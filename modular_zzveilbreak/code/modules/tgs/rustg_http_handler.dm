// Modular TGS HTTP handler backed by rust_g instead of world.Export()
// Avoids BYOND 516.1693 world.Export() CLOSE-WAIT hangs against TGS 5.11.0.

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
	TgsNew(new /datum/tgs_event_handler/impl, TGS_SECURITY_TRUSTED, new /datum/tgs_http_handler/rustg)
	GLOB.revdata.load_tgs_info()
