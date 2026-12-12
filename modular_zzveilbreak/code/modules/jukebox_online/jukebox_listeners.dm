// Manages spatial hearing, listener registration, muting, and client reconnect updates for /datum/online_jukebox using BYOND 516 sound.atom.
/datum/online_jukebox/proc/unlisten_all()
	for(var/mob/listening as anything in listeners.Copy())
		deregister_listener(listening)
	listeners.Cut()
	listener_containers.Cut()
	for(var/atom/container as anything in container_refs.Copy())
		UnregisterSignal(container, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))
	container_refs.Cut()
	for(var/mob/pending as anything in pending_listeners.Copy())
		remove_pending_listener(pending)
	pending_listeners.Cut()

/datum/online_jukebox/proc/update_all()
	for(var/mob/listening as anything in listeners.Copy())
		update_listener(listening)

/datum/online_jukebox/proc/check_all_ranges()
	for(var/mob/listening as anything in listeners.Copy())
		if(isnull(listening?.client) || !is_in_range(listening))
			deregister_listener(listening)

/datum/online_jukebox/proc/is_in_range(mob/listener)
	var/turf/sound_turf = get_turf(parent_atom)
	var/turf/listener_turf = get_turf(listener)
	if(isnull(sound_turf) || isnull(listener_turf) || sound_turf.z != listener_turf.z)
		return FALSE
	return abs(sound_turf.x - listener_turf.x) <= x_cutoff && abs(sound_turf.y - listener_turf.y) <= z_cutoff

/datum/online_jukebox/proc/check_new_listener(datum/source, atom/movable/entered)
	SIGNAL_HANDLER
	if(isnull(active_song_sound) || !ismovable(entered))
		return
	if(ismob(entered))
		try_register_mob(entered)
	for(var/mob/nested_mob in entered.get_all_contents_type(/mob))
		try_register_mob(nested_mob)

/datum/online_jukebox/proc/try_register_mob(mob/candidate)
	if(!ismob(candidate) || (candidate in listeners) || !is_in_range(candidate))
		return
	if(isnull(candidate.client))
		add_pending_listener(candidate)
		return
	register_listener(candidate)

/datum/online_jukebox/proc/add_pending_listener(mob/candidate)
	if(!ismob(candidate) || (candidate in pending_listeners))
		return
	pending_listeners += candidate
	RegisterSignal(candidate, COMSIG_MOB_LOGIN, PROC_REF(listener_login))
	RegisterSignal(candidate, COMSIG_QDELETING, PROC_REF(pending_mob_deleted))

/datum/online_jukebox/proc/remove_pending_listener(mob/candidate)
	if(!candidate || !(candidate in pending_listeners))
		return
	pending_listeners -= candidate
	UnregisterSignal(candidate, list(COMSIG_MOB_LOGIN, COMSIG_QDELETING))

/datum/online_jukebox/proc/pending_mob_deleted(mob/source)
	SIGNAL_HANDLER
	remove_pending_listener(source)

/datum/online_jukebox/proc/register_listener(mob/new_listener)
	if(!ismob(new_listener) || isnull(new_listener.client) || (new_listener in listeners) || !is_in_range(new_listener))
		return

	remove_pending_listener(new_listener)

	listeners[new_listener] = NONE
	RegisterSignal(new_listener, COMSIG_QDELETING, PROC_REF(listener_deleted))
	RegisterSignal(new_listener, COMSIG_MOB_LOGOUT, PROC_REF(listener_logout))
	RegisterSignal(new_listener, COMSIG_MOVABLE_MOVED, PROC_REF(listener_moved))
	RegisterSignal(new_listener, COMSIG_MOB_JUKEBOX_PREFERENCE_APPLIED, PROC_REF(listener_pref_changed))
	RegisterSignals(new_listener, list(SIGNAL_ADDTRAIT(TRAIT_DEAF), SIGNAL_REMOVETRAIT(TRAIT_DEAF)), PROC_REF(listener_deaf))

	track_listener_containers(new_listener)

	var/pref_volume = new_listener.client.prefs?.read_preference(/datum/preference/numeric/volume/sound_jukebox)
	if(HAS_TRAIT(new_listener, TRAIT_DEAF) || !pref_volume)
		listeners[new_listener] |= SOUND_MUTE

	update_listener(new_listener)

/datum/online_jukebox/proc/track_listener_containers(mob/listener)
	untrack_listener_containers(listener)
	var/list/tracked = list()
	var/atom/curr = listener.loc
	while(ismovable(curr))
		tracked += curr
		var/refs = container_refs[curr] || 0
		if(refs == 0)
			RegisterSignal(curr, COMSIG_MOVABLE_MOVED, PROC_REF(container_moved))
			RegisterSignal(curr, COMSIG_QDELETING, PROC_REF(container_deleted))
		container_refs[curr] = refs + 1
		curr = curr.loc
	if(length(tracked))
		listener_containers[listener] = tracked

/datum/online_jukebox/proc/untrack_listener_containers(mob/listener)
	var/list/tracked = listener_containers[listener]
	if(!tracked)
		return
	listener_containers -= listener
	for(var/atom/curr as anything in tracked)
		var/refs = container_refs[curr]
		if(isnull(refs))
			continue
		if(refs <= 1)
			container_refs -= curr
			UnregisterSignal(curr, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))
		else
			container_refs[curr] = refs - 1

/datum/online_jukebox/proc/container_deleted(atom/movable/source)
	SIGNAL_HANDLER
	container_refs -= source
	UnregisterSignal(source, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))

/datum/online_jukebox/proc/container_moved(atom/movable/source, ...)
	SIGNAL_HANDLER
	for(var/mob/nested_mob in source.get_all_contents_type(/mob))
		if((nested_mob in listeners) && !is_in_range(nested_mob))
			deregister_listener(nested_mob)

/datum/online_jukebox/proc/listener_deleted(mob/source)
	SIGNAL_HANDLER
	deregister_listener(source)

/datum/online_jukebox/proc/listener_logout(mob/source)
	SIGNAL_HANDLER
	deregister_listener(source)
	if(!QDELETED(source) && !isnull(active_song_sound) && is_in_range(source))
		add_pending_listener(source)

/datum/online_jukebox/proc/listener_login(mob/source)
	SIGNAL_HANDLER
	remove_pending_listener(source)
	if(!isnull(active_song_sound) && is_in_range(source))
		register_listener(source)

/datum/online_jukebox/proc/listener_moved(mob/source)
	SIGNAL_HANDLER
	if(!(source in listeners))
		return
	if(!is_in_range(source))
		deregister_listener(source)
		return
	track_listener_containers(source)

/datum/online_jukebox/proc/listener_pref_changed(mob/source)
	SIGNAL_HANDLER
	if(source in listeners)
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

	listeners[listener] &= ~SOUND_MUTE
	return TRUE

/datum/online_jukebox/proc/deregister_listener(mob/no_longer_listening)
	if(!no_longer_listening)
		return
	listeners -= no_longer_listening
	untrack_listener_containers(no_longer_listening)
	no_longer_listening.stop_sound_channel(online_channel)
	UnregisterSignal(no_longer_listening, list(
		COMSIG_MOB_LOGIN,
		COMSIG_MOB_LOGOUT,
		COMSIG_QDELETING,
		COMSIG_MOVABLE_MOVED,
		COMSIG_MOB_JUKEBOX_PREFERENCE_APPLIED,
		SIGNAL_ADDTRAIT(TRAIT_DEAF),
		SIGNAL_REMOVETRAIT(TRAIT_DEAF),
	))

/datum/online_jukebox/proc/update_listener(mob/listener)
	if(isnull(active_song_sound) || QDELETED(src))
		return

	if(isnull(listener?.client) || !is_in_range(listener))
		deregister_listener(listener)
		return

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
		active_song_sound.file = active_sound_file
		active_song_sound.atom = parent_atom
		if(track_start_time)
			var/elapsed_ticks = world.time - track_start_time
			if(sound_loops && online_track_duration > 0)
				elapsed_ticks %= online_track_duration
			if(elapsed_ticks > 0)
				active_song_sound.offset = elapsed_ticks / 10
		active_song_sound.status = SOUND_STREAM | (listeners[listener] || NONE)
		listeners[listener] |= SOUND_UPDATE
	else
		active_song_sound.file = null
		active_song_sound.status = SOUND_STREAM | (listeners[listener] || NONE)

	SEND_SOUND(listener, active_song_sound)
	active_song_sound.file = null
	active_song_sound.status = SOUND_STREAM
	active_song_sound.offset = 0
