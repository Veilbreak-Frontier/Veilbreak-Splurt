// Manages the SSjukebox subsystem, sound channel allocation, directory resolution, and periodic jukebox processing.
SUBSYSTEM_DEF(jukebox)
	name = "Online Jukebox"
	init_stage = INITSTAGE_MAIN
	priority = FIRE_PRIORITY_ASSETS
	ss_flags = SS_KEEP_TIMING
	wait = 1 SECONDS

	var/api_url = "http://localhost:8001"
	var/api_healthy = FALSE
	var/cached_music_dir
	var/list/library_tracks = list()
	var/list/cached_ui_tracks
	var/list/cached_ui_stats
	var/list/available_channels = list()
	var/list/active_requests = list()
	var/next_request_id = 0
	var/list/download_cooldowns = list()
	var/list/datum/online_jukebox/active_jukeboxes = list()
	var/next_health_check = 0
	var/library_loaded = FALSE

/datum/controller/subsystem/jukebox/Initialize()
	if(!length(available_channels))
		populate_channels()
	load_library()
	check_health_async()
	return SS_INIT_SUCCESS

/datum/controller/subsystem/jukebox/fire()
	if(world.time >= next_health_check)
		check_health_async()
		next_health_check = world.time + (1 MINUTES)

	for(var/datum/online_jukebox/juke as anything in active_jukeboxes.Copy())
		if(QDELETED(juke))
			active_jukeboxes -= juke
			continue
		juke.process_tick()

/datum/controller/subsystem/jukebox/proc/populate_channels()
	available_channels = list()
	for(var/channel in JUKEBOX_CHANNEL_MIN to JUKEBOX_CHANNEL_MAX)
		available_channels += channel

/datum/controller/subsystem/jukebox/proc/allocate_channel()
	if(!length(available_channels))
		populate_channels()
	var/idx = length(available_channels)
	var/channel = available_channels[idx]
	available_channels.Cut(idx)
	return channel

/datum/controller/subsystem/jukebox/proc/free_channel(channel)
	if(!isnum(channel) || channel < JUKEBOX_CHANNEL_MIN || channel > JUKEBOX_CHANNEL_MAX)
		return
	if(!(channel in available_channels))
		available_channels += channel

/datum/controller/subsystem/jukebox/proc/get_music_dir()
	if(cached_music_dir)
		return cached_music_dir
	var/local_path = "data/config/[JUKEBOX_MUSIC_DIR_NAME]"
	if(fexists(local_path))
		cached_music_dir = local_path
		return cached_music_dir
	var/shared_path = "/srv/tgstation_instances/livenew/Configuration/GameStaticFiles/config/[JUKEBOX_MUSIC_DIR_NAME]"
	if(fexists(shared_path))
		cached_music_dir = shared_path
		return cached_music_dir
	cached_music_dir = "config/[JUKEBOX_MUSIC_DIR_NAME]"
	return cached_music_dir

/datum/controller/subsystem/jukebox/proc/get_sounds_dir()
	return "[get_music_dir()]/sounds"

/datum/controller/subsystem/jukebox/proc/get_library_file()
	return "[get_music_dir()]/music_library.json"

/datum/controller/subsystem/jukebox/proc/update_all_uis()
	for(var/datum/online_jukebox/juke as anything in active_jukeboxes.Copy())
		if(!QDELETED(juke))
			juke.ui?.update_ui()
