// Fenotech Earpod: Async Python-backed personal & mobile spatial media player (port 8003).
// Supports both Mobile Jukebox (Speaker Mode, moving with the wearer/item) and Private Earpod Mode.

/datum/action/item_action/open_ipod
	name = "Open Fenotech Earpod"
	desc = "Open your Fenotech Earpod interface to upload, tag, and play tracks."
	button_icon = 'modular_zzplurt/icons/obj/clothing/accessories.dmi'
	button_icon_state = "ipod"

/obj/item/clothing/ears/ipod/online
	name = "\improper Fenotech Earpod"
	desc = "A sleek Fenotech portable media player linked to the station cloud audio library. Supports both private earpod listening and mobile speaker broadcast!"
	actions_types = list(/datum/action/item_action/open_ipod)

	var/datum/online_jukebox/speaker_jukebox
	var/speaker_mode = TRUE
	var/sound/active_sound
	var/sound_channel
	var/sound_loops = FALSE
	var/current_track_id
	var/current_track_title
	var/current_track_artist
	var/current_track_album
	var/current_track_duration = 0
	var/track_start_time = 0
	var/status_message = ""
	var/uploading = FALSE
	var/list/upload_chunks
	var/upload_filename
	var/upload_total_chunks = 0
	var/upload_expected_bytes = 0
	var/upload_ack = -1
	var/upload_session = 0
	var/ipod_64k_var_pad_v1 = 0
	var/upload_chunk_total = 0
	var/pending_metadata_track_id
	var/mob/living/current_listener
	var/mob/tracked_carrier

/obj/item/clothing/ears/ipod/online/Initialize(mapload)
	. = ..()
	sound_channel = SSipod.allocate_channel()
	speaker_jukebox = new(src)
	speaker_jukebox.set_new_volume(volume)

/obj/item/clothing/ears/ipod/online/Destroy()
	stop_playback()
	untrack_carrier()
	QDEL_NULL(speaker_jukebox)
	if(sound_channel)
		SSipod.free_channel(sound_channel)
		sound_channel = null
	SStgui.close_uis(src)
	return ..()

/obj/item/clothing/ears/ipod/online/proc/track_carrier(mob/carrier)
	if(tracked_carrier == carrier)
		return
	untrack_carrier()
	if(ismob(carrier))
		tracked_carrier = carrier
		RegisterSignal(carrier, COMSIG_MOVABLE_MOVED, PROC_REF(on_carrier_moved))
		RegisterSignal(carrier, COMSIG_QDELETING, PROC_REF(on_carrier_deleted))

/obj/item/clothing/ears/ipod/online/proc/untrack_carrier()
	if(tracked_carrier)
		UnregisterSignal(tracked_carrier, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))
		tracked_carrier = null

/obj/item/clothing/ears/ipod/online/proc/on_carrier_moved(atom/movable/source, atom/old_loc, dir, forced)
	SIGNAL_HANDLER
	if(speaker_mode && speaker_jukebox?.playing_online)
		speaker_jukebox.update_all()

/obj/item/clothing/ears/ipod/online/proc/on_carrier_deleted(datum/source)
	SIGNAL_HANDLER
	untrack_carrier()

/obj/item/clothing/ears/ipod/online/attack_self(mob/user)
	ui_interact(user)

/obj/item/clothing/ears/ipod/online/ui_action_click(mob/user, datum/action/action, leftclick)
	ui_interact(user)

/obj/item/clothing/ears/ipod/online/click_alt(mob/user)
	ui_interact(user)
	return CLICK_ACTION_SUCCESS

/obj/item/clothing/ears/ipod/online/equipped(mob/user, slot)
	. = ..()
	track_carrier(user)
	if(!speaker_mode && playing && current_listener && current_listener != user)
		stop_playback()

/obj/item/clothing/ears/ipod/online/pickup(mob/user)
	. = ..()
	track_carrier(user)

/obj/item/clothing/ears/ipod/online/dropped(mob/user)
	. = ..()
	untrack_carrier()
	if(speaker_mode && speaker_jukebox?.playing_online)
		speaker_jukebox.update_all()
	else if(!speaker_mode && playing)
		stop_playback()

/obj/item/clothing/ears/ipod/online/examine(mob/user)
	. = list(
		"[icon2html(src, user)] This is \a [src].",
		desc,
	)
	. += span_info("Output Mode: <b>[speaker_mode ? "Mobile Speaker (Area Broadcast)" : "Private Earpod"]</b>.")
	if(playing && current_track_title)
		. += span_notice("Currently playing: <b>[current_track_title]</b>[current_track_artist ? " by [current_track_artist]" : ""].")
	. += span_info("Activate in hand, use the action button, or Alt-click to open the media player.")

/obj/item/clothing/ears/ipod/online/proc/play_track(track_id, mob/living/user)
	var/list/track = SSipod.library_tracks[track_id]
	if(!islist(track))
		status_message = "Track not found in library. Try refreshing."
		SStgui.update_uis(src)
		return FALSE

	if(!speaker_mode && (!isliving(user) || (loc != user && !(src in user.get_all_contents()))))
		status_message = "You must be wearing or holding the earpod for Private Mode (or switch to Speaker Mode)."
		SStgui.update_uis(src)
		return FALSE

	var/sound_path = "[SSipod.get_sounds_dir()]/[track_id].ogg"
	if(!fexists(sound_path))
		status_message = "Fetching audio stream from backend..."
		SStgui.update_uis(src)
		SSipod.ensure_track_audio_async(track_id, src, user)
		return TRUE

	stop_playback()

	var/sound_file = file(sound_path)
	current_track_id = track_id
	current_track_title = track["title"] || "Untitled Track"
	current_track_artist = track["artist"] || ""
	current_track_album = track["album"] || ""
	current_track_duration = (text2num(track["duration"]) || 0) * 10
	if(current_track_duration <= 0)
		current_track_duration = SSsounds.get_sound_length(sound_file)
	track_start_time = world.time
	playing = TRUE
	status_message = ""

	if(ismob(loc))
		track_carrier(loc)

	if(speaker_mode && speaker_jukebox)
		speaker_jukebox.sound_loops = sound_loops
		speaker_jukebox.volume = volume
		speaker_jukebox.online_track_name = current_track_title
		speaker_jukebox.online_track_duration = current_track_duration
		speaker_jukebox.online_track_hash = track_id
		speaker_jukebox.playing_online = TRUE
		speaker_jukebox.track_start_time = track_start_time

		var/area/earpod_area = get_area(src)
		var/sound/spatial_snd = sound(sound_file)
		spatial_snd.channel = speaker_jukebox.online_channel
		spatial_snd.priority = 255
		spatial_snd.falloff = 2
		spatial_snd.volume = volume
		spatial_snd.y = 1
		spatial_snd.environment = earpod_area?.sound_environment || SOUND_ENVIRONMENT_NONE
		spatial_snd.repeat = sound_loops
		speaker_jukebox.active_song_sound = spatial_snd

		for(var/atom/movable/nearby in range(world.view, get_turf(src)))
			if(ismob(nearby))
				speaker_jukebox.register_listener(nearby)
			for(var/mob/nested_mob in nearby.get_all_contents_type(/mob))
				speaker_jukebox.register_listener(nested_mob)
		speaker_jukebox.update_all()
	else
		current_listener = user
		active_sound = sound(sound_file)
		active_sound.channel = sound_channel
		active_sound.priority = 255
		active_sound.volume = volume
		active_sound.repeat = sound_loops
		active_sound.status = SOUND_STREAM
		SEND_SOUND(user, active_sound)

	SStgui.update_uis(src)
	return TRUE

/obj/item/clothing/ears/ipod/online/proc/stop_playback()
	if(speaker_jukebox?.playing_online || speaker_jukebox?.active_song_sound)
		speaker_jukebox.stop_music()
	if(current_listener && sound_channel)
		var/sound/stop_snd = sound(null, channel = sound_channel)
		SEND_SOUND(current_listener, stop_snd)
	active_sound = null
	playing = FALSE
	current_listener = null
	current_track_id = null
	current_track_title = null
	current_track_artist = null
	current_track_album = null
	current_track_duration = 0
	track_start_time = 0
	SStgui.update_uis(src)

/obj/item/clothing/ears/ipod/online/proc/set_volume(new_vol)
	volume = clamp(new_vol, 0, 100)
	if(speaker_mode && speaker_jukebox)
		speaker_jukebox.set_new_volume(volume)
	else if(playing && active_sound && current_listener)
		active_sound.volume = volume
		active_sound.status = SOUND_STREAM | SOUND_UPDATE
		SEND_SOUND(current_listener, active_sound)
	SStgui.update_uis(src)

/obj/item/clothing/ears/ipod/online/proc/set_looping(loop_state)
	sound_loops = !!loop_state
	if(speaker_mode && speaker_jukebox)
		speaker_jukebox.set_looping(sound_loops)
	else if(playing && active_sound && current_listener)
		active_sound.repeat = sound_loops
		active_sound.status = SOUND_STREAM | SOUND_UPDATE
		SEND_SOUND(current_listener, active_sound)
	SStgui.update_uis(src)

/obj/item/clothing/ears/ipod/online/proc/set_speaker_mode(new_mode, mob/living/user)
	var/target_mode = !!new_mode
	if(speaker_mode == target_mode)
		return
	var/resume_track_id = playing ? current_track_id : null
	stop_playback()
	speaker_mode = target_mode
	if(resume_track_id)
		play_track(resume_track_id, user)
	SStgui.update_uis(src)

/obj/item/clothing/ears/ipod/online/ui_state(mob/user)
	return GLOB.inventory_state

/obj/item/clothing/ears/ipod/online/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		SSipod.sync_tracks_async(src)
		ui = new(user, src, "PersonalMediaPlayer")
		ui.open()

/obj/item/clothing/ears/ipod/online/ui_data(mob/user)
	var/list/tracks_list = list()
	for(var/track_id in SSipod.library_tracks)
		var/list/t = SSipod.library_tracks[track_id]
		if(!islist(t))
			continue
		tracks_list += list(list(
			"id" = t["id"],
			"title" = t["title"] || "Untitled Track",
			"artist" = t["artist"] || "",
			"album" = t["album"] || "",
			"duration" = text2num(t["duration"]) || 0,
			"needs_metadata" = !!t["needs_metadata"],
			"uploaded_by" = t["uploaded_by"] || "Unknown",
			"play_count" = text2num(t["play_count"]) || 0,
		))

	if(playing && current_track_duration > 0 && !sound_loops && (world.time - track_start_time >= current_track_duration))
		stop_playback()

	var/progress = 0
	if(playing && track_start_time > 0)
		progress = world.time - track_start_time
		if(sound_loops && current_track_duration > 0)
			progress = progress % current_track_duration

	return list(
		"api_url" = SSipod.api_url,
		"api_healthy" = SSipod.api_healthy,
		"uploader_ckey" = user?.ckey || "Unknown",
		"playing" = playing,
		"speaker_mode" = speaker_mode,
		"volume" = volume,
		"sound_loops" = sound_loops,
		"current_track_id" = current_track_id,
		"current_track_title" = current_track_title,
		"current_track_artist" = current_track_artist,
		"current_track_album" = current_track_album,
		"current_track_duration" = current_track_duration,
		"track_progress" = progress,
		"status_message" = status_message,
		"uploading" = uploading,
		"pending_metadata_track_id" = pending_metadata_track_id,
		"tracks" = tracks_list,
	)

/obj/item/clothing/ears/ipod/online/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	var/mob/user = ui.user
	switch(action)
		if("refresh_library")
			status_message = ""
			SSipod.sync_tracks_async(src)
			return TRUE

		if("upload_start")
			var/filename = params["filename"]
			var/session_id = text2num(params["session"])
			var/session = text2num(params["session"])
			var/total = text2num(params["total"])
			var/expected_bytes = text2num(params["expected_bytes"])
			if(!filename || isnull(total) || total <= 0)
				return TRUE
			upload_chunks = list()
			upload_filename = filename
			upload_total_chunks = total
			upload_expected_bytes = expected_bytes || 0
			upload_ack = -1
			upload_session = session_id || world.time
			upload_session = session || 1
			status_message = "Starting upload of [filename] (0/[total])..."
			return TRUE

		if("upload_chunk")
			var/idx = text2num(params["index"])
			var/total = text2num(params["total"])
			var/chunk = params["chunk"]
			var/filename = params["filename"]
			var/expected_bytes = text2num(params["expected_bytes"])
			if(!chunk || !filename || isnull(idx) || isnull(total))
				return TRUE
			if(idx == 0 && (!islist(upload_chunks) || upload_filename != filename))
				upload_chunks = list()
				upload_filename = filename
				upload_total_chunks = total
				upload_expected_bytes = expected_bytes || 0
				upload_ack = -1
			if(islist(upload_chunks) && idx == length(upload_chunks))
				upload_chunks += chunk
				upload_ack = idx
				status_message = "Uploading [filename] ([length(upload_chunks)]/[total])..."
			return TRUE

		if("upload_finish")
			if(!islist(upload_chunks) || !length(upload_chunks) || !upload_filename)
				status_message = "Upload failed: missing file chunks (received [islist(upload_chunks) ? length(upload_chunks) : 0]/[upload_total_chunks])."
				upload_chunks = null
				upload_filename = null
				upload_ack = -1
				return TRUE
			if(upload_total_chunks > 0 && length(upload_chunks) != upload_total_chunks)
				status_message = "Upload incomplete ([length(upload_chunks)]/[upload_total_chunks] chunks arrived). Please try again."
				upload_chunks = null
				upload_filename = null
				upload_ack = -1
				return TRUE
			var/full_b64 = jointext(upload_chunks, "")
			var/fname = upload_filename
			var/exp_bytes = upload_expected_bytes
			upload_chunks = null
			upload_filename = null
			upload_total_chunks = 0
			upload_expected_bytes = 0
			upload_ack = -1
			if(!SSipod.api_healthy)
				status_message = "Audio backend is offline - cannot upload right now."
				return TRUE
			uploading = TRUE
			status_message = "Converting [fname] on audio backend..."
			SSipod.upload_track_async(fname, full_b64, user?.ckey, src, exp_bytes)
			return TRUE

		if("upload_b64")
			if(uploading)
				status_message = "An upload is already in progress."
				return TRUE
			var/filename = params["filename"]
			var/data_b64 = params["data_b64"]
			if(!filename || !data_b64)
				status_message = "No file data received."
				return TRUE
			if(!SSipod.api_healthy)
				status_message = "Audio backend is offline—cannot upload right now."
				return TRUE
			uploading = TRUE
			status_message = "Uploading and converting audio..."
			SSipod.upload_track_async(filename, data_b64, user?.ckey, src)
			return TRUE

		if("upload_complete")
			var/track_id = params["track_id"]
			var/needs_meta = !!params["needs_metadata"]
			if(needs_meta && track_id)
				pending_metadata_track_id = track_id
				status_message = "Track uploaded! Some metadata was missing—fill in the fields below and click Save."
			else
				pending_metadata_track_id = null
				status_message = "Track uploaded and added to library!"
			SSipod.sync_tracks_async(src)
			return TRUE

		if("save_metadata")
			var/track_id = params["track_id"]
			if(!track_id)
				return FALSE
			var/title = copytext(trim(params["title"] || ""), 1, 120)
			var/artist = copytext(trim(params["artist"] || ""), 1, 120)
			var/album = copytext(trim(params["album"] || ""), 1, 120)
			pending_metadata_track_id = null
			status_message = "Track metadata saved."
			SSipod.save_metadata_async(track_id, title, artist, album, src)
			return TRUE

		if("dismiss_metadata")
			pending_metadata_track_id = null
			status_message = ""
			return TRUE

		if("play_track")
			var/track_id = params["track_id"]
			if(!track_id)
				return FALSE
			play_track(track_id, user)
			return TRUE

		if("stop_playback")
			stop_playback()
			return TRUE

		if("set_volume")
			var/vol = text2num(params["volume"])
			if(!isnull(vol))
				set_volume(vol)
			return TRUE

		if("set_loop")
			set_looping(params["looping"])
			return TRUE

		if("set_speaker_mode")
			set_speaker_mode(params["speaker_mode"], user)
			return TRUE

	return FALSE
