/*
 * Admin Global Cloud Sound & Upload console backed by SSipod (Fenotech Earpod audio library).
 * Provides two R_SOUND verbs under ADMIN_CATEGORY_FUN:
 * - Play Cloud Library Sound: browse/search/manage the cloud library and broadcast tracks globally on CHANNEL_ADMIN.
 * - Upload Cloud Audio: opens the cloud audio uploader directly and syncs the uploaded track into SSipod.
 */

GLOBAL_DATUM_INIT(admin_cloud_player, /datum/admin_cloud_media_player, new)

/datum/admin_cloud_media_player
	var/playing = FALSE
	var/volume = 60
	var/playback_mode = 0 // 0 = Play Once, 1 = Loop Track, 2 = Auto-Next
	var/announce_track = TRUE
	var/current_track_id
	var/current_track_title
	var/current_track_artist
	var/current_track_album
	var/current_track_duration = 0
	var/track_start_time = 0
	var/status_message = ""
	var/uploading = FALSE
	var/pending_metadata_track_id
	var/auto_open_upload = FALSE
	var/pending_download_track_id
	var/last_dj_ckey
	var/advance_timer_id

/datum/admin_cloud_media_player/Destroy()
	stop_global_playback(silent = TRUE)
	return ..()

/datum/admin_cloud_media_player/ui_state(mob/user)
	return GLOB.admin_state

/datum/admin_cloud_media_player/ui_interact(mob/user, datum/tgui/ui)
	if(!check_rights_for(user?.client, R_SOUND))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		SSipod.sync_tracks_async()
		ui = new(user, src, "PersonalMediaPlayer")
		ui.open()

/datum/admin_cloud_media_player/ui_data(mob/user)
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

	var/progress = 0
	if(playing && track_start_time > 0)
		progress = world.time - track_start_time
		if((playback_mode == 1) && current_track_duration > 0)
			progress = progress % current_track_duration

	var/should_auto_upload = auto_open_upload
	auto_open_upload = FALSE

	return list(
		"api_url" = SSipod.api_url,
		"public_api_url" = SSipod.public_api_url,
		"api_healthy" = SSipod.api_healthy,
		"uploader_ckey" = user?.ckey || "Admin",
		"is_admin" = TRUE,
		"is_admin_console" = TRUE,
		"auto_open_upload" = should_auto_upload,
		"announce_track" = announce_track,
		"playing" = playing,
		"speaker_mode" = TRUE,
		"volume" = volume,
		"playback_mode" = playback_mode,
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

/datum/admin_cloud_media_player/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	if(!check_rights_for(user?.client, R_SOUND))
		return FALSE

	switch(action)
		if("refresh_library")
			status_message = ""
			SSipod.sync_tracks_async()
			SStgui.update_uis(src)
			return TRUE

		if("upload_complete")
			var/track_id = params["track_id"]
			var/needs_meta = !!params["needs_metadata"]
			if(needs_meta && track_id)
				pending_metadata_track_id = track_id
				status_message = "Track uploaded! Some metadata was missing—fill in the fields below and click Save."
			else
				pending_metadata_track_id = null
				status_message = "Track uploaded and added to the audio library!"
			if(track_id)
				SSipod.ensure_track_audio_async(track_id)
			SSipod.sync_tracks_async()
			SStgui.update_uis(src)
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
			SSipod.save_metadata_async(track_id, title, artist, album)
			addtimer(CALLBACK(src, PROC_REF(refresh_uis_delayed)), 1 SECONDS)
			return TRUE

		if("delete_track")
			var/track_id = params["track_id"]
			if(!track_id)
				return FALSE
			if(current_track_id == track_id)
				stop_global_playback(user)
			status_message = "Track deleted from library."
			SSipod.delete_track_async(track_id)
			SStgui.update_uis(src)
			return TRUE

		if("dismiss_metadata")
			pending_metadata_track_id = null
			status_message = ""
			return TRUE

		if("play_track")
			var/track_id = params["track_id"]
			if(!track_id)
				return FALSE
			play_global_track(track_id, user)
			return TRUE

		if("stop_playback")
			stop_global_playback(user)
			return TRUE

		if("prev_track")
			play_adjacent_track(-1, user)
			return TRUE

		if("next_track")
			play_adjacent_track(1, user)
			return TRUE

		if("set_volume")
			var/vol = text2num(params["volume"])
			if(!isnull(vol))
				set_global_volume(vol)
			return TRUE

		if("set_playback_mode")
			set_global_playback_mode(params["mode"])
			return TRUE

		if("toggle_announce")
			announce_track = !announce_track
			return TRUE

	return FALSE

/datum/admin_cloud_media_player/proc/refresh_uis_delayed()
	SStgui.update_uis(src)

/datum/admin_cloud_media_player/proc/play_global_track(track_id, mob/admin_user)
	var/list/track = SSipod.library_tracks[track_id]
	if(!islist(track))
		status_message = "Track not found in library. Try refreshing."
		SStgui.update_uis(src)
		return FALSE

	var/sound_path = "[SSipod.get_sounds_dir()]/[track_id].ogg"
	if(fexists(sound_path) && length(file(sound_path)) <= 0)
		fdel(sound_path)

	if(!fexists(sound_path))
		pending_download_track_id = track_id
		last_dj_ckey = admin_user?.ckey || last_dj_ckey
		status_message = "Fetching audio stream from audio library backend..."
		SStgui.update_uis(src)
		SSipod.ensure_track_audio_async(track_id)
		addtimer(CALLBACK(src, PROC_REF(poll_pending_global_track), track_id, admin_user ? WEAKREF(admin_user) : null, world.time), 0.5 SECONDS)
		return TRUE

	pending_download_track_id = null
	stop_global_playback(silent = TRUE)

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
	status_message = "Broadcasting globally on CHANNEL_ADMIN."
	if(admin_user?.ckey)
		last_dj_ckey = admin_user.ckey

	SSipod.record_play_async(track_id)

	var/list/recipients = list()
	for(var/client/C as anything in GLOB.clients)
		var/volume_modifier = C.prefs?.read_preference(/datum/preference/numeric/volume/sound_midi)
		if(isnull(volume_modifier))
			volume_modifier = 100
		if(volume_modifier > 0)
			var/admin_vol_scale = isnum(C.admin_music_volume) ? C.admin_music_volume : 1
			var/final_vol = clamp(round(volume * admin_vol_scale * (volume_modifier / 100)), 0, 100)
			if(final_vol <= 0)
				continue
			recipients += C
			SEND_SOUND(C, sound(null, channel = CHANNEL_LOBBYMUSIC))
			C.tgui_panel?.stop_music()
			var/sound/client_sound = sound(sound_file)
			client_sound.channel = CHANNEL_ADMIN
			client_sound.priority = 255
			client_sound.repeat = (playback_mode == 1)
			client_sound.status = SOUND_STREAM
			client_sound.volume = final_vol
			SEND_SOUND(C, client_sound)

	if(announce_track && length(recipients))
		var/credit_line = current_track_artist ? "Now Playing: <b>[html_encode(current_track_title)]</b> by <b>[html_encode(current_track_artist)]</b>" : "Now Playing: <b>[html_encode(current_track_title)]</b>"
		to_chat(recipients, fieldset_block("Admin Audio Broadcast", credit_line, "boxed_message"))

	if(admin_user)
		log_admin("[key_name(admin_user)] played library sound: [current_track_title] ([track_id])")
		message_admins("[key_name_admin(admin_user)] played library sound: [current_track_title] ([track_id])")

	if(current_track_duration > 0 && playback_mode != 1)
		advance_timer_id = addtimer(CALLBACK(src, PROC_REF(on_track_finished), track_id), current_track_duration, TIMER_STOPPABLE)

	SStgui.update_uis(src)
	return TRUE

/datum/admin_cloud_media_player/proc/poll_pending_global_track(track_id, datum/weakref/admin_ref, start_time)
	if(pending_download_track_id != track_id)
		return
	var/sound_path = "[SSipod.get_sounds_dir()]/[track_id].ogg"
	if(fexists(sound_path) && length(file(sound_path)) > 0)
		var/mob/admin_user = admin_ref?.resolve()
		play_global_track(track_id, admin_user)
		return
	if(world.time > start_time + (30 SECONDS))
		pending_download_track_id = null
		status_message = "Timed out fetching track audio from audio library backend."
		SStgui.update_uis(src)
		return
	addtimer(CALLBACK(src, PROC_REF(poll_pending_global_track), track_id, admin_ref, start_time), 0.5 SECONDS)

/datum/admin_cloud_media_player/proc/on_track_finished(finished_id)
	advance_timer_id = null
	if(!playing || current_track_id != finished_id)
		return
	if(playback_mode == 2)
		play_adjacent_track(1, null)
	else
		stop_global_playback(silent = TRUE)

/datum/admin_cloud_media_player/proc/play_adjacent_track(step_dir, mob/admin_user)
	if(!length(SSipod.library_tracks))
		stop_global_playback(admin_user)
		return
	var/list/ids = list()
	for(var/tid in SSipod.library_tracks)
		ids += tid
	var/idx = ids.Find(current_track_id)
	var/target_idx
	if(step_dir >= 0)
		target_idx = (idx && idx < length(ids)) ? (idx + 1) : 1
	else
		target_idx = (idx && idx > 1) ? (idx - 1) : length(ids)
	play_global_track(ids[target_idx], admin_user)

/datum/admin_cloud_media_player/proc/stop_global_playback(mob/admin_user, silent = FALSE)
	if(advance_timer_id)
		deltimer(advance_timer_id)
		advance_timer_id = null
	pending_download_track_id = null

	if(playing || !silent)
		for(var/client/C as anything in GLOB.clients)
			SEND_SOUND(C, sound(null, channel = CHANNEL_ADMIN))

	var/was_playing = playing
	playing = FALSE
	current_track_id = null
	current_track_title = null
	current_track_artist = null
	current_track_album = null
	current_track_duration = 0
	track_start_time = 0
	if(!silent)
		status_message = "Global playback stopped."
	if(admin_user && was_playing)
		log_admin("[key_name(admin_user)] stopped global library sound.")
		message_admins("[key_name_admin(admin_user)] stopped global library sound.")
	SStgui.update_uis(src)

/datum/admin_cloud_media_player/proc/set_global_volume(new_vol)
	volume = clamp(new_vol, 0, 100)
	if(playing)
		for(var/client/C as anything in GLOB.clients)
			var/volume_modifier = C.prefs?.read_preference(/datum/preference/numeric/volume/sound_midi)
			if(isnull(volume_modifier))
				volume_modifier = 100
			if(volume_modifier > 0)
				var/admin_vol_scale = isnum(C.admin_music_volume) ? C.admin_music_volume : 1
				var/sound/vol_snd = sound(null, channel = CHANNEL_ADMIN)
				vol_snd.volume = clamp(round(volume * admin_vol_scale * (volume_modifier / 100)), 0, 100)
				vol_snd.status = SOUND_STREAM | SOUND_UPDATE
				SEND_SOUND(C, vol_snd)
	SStgui.update_uis(src)

/datum/admin_cloud_media_player/proc/set_global_playback_mode(new_mode)
	playback_mode = clamp(text2num(new_mode) || 0, 0, 2)
	if(advance_timer_id)
		deltimer(advance_timer_id)
		advance_timer_id = null
	if(playing)
		var/should_loop = (playback_mode == 1)
		for(var/client/C as anything in GLOB.clients)
			var/sound/loop_snd = sound(null, channel = CHANNEL_ADMIN)
			loop_snd.repeat = should_loop
			loop_snd.status = SOUND_STREAM | SOUND_UPDATE
			SEND_SOUND(C, loop_snd)
		if(!should_loop && current_track_duration > 0)
			var/remaining = max(1, current_track_duration - (world.time - track_start_time))
			advance_timer_id = addtimer(CALLBACK(src, PROC_REF(on_track_finished), current_track_id), remaining, TIMER_STOPPABLE)
	SStgui.update_uis(src)

ADMIN_VERB(play_library_sound, R_SOUND, "Play Library Sound", "Browse, upload, and play tracks from the Fenotech audio library to all players.", ADMIN_CATEGORY_FUN)
	GLOB.admin_cloud_player.auto_open_upload = FALSE
	GLOB.admin_cloud_player.ui_interact(user.mob)
	BLACKBOX_LOG_ADMIN_VERB("Play Library Sound")
