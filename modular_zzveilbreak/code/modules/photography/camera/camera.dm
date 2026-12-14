// Custom BYOND 516 camera capture hooks that route all photo sources through veilbreak_camera_get_icon().

/obj/item/camera/ranged_interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(disk)
		if(!ismob(interacting_with))
			to_chat(user, span_warning("Invalid holodisk target."))
			return ITEM_INTERACT_BLOCKING
		if(disk.record)
			QDEL_NULL(disk.record)

		disk.record = new
		var/mob/recorded_mob = interacting_with
		disk.record.caller_name = recorded_mob.name
		disk.record.set_caller_image(recorded_mob)

	veilbreak_attempt_picture(interacting_with, user)
	return ITEM_INTERACT_SUCCESS

/obj/item/camera/siliconcam/InterceptClickOn(mob/living/silicon/clicker, params, atom/clicked_on)
	if(!can_take_picture(clicker))
		return
	clicker.face_atom(clicked_on)
	veilbreak_attempt_picture(clicked_on, clicker)
	toggle_camera_mode(clicker, sound = FALSE)

/datum/computer_file/program/maintenance/camera/take_picture(mob/user, turf/target)
	internal_camera.see_ghosts = (locate(/datum/computer_file/program/maintenance/spectre_meter) in computer.stored_files) ? CAMERA_SEE_GHOSTS_BASIC : CAMERA_NO_GHOSTS
	internal_camera.veilbreak_attempt_picture(target, user)

/obj/item/circuit_component/camera/input_received(datum/port/input/port)
	var/atom/target = picture_target.value
	if(!target)
		var/turf/our_turf = get_location()
		target = locate(our_turf.x + picture_coord_x.value, our_turf.y + picture_coord_y.value, our_turf.z)
		if(!target)
			return
	camera?.veilbreak_attempt_picture(target)

/obj/item/circuit_component/mod_program/camera/input_received(datum/port/input/port)
	if(!COMPONENT_TRIGGERED_BY(port, trigger_input))
		return
	var/atom/target = picture_target.value
	if(!target)
		var/turf/our_turf = get_location()
		target = locate(our_turf.x, our_turf.y, our_turf.z)
		if(!target)
			return
	var/datum/computer_file/program/maintenance/camera/cam = associated_program
	cam?.internal_camera?.veilbreak_attempt_picture(target)

/obj/item/camera/proc/veilbreak_attempt_picture(atom/target, mob/user)
	if(!on)
		if(user)
			user.balloon_alert(user, "flash still charging!")
		return FALSE

	if(blending)
		if(user)
			user.balloon_alert(user, "image still blending!")
		return FALSE

	blending = TRUE
	INVOKE_ASYNC(src, PROC_REF(veilbreak_capture_image_safe), target, user)
	return TRUE

/obj/item/camera/proc/veilbreak_capture_image_safe(atom/target, mob/user)
	veilbreak_capture_image(target, user)
	blending = FALSE

/obj/item/camera/proc/veilbreak_capture_image(atom/target, mob/user)
	var/turf/target_turf = get_turf(target)
	var/view_size = user?.client?.view || world.view
	if(isnull(target_turf))
		return
	if(user)
		if(isAI(user))
			if(!SScameras.is_visible_by_cameras(target_turf))
				return
		else if(!(target_turf in view(view_size, user)))
			return

	var/size_x = picture_size_x - 1
	var/size_y = picture_size_y - 1
	var/list/viewlist = getviewsize(view_size)
	var/view_range = max(viewlist[1], viewlist[2]) + max(size_x, size_y)
	var/viewer = user ? get_turf(user.client?.eye || user) : get_turf(src)
	var/list/seen = get_hear_turfs(view_range, viewer)
	if(!(target_turf in seen))
		return

	on_flash(target, user)
	var/list/mobs_spotted = list()
	var/list/dead_spotted = list()
	var/list/turfs = list()
	var/list/mobs = list()
	var/blueprints = FALSE
	var/width = APERTURE_TO_METERS(picture_size_x)
	var/height = APERTURE_TO_METERS(picture_size_y)
	var/list/names = list()
	var/cameranet_user = user && (isAI(user) || istype(viewer, /mob/eye/camera))
	var/datum/turf_reservation/clone_area = SSmapping.request_turf_block_reservation(width, height, 1)
	for(var/turf/seen_placeholder as anything in CORNER_BLOCK_OFFSET(target_turf, width, height, -size_x, -size_y))
		if(isnull(seen_placeholder))
			continue
		if(cameranet_user && !SScameras.is_visible_by_cameras(seen_placeholder))
			continue
		if(!cameranet_user && !(seen_placeholder in seen))
			continue

		var/turf/target_placeholder = seen_placeholder
		while(!isnull(target_placeholder))
			turfs += target_placeholder
			for(var/mob/mob_there in target_placeholder)
				mobs += mob_there
			if(locate(/obj/item/blueprints) in target_placeholder)
				blueprints = TRUE

			if(isopenspaceturf(target_placeholder) || istype(target_placeholder, /turf/open/floor/glass))
				target_placeholder = GET_TURF_BELOW(target_placeholder)
			else
				break

	steal_souls(mobs)

	var/list/desc = list("This is a photo of an area of [width] meters by [height] meters.")
	for(var/mob/mob as anything in mobs)
		mobs_spotted += mob
		if(mob.stat == DEAD)
			dead_spotted += mob
		var/info = mob.get_photo_description(src)
		if(!isnull(info))
			desc += info

	var/list/dbg = list()
	var/icon/get_icon = veilbreak_camera_get_icon(turfs, target_turf, clone_area, dbg)
	if(user)
		to_chat(user, span_notice("\[PHOTO_DEBUG\] target=([target_turf.x],[target_turf.y],[target_turf.z]) turfs=[length(turfs)] mobs=[length(mobs)] dbg=[length(dbg)]"))
		var/limit = min(length(dbg), 80)
		for(var/i = 1 to limit)
			to_chat(user, span_notice(html_encode(dbg[i])))
	get_icon.Blend("#000", ICON_UNDERLAY)
	qdel(clone_area)
	for(var/mob/living/carbon/human/person in mobs)
		if(person.obscured_slots & HIDEFACE)
			continue
		names += "[person.name]"

	var/datum/picture/picture = new(
		"picture",
		desc.Join("<br>"),
		mobs_spotted,
		dead_spotted,
		names,
		get_icon,
		null,
		width * ICON_SIZE_X,
		height * ICON_SIZE_Y,
		blueprints,
		can_see_ghosts = see_ghosts,
	)
	after_picture(user, picture)
	SEND_SIGNAL(src, COMSIG_CAMERA_IMAGE_CAPTURED, target, user, picture)
