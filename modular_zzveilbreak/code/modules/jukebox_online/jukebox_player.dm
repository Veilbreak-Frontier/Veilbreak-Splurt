// Defines the /datum/online_jukebox playback controller, file polling, and audio stream lifecycle.
/datum/online_jukebox
	VAR_FINAL/atom/parent_atom
	VAR_FINAL/datum/online_jukebox_ui/ui
	VAR_FINAL/sound/active_song_sound
	VAR_FINAL/online_channel

	var/active_sound_file
	var/online_track_url
	var/online_track_name
	var/online_track_duration = 0
	var/online_track_hash
	var/playing_online = FALSE
	var/track_start_time = 0
	var/volume = 50
	var/sound_loops = FALSE
	var/online_error_message = ""
	var/downloading = FALSE

	VAR_PRIVATE/list/mob/listeners = list()
	VAR_PRIVATE/list/mob/pending_listeners = list()
	VAR_PRIVATE/list/listener_containers = list()
	VAR_PRIVATE/list/container_refs = list()
	VAR_PRIVATE/sound_range
	VAR_PRIVATE/x_cutoff
	VAR_PRIVATE/z_cutoff
	VAR_PRIVATE/last_ui_update = 0
	VAR_PRIVATE/ui_update_cooldown = 1 SECONDS
	VAR_PRIVATE/file_poll_timerid

/datum/online_jukebox/New(atom/new_parent)
	if(!ismovable(new_parent) && !isturf(new_parent))
		stack_trace("[type] created on non-turf or non-movable: [new_parent ? "[new_parent] ([new_parent.type])" : "null"]")
		qdel(src)
		return

	parent_atom = new_parent
	online_channel = SSjukebox.allocate_channel()

	sound_range = world.view
	var/list/worldviewsize = getviewsize(sound_range)
	x_cutoff = ceil(worldviewsize[1] * 1.25 / 2)
	z_cutoff = ceil(worldviewsize[2] * 1.25 / 2)

	var/static/list/connections = list(COMSIG_ATOM_ENTERED = PROC_REF(check_new_listener))
	AddComponent(/datum/component/connect_range, parent_atom, connections, max(x_cutoff, z_cutoff))

	RegisterSignal(parent_atom, COMSIG_ENTER_AREA, PROC_REF(on_enter_area))
	RegisterSignal(parent_atom, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(parent_atom, COMSIG_QDELETING, PROC_REF(on_parent_deleted))

	ui = new /datum/online_jukebox_ui(src)
	SSjukebox.active_jukeboxes += src

	if(!SSjukebox.library_loaded)
		SSjukebox.load_library()

/datum/online_jukebox/Destroy()
	SSjukebox.active_jukeboxes -= src
	stop_music()
	if(online_channel)
		SSjukebox.free_channel(online_channel)
		online_channel = null
	QDEL_NULL(ui)
	parent_atom = null
	return ..()

/datum/online_jukebox/proc/on_parent_deleted(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/online_jukebox/proc/on_moved(datum/source, ...)
	SIGNAL_HANDLER
	check_all_ranges()

/datum/online_jukebox/proc/on_enter_area(datum/source, area/new_area)
	SIGNAL_HANDLER
	if(!active_song_sound)
		return
	var/new_env = isnull(new_area?.sound_environment) ? SOUND_ENVIRONMENT_NONE : new_area.sound_environment
	if(active_song_sound.environment != new_env)
		active_song_sound.environment = new_env
		update_all()

/datum/online_jukebox/proc/set_status_message(message)
	online_error_message = message
	ui?.update_ui(force = TRUE)

/datum/online_jukebox/proc/process_tick()
	if(!playing_online || QDELETED(src))
		return

	if(ui && world.time >= last_ui_update + ui_update_cooldown)
		ui.update_ui()
		last_ui_update = world.time

	if(online_track_duration > 0 && (world.time - track_start_time >= online_track_duration))
		if(!sound_loops)
			stop_music()
		else
			var/elapsed = world.time - track_start_time
			track_start_time += floor(elapsed / online_track_duration) * online_track_duration

/datum/online_jukebox/proc/get_online_ui_data()
	return list(
		"online_track_url" = online_track_url,
		"online_track_name" = online_track_name,
		"online_track_duration" = online_track_duration,
		"playing_online" = playing_online,
		"track_progress" = get_track_progress(),
		"online_error_message" = online_error_message,
		"volume" = volume,
		"sound_loops" = sound_loops,
		"api_healthy" = SSjukebox.api_healthy,
		"active_song_sound" = !!active_song_sound,
		"library_tracks" = SSjukebox.get_ui_tracks(),
		"library_stats" = SSjukebox.get_ui_stats(),
		"update_timestamp" = world.time,
		"downloading" = downloading,
	)

/datum/online_jukebox/proc/get_track_progress()
	if(!playing_online || !online_track_duration || !track_start_time)
		return 0
	var/progress = world.time - track_start_time
	if(progress >= online_track_duration)
		return sound_loops ? (progress % online_track_duration) : online_track_duration
	return progress

/datum/online_jukebox/proc/play_library_track_on_success(url_hash, mob/user)
	var/list/track_data = SSjukebox.library_tracks[url_hash]
	if(!track_data)
		set_status_message("Track downloaded but not found in library.")
		return FALSE
	online_error_message = ""
	return play_library_track(url_hash, user)

/datum/online_jukebox/proc/play_library_track(url_hash, mob/user)
	var/list/track_data = SSjukebox.library_tracks[url_hash]
	if(!track_data)
		set_status_message("Track not found in library.")
		return FALSE

	if(!isnull(file_poll_timerid))
		deltimer(file_poll_timerid)
		file_poll_timerid = null

	var/sound_path = "[SSjukebox.get_sounds_dir()]/[url_hash].ogg"
	if(fexists(sound_path))
		return play_library_track_internal(url_hash, user)

	set_status_message("Waiting for sound file...")
	file_poll_timerid = addtimer(CALLBACK(src, PROC_REF(poll_for_file), url_hash, user, sound_path, 10), 2 SECONDS, TIMER_UNIQUE | TIMER_STOPPABLE | TIMER_DELETE_ME)
	return TRUE

/datum/online_jukebox/proc/poll_for_file(url_hash, mob/user, sound_path, attempts)
	file_poll_timerid = null
	if(QDELETED(src))
		return
	if(fexists(sound_path))
		play_library_track_internal(url_hash, user)
		return
	if(attempts > 0)
		file_poll_timerid = addtimer(CALLBACK(src, PROC_REF(poll_for_file), url_hash, user, sound_path, attempts - 1), 1 SECONDS, TIMER_UNIQUE | TIMER_STOPPABLE | TIMER_DELETE_ME)
	else
		set_status_message("Sound file missing; try refreshing the library.")

/datum/online_jukebox/proc/play_library_track_internal(url_hash, mob/user)
	var/list/track_data = SSjukebox.library_tracks[url_hash]
	if(!track_data)
		return FALSE

	var/obj/machinery/jukebox/online/parent_obj = parent_atom
	if(istype(parent_obj))
		if(!parent_obj.anchored)
			set_status_message("The jukebox must be secured to the floor to play music!")
			return FALSE
		if(parent_obj.music_player?.active_song_sound)
			parent_obj.music_player.unlisten_all()

	stop_music()

	var/sound_path = "[SSjukebox.get_sounds_dir()]/[url_hash].ogg"
	active_sound_file = file(sound_path)

	online_track_url = track_data["url"]
	online_track_name = track_data["track_name"]
	online_track_duration = (track_data["duration"] || 0) * 10
	if(online_track_duration <= 0)
		online_track_duration = SSsounds.get_sound_length(active_sound_file)
	online_track_hash = url_hash
	playing_online = TRUE
	track_start_time = world.time
	online_error_message = ""

	var/area/juke_area = get_area(parent_atom)

	var/sound/stream_sound = sound(null)
	stream_sound.atom = parent_atom
	stream_sound.channel = online_channel
	stream_sound.priority = 255
	stream_sound.falloff = 2
	stream_sound.y = 1
	stream_sound.volume = volume
	stream_sound.environment = isnull(juke_area?.sound_environment) ? SOUND_ENVIRONMENT_NONE : juke_area.sound_environment
	stream_sound.repeat = sound_loops
	stream_sound.status = SOUND_STREAM

	active_song_sound = stream_sound

	for(var/atom/movable/nearby in range(max(x_cutoff, z_cutoff), parent_atom))
		if(ismob(nearby))
			try_register_mob(nearby)
		for(var/mob/nested_mob in nearby.get_all_contents_type(/mob))
			try_register_mob(nested_mob)

	if(istype(parent_obj))
		parent_obj.update_use_power(ACTIVE_POWER_USE)
		parent_obj.update_appearance(UPDATE_ICON_STATE)

	SSjukebox.record_play(url_hash)
	ui?.update_ui(force = TRUE)
	return TRUE

/datum/online_jukebox/proc/stop_music()
	if(!isnull(file_poll_timerid))
		deltimer(file_poll_timerid)
		file_poll_timerid = null

	var/was_playing = playing_online || !isnull(active_song_sound)
	playing_online = FALSE
	active_song_sound = null
	active_sound_file = null
	online_error_message = ""

	unlisten_all()

	online_track_url = null
	online_track_name = null
	online_track_duration = 0
	online_track_hash = null
	track_start_time = 0

	var/obj/machinery/jukebox/online/parent_obj = parent_atom
	if(istype(parent_obj) && !QDELETED(parent_obj))
		if(was_playing)
			playsound(parent_obj, 'sound/machines/terminal/terminal_off.ogg', 50, TRUE)
		parent_obj.update_use_power(IDLE_POWER_USE)
		parent_obj.update_appearance(UPDATE_ICON_STATE)

	ui?.update_ui(force = TRUE)

/datum/online_jukebox/proc/set_new_volume(new_volume)
	volume = clamp(new_volume, 0, 100)
	if(active_song_sound)
		active_song_sound.volume = volume
		update_all()
	ui?.update_ui(force = TRUE)

/datum/online_jukebox/proc/set_looping(looping)
	sound_loops = !!looping
	if(sound_loops && online_track_duration > 0 && track_start_time > 0)
		var/elapsed = world.time - track_start_time
		if(elapsed >= online_track_duration)
			track_start_time += floor(elapsed / online_track_duration) * online_track_duration
	if(active_song_sound)
		active_song_sound.repeat = sound_loops
		update_all()
	ui?.update_ui(force = TRUE)
