// Plane- and layer-accurate compositor for BYOND 516 photography.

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

	var/eff_alpha = round((appearance.alpha * parent_alpha) / 255)
	if(eff_alpha <= 0)
		return

	var/eff_plane = (appearance.plane == FLOAT_PLANE) ? parent_plane : appearance.plane
	if(eff_plane == LIGHTING_PLANE || eff_plane == ABOVE_LIGHTING_PLANE || eff_plane == EMISSIVE_PLANE)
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

	var/matrix/eff_transform = null
	if(appearance.appearance_flags & RESET_TRANSFORM)
		eff_transform = appearance.transform
	else if(parent_transform && appearance.transform)
		eff_transform = matrix(parent_transform)
		eff_transform.Multiply(appearance.transform)
	else
		eff_transform = appearance.transform || parent_transform

	var/cur_x = base_x + appearance.pixel_x + appearance.pixel_w
	var/cur_y = base_y + appearance.pixel_y + appearance.pixel_z

	for(var/u in appearance.underlays)
		var/image/U = u
		if(!U)
			continue
		veilbreak_collect_appearance_pieces(
			image(U), cur_x, cur_y, sort_y, eff_plane, eff_layer - 0.0001,
			curdir, curicon, curstate, curblend, eff_color, eff_alpha, eff_transform, out_pieces
		)

	if(curicon)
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
						base_img.MapColors(arglist(eff_color))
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
	if(!A || istype(A, /atom/movable/lighting_object))
		return
	if(A.plane == LIGHTING_PLANE || A.plane == ABOVE_LIGHTING_PLANE || A.plane == EMISSIVE_PLANE)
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
		if(!V || istype(V, /atom/movable/lighting_object))
			continue
		if(V.plane == LIGHTING_PLANE || V.plane == ABOVE_LIGHTING_PLANE || V.plane == EMISSIVE_PLANE)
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
