// Provides the /datum/online_jukebox_ui TGUI interface handler for online track importing, library browsing, and playback controls.
/datum/online_jukebox_ui
	VAR_FINAL/datum/online_jukebox/jukebox
	VAR_PRIVATE/last_update = 0
	VAR_PRIVATE/update_cooldown = 1 SECONDS

/datum/online_jukebox_ui/New(datum/online_jukebox/target_jukebox)
	jukebox = target_jukebox

/datum/online_jukebox_ui/Destroy()
	SStgui.close_uis(src)
	jukebox = null
	return ..()

/datum/online_jukebox_ui/ui_host(mob/user)
	return jukebox?.parent_atom || src

/datum/online_jukebox_ui/ui_state(mob/user)
	return isobserver(user) ? GLOB.default_state : GLOB.physical_state

/datum/online_jukebox_ui/ui_status(mob/user, datum/ui_state/state)
	if(isobserver(user))
		return ..()
	var/obj/machinery/jukebox/online/parent_obj = jukebox?.parent_atom
	if(istype(parent_obj) && (!parent_obj.anchored || !parent_obj.allowed(user)))
		return UI_CLOSE
	return ..()

/datum/online_jukebox_ui/ui_interact(mob/user, datum/tgui/ui)
	if(!isobserver(user))
		var/obj/machinery/jukebox/online/parent_obj = jukebox?.parent_atom
		if(istype(parent_obj))
			if(!parent_obj.anchored)
				parent_obj.balloon_alert(user, "must be anchored!")
				return
			if(!parent_obj.allowed(user))
				parent_obj.balloon_alert(user, "access denied!")
				user.playsound_local(parent_obj, 'sound/machines/compiler/compiler-failure.ogg', 20, TRUE)
				return

	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "OnlineJukebox")
		ui.open()

/datum/online_jukebox_ui/ui_data(mob/user)
	if(QDELETED(jukebox))
		return list()
	return jukebox.get_online_ui_data()

/datum/online_jukebox_ui/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..() || QDELETED(jukebox))
		return TRUE

	var/mob/user = ui.user
	if(isobserver(user))
		return FALSE

	var/obj/machinery/jukebox/online/parent_obj = jukebox.parent_atom
	if(istype(parent_obj))
		if(!parent_obj.allowed(user))
			return FALSE
		if((action in list("play_online", "download_url", "play_library")) && !parent_obj.anchored)
			jukebox.set_status_message("The jukebox must be anchored to play music!")
			return TRUE

	switch(action)
		if("play_online", "download_url")
			var/url = trim(params["url"])
			if(!url)
				jukebox.set_status_message("No URL provided.")
				return TRUE
			var/list/validation = SSjukebox.validate_url(url)
			if(!validation["valid"])
				jukebox.set_status_message(validation["error"] || "Invalid URL.")
				return TRUE
			if(!SSjukebox.api_healthy)
				jukebox.set_status_message("API is currently offline. Cannot download.")
				return TRUE
			SSjukebox.download_track_async(url, user, jukebox)
			return TRUE

		if("play_library")
			var/url_hash = params["url_hash"]
			if(!url_hash)
				return FALSE
			if(jukebox.downloading)
				jukebox.set_status_message("Cannot play while downloading.")
				return TRUE
			jukebox.play_library_track(url_hash, user)
			return TRUE

		if("stop_music")
			jukebox.stop_music()
			return TRUE

		if("set_volume")
			var/vol = text2num(params["volume"])
			if(!isnull(vol))
				jukebox.set_new_volume(vol)
			return TRUE

		if("set_loop")
			jukebox.sound_loops = !!params["looping"]
			if(jukebox.active_song_sound)
				jukebox.active_song_sound.repeat = jukebox.sound_loops
			update_ui(force = TRUE)
			return TRUE

		if("refresh_library")
			SSjukebox.load_library()
			SSjukebox.check_health_async()
			jukebox.set_status_message(SSjukebox.api_healthy ? "Library refreshed and API is online." : "Library refreshed; checking API status...")
			return TRUE

	return FALSE

/datum/online_jukebox_ui/proc/update_ui(force = FALSE)
	if(!force && world.time < last_update + update_cooldown)
		return
	last_update = world.time
	SStgui.update_uis(src)
