// Handles loading, sorting, caching, URL validation, play count recording, and pruning of the online jukebox track library.
/proc/cmp_online_jukebox_tracks(list/a, list/b)
	if(a["play_count"] != b["play_count"])
		return a["play_count"] - b["play_count"]
	return a["last_played"] - b["last_played"]

/datum/controller/subsystem/jukebox/proc/invalidate_cache()
	cached_ui_tracks = null
	cached_ui_stats = null

/datum/controller/subsystem/jukebox/proc/load_library()
	library_loaded = TRUE
	var/library_path = get_library_file()
	if(!fexists(library_path))
		return FALSE

	var/json_data = file2text(library_path)
	if(!json_data)
		return FALSE

	var/list/library_data = json_decode(json_data)
	if(!islist(library_data) || !islist(library_data["tracks"]))
		return FALSE

	library_tracks.Cut()
	var/list/raw_tracks = library_data["tracks"]
	var/list/play_counts = islist(library_data["play_count"]) ? library_data["play_count"] : list()
	var/list/last_played_times = islist(library_data["last_played"]) ? library_data["last_played"] : list()

	for(var/url_hash in raw_tracks)
		var/list/track_data = raw_tracks[url_hash]
		if(!islist(track_data))
			continue
		library_tracks[url_hash] = list(
			"file_path" = track_data["file_path"],
			"track_name" = track_data["track_name"] || "Unknown Track",
			"duration" = text2num(track_data["duration"]) || 0,
			"url" = track_data["url"],
			"url_hash" = track_data["url_hash"] || url_hash,
			"play_count" = text2num(play_counts[url_hash]) || 0,
			"last_played" = text2num(last_played_times[url_hash]) || 0,
		)

	invalidate_cache()
	update_all_uis()
	return TRUE

/datum/controller/subsystem/jukebox/proc/get_sorted_tracks()
	var/list/tracks = list()
	for(var/url_hash in library_tracks)
		tracks += list(library_tracks[url_hash])
	sortTim(tracks, GLOBAL_PROC_REF(cmp_online_jukebox_tracks))
	return tracks

/datum/controller/subsystem/jukebox/proc/get_ui_tracks()
	if(cached_ui_tracks)
		return cached_ui_tracks

	var/list/ui_tracks = list()
	for(var/list/track in get_sorted_tracks())
		var/last_played = track["last_played"]
		ui_tracks += list(list(
			"name" = track["track_name"],
			"duration" = DisplayTimeText(track["duration"] * 10),
			"url_hash" = track["url_hash"],
			"play_count" = track["play_count"],
			"last_played" = last_played ? time2text(last_played, "YYYY/MM/DD hh:mm:ss") : "Never",
		))
	cached_ui_tracks = ui_tracks
	return cached_ui_tracks

/datum/controller/subsystem/jukebox/proc/get_ui_stats()
	if(cached_ui_stats)
		return cached_ui_stats

	var/list/sorted = get_sorted_tracks()
	var/list/most_played = list()
	var/total_len = length(sorted)
	if(total_len > 0)
		for(var/i in total_len to max(1, total_len - 2) step -1)
			var/list/track = sorted[i]
			most_played += list(list(
				"name" = track["track_name"],
				"plays" = track["play_count"],
			))

	cached_ui_stats = list(
		"total_tracks" = length(library_tracks),
		"max_tracks" = JUKEBOX_MAX_LIBRARY_TRACKS,
		"most_played" = most_played,
	)
	return cached_ui_stats

/datum/controller/subsystem/jukebox/proc/validate_url(url)
	if(!istext(url) || !findtext(url, "http"))
		return list("valid" = FALSE, "error" = "Invalid URL.")
	var/static/list/supported_domains = list("soundcloud.com", "bandcamp.com")
	for(var/domain in supported_domains)
		if(findtext(url, domain))
			return list("valid" = TRUE)
	return list("valid" = FALSE, "error" = "Unsupported platform. Supported: SoundCloud, Bandcamp.")

/datum/controller/subsystem/jukebox/proc/record_play(url_hash)
	if(!url_hash)
		return
	var/list/track = library_tracks[url_hash]
	if(!track)
		return
	track["play_count"]++
	track["last_played"] = world.realtime
	invalidate_cache()

	var/datum/http_request/request = new()
	request.prepare(RUSTG_HTTP_METHOD_POST, "[api_url]/record_play/[url_hash]", "", "")
	request.begin_async()
	prune_library()

/datum/controller/subsystem/jukebox/proc/prune_library()
	if(length(library_tracks) <= JUKEBOX_MAX_LIBRARY_TRACKS)
		return TRUE
	var/list/sorted = get_sorted_tracks()
	if(!length(sorted))
		return FALSE

	var/list/in_use_hashes = list()
	for(var/datum/online_jukebox/juke as anything in active_jukeboxes)
		if(!QDELETED(juke) && juke.playing_online && juke.online_track_hash)
			in_use_hashes[juke.online_track_hash] = TRUE

	var/remove_hash
	for(var/list/candidate in sorted)
		var/cand_hash = candidate["url_hash"]
		if(!in_use_hashes[cand_hash])
			remove_hash = cand_hash
			break

	if(!remove_hash)
		return FALSE

	library_tracks -= remove_hash
	invalidate_cache()

	var/sound_path = "[get_sounds_dir()]/[remove_hash].ogg"
	if(fexists(sound_path))
		fdel(sound_path)

	var/datum/http_request/request = new()
	request.prepare(RUSTG_HTTP_METHOD_DELETE, "[api_url]/remove_track/[remove_hash]", "", "")
	request.begin_async()
	return TRUE
