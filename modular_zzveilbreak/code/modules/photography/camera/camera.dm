// BYOND 516 getFlatIcon() skips vis_contents and turns T.lighting_object's 4x5 color matrix into black pixels under BLEND_MULTIPLY.
// Overrides camera capture paths to recursively flatten atoms (including overlays and vis_contents) directly via build_recursive_flattened_icon().
// Shades captured turfs via T.get_lumcount() on an opaque white tile instead of flattening T.lighting_object.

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
	INVOKE_ASYNC(src, PROC_REF(veilbreak_capture_image), target, user)
	return TRUE

/**
 * Renders an image of the target and all its surrounding tiles
 * Arguments passed from veilbreak_attempt_picture()
*/
/obj/item/camera/proc/veilbreak_capture_image(atom/target, mob/user)
	//Checking if we can target
	var/turf/target_turf = get_turf(target)
	var/view_size = user?.client?.view || world.view
	if(isnull(target_turf))
		blending = FALSE
		return
	if(isAI(user))
		if(!SScameras.is_visible_by_cameras(target_turf))
			blending = FALSE
			return
	else if(!(target_turf in view(view_size, user)))
		blending = FALSE
		return

	//These vars will be reused later on
	var/size_x = picture_size_x - 1
	var/size_y = picture_size_y - 1
	var/list/viewlist = getviewsize(view_size)
	var/view_range = max(viewlist[1], viewlist[2]) + max(size_x, size_y)
	var/viewer = get_turf(user?.client?.eye || user)
	var/list/seen = get_hear_turfs(view_range, viewer)
	if(!(target_turf in seen))
		blending = FALSE
		return

	//taking the actual picture
	on_flash(target, user)
	var/list/mobs_spotted = list()
	var/list/dead_spotted = list()
	var/list/turfs = list()
	var/list/mobs = list()
	var/blueprints = FALSE
	var/width = APERTURE_TO_METERS(picture_size_x)
	var/height = APERTURE_TO_METERS(picture_size_y)
	///list of human names taken on picture
	var/list/names = list()
	var/cameranet_user = isAI(user) || istype(viewer, /mob/eye/camera)
	var/datum/turf_reservation/clone_area = SSmapping.request_turf_block_reservation(width, height, 1)
	for(var/turf/seen_placeholder as anything in CORNER_BLOCK_OFFSET(target_turf, width, height, -size_x, -size_y))
		if(isnull(seen_placeholder))
			continue
		if(cameranet_user && !SScameras.is_visible_by_cameras(seen_placeholder))
			continue
		if(!cameranet_user && !(seen_placeholder in seen))
			continue

		//Multi-z photography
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

	// do this before picture is taken so we can reveal revenants for the photo
	steal_souls(mobs)

	var/list/desc = list("This is a photo of an area of [width] meters by [height] meters.")
	for(var/mob/mob as anything in mobs)
		mobs_spotted += mob
		if(mob.stat == DEAD)
			dead_spotted += mob
		var/info = mob.get_photo_description(src)
		if(!isnull(info))
			desc += info

	var/icon/get_icon = veilbreak_camera_get_icon(turfs, target_turf, clone_area)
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
	blending = FALSE

/**
 * Action to take after the picture is taken
 *
 * Arguments
 *
 * * mob/user - the user who took the picture
 * * datum/picture/picture - the picture taken
*/

#define PHYSICAL_POSITION(atom) ((atom.y * ICON_SIZE_Y) + (atom.pixel_y))

/obj/item/camera/proc/veilbreak_camera_get_icon(list/turfs, turf/center, datum/turf_reservation/clone_area)
	var/psize_x = clone_area.width * ICON_SIZE_X
	var/psize_y = clone_area.height * ICON_SIZE_Y
	var/list/render_queue = list()
	var/xcomp = (psize_x / 2) - 16
	var/ycomp = (psize_y / 2) - 16

	for(var/t in turfs)
		var/turf/T = t
		render_queue += T
		for(var/atom/movable/AM in T)
			if(AM.invisibility)
				if(!(see_ghosts && (isobserver(AM) || HAS_TRAIT(AM, TRAIT_INVISIBLE_TO_CAMERA))))
					continue
			render_queue += AM

	var/list/sorted = list()
	var/j
	for(var/i in 1 to render_queue.len)
		var/atom/c = render_queue[i]
		for(j = sorted.len, j > 0, --j)
			var/atom/c2 = sorted[j]
			if(c2.plane > c.plane)
				continue
			if(c2.plane < c.plane)
				break
			var/c_pos = PHYSICAL_POSITION(c)
			var/c2_pos = PHYSICAL_POSITION(c2)
			if(c2_pos - 32 >= c_pos)
				break
			if(c2_pos <= c_pos - 32)
				continue
			if(c2.layer < c.layer)
				break
		sorted.Insert(j + 1, c)
		CHECK_TICK

	var/icon/res = icon('icons/blanks/96x96.dmi', "nothing")
	res.Scale(psize_x, psize_y)

	for(var/atom/A in sorted)
		var/icon/img = build_recursive_flattened_icon(A)
		if(!img)
			continue

		var/xo = (A.x - center.x) * ICON_SIZE_X + A.pixel_x + xcomp
		var/yo = (A.y - center.y) * ICON_SIZE_Y + A.pixel_y + ycomp

		if(ismovable(A))
			var/atom/movable/AM = A
			xo += AM.step_x
			yo += AM.step_y

		if(A.transform)
			var/matrix/M = A.transform
			var/datum/decompose_matrix/decompose = M.decompose()
			if(decompose.scale_x != 1 || decompose.scale_y != 1)
				var/bw = img.Width()
				var/bh = img.Height()
				img.Scale(bw * abs(decompose.scale_x), bh * decompose.scale_y)
				if(decompose.scale_x < 0)
					img.Flip(EAST)
				xo -= (img.Width() - bw) / 2
				yo -= (img.Height() - bh) / 2
			if(decompose.rotation != 0)
				img.Turn(decompose.rotation)
			xo += decompose.shift_x
			yo += decompose.shift_y

		res.Blend(img, blendMode2iconMode(A.blend_mode), xo, yo)
		CHECK_TICK

	// Apply per-turf lighting via get_lumcount() without flattening T.lighting_object's 4x5 matrix
	for(var/t in turfs)
		var/turf/T = t
		if(T.lighting_object)
			var/lum = T.get_lumcount()
			if(lum < 0.95)
				var/icon/shade_icon = icon('icons/effects/alphacolors.dmi', "white")
				var/shade = clamp(round(lum * 255), 0, 255)
				shade_icon.Blend(rgb(shade, shade, shade), ICON_MULTIPLY)
				var/xo = (T.x - center.x) * ICON_SIZE_X + xcomp
				var/yo = (T.y - center.y) * ICON_SIZE_Y + ycomp
				res.Blend(shade_icon, ICON_MULTIPLY, xo, yo)

	if(print_monochrome)
		res.GrayScale()

	return res

/proc/build_recursive_flattened_icon(atom/A, list/passed_color)
	if(!A || !A.icon)
		return null
	var/icon/base = icon(A.icon, A.icon_state, A.dir, 1, 0)
	var/list/working_color = passed_color

	if(!working_color && A.color && A.color != "#ffffff")
		working_color = islist(A.color) ? A.color : list(A.color)

	if(!working_color && A.atom_colours)
		for(var/i in A.atom_colours.len to 1 step -1)
			var/list/color_data = A.atom_colours[i]
			if(color_data && color_data[1])
				working_color = islist(color_data[1]) ? color_data[1] : list(color_data[1])
				break

	if(working_color)
		if(length(working_color) >= 20)
			base.MapColors(arglist(working_color))
		else
			for(var/c_val in working_color)
				base.Blend(c_val, ICON_MULTIPLY)

	if(length(A.overlays))
		for(var/overlay in A.overlays)
			var/icon/ov
			if(istype(overlay, /image))
				var/image/I = overlay
				if(I.plane == LIGHTING_PLANE || I.plane == ABOVE_LIGHTING_PLANE || I.plane == EMISSIVE_PLANE)
					continue
				ov = icon(I.icon || A.icon, I.icon_state, I.dir || A.dir, 1, 0)
				if(I.color && I.color != "#ffffff")
					ov.Blend(I.color, ICON_MULTIPLY)
			else if(isappearance(overlay))
				var/mutable_appearance/MA = overlay
				if(MA.plane == LIGHTING_PLANE || MA.plane == ABOVE_LIGHTING_PLANE || MA.plane == EMISSIVE_PLANE)
					continue
				ov = icon(MA.icon || A.icon, MA.icon_state, MA.dir || A.dir, 1, 0)
				if(MA.color && MA.color != "#ffffff")
					ov.Blend(MA.color, ICON_MULTIPLY)

			if(ov)
				if(working_color)
					if(length(working_color) >= 20)
						ov.MapColors(arglist(working_color))
					else
						for(var/cv in working_color)
							ov.Blend(cv, ICON_MULTIPLY)
				base.Blend(ov, ICON_OVERLAY)

	if(ismovable(A))
		var/atom/movable/AM = A
		for(var/atom/V in AM.vis_contents)
			if(V.plane == LIGHTING_PLANE || V.plane == ABOVE_LIGHTING_PLANE || V.plane == EMISSIVE_PLANE)
				continue
			var/icon/vic = build_recursive_flattened_icon(V, working_color)
			if(vic)
				base.Blend(vic, ICON_OVERLAY, V.pixel_x + V.pixel_w, V.pixel_y + V.pixel_z)

	if(A.alpha < 255)
		base.MapColors(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,A.alpha/255, 0,0,0,0)

	return base

#undef PHYSICAL_POSITION
