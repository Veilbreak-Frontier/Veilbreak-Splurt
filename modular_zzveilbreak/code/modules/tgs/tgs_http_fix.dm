// Veilbreak TGS HTTP handler override using rust_g HTTP instead of BYOND world.Export().
/datum/tgs_http_handler/byond_world_export/PerformGet(url)
	var/datum/http_request/req = new()
	req.prepare(RUSTG_HTTP_METHOD_GET, url, timeout_seconds = 10)
	if(Master?.current_runlevel)
		req.begin_async()
		UNTIL(req.is_complete())
	else
		req.execute_blocking()
	var/datum/http_response/res = req.into_response()
	if(res.errored || res.status_code < 200 || res.status_code >= 300 || isnull(res.body))
		TGS_ERROR_LOG("byond_world_export (rust_g): Failed request: [url] (status=[res.status_code], error=[res.error])")
		return new /datum/tgs_http_result(null, FALSE)
	return new /datum/tgs_http_result(res.body, TRUE)
