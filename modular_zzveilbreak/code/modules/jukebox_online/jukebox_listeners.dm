// Uses the exact vanilla /datum/jukebox spatial, mute, and listener registration pipeline for /datum/online_jukebox.
#define ONLINE_JUKE_MUTE_DEAF (1<<0)
#define ONLINE_JUKE_MUTE_PREF (1<<1)
#define ONLINE_JUKE_MUTE_RANGE (1<<2)

/datum/online_jukebox/proc/unlisten_all()
	for(var/mob/listening as anything in listeners.Copy())
		deregister_listener(listening)
	listeners.Cut()
	listener_containers.Cut()
	for(var/atom/container as anything in container_refs.Copy())
		UnregisterSignal(container, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))
	container_refs.Cut()
	active_song_sound = null

/datum/online_jukebox/proc/update_all()
	for(var/mob/listening as anything in listeners.Copy())
		update_listener(listening)

/datum/online_jukebox/proc/check_new_listener(datum/source, atom/movable/entered)
	SIGNAL_HANDLER
	if(isnull(active_song_sound) || !ismovable(entered))
		return
	if(ismob(entered) && !(entered in listeners))
		register_listener(entered)
	for(var/mob/nested_mob in entered.get_all_contents_type(/mob))
		if(!(nested_mob in listeners))
			register_listener(nested_mob)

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
	track_listener_containers(new_listener)

	var/pref_volume = new_listener.client?.prefs.read_preference(/datum/preference/numeric/volume/sound_jukebox)
	if(HAS_TRAIT(new_listener, TRAIT_DEAF) || !pref_volume)
		listeners[new_listener] |= SOUND_MUTE

	update_listener(new_listener)
	listeners[new_listener] |= SOUND_UPDATE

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
		if(nested_mob in listeners)
			update_listener(nested_mob)

/datum/online_jukebox/proc/listener_deleted(mob/source)
	SIGNAL_HANDLER
	deregister_listener(source)

/datum/online_jukebox/proc/listener_moved(mob/source)
	SIGNAL_HANDLER
	if(!(source in listeners))
		return
	track_listener_containers(source)
	update_listener(source)

/datum/online_jukebox/proc/listener_login(mob/source)
	SIGNAL_HANDLER
	deregister_listener(source)
	register_listener(source)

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
	var/pref_volume = listener.client?.prefs.read_preference(/datum/preference/numeric/volume/sound_jukebox)
	if((reason & ONLINE_JUKE_MUTE_PREF) && !pref_volume)
		return FALSE

	if(reason & ONLINE_JUKE_MUTE_RANGE)
		var/turf/sound_turf = get_turf(parent_atom)
		var/turf/listener_turf = get_turf(listener)
		if(isnull(sound_turf) || isnull(listener_turf))
			return FALSE
		if(sound_turf.z != listener_turf.z)
			return FALSE
		if(abs(sound_turf.x - listener_turf.x) > x_cutoff)
			return FALSE
		if(abs(sound_turf.y - listener_turf.y) > z_cutoff)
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
		COMSIG_QDELETING,
		COMSIG_MOVABLE_MOVED,
		COMSIG_MOB_JUKEBOX_PREFERENCE_APPLIED,
		SIGNAL_ADDTRAIT(TRAIT_DEAF),
		SIGNAL_REMOVETRAIT(TRAIT_DEAF),
	))

/datum/online_jukebox/proc/update_listener(mob/listener)
	if(isnull(active_song_sound) || isnull(listener?.client))
		return

	active_song_sound.status = listeners[listener] || NONE

	var/turf/sound_turf = get_turf(parent_atom)
	var/turf/listener_turf = get_turf(listener)
	if(isnull(sound_turf) || isnull(listener_turf))
		active_song_sound.x = 0
		active_song_sound.z = 0
	else if(sound_turf.z != listener_turf.z)
		listeners[listener] |= SOUND_MUTE
	else
		var/new_x = sound_turf.x - listener_turf.x
		var/new_z = sound_turf.y - listener_turf.y

		if((abs(new_x) > x_cutoff || abs(new_z) > z_cutoff))
			listeners[listener] |= SOUND_MUTE
		else if(listeners[listener] & SOUND_MUTE)
			unmute_listener(listener, ONLINE_JUKE_MUTE_RANGE)

		active_song_sound.x = new_x
		active_song_sound.z = new_z

		var/pref_volume = listener.client?.prefs.read_preference(/datum/preference/numeric/volume/sound_jukebox)
		if(!pref_volume)
			listeners[listener] |= SOUND_MUTE
		else
			unmute_listener(listener, ONLINE_JUKE_MUTE_PREF)
			active_song_sound.volume = volume * (pref_volume / 100)

	SEND_SOUND(listener, active_song_sound)

#undef ONLINE_JUKE_MUTE_DEAF
#undef ONLINE_JUKE_MUTE_PREF
#undef ONLINE_JUKE_MUTE_RANGE
