// Performs asynchronous HTTP health checks and track download requests against the external jukebox microservice.
/datum/controller/subsystem/jukebox/proc/check_health_async()
	var/request_key = "[++next_request_id]"
	var/datum/http_request/request = new()
	if(!request)
		api_healthy = FALSE
		return
	active_requests[request_key] = list(
		"request" = request,
		"start" = world.time,
	)
	request.prepare(RUSTG_HTTP_METHOD_GET, "[api_url]/health", "", "")
	request.begin_async()
	addtimer(CALLBACK(src, PROC_REF(poll_health), request_key), 1 SECONDS)

/datum/controller/subsystem/jukebox/proc/poll_health(request_key)
	var/list/req_data = active_requests[request_key]
	if(!req_data)
		return
	var/datum/http_request/request = req_data["request"]
	if(world.time > req_data["start"] + (15 SECONDS))
		active_requests -= request_key
		if(api_healthy)
			api_healthy = FALSE
			update_all_uis()
		return
	if(!request.is_complete())
		addtimer(CALLBACK(src, PROC_REF(poll_health), request_key), 1 SECONDS)
		return
	active_requests -= request_key
	var/datum/http_response/response = request.into_response()
	var/was_healthy = api_healthy
	api_healthy = (!isnull(response) && !response.errored && response.status_code == 200)
	if(was_healthy != api_healthy)
		update_all_uis()

/datum/controller/subsystem/jukebox/proc/download_track_async(url, mob/user, datum/online_jukebox/jukebox)
	if(!url || QDELETED(jukebox) || !user?.ckey)
		return

	var/last_time = download_cooldowns[user.ckey]
	if(last_time && world.time < last_time + JUKEBOX_DOWNLOAD_COOLDOWN)
		jukebox.set_status_message("Please wait before downloading another track.")
		return
	if(jukebox.downloading)
		jukebox.set_status_message("Already downloading a track. Please wait.")
		return

	var/request_key = "[++next_request_id]"
	var/datum/http_request/request = new()
	if(!request)
		jukebox.set_status_message("HTTP system unavailable.")
		return

	download_cooldowns[user.ckey] = world.time
	jukebox.downloading = TRUE
	jukebox.set_status_message("Downloading track... Please wait.")

	active_requests[request_key] = list(
		"request" = request,
		"jukebox" = WEAKREF(jukebox),
		"user" = WEAKREF(user),
		"start" = world.time,
	)
	request.prepare(RUSTG_HTTP_METHOD_GET, "[api_url]/download?url=[url_encode(url)]", "", "")
	request.begin_async()
	addtimer(CALLBACK(src, PROC_REF(poll_download), request_key), 1 SECONDS)

/datum/controller/subsystem/jukebox/proc/poll_download(request_key)
	var/list/req_data = active_requests[request_key]
	if(!req_data)
		return

	var/datum/http_request/request = req_data["request"]
	var/datum/weakref/juke_ref = req_data["jukebox"]
	var/datum/online_jukebox/jukebox = juke_ref?.resolve()

	if(world.time > req_data["start"] + JUKEBOX_HTTP_TIMEOUT)
		active_requests -= request_key
		if(!QDELETED(jukebox))
			jukebox.downloading = FALSE
			jukebox.set_status_message("Download timed out.")
		return

	if(!request.is_complete())
		addtimer(CALLBACK(src, PROC_REF(poll_download), request_key), 1 SECONDS)
		return

	active_requests -= request_key
	var/datum/http_response/response = request.into_response()
	var/datum/weakref/user_ref = req_data["user"]
	handle_download_completion(jukebox, user_ref?.resolve(), response)

/datum/controller/subsystem/jukebox/proc/handle_download_completion(datum/online_jukebox/jukebox, mob/user, datum/http_response/response)
	if(QDELETED(jukebox))
		return
	jukebox.downloading = FALSE

	if(isnull(response) || response.errored || response.status_code != 200)
		var/code = response?.status_code || 0
		jukebox.set_status_message("API Error ([code]).")
		return

	var/list/result = json_decode(response.body)
	if(!islist(result) || !result["success"])
		jukebox.set_status_message(result?["error"] || "Unknown API error.")
		return

	load_library()
	jukebox.play_library_track_on_success(result["url_hash"], user)
