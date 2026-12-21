// Modular TGS HTTP handler backed by rust_g instead of world.Export()
// Also ensures world.sleep_offline = FALSE before TgsNew() so -invisible instances
// do not stall on TGS's startup sleep(world.tick_lag) tick in BYOND 516.1693.

/datum/tgs_http_handler/rustg

/datum/tgs_http_handler/rustg/PerformGet(url)
	var/datum/http_request/request = new
	request.prepare("GET", url, timeout_seconds = 10)
	request.execute_blocking()
	var/datum/http_response/response = request.into_response()
	if(response.errored || isnull(response.status_code) || response.status_code < 200 || response.status_code >= 300)
		TGS_ERROR_LOG("rustg_http_handler: Failed request ([response.status_code]): [url] ([response.error])")
		return new /datum/tgs_http_result(null, FALSE)
	if(!response.body)
		TGS_ERROR_LOG("rustg_http_handler: Failed request, missing content: [url]")
		return new /datum/tgs_http_result(null, FALSE)
	return new /datum/tgs_http_result(response.body, TRUE)

/world/InitTgs()
	world.sleep_offline = FALSE
	var/datum/tgs_http_handler/handler = fexists(RUST_G) ? new /datum/tgs_http_handler/rustg : null
	TgsNew(new /datum/tgs_event_handler/impl, TGS_SECURITY_TRUSTED, handler)
	GLOB.revdata.load_tgs_info()
