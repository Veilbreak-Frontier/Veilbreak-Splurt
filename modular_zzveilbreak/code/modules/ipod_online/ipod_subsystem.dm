SUBSYSTEM_DEF(ipod)
	name = "Fenotech Earpod Audio"
	init_stage = INITSTAGE_MAIN
	priority = FIRE_PRIORITY_ASSETS
	ss_flags = SS_KEEP_TIMING
	wait = 30 SECONDS

	var/api_url = "http://localhost:8003"
	var/public_api_url = "https://veilbreak-frontier.net/earpod"
	var/api_healthy = FALSE
	var/cached_music_dir
	var/list/library_tracks = list()
	var/list/downloading_tracks = list()
	var/list/available_channels = list()
	var/list/active_requests = list()
	var/next_request_id = 0

/datum/controller/subsystem/ipod/Initialize()
	if(!length(available_channels))
		populate_channels()
	load_public_url_config()
	load_library_from_disk()
	check_health_async()
	sync_tracks_async()
	return SS_INIT_SUCCESS

/datum/controller/subsystem/ipod/fire()
	check_health_async()
	sync_tracks_async()

/datum/controller/subsystem/ipod/proc/populate_channels()
	available_channels = list()
	for(var/channel in IPOD_CHANNEL_MIN to IPOD_CHANNEL_MAX)
		available_channels += channel

/datum/controller/subsystem/ipod/proc/allocate_channel()
	if(!length(available_channels))
		populate_channels()
	var/idx = length(available_channels)
	var/channel = available_channels[idx]
	available_channels.Cut(idx)
	return channel

/datum/controller/subsystem/ipod/proc/free_channel(channel)
	if(!isnum(channel) || channel < IPOD_CHANNEL_MIN || channel > IPOD_CHANNEL_MAX)
		return
	if(!(channel in available_channels))
		available_channels += channel

/datum/controller/subsystem/ipod/proc/get_music_dir()
	if(cached_music_dir)
		return cached_music_dir
	var/local_path = "data/config/[IPOD_MUSIC_DIR_NAME]"
	if(fexists(local_path))
		cached_music_dir = local_path
		return cached_music_dir
	cached_music_dir = "config/[IPOD_MUSIC_DIR_NAME]"
	return cached_music_dir

/datum/controller/subsystem/ipod/proc/get_sounds_dir()
	return "[get_music_dir()]/sounds"

/datum/controller/subsystem/ipod/proc/get_library_file()
	return "[get_music_dir()]/music_library.json"

/datum/controller/subsystem/ipod/proc/load_library_from_disk()
	var/lib_file = get_library_file()
	if(!fexists(lib_file))
		return FALSE
	var/raw = file2text(lib_file)
	if(!raw)
		return FALSE
	var/list/decoded = json_decode(raw)
	if(!islist(decoded) || !islist(decoded["tracks"]))
		return FALSE
	library_tracks.Cut()
	for(var/track_id in decoded["tracks"])
		var/list/t = decoded["tracks"][track_id]
		if(islist(t))
			library_tracks[track_id] = t
	return TRUE

/datum/controller/subsystem/ipod/proc/check_health_async(obj/item/clothing/ears/ipod/online/notify_ipod)
	var/request_key = "[++next_request_id]"
	var/datum/http_request/request = new()
	if(!request)
		api_healthy = FALSE
		return
	active_requests[request_key] = list(
		"request" = request,
		"start" = world.time,
		"ipod" = notify_ipod ? WEAKREF(notify_ipod) : null,
	)
	request.prepare(RUSTG_HTTP_METHOD_GET, "[api_url]/health", "", "")
	request.begin_async()
	addtimer(CALLBACK(src, PROC_REF(poll_health), request_key), 0.5 SECONDS)

/datum/controller/subsystem/ipod/proc/poll_health(request_key)
	var/list/req_data = active_requests[request_key]
	if(!req_data)
		return
	var/datum/http_request/request = req_data["request"]
	if(world.time > req_data["start"] + IPOD_HTTP_TIMEOUT)
		active_requests -= request_key
		api_healthy = FALSE
		var/obj/item/clothing/ears/ipod/online/ipod = req_data["ipod"]?.resolve()
		if(ipod)
			SStgui.update_uis(ipod)
		return
	if(!request.is_complete())
		addtimer(CALLBACK(src, PROC_REF(poll_health), request_key), 0.5 SECONDS)
		return

	active_requests -= request_key
	var/datum/http_response/response = request.into_response()
	api_healthy = (!isnull(response) && !response.errored && response.status_code == 200)
	var/obj/item/clothing/ears/ipod/online/ipod = req_data["ipod"]?.resolve()
	if(ipod)
		SStgui.update_uis(ipod)

/datum/controller/subsystem/ipod/proc/sync_tracks_async(obj/item/clothing/ears/ipod/online/notify_ipod)
	var/request_key = "[++next_request_id]"
	var/datum/http_request/request = new()
	if(!request)
		api_healthy = FALSE
		return
	active_requests[request_key] = list(
		"request" = request,
		"start" = world.time,
		"ipod" = notify_ipod ? WEAKREF(notify_ipod) : null,
	)
	request.prepare(RUSTG_HTTP_METHOD_GET, "[api_url]/tracks", "", "")
	request.begin_async()
	addtimer(CALLBACK(src, PROC_REF(poll_tracks), request_key), 0.5 SECONDS)

/datum/controller/subsystem/ipod/proc/poll_tracks(request_key)
	var/list/req_data = active_requests[request_key]
	if(!req_data)
		return
	var/datum/http_request/request = req_data["request"]
	if(world.time > req_data["start"] + IPOD_HTTP_TIMEOUT)
		active_requests -= request_key
		api_healthy = FALSE
		var/obj/item/clothing/ears/ipod/online/ipod = req_data["ipod"]?.resolve()
		if(ipod)
			SStgui.update_uis(ipod)
		return
	if(!request.is_complete())
		addtimer(CALLBACK(src, PROC_REF(poll_tracks), request_key), 0.5 SECONDS)
		return

	active_requests -= request_key
	var/datum/http_response/response = request.into_response()
	if(isnull(response) || response.errored || response.status_code != 200)
		api_healthy = FALSE
	else
		api_healthy = TRUE
		var/list/decoded = json_decode(response.body)
		if(islist(decoded) && islist(decoded["tracks"]))
			library_tracks.Cut()
			for(var/list/t in decoded["tracks"])
				if(islist(t) && t["id"])
					library_tracks[t["id"]] = t
					if(!fexists("[get_sounds_dir()]/[t["id"]].ogg"))
						ensure_track_audio_async(t["id"])

	var/obj/item/clothing/ears/ipod/online/ipod = req_data["ipod"]?.resolve()
	if(ipod)
		SStgui.update_uis(ipod)

/datum/controller/subsystem/ipod/proc/submit_local_upload_async(abs_file_path, original_name, uploader_ckey, obj/item/clothing/ears/ipod/online/notify_ipod)
	var/request_key = "[++next_request_id]"
	var/datum/http_request/request = new()
	if(!request)
		if(notify_ipod)
			notify_ipod.uploading = FALSE
			notify_ipod.status_message = "HTTP subsystem unavailable."
			SStgui.update_uis(notify_ipod)
		return
	var/body = json_encode(list(
		"file_path" = abs_file_path,
		"original_name" = original_name,
		"uploaded_by" = uploader_ckey,
	))
	active_requests[request_key] = list(
		"request" = request,
		"start" = world.time,
		"ipod" = notify_ipod ? WEAKREF(notify_ipod) : null,
	)
	request.prepare(RUSTG_HTTP_METHOD_POST, "[api_url]/upload_local", body, list("Content-Type" = "application/json"))
	request.begin_async()
	addtimer(CALLBACK(src, PROC_REF(poll_local_upload), request_key), 0.5 SECONDS)

/datum/controller/subsystem/ipod/proc/poll_local_upload(request_key)
	var/list/req_data = active_requests[request_key]
	if(!req_data)
		return
	var/datum/http_request/request = req_data["request"]
	var/obj/item/clothing/ears/ipod/online/ipod = req_data["ipod"]?.resolve()
	if(world.time > req_data["start"] + (45 SECONDS))
		active_requests -= request_key
		if(ipod)
			ipod.uploading = FALSE
			ipod.status_message = "Audio conversion timed out."
			SStgui.update_uis(ipod)
		return
	if(!request.is_complete())
		addtimer(CALLBACK(src, PROC_REF(poll_local_upload), request_key), 0.5 SECONDS)
		return

	active_requests -= request_key
	var/datum/http_response/response = request.into_response()
	if(ipod)
		ipod.uploading = FALSE
	if(isnull(response) || response.errored || response.status_code != 200)
		api_healthy = FALSE
		if(ipod)
			var/list/err_json = response?.body ? json_decode(response.body) : null
			ipod.status_message = (islist(err_json) && err_json["detail"]) ? err_json["detail"] : "Backend rejected or failed to convert the audio file."
			SStgui.update_uis(ipod)
		return

	api_healthy = TRUE
	var/list/decoded = json_decode(response.body)
	var/list/track = islist(decoded) ? decoded["track"] : null
	var/needs_meta = islist(decoded) ? !!decoded["needs_metadata"] : FALSE
	if(islist(track) && track["id"])
		library_tracks[track["id"]] = track
		if(ipod)
			if(needs_meta)
				ipod.pending_metadata_track_id = track["id"]
				ipod.status_message = "Uploaded! Some tags were missing—enter them below and click Save."
			else
				ipod.pending_metadata_track_id = null
				ipod.status_message = "Track converted to OGG and added to library!"
	sync_tracks_async(ipod)

/datum/controller/subsystem/ipod/proc/save_metadata_async(track_id, title, artist, album, obj/item/clothing/ears/ipod/online/notify_ipod)
	if(!track_id)
		return
	var/request_key = "[++next_request_id]"
	var/datum/http_request/request = new()
	if(!request)
		return
	var/body = json_encode(list(
		"title" = title,
		"artist" = artist,
		"album" = album,
	))
	active_requests[request_key] = list(
		"request" = request,
		"start" = world.time,
		"ipod" = notify_ipod ? WEAKREF(notify_ipod) : null,
	)
	request.prepare(RUSTG_HTTP_METHOD_POST, "[api_url]/tracks/[url_encode(track_id)]/metadata", body, list("Content-Type" = "application/json"))
	request.begin_async()
	addtimer(CALLBACK(src, PROC_REF(poll_metadata_save), request_key), 0.5 SECONDS)

/datum/controller/subsystem/ipod/proc/poll_metadata_save(request_key)
	var/list/req_data = active_requests[request_key]
	if(!req_data)
		return
	var/datum/http_request/request = req_data["request"]
	if(world.time > req_data["start"] + IPOD_HTTP_TIMEOUT)
		active_requests -= request_key
		return
	if(!request.is_complete())
		addtimer(CALLBACK(src, PROC_REF(poll_metadata_save), request_key), 0.5 SECONDS)
		return
	active_requests -= request_key
	var/obj/item/clothing/ears/ipod/online/ipod = req_data["ipod"]?.resolve()
	sync_tracks_async(ipod)

/datum/controller/subsystem/ipod/proc/upload_track_async(filename, data_b64, uploader_ckey, obj/item/clothing/ears/ipod/online/notify_ipod, expected_bytes = 0)
	if(!filename || !data_b64)
		return
	var/request_key = "[++next_request_id]"
	var/datum/http_request/request = new()
	if(!request)
		return
	var/body = json_encode(list(
		"filename" = filename,
		"data_b64" = data_b64,
		"uploaded_by" = uploader_ckey || "Unknown",
		"expected_bytes" = expected_bytes > 0 ? expected_bytes : null,
	))
	active_requests[request_key] = list(
		"request" = request,
		"start" = world.time,
		"ipod" = notify_ipod ? WEAKREF(notify_ipod) : null,
	)
	request.prepare(RUSTG_HTTP_METHOD_POST, "[api_url]/upload_b64", body, list("Content-Type" = "application/json"))
	request.begin_async()
	addtimer(CALLBACK(src, PROC_REF(poll_upload), request_key), 0.5 SECONDS)

/datum/controller/subsystem/ipod/proc/poll_upload(request_key)
	var/list/req_data = active_requests[request_key]
	if(!req_data)
		return
	var/datum/http_request/request = req_data["request"]
	var/obj/item/clothing/ears/ipod/online/ipod = req_data["ipod"]?.resolve()
	if(world.time > req_data["start"] + (45 SECONDS))
		active_requests -= request_key
		if(ipod)
			ipod.uploading = FALSE
			ipod.status_message = "Upload timed out waiting for audio conversion."
			SStgui.update_uis(ipod)
		return
	if(!request.is_complete())
		addtimer(CALLBACK(src, PROC_REF(poll_upload), request_key), 0.5 SECONDS)
		return

	active_requests -= request_key
	var/datum/http_response/response = request.into_response()
	if(ipod)
		ipod.uploading = FALSE
	if(isnull(response) || response.errored || response.status_code != 200)
		var/list/err = istext(response?.body) ? json_decode(response.body) : null
		if(ipod)
			ipod.status_message = err?["detail"] || "Upload failed (API offline or invalid audio file)."
			SStgui.update_uis(ipod)
		return

	api_healthy = TRUE
	var/list/decoded = json_decode(response.body)
	var/list/track = decoded?["track"]
	if(ipod && islist(track))
		if(decoded["needs_metadata"])
			ipod.pending_metadata_track_id = track["id"]
			ipod.status_message = "Uploaded! Missing tags detected—fill in the metadata below and click Save."
		else
			ipod.pending_metadata_track_id = null
			ipod.status_message = "Track converted and added to library!"
	sync_tracks_async(ipod)

/datum/controller/subsystem/ipod/proc/ensure_track_audio_async(track_id, obj/item/clothing/ears/ipod/online/autoplay_ipod, mob/living/autoplay_user)
	if(!track_id)
		return
	var/dest_path = "[get_sounds_dir()]/[track_id].ogg"
	if(fexists(dest_path))
		if(length(file(dest_path)) > 0)
			if(autoplay_ipod)
				autoplay_ipod.play_track(track_id, autoplay_user)
			return
		fdel(dest_path)
	if(downloading_tracks[track_id])
		if(autoplay_ipod)
			downloading_tracks[track_id] = list(
				"ipod" = WEAKREF(autoplay_ipod),
				"user" = autoplay_user ? WEAKREF(autoplay_user) : null,
			)
		return
	var/request_key = "[++next_request_id]"
	var/datum/http_request/request = new()
	if(!request)
		return
	downloading_tracks[track_id] = list(
		"ipod" = autoplay_ipod ? WEAKREF(autoplay_ipod) : null,
		"user" = autoplay_user ? WEAKREF(autoplay_user) : null,
	)
	active_requests[request_key] = list(
		"request" = request,
		"start" = world.time,
		"track_id" = track_id,
	)
	if(!fexists("[get_sounds_dir()]/.keep"))
		text2file("", "[get_sounds_dir()]/.keep")
	request.prepare(RUSTG_HTTP_METHOD_GET, "[api_url]/tracks/[track_id]/audio", "", "", dest_path)
	request.begin_async()
	addtimer(CALLBACK(src, PROC_REF(poll_track_audio), request_key), 0.5 SECONDS)

/datum/controller/subsystem/ipod/proc/poll_track_audio(request_key)
	var/list/req_data = active_requests[request_key]
	if(!req_data)
		return
	var/datum/http_request/request = req_data["request"]
	var/track_id = req_data["track_id"]
	if(world.time > req_data["start"] + (30 SECONDS))
		active_requests -= request_key
		var/list/waiters = downloading_tracks[track_id]
		downloading_tracks -= track_id
		var/obj/item/clothing/ears/ipod/online/ipod = waiters?["ipod"]?.resolve()
		if(ipod)
			ipod.status_message = "Timed out fetching audio file from backend."
			SStgui.update_uis(ipod)
		return
	if(!request.is_complete())
		addtimer(CALLBACK(src, PROC_REF(poll_track_audio), request_key), 0.5 SECONDS)
		return

	active_requests -= request_key
	var/list/waiters = downloading_tracks[track_id]
	downloading_tracks -= track_id
	var/datum/http_response/response = request.into_response()
	var/obj/item/clothing/ears/ipod/online/ipod = waiters?["ipod"]?.resolve()
	var/mob/living/user = waiters?["user"]?.resolve()
	var/final_path = "[get_sounds_dir()]/[track_id].ogg"
	if(isnull(response) || response.errored || response.status_code != 200 || !fexists(final_path) || length(file(final_path)) <= 0)
		if(fexists(final_path))
			fdel(final_path)
		if(ipod)
			ipod.status_message = "Failed to fetch audio file from backend (HTTP [response?.status_code || "err"])."
			SStgui.update_uis(ipod)
		return
	if(ipod)
		ipod.play_track(track_id, user)

/datum/controller/subsystem/ipod/proc/load_public_url_config()
	var/cfg_file = "[get_music_dir()]/public_api_url.txt"
	if(fexists(cfg_file))
		var/val = trim(file2text(cfg_file))
		if(val)
			public_api_url = val
