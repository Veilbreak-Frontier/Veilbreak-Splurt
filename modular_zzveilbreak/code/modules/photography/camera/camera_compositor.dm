// Plane- and layer-accurate compositor for BYOND 516 photography.

/proc/veilbreak_is_ignored_plane(plane_val)
	switch(plane_val)
		if(
			EMISSIVE_PLANE,
			LIGHTING_PLANE,
			RENDER_PLANE_TURF_LIGHTING,
			RENDER_PLANE_EMISSIVE,
			RENDER_PLANE_EMISSIVE_BLOOM_MASK,
			RENDER_PLANE_EMISSIVE_BLOOM,
			RENDER_PLANE_SPECULAR_MASK,
			RENDER_PLANE_O_LIGHTING,
			RENDER_PLANE_LIGHTING,
			RENDER_PLANE_LIGHT_MASK,
			RENDER_PLANE_SPECULAR,
			ABOVE_LIGHTING_PLANE,
			WEATHER_GLOW_PLANE,
			PIPECRAWL_IMAGES_PLANE,
			CAMERA_STATIC_PLANE,
			FULLSCREEN_PLANE,
			RUNECHAT_PLANE,
			BALLOON_CHAT_PLANE,
			HUD_PLANE,
			ABOVE_HUD_PLANE,
			SPLASHSCREEN_PLANE,
			RENDER_PLANE_GAME,
			RENDER_PLANE_GAME_MASKED,
			RENDER_PLANE_GAME_UNMASKED,
			RENDER_PLANE_NON_GAME,
			ESCAPE_MENU_PLANE,
			RENDER_PLANE_MASTER
		)
			return TRUE
	return FALSE

/datum/veilbreak_render_piece
	var/icon/icon_obj
	var/plane = GAME_PLANE
	var/layer = OBJ_LAYER
	var/sort_y = 0
	var/blend_mode = BLEND_DEFAULT
	var/x = 1
	var/y = 1

/proc/veilbreak_apply_matrix(icon/img, matrix/M, list/offset_out)
	if(!img || !M)
		return img
	var/datum/decompose_matrix/decompose = M.decompose()
	if(decompose.scale_x != 1 || decompose.scale_y != 1)
		var/pre_w = img.Width()
		var/pre_h = img.Height()
		img.Scale(max(1, round(pre_w * abs(decompose.scale_x))), max(1, round(pre_h * abs(decompose.scale_y))))
		if(decompose.scale_x < 0)
			img.Flip(EAST)
		if(decompose.scale_y < 0)
			img.Flip(NORTH)
		offset_out[1] -= FLOOR((img.Width() - pre_w) / 2, 1)
		offset_out[2] -= FLOOR((img.Height() - pre_h) / 2, 1)
	if(decompose.rotation != 0)
		var/sq = max(img.Width(), img.Height(), 64)
		var/pad_x = FLOOR((sq - img.Width()) / 2, 1)
		var/pad_y = FLOOR((sq - img.Height()) / 2, 1)
		var/icon/rot_canvas = icon('icons/blanks/96x96.dmi', "nothing")
		rot_canvas.Scale(sq, sq)
		rot_canvas.Blend(img, ICON_OVERLAY, 1 + pad_x, 1 + pad_y)
		rot_canvas.Turn(decompose.rotation)
		offset_out[1] -= pad_x
		offset_out[2] -= pad_y
		img = rot_canvas
	offset_out[1] += decompose.shift_x
	offset_out[2] += decompose.shift_y
	return img

/proc/veilbreak_collect_appearance_pieces(
	image/appearance,
	base_x,
	base_y,
	sort_y,
	parent_plane,
	parent_layer,
	defdir,
	deficon,
	defstate,
	defblend,
	parentcolor,
	parent_alpha,
	matrix/parent_transform,
	list/out_pieces
)
	if(!appearance || appearance.alpha <= 0)
		return
	if(appearance.render_target && !appearance.render_source)
		return

	var/eff_alpha = round((appearance.alpha * parent_alpha) / 255)
	if(eff_alpha <= 0)
		return

	var/eff_plane = (appearance.plane == FLOAT_PLANE) ? parent_plane : appearance.plane
	if(veilbreak_is_ignored_plane(eff_plane))
		return

	var/eff_layer = appearance.layer
	if(eff_layer < 0)
		if(eff_layer <= -1000)
			return
		eff_layer = parent_layer + eff_layer / 1000
	else if(eff_layer == FLOAT_LAYER)
		eff_layer = parent_layer
	if((eff_layer >= TOPDOWN_LAYER && eff_layer < EFFECTS_LAYER) || eff_layer > TOPDOWN_LAYER + EFFECTS_LAYER)
		eff_layer -= TOPDOWN_LAYER

	var/curdir = (!appearance.dir || appearance.dir == SOUTH) ? (defdir || SOUTH) : appearance.dir
	var/curicon = appearance.icon || deficon
	var/curstate = appearance.icon_state || defstate
	var/curblend = (appearance.blend_mode == BLEND_DEFAULT) ? (defblend || BLEND_DEFAULT) : appearance.blend_mode

	var/eff_color = appearance.color
	if(parentcolor && !(appearance.appearance_flags & RESET_COLOR) && !eff_color)
		eff_color = parentcolor

	var/dx = appearance.pixel_x + appearance.pixel_w
	var/dy = appearance.pixel_y + appearance.pixel_z
	if(parent_transform && !(appearance.appearance_flags & RESET_TRANSFORM) && (dx != 0 || dy != 0))
		var/rot_dx = round(parent_transform.a * dx + parent_transform.b * dy)
		var/rot_dy = round(parent_transform.d * dx + parent_transform.e * dy)
		dx = rot_dx
		dy = rot_dy

	var/matrix/eff_transform = null
	if(appearance.appearance_flags & RESET_TRANSFORM)
		eff_transform = appearance.transform
	else if(parent_transform && appearance.transform)
		eff_transform = matrix(parent_transform)
		eff_transform.Multiply(appearance.transform)
	else
		eff_transform = appearance.transform || parent_transform

	var/cur_x = base_x + dx
	var/cur_y = base_y + dy

	for(var/u in appearance.underlays)
		var/image/U = u
		if(!U)
			continue
		veilbreak_collect_appearance_pieces(
			image(U), cur_x, cur_y, sort_y, eff_plane, eff_layer - 0.0001,
			curdir, curicon, curstate, curblend, eff_color, eff_alpha, eff_transform, out_pieces
		)

	if(curicon && (isicon(curicon) || (istext(curicon) && fexists(curicon))))
		var/use_state = curstate
		var/valid = TRUE
		if(!icon_exists(curicon, use_state))
			if(icon_exists(curicon, ""))
				use_state = ""
			else
				valid = FALSE
		if(valid)
			var/use_dir = curdir
			if(use_dir != SOUTH && !length(icon_states(icon(curicon, use_state, NORTH))))
				use_dir = SOUTH
			var/icon/base_img = icon(icon(curicon, use_state, use_dir), "", SOUTH, TRUE)
			if(base_img)
				if(eff_alpha < 255)
					base_img.Blend(rgb(255, 255, 255, eff_alpha), ICON_MULTIPLY)
				if(eff_color)
					if(islist(eff_color))
						var/icon/alpha_keep = null
						if(length(eff_color) >= 20 && (eff_color[17] || eff_color[18] || eff_color[19] || eff_color[20]))
							alpha_keep = icon(base_img)
							alpha_keep.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 1,1,1,0)
						base_img.MapColors(arglist(eff_color))
						if(alpha_keep)
							base_img.Blend(alpha_keep, ICON_MULTIPLY)
					else
						base_img.Blend(eff_color, ICON_MULTIPLY)

				var/list/pos = list(
					cur_x - FLOOR((base_img.Width() - ICON_SIZE_X) / 2, 1),
					cur_y - FLOOR((base_img.Height() - ICON_SIZE_Y) / 2, 1),
				)
				if(eff_transform)
					base_img = veilbreak_apply_matrix(base_img, eff_transform, pos)

				var/datum/veilbreak_render_piece/piece = new()
				piece.icon_obj = base_img
				piece.plane = eff_plane
				piece.layer = eff_layer
				piece.sort_y = sort_y
				piece.blend_mode = curblend
				piece.x = pos[1]
				piece.y = pos[2]
				out_pieces += piece

	for(var/o in appearance.overlays)
		var/image/O = o
		if(!O)
			continue
		veilbreak_collect_appearance_pieces(
			image(O), cur_x, cur_y, sort_y, eff_plane, eff_layer + 0.0001,
			curdir, curicon, curstate, curblend, eff_color, eff_alpha, eff_transform, out_pieces
		)

/proc/veilbreak_collect_atom_pieces(atom/A, center_x, center_y, xcomp, ycomp, see_ghosts, list/out_pieces)
	if(!A || istype(A, /atom/movable/lighting_object) || istype(A, /obj/effect/abstract))
		return
	if(veilbreak_is_ignored_plane(A.plane))
		return
	if(A.invisibility && !(see_ghosts && (isobserver(A) || HAS_TRAIT(A, TRAIT_INVISIBLE_TO_CAMERA))))
		return

	var/bx = (A.x - center_x) * ICON_SIZE_X + xcomp
	var/by = (A.y - center_y) * ICON_SIZE_Y + ycomp
	if(ismovable(A))
		var/atom/movable/AM = A
		bx += AM.step_x
		by += AM.step_y

	var/sy = (A.y * ICON_SIZE_Y) + A.pixel_y + A.pixel_z

	veilbreak_collect_appearance_pieces(
		A, bx, by, sy, A.plane, A.layer, A.dir, A.icon, A.icon_state, A.blend_mode, null, 255, null, out_pieces
	)

	var/list/vc = isturf(A) ? A:vis_contents : (ismovable(A) ? A:vis_contents : null)
	for(var/atom/V in vc)
		if(!V || istype(V, /atom/movable/lighting_object) || istype(V, /obj/effect/abstract))
			continue
		if(veilbreak_is_ignored_plane(V.plane))
			continue
		if(V.invisibility)
			continue
		var/vx = bx + A.pixel_x + A.pixel_w
		var/vy = by + A.pixel_y + A.pixel_z
		var/v_plane = (V.plane == FLOAT_PLANE) ? A.plane : V.plane
		var/v_layer = (V.layer == FLOAT_LAYER) ? (A.layer + 0.0001) : V.layer
		var/matrix/v_transform = (V.appearance_flags & RESET_TRANSFORM) ? V.transform : A.transform
		veilbreak_collect_appearance_pieces(
			V, vx, vy, sy, v_plane, v_layer, V.dir || A.dir, V.icon, V.icon_state, V.blend_mode, null, A.alpha, v_transform, out_pieces
		)

/obj/item/camera/proc/veilbreak_camera_get_icon(list/turfs, turf/center, datum/turf_reservation/clone_area)
	var/psize_x = clone_area.width * ICON_SIZE_X
	var/psize_y = clone_area.height * ICON_SIZE_Y
	var/list/pieces = list()
	var/xcomp = FLOOR(psize_x / 2, 1) - 15
	var/ycomp = FLOOR(psize_y / 2, 1) - 15

	for(var/t in turfs)
		var/turf/T = t
		veilbreak_collect_atom_pieces(T, center.x, center.y, xcomp, ycomp, see_ghosts, pieces)
		if(T.loc?.icon_state)
			veilbreak_collect_atom_pieces(T.loc, center.x, center.y, xcomp, ycomp, see_ghosts, pieces)
		for(var/atom/movable/AM in T)
			veilbreak_collect_atom_pieces(AM, center.x, center.y, xcomp, ycomp, see_ghosts, pieces)
		CHECK_TICK

	var/list/sorted = list()
	var/j
	for(var/i in 1 to pieces.len)
		var/datum/veilbreak_render_piece/p = pieces[i]
		for(j = sorted.len, j > 0, --j)
			var/datum/veilbreak_render_piece/p2 = sorted[j]
			if(p2.plane > p.plane)
				continue
			if(p2.plane < p.plane)
				break
			if(p2.layer > p.layer)
				continue
			if(p2.layer < p.layer)
				break
			if(p2.sort_y <= p.sort_y)
				continue
			break
		sorted.Insert(j + 1, p)
		CHECK_TICK

	var/icon/res = icon('icons/blanks/96x96.dmi', "nothing")
	res.Scale(psize_x, psize_y)

	for(var/datum/veilbreak_render_piece/p as anything in sorted)
		res.Blend(p.icon_obj, blendMode2iconMode(p.blend_mode), p.x, p.y)
		CHECK_TICK
	QDEL_LIST(sorted)

	// Apply per-turf RGB lighting from lighting corners without flattening T.lighting_object's 4x5 matrix
	for(var/t in turfs)
		var/turf/T = t
		if(T.lighting_object)
			var/list/corners = list(T.lighting_corner_NE, T.lighting_corner_SE, T.lighting_corner_SW, T.lighting_corner_NW)
			var/r_sum = 0
			var/g_sum = 0
			var/b_sum = 0
			var/count = 0
			for(var/datum/lighting_corner/C as anything in corners)
				if(!C)
					continue
				r_sum += C.cache_r
				g_sum += C.cache_g
				b_sum += C.cache_b
				count++
			if(count > 0)
				var/r_avg = clamp(round((r_sum / count) * 255), 0, 255)
				var/g_avg = clamp(round((g_sum / count) * 255), 0, 255)
				var/b_avg = clamp(round((b_sum / count) * 255), 0, 255)
				if(r_avg < 245 || g_avg < 245 || b_avg < 245)
					var/icon/shade_icon = icon('icons/effects/alphacolors.dmi', "white")
					shade_icon.Blend(rgb(r_avg, g_avg, b_avg), ICON_MULTIPLY)
					var/xo = (T.x - center.x) * ICON_SIZE_X + xcomp
					var/yo = (T.y - center.y) * ICON_SIZE_Y + ycomp
					res.Blend(shade_icon, ICON_MULTIPLY, xo, yo)

	if(print_monochrome)
		res.GrayScale()

	return res
