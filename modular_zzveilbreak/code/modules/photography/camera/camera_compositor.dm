// Plane- and layer-accurate compositor for BYOND 516 photography.

/proc/veilbreak_flatten_keep_together(
	image/root_app,
	base_x,
	base_y,
	sort_y,
	eff_plane,
	eff_layer,
	eff_sort_y,
	curdir,
	curicon,
	curstate,
	curblend,
	eff_color,
	eff_alpha,
	matrix/eff_transform,
	list/render_targets,
	list/visited_targets,
	list/out_pieces
)
	var/list/local_pieces = list()
	var/list/escaped_pieces = list()
	var/pivot_x = 49
	var/pivot_y = 49

	veilbreak_collect_appearance_pieces(
		root_app, pivot_x, pivot_y, 0, eff_plane, eff_layer,
		curdir, curicon, curstate, BLEND_DEFAULT, null, 255, null,
		render_targets, visited_targets, local_pieces, TRUE, escaped_pieces, TRUE
	)
	for(var/datum/veilbreak_render_piece/ep as anything in escaped_pieces)
		ep.x += base_x - (pivot_x - 1)
		ep.y += base_y - (pivot_y - 1)
		ep.sort_y = eff_sort_y
		if(eff_alpha < 255)
			ep.icon_obj.Blend(rgb(255, 255, 255, eff_alpha), ICON_MULTIPLY)
		if(eff_transform)
			var/list/epos = list(ep.x, ep.y)
			ep.icon_obj = veilbreak_apply_matrix(ep.icon_obj, eff_transform, epos)
			ep.x = epos[1]
			ep.y = epos[2]
		out_pieces += ep
	if(!length(local_pieces))
		return

	local_pieces = veilbreak_sort_pieces(local_pieces)
	if(!eff_transform && eff_alpha == 255 && !eff_color)
		for(var/datum/veilbreak_render_piece/lp as anything in local_pieces)
			lp.x += base_x - (pivot_x - 1)
			lp.y += base_y - (pivot_y - 1)
			lp.plane = veilbreak_true_plane(eff_plane)
			lp.sort_y = eff_sort_y
			out_pieces += lp
		return

	var/icon/group_img = icon('icons/blanks/96x96.dmi', "nothing")
	group_img.Scale(128, 128)
	for(var/datum/veilbreak_render_piece/lp as anything in local_pieces)
		if(lp.blend_mode == BLEND_INSET_OVERLAY)
			var/icon/alpha_mask = icon(group_img)
			alpha_mask.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 1,1,1,0)
			var/icon/inset_img = icon(lp.icon_obj)
			inset_img.Blend(alpha_mask, ICON_MULTIPLY, 2 - lp.x, 2 - lp.y)
			group_img.Blend(inset_img, ICON_OVERLAY, lp.x, lp.y)
		else
			group_img.Blend(lp.icon_obj, blendMode2iconMode(lp.blend_mode), lp.x, lp.y)
	QDEL_LIST(local_pieces)

	if(eff_alpha < 255)
		group_img.Blend(rgb(255, 255, 255, eff_alpha), ICON_MULTIPLY)
	if(eff_color)
		if(islist(eff_color))
			group_img.MapColors(arglist(eff_color))
		else
			group_img.Blend(eff_color, ICON_MULTIPLY)

	// Crop to non-empty bounds so pos is positive and aligned on slice_canvas
	var/list/pos = list(base_x - (pivot_x - 1), base_y - (pivot_y - 1))
	if(eff_transform)
		group_img = veilbreak_apply_matrix(group_img, eff_transform, pos)
	else
		// Extract exact 64x64 centered region around the mob tile (pivot 49..80 -> 33..96) to avoid negative blit coords
		group_img.Crop(33, 33, 96, 96)
		pos = list(base_x - 16, base_y - 16)

	var/datum/veilbreak_render_piece/piece = new()
	piece.icon_obj = group_img
	var/kt_true_plane = veilbreak_true_plane(eff_plane)
	var/kt_is_emissive = (kt_true_plane == EMISSIVE_PLANE)
	piece.plane = kt_is_emissive ? ABOVE_LIGHTING_PLANE : kt_true_plane
	piece.layer = eff_layer
	piece.sort_y = eff_sort_y
	piece.blend_mode = curblend
	piece.x = pos[1]
	piece.y = pos[2]
	piece.unlit = (kt_true_plane == ABOVE_LIGHTING_PLANE)
	piece.is_emissive_mask = kt_is_emissive
	out_pieces += piece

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
	list/render_targets,
	list/visited_targets,
	list/out_pieces,
	inside_keep_together = FALSE,
	list/escaped_pieces = null,
	is_kt_root = FALSE
)
	if(!appearance || appearance.alpha <= 0)
		return
	if(!appearance.render_source && appearance.render_target && copytext(appearance.render_target, 1, 2) == "*" && !(appearance.render_target in visited_targets))
		return

	if(appearance.render_source)
		if(appearance.render_source in visited_targets)
			return
		var/target_ref = render_targets?[appearance.render_source]
		if(!target_ref)
			return
		var/list/next_visited = visited_targets ? visited_targets.Copy() : list()
		next_visited += appearance.render_source
		var/rs_plane = (appearance.plane == FLOAT_PLANE) ? parent_plane : appearance.plane
		var/rs_layer = (appearance.layer == FLOAT_LAYER) ? parent_layer : appearance.layer
		var/rs_alpha = round((appearance.alpha * parent_alpha) / 255)
		var/rs_x = base_x + appearance.pixel_x + appearance.pixel_w
		var/rs_y = base_y + appearance.pixel_y + appearance.pixel_z
		if(isatom(target_ref))
			var/atom/TA = target_ref
			veilbreak_collect_appearance_pieces(
				TA, rs_x, rs_y, sort_y, rs_plane, rs_layer, TA.dir, TA.icon, TA.icon_state,
				appearance.blend_mode, appearance.color || parentcolor, rs_alpha,
				appearance.transform || parent_transform, render_targets, next_visited, out_pieces, inside_keep_together
			)
		else
			var/image/TI = target_ref
			veilbreak_collect_appearance_pieces(
				image(TI), rs_x, rs_y, sort_y, rs_plane, rs_layer, defdir, deficon, defstate,
				appearance.blend_mode, appearance.color || parentcolor, rs_alpha,
				appearance.transform || parent_transform, render_targets, next_visited, out_pieces, inside_keep_together
			)
		return

	var/eff_alpha = appearance.alpha
	if(eff_alpha <= 0)
		return

	var/eff_plane = (appearance.plane == FLOAT_PLANE) ? parent_plane : appearance.plane
	var/true_plane = veilbreak_true_plane(eff_plane)
	var/is_emissive = (true_plane == EMISSIVE_PLANE)
	if(is_emissive && veilbreak_is_emissive_blocker(appearance.color))
		return
	if(!is_emissive && veilbreak_is_ignored_plane(eff_plane))
		return
	if(!is_kt_root && inside_keep_together && escaped_pieces && ((appearance.appearance_flags & KEEP_APART) || is_emissive || true_plane != veilbreak_true_plane(parent_plane)))
		veilbreak_collect_appearance_pieces(
			appearance, base_x, base_y, sort_y, parent_plane, parent_layer,
			defdir, deficon, defstate, defblend, parentcolor, parent_alpha, parent_transform,
			render_targets, visited_targets, escaped_pieces, FALSE, null
		)
		return

	var/eff_layer = appearance.layer
	if(eff_layer < 0)
		if(eff_layer <= -1000)
			return
		var/anchor_layer = FLOOR(parent_layer, 0.01)
		eff_layer = anchor_layer - 0.059 + (clamp(40 + eff_layer, 0, 40) / 40) * 0.058
	else if(eff_layer == FLOAT_LAYER)
		eff_layer = parent_layer

	var/eff_sort_y = sort_y
	if(veilbreak_is_flat_plane(true_plane))
		eff_sort_y = 0
		if(IS_TOPDOWN_PLANE(eff_plane) && eff_layer >= TOPDOWN_LAYER && eff_layer < BACKGROUND_LAYER)
			eff_layer -= TOPDOWN_LAYER

	var/curdir = (!appearance.dir || appearance.dir == SOUTH) ? (defdir || SOUTH) : appearance.dir
	var/curicon = appearance.icon || deficon
	var/curstate = isnull(appearance.icon_state) ? defstate : appearance.icon_state
	var/curblend = (appearance.blend_mode == BLEND_DEFAULT) ? (defblend || BLEND_DEFAULT) : appearance.blend_mode

	var/eff_color = appearance.color
	var/inherited_color = (parentcolor && !(appearance.appearance_flags & RESET_COLOR)) ? parentcolor : null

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

	if(!is_kt_root && (appearance.appearance_flags & KEEP_TOGETHER))
		var/kt_color = eff_color || inherited_color
		veilbreak_flatten_keep_together(
			appearance, base_x, base_y, sort_y, eff_plane, eff_layer, eff_sort_y,
			curdir, curicon, curstate, curblend, kt_color, eff_alpha, eff_transform,
			render_targets, visited_targets, out_pieces
		)
		return

	for(var/u in appearance.underlays)
		var/image/U = u
		if(!U)
			continue
		veilbreak_collect_appearance_pieces(
			image(U), cur_x, cur_y, sort_y, eff_plane, eff_layer - 0.0001,
			curdir, curicon, curstate, curblend, (eff_color || inherited_color), eff_alpha, eff_transform,
			render_targets, visited_targets, out_pieces, inside_keep_together, escaped_pieces
		)

	if(curicon && (isicon(curicon) || (istext(curicon) && fexists(curicon))) && !veilbreak_is_light_overlay_icon(curicon))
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
				if(is_emissive)
					if(islist(eff_color) && length(eff_color) >= 16)
						var/em_alpha = clamp(round(max(eff_color[13], eff_color[14]) * 255), 0, 255)
						if(em_alpha < 255)
							base_img.Blend(rgb(255, 255, 255, em_alpha), ICON_MULTIPLY)
					if(inherited_color && istext(inherited_color))
						base_img.Blend(inherited_color, ICON_MULTIPLY)
				else if(!is_emissive)
					for(var/c_step in list(eff_color, inherited_color))
						if(!c_step)
							continue
						if(islist(c_step))
							var/icon/alpha_keep = null
							if(length(c_step) >= 20 && (c_step[17] || c_step[18] || c_step[19] || c_step[20]))
								alpha_keep = icon(base_img)
								alpha_keep.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 1,1,1,0)
							base_img.MapColors(arglist(c_step))
							if(alpha_keep)
								base_img.Blend(alpha_keep, ICON_MULTIPLY)
						else
							base_img.Blend(c_step, ICON_MULTIPLY)

				var/list/pos = list(
					cur_x - FLOOR((base_img.Width() - ICON_SIZE_X) / 2, 1),
					cur_y - FLOOR((base_img.Height() - ICON_SIZE_Y) / 2, 1),
				)
				if(eff_transform)
					base_img = veilbreak_apply_matrix(base_img, eff_transform, pos)

				var/datum/veilbreak_render_piece/piece = new()
				piece.icon_obj = base_img
				piece.plane = is_emissive ? ABOVE_LIGHTING_PLANE : true_plane
				piece.layer = eff_layer
				piece.sort_y = eff_sort_y
				piece.blend_mode = curblend
				piece.x = pos[1]
				piece.y = pos[2]
				piece.unlit = (true_plane == ABOVE_LIGHTING_PLANE)
				piece.is_emissive_mask = is_emissive
				out_pieces += piece

	for(var/o in appearance.overlays)
		var/image/O = o
		if(!O)
			continue
		veilbreak_collect_appearance_pieces(
			image(O), cur_x, cur_y, sort_y, eff_plane, eff_layer + 0.0001,
			curdir, curicon, curstate, curblend, (eff_color || inherited_color), eff_alpha, eff_transform,
			render_targets, visited_targets, out_pieces, inside_keep_together, escaped_pieces
		)
