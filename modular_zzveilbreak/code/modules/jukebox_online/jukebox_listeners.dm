// Manages spatial hearing, listener registration, muting, and client reconnect updates for /datum/online_jukebox.
/datum/online_jukebox/proc/unlisten_all()
	for(var/mob/listening as anything in listeners.Copy())
		deregister_listener(listening)
	listeners.Cut()

/datum/online_jukebox/proc/update_all()
	for(var/mob/listening as anything in listeners.Copy())
		update_listener(listening)

/datum/online_jukebox/proc/check_new_listener(datum/source, atom/movable/entered)
	SIGNAL_HANDLER
	if(isnull(active_song_sound) || !ismob(entered) || (entered in listeners))
		return
	register_listener(entered)

/datum/online_jukebox/proc/register_listener(mob/new_listener)
	if(!ismob(new_listener) || (new_listener in listeners))
		return

	listeners[new_listener] = NONE
	RegisterSignal(new_listener, COMSIG_QDELETING, PROC_REF(listener_deleted))

	if(isnull(new_listener.client))
		RegisterSignal(new_listener, COMSIG_MOB_LOGIN, PROC_REF(listener_login))
		return

	RegisterSignals(new_listener, list(COMSIG_MOVABLE_MOVED, COMSIG_MOB_JUKEBOX_PREFERENCE_APPLIED), PROC_REF(listener_moved))
	RegisterSignals(new_listener, list(SIGNAL_ADDTRAIT(TRAIT_DEAF), SIGNAL_REMOVETRAIT(TRAIT_DEAF)), PROC_REF(listener_deaf))

	var/pref_volume = new_listener.client.prefs?.read_preference(/datum/preference/numeric/volume/sound_jukebox)
	if(HAS_TRAIT(new_listener, TRAIT_DEAF) || !pref_volume)
		listeners[new_listener] |= SOUND_MUTE

	update_listener(new_listener)
	listeners[new_listener] |= SOUND_UPDATE

/datum/online_jukebox/proc/listener_deleted(mob/source)
	SIGNAL_HANDLER
	deregister_listener(source)

/datum/online_jukebox/proc/listener_login(mob/source)
	SIGNAL_HANDLER
	deregister_listener(source)
	register_listener(source)

/datum/online_jukebox/proc/listener_moved(mob/source)
	SIGNAL_HANDLER
	update_listener(source)

/datum/online_jukebox/proc/listener_deaf(mob/source)
	SIGNAL_HANDLER
	if(HAS_TRAIT(source, TRAIT_DEAF))
		listeners[source] |= SOUND_MUTE
	else if(!unmute_listener(source, ONLINE_JUKE_MUTE_DEAF))
		return
	update_listener(source)

/datum/online_jukebox/proc/unmute_listener(mob/listener, reason)
	reason = ~reason
	if((reason & ONLINE_JUKE_MUTE_DEAF) && HAS_TRAIT(listener, TRAIT_DEAF))
		return FALSE
	var/pref_volume = listener.client?.prefs?.read_preference(/datum/preference/numeric/volume/sound_jukebox)
	if((reason & ONLINE_JUKE_MUTE_PREF) && !pref_volume)
		return FALSE
	if(reason & ONLINE_JUKE_MUTE_RANGE)
		var/turf/sound_turf = get_turf(parent_atom)
		var/turf/listener_turf = get_turf(listener)
		if(isnull(sound_turf) || isnull(listener_turf) || sound_turf.z != listener_turf.z)
			return FALSE
		if(abs(sound_turf.x - listener_turf.x) > x_cutoff || abs(sound_turf.y - listener_turf.y) > z_cutoff)
			return FALSE

	listeners[listener] &= ~SOUND_MUTE
	return TRUE

/datum/online_jukebox/proc/deregister_listener(mob/no_longer_listening)
	if(!no_longer_listening)
		return
	listeners -= no_longer_listening
	no_longer_listening.stop_sound_channel(online_channel)
	UnregisterSignal(no_longer_listening, list(
		COMSIG_MOB_LOGIN,
		COMSIG_QDELETING,
		COMSIG_MOVABLE_MOVED,
		COMSIG_MOB_JUKEBOX_PREFERENCE_APPLIED,
		SIGNAL_ADDTRAIT(TRAIT_DEAF),
		SIGNAL_REMOVETRAIT(TRAIT_DEAF),
	))

/datum/online_jukebox/proc/update_listener(mob/listener)
	if(isnull(active_song_sound) || isnull(listener?.client) || QDELETED(src))
		return

	var/turf/sound_turf = get_turf(parent_atom)
	var/turf/listener_turf = get_turf(listener)

	if(isnull(sound_turf) || isnull(listener_turf) || sound_turf.z != listener_turf.z)
		listeners[listener] |= SOUND_MUTE
		active_song_sound.x = 0
		active_song_sound.z = 0
		active_song_sound.volume = 0
	else
		var/new_x = sound_turf.x - listener_turf.x
		var/new_z = sound_turf.y - listener_turf.y
		if(abs(new_x) > x_cutoff || abs(new_z) > z_cutoff)
			listeners[listener] |= SOUND_MUTE
		else if(listeners[listener] & SOUND_MUTE)
			unmute_listener(listener, ONLINE_JUKE_MUTE_RANGE)

		active_song_sound.x = new_x
		active_song_sound.z = new_z

		var/pref_volume = listener.client.prefs?.read_preference(/datum/preference/numeric/volume/sound_jukebox)
		if(!pref_volume || (listeners[listener] & SOUND_MUTE))
			if(!pref_volume)
				listeners[listener] |= SOUND_MUTE
			active_song_sound.volume = 0
		else
			unmute_listener(listener, ONLINE_JUKE_MUTE_PREF)
			active_song_sound.volume = volume * (pref_volume / 100)

	var/is_first_play = !(listeners[listener] & SOUND_UPDATE)
	if(is_first_play)
		if(track_start_time)
			var/elapsed_ticks = world.time - track_start_time
			if(elapsed_ticks > 0)
				active_song_sound.offset = elapsed_ticks / 10
		active_song_sound.status = SOUND_STREAM | (listeners[listener] || NONE)
	else
		active_song_sound.status = listeners[listener] || NONE

	SEND_SOUND(listener, active_song_sound)
	active_song_sound.status = SOUND_STREAM
	active_song_sound.offset = 0
