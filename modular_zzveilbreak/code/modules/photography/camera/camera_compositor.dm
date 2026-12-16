// Plane- and layer-accurate compositor for BYOND 516 photography.

/proc/veilbreak_flatten_pieces_to_canvas(list/pieces, pivot_x, pivot_y, canvas_w, canvas_h)
	var/icon/group_img = icon('icons/blanks/96x96.dmi', "nothing")
	group_img.Scale(canvas_w, canvas_h)
	var/shift = pivot_x - 49
	for(var/datum/veilbreak_render_piece/lp as anything in pieces)
		if(length(lp.sub_pieces))
			for(var/datum/veilbreak_render_piece/sp as anything in lp.sub_pieces)
				var/sx = sp.x + shift
				var/sy = sp.y + shift
				if(sp.blend_mode == BLEND_INSET_OVERLAY)
					var/icon/alpha_mask = icon(group_img)
					alpha_mask.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 1,1,1,0)
					var/icon/inset_img = icon(sp.icon_obj)
					inset_img.Blend(alpha_mask, ICON_MULTIPLY, 2 - sx, 2 - sy)
					group_img.Blend(inset_img, ICON_OVERLAY, sx, sy)
				else
					group_img.Blend(sp.icon_obj, blendMode2iconMode(sp.blend_mode), sx, sy)
			QDEL_LIST(lp.sub_pieces)
			qdel(lp)
		else if(lp.icon_obj)
			var/lx = lp.x + shift
			var/ly = lp.y + shift
			if(lp.blend_mode == BLEND_INSET_OVERLAY)
				var/icon/alpha_mask = icon(group_img)
				alpha_mask.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 1,1,1,0)
				var/icon/inset_img = icon(lp.icon_obj)
				inset_img.Blend(alpha_mask, ICON_MULTIPLY, 2 - lx, 2 - ly)
				group_img.Blend(inset_img, ICON_OVERLAY, lx, ly)
			else
				group_img.Blend(lp.icon_obj, blendMode2iconMode(lp.blend_mode), lx, ly)
			qdel(lp)
	return group_img

/proc/veilbreak_choose_canvas_bounds(list/pieces, list/out_bounds)
	var/min_x = 49
	var/min_y = 49
	var/max_x = 80
	var/max_y = 80
	for(var/datum/veilbreak_render_piece/lp as anything in pieces)
		if(length(lp.sub_pieces))
			for(var/datum/veilbreak_render_piece/sp as anything in lp.sub_pieces)
				if(sp.icon_obj)
					min_x = min(min_x, sp.x)
					min_y = min(min_y, sp.y)
					max_x = max(max_x, sp.x + sp.icon_obj.Width() - 1)
					max_y = max(max_y, sp.y + sp.icon_obj.Height() - 1)
		else if(lp.icon_obj)
			min_x = min(min_x, lp.x)
			min_y = min(min_y, lp.y)
			max_x = max(max_x, lp.x + lp.icon_obj.Width() - 1)
			max_y = max(max_y, lp.y + lp.icon_obj.Height() - 1)
	if(min_x >= 49 && min_y >= 49 && max_x <= 80 && max_y <= 80)
		out_bounds[1] = 1
		out_bounds[2] = 32
	else if(min_x >= 33 && min_y >= 33 && max_x <= 96 && max_y <= 96)
		out_bounds[1] = 17
		out_bounds[2] = 64
	else if(min_x < 1 || min_y < 1 || max_x > 128 || max_y > 128)
		out_bounds[1] = 113
		out_bounds[2] = 256
	else
		out_bounds[1] = 49
		out_bounds[2] = 128

/proc/veilbreak_flatten_keep_together(
	image/root_app,
	draw_x,
	draw_y,
	sort_y,
	eff_plane,
	eff_layer,
	eff_sort_y,
	curdir,
	curicon,
	curstate,
	curblend,
	list/color_steps,
	eff_alpha,
	matrix/eff_transform,
	list/root_filters,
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
		curdir, curicon, curstate, BLEND_DEFAULT, list(), 255, null,
		render_targets, visited_targets, local_pieces, TRUE, escaped_pieces, TRUE, FALSE, TRUE
	)
	for(var/datum/veilbreak_render_piece/ep as anything in escaped_pieces)
		ep.x += draw_x - pivot_x
		ep.y += draw_y - pivot_y
		ep.sort_y = eff_sort_y
		if(eff_alpha < 255 && !ep.is_emissive_mask && !ep.is_emissive_blocker)
			if(length(ep.sub_pieces))
				for(var/datum/veilbreak_render_piece/sp as anything in ep.sub_pieces)
					sp.icon_obj?.Blend(rgb(255, 255, 255, eff_alpha), ICON_MULTIPLY)
			else if(ep.icon_obj)
				ep.icon_obj.Blend(rgb(255, 255, 255, eff_alpha), ICON_MULTIPLY)
		if(eff_transform)
			if(length(ep.sub_pieces))
				for(var/datum/veilbreak_render_piece/sp as anything in ep.sub_pieces)
					if(!sp.icon_obj)
						continue
					var/list/pos = list(sp.x, sp.y)
					sp.icon_obj = veilbreak_apply_matrix(sp.icon_obj, eff_transform, pos)
					sp.x = pos[1]
					sp.y = pos[2]
			else if(ep.icon_obj)
				var/list/pos = list(ep.x, ep.y)
				ep.icon_obj = veilbreak_apply_matrix(ep.icon_obj, eff_transform, pos)
				ep.x = pos[1]
				ep.y = pos[2]
		out_pieces += ep

	if(!length(local_pieces))
		return

	local_pieces = veilbreak_sort_pieces(local_pieces)
	var/has_inset = FALSE
	for(var/datum/veilbreak_render_piece/lp as anything in local_pieces)
		if(lp.blend_mode == BLEND_INSET_OVERLAY)
			has_inset = TRUE
			break
		if(length(lp.sub_pieces))
			for(var/datum/veilbreak_render_piece/sp as anything in lp.sub_pieces)
				if(sp.blend_mode == BLEND_INSET_OVERLAY)
					has_inset = TRUE
					break
			if(has_inset)
				break

	var/has_filters = veilbreak_has_renderable_filters(root_filters)
	var/kt_true_plane = veilbreak_true_plane(eff_plane)
	var/kt_is_emissive = (kt_true_plane == EMISSIVE_PLANE)
	var/first_color = length(color_steps) ? color_steps[1] : null
	var/kt_is_blocker = kt_is_emissive && veilbreak_is_emissive_blocker(first_color)

	if(eff_alpha == 255 && !length(color_steps) && !has_filters && !has_inset && !kt_is_emissive)
		var/datum/decompose_matrix/decompose = eff_transform ? eff_transform.decompose() : null
		if(!decompose || abs(decompose.rotation) <= 0.1)
			var/list/flat_subs = list()
			if(!decompose)
				for(var/datum/veilbreak_render_piece/lp as anything in local_pieces)
					if(length(lp.sub_pieces))
						for(var/datum/veilbreak_render_piece/sp as anything in lp.sub_pieces)
							sp.x += draw_x - pivot_x
							sp.y += draw_y - pivot_y
							flat_subs += sp
						lp.sub_pieces.Cut()
						qdel(lp)
					else
						lp.x += draw_x - pivot_x
						lp.y += draw_y - pivot_y
						flat_subs += lp
			else if(abs(decompose.scale_x - 1) <= 0.001 && abs(decompose.scale_y - 1) <= 0.001 && decompose.scale_x > 0 && decompose.scale_y > 0)
				var/sx = round(decompose.shift_x)
				var/sy = round(decompose.shift_y)
				for(var/datum/veilbreak_render_piece/lp as anything in local_pieces)
					if(length(lp.sub_pieces))
						for(var/datum/veilbreak_render_piece/sp as anything in lp.sub_pieces)
							sp.x += draw_x - pivot_x + sx
							sp.y += draw_y - pivot_y + sy
							flat_subs += sp
						lp.sub_pieces.Cut()
						qdel(lp)
					else
						lp.x += draw_x - pivot_x + sx
						lp.y += draw_y - pivot_y + sy
						flat_subs += lp
			else
				var/list/sbounds = list(49, 128)
				veilbreak_choose_canvas_bounds(local_pieces, sbounds)
				var/cpivot = sbounds[1]
				var/csize = sbounds[2]
				var/new_w = max(1, round(csize * abs(decompose.scale_x)))
				var/new_h = max(1, round(csize * abs(decompose.scale_y)))
				var/vx = round(draw_x - (cpivot - 1) - FLOOR((new_w - csize) / 2, 1) + decompose.shift_x)
				var/vy = round(draw_y - (cpivot - 1) - FLOOR((new_h - csize) / 2, 1) + decompose.shift_y)
				var/shift = cpivot - 49
				for(var/datum/veilbreak_render_piece/lp as anything in local_pieces)
					if(length(lp.sub_pieces))
						for(var/datum/veilbreak_render_piece/sp as anything in lp.sub_pieces)
							var/list/pos = list(vx, vy)
							var/icon/simg = veilbreak_scale_subpiece_on_grid(sp.icon_obj, sp.x + shift, sp.y + shift, csize, decompose.scale_x, decompose.scale_y, pos)
							if(simg)
								sp.icon_obj = simg
								sp.x = pos[1]
								sp.y = pos[2]
								flat_subs += sp
							else
								qdel(sp)
						lp.sub_pieces.Cut()
						qdel(lp)
					else
						var/list/pos = list(vx, vy)
						var/icon/simg = veilbreak_scale_subpiece_on_grid(lp.icon_obj, lp.x + shift, lp.y + shift, csize, decompose.scale_x, decompose.scale_y, pos)
						if(simg)
							lp.icon_obj = simg
							lp.x = pos[1]
							lp.y = pos[2]
							flat_subs += lp
						else
							qdel(lp)
			var/datum/veilbreak_render_piece/piece = new()
			piece.plane = kt_true_plane
			piece.layer = eff_layer
			piece.sort_y = eff_sort_y
			piece.blend_mode = curblend
			piece.unlit = (kt_true_plane == ABOVE_LIGHTING_PLANE)
			piece.sub_pieces = flat_subs
			out_pieces += piece
			return

	var/list/bounds = list(49, 128)
	veilbreak_choose_canvas_bounds(local_pieces, bounds)
	var/canvas_pivot = bounds[1]
	var/canvas_size = bounds[2]

	var/icon/group_img = veilbreak_flatten_pieces_to_canvas(local_pieces, canvas_pivot, canvas_pivot, canvas_size, canvas_size)

	if(eff_alpha < 255)
		group_img.Blend(rgb(255, 255, 255, eff_alpha), ICON_MULTIPLY)

	if(kt_is_emissive)
		if(has_filters)
			group_img = veilbreak_apply_filters(group_img, root_filters, render_targets, curdir, canvas_pivot, canvas_pivot)
		if(kt_is_blocker)
			group_img.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 0,0,0,0)
			if(islist(first_color) && length(first_color) >= 16 && first_color[16] < 1)
				var/blk_alpha = clamp(round(first_color[16] * 255), 0, 255)
				if(blk_alpha < 255)
					group_img.Blend(rgb(255, 255, 255, blk_alpha), ICON_MULTIPLY)
		else
			group_img.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 1,1,1,0)
			var/em_strength = veilbreak_emissive_strength(first_color)
			if(em_strength < 1)
				var/em_alpha = clamp(round(em_strength * 255), 0, 255)
				group_img.Blend(rgb(255, 255, 255, em_alpha), ICON_MULTIPLY)
	else
		for(var/c_step in color_steps)
			veilbreak_apply_color(group_img, c_step)
		if(has_filters)
			group_img = veilbreak_apply_filters(group_img, root_filters, render_targets, curdir, canvas_pivot, canvas_pivot)

	var/list/pos = list(draw_x - (canvas_pivot - 1), draw_y - (canvas_pivot - 1))
	if(eff_transform)
		group_img = veilbreak_apply_matrix(group_img, eff_transform, pos)

	var/datum/veilbreak_render_piece/piece = new()
	piece.icon_obj = group_img
	piece.plane = kt_is_emissive ? ABOVE_LIGHTING_PLANE : kt_true_plane
	piece.layer = eff_layer
	piece.sort_y = eff_sort_y
	piece.blend_mode = curblend
	piece.x = pos[1]
	piece.y = pos[2]
	piece.unlit = (kt_true_plane == ABOVE_LIGHTING_PLANE)
	piece.is_emissive_mask = kt_is_emissive && !kt_is_blocker
	piece.is_emissive_blocker = kt_is_blocker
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
	list/parentcolor,
	parent_alpha,
	matrix/parent_transform,
	list/render_targets,
	list/visited_targets,
	list/out_pieces,
	inside_keep_together = FALSE,
	list/escaped_pieces = null,
	is_kt_root = FALSE,
	is_underlay = FALSE,
	skip_root_offset = FALSE
)
	if(!appearance || appearance.alpha <= 0)
		return
	if(!appearance.render_source && appearance.render_target && copytext(appearance.render_target, 1, 2) == "*" && !(appearance.render_target in visited_targets))
		return

	var/eff_alpha = 255
	if(!skip_root_offset)
		eff_alpha = appearance.alpha
		if(parent_alpha < 255 && !(appearance.appearance_flags & RESET_ALPHA))
			eff_alpha = round((eff_alpha * parent_alpha) / 255)
		if(eff_alpha <= 0)
			return

	var/eff_plane = (appearance.plane == FLOAT_PLANE) ? parent_plane : appearance.plane
	var/true_plane = veilbreak_true_plane(eff_plane)
	var/is_emissive = (true_plane == EMISSIVE_PLANE)

	var/eff_color = skip_root_offset ? null : appearance.color
	var/list/color_steps = list()
	if(eff_color)
		color_steps += list(eff_color)
	if(!skip_root_offset && length(parentcolor) && !(appearance.appearance_flags & RESET_COLOR))
		color_steps += parentcolor

	var/is_em_blocker = FALSE
	var/em_strength = 1
	if(is_emissive)
		if(veilbreak_is_emissive_blocker(eff_color))
			is_em_blocker = TRUE
		else if(islist(eff_color) && length(eff_color) >= 19 && eff_color[17] == 0 && eff_color[18] == 0 && eff_color[19] > 0)
			return
		else
			em_strength = veilbreak_emissive_strength(eff_color)
			if(em_strength <= 0)
				return
	else if(veilbreak_is_ignored_plane(eff_plane))
		return

	if(!is_kt_root && inside_keep_together && escaped_pieces && ((appearance.appearance_flags & KEEP_APART) || is_emissive || true_plane != veilbreak_true_plane(parent_plane)))
		veilbreak_collect_appearance_pieces(
			appearance, base_x, base_y, sort_y, parent_plane, parent_layer,
			defdir, deficon, defstate, defblend, parentcolor,
			(appearance.appearance_flags & RESET_ALPHA) ? 255 : parent_alpha,
			parent_transform, render_targets, visited_targets, escaped_pieces, FALSE, null, FALSE, is_underlay, FALSE
		)
		return

	var/eff_layer = appearance.layer
	if(eff_layer < 0)
		if(eff_layer <= -1000)
			return
		var/norm = clamp(100 + eff_layer, 0, 100) / 100
		if(is_underlay)
			eff_layer = parent_layer - 0.001 + norm * 0.0009
		else
			eff_layer = parent_layer + 0.0001 + norm * 0.0009
	else if(eff_layer == FLOAT_LAYER)
		eff_layer = parent_layer

	var/eff_sort_y = sort_y
	if(veilbreak_is_flat_plane(true_plane))
		eff_sort_y = 0
		if(IS_TOPDOWN_PLANE(eff_plane) && eff_layer >= TOPDOWN_LAYER && eff_layer < BACKGROUND_LAYER)
			eff_layer -= TOPDOWN_LAYER

	var/dx = 0
	var/dy = 0
	var/matrix/eff_transform = null
	if(!skip_root_offset)
		dx = appearance.pixel_x + appearance.pixel_w
		dy = appearance.pixel_y + appearance.pixel_z
		if(parent_transform && !(appearance.appearance_flags & RESET_TRANSFORM) && (dx != 0 || dy != 0))
			var/rot_dx = round(parent_transform.a * dx + parent_transform.b * dy)
			var/rot_dy = round(parent_transform.d * dx + parent_transform.e * dy)
			dx = rot_dx
			dy = rot_dy

		var/matrix/app_tx = appearance.transform
		if(veilbreak_is_identity_matrix(app_tx))
			app_tx = null
		if(appearance.appearance_flags & RESET_TRANSFORM)
			eff_transform = app_tx
		else if(parent_transform && app_tx)
			eff_transform = matrix(parent_transform)
			eff_transform.Multiply(app_tx)
		else
			eff_transform = app_tx || parent_transform

	var/cur_x = base_x + dx
	var/cur_y = base_y + dy
	var/curdir = (!appearance.dir || appearance.dir == SOUTH) ? (defdir || SOUTH) : appearance.dir
	var/curblend = (appearance.blend_mode == BLEND_DEFAULT) ? (defblend || BLEND_DEFAULT) : appearance.blend_mode

	if(appearance.render_source)
		if(appearance.render_source in visited_targets)
			return
		var/target_ref = render_targets?[appearance.render_source]
		if(!target_ref)
			return
		var/list/next_visited = visited_targets ? visited_targets.Copy() : list()
		next_visited += appearance.render_source
		var/list/temp_pieces = list()
		if(isatom(target_ref))
			var/atom/TA = target_ref
			veilbreak_collect_appearance_pieces(
				TA, 49, 49, 0, TA.plane, TA.layer, TA.dir, TA.icon, TA.icon_state,
				BLEND_DEFAULT, list(), 255, null, render_targets, next_visited, temp_pieces, FALSE, null, FALSE, FALSE, TRUE
			)
		else
			var/image/TI = target_ref
			veilbreak_collect_appearance_pieces(
				image(TI), 49, 49, 0, parent_plane, eff_layer, defdir, deficon, defstate,
				BLEND_DEFAULT, list(), 255, null, render_targets, next_visited, temp_pieces, FALSE, null, FALSE, FALSE, TRUE
			)
		var/list/render_pieces = list()
		for(var/datum/veilbreak_render_piece/tp as anything in temp_pieces)
			if(tp.is_emissive_mask || tp.is_emissive_blocker)
				qdel(tp)
				continue
			render_pieces += tp
		if(!length(render_pieces))
			return
		render_pieces = veilbreak_sort_pieces(render_pieces)
		var/list/bounds = list(49, 128)
		veilbreak_choose_canvas_bounds(render_pieces, bounds)
		var/canvas_pivot = bounds[1]
		var/canvas_size = bounds[2]
		var/icon/rs_img = veilbreak_flatten_pieces_to_canvas(render_pieces, canvas_pivot, canvas_pivot, canvas_size, canvas_size)
		if(eff_alpha < 255)
			rs_img.Blend(rgb(255, 255, 255, eff_alpha), ICON_MULTIPLY)
		if(is_emissive)
			if(veilbreak_has_renderable_filters(appearance.filters))
				rs_img = veilbreak_apply_filters(rs_img, appearance.filters, render_targets, curdir, canvas_pivot, canvas_pivot)
			if(is_em_blocker)
				rs_img.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 0,0,0,0)
				if(islist(eff_color) && length(eff_color) >= 16 && eff_color[16] < 1)
					var/blk_alpha = clamp(round(eff_color[16] * 255), 0, 255)
					if(blk_alpha < 255)
						rs_img.Blend(rgb(255, 255, 255, blk_alpha), ICON_MULTIPLY)
			else
				rs_img.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 1,1,1,0)
				if(em_strength < 1)
					var/em_alpha = clamp(round(em_strength * 255), 0, 255)
					rs_img.Blend(rgb(255, 255, 255, em_alpha), ICON_MULTIPLY)
		else
			for(var/c_step in color_steps)
				veilbreak_apply_color(rs_img, c_step)
			if(veilbreak_has_renderable_filters(appearance.filters))
				rs_img = veilbreak_apply_filters(rs_img, appearance.filters, render_targets, curdir, canvas_pivot, canvas_pivot)
		var/list/pos = list(cur_x - (canvas_pivot - 1), cur_y - (canvas_pivot - 1))
		if(eff_transform)
			rs_img = veilbreak_apply_matrix(rs_img, eff_transform, pos)
		var/datum/veilbreak_render_piece/rs_piece = new()
		rs_piece.icon_obj = rs_img
		rs_piece.plane = is_emissive ? ABOVE_LIGHTING_PLANE : true_plane
		rs_piece.layer = eff_layer
		rs_piece.sort_y = eff_sort_y
		rs_piece.blend_mode = curblend
		rs_piece.x = pos[1]
		rs_piece.y = pos[2]
		rs_piece.unlit = (true_plane == ABOVE_LIGHTING_PLANE)
		rs_piece.is_emissive_mask = is_emissive && !is_em_blocker
		rs_piece.is_emissive_blocker = is_em_blocker
		out_pieces += rs_piece
		return

	var/curicon = null
	var/curstate = null
	if(is_kt_root)
		curicon = deficon
		curstate = defstate
	else if(appearance.icon)
		curicon = appearance.icon
		curstate = isnull(appearance.icon_state) ? "" : appearance.icon_state
	else if(appearance.icon_state)
		curicon = deficon
		curstate = appearance.icon_state

	var/child_deficon = curicon || deficon
	var/child_defstate = !isnull(curstate) ? curstate : defstate

	if(!is_kt_root && (appearance.appearance_flags & KEEP_TOGETHER))
		veilbreak_flatten_keep_together(
			appearance, cur_x, cur_y, sort_y, eff_plane, eff_layer, eff_sort_y,
			curdir, child_deficon, child_defstate, curblend, color_steps, eff_alpha, eff_transform,
			appearance.filters, render_targets, visited_targets, out_pieces
		)
		return

	for(var/u in appearance.underlays)
		var/image/U = u
		if(!U)
			continue
		veilbreak_collect_appearance_pieces(
			image(U), cur_x, cur_y, sort_y, eff_plane, eff_layer,
			curdir, child_deficon, child_defstate, curblend, color_steps, eff_alpha, eff_transform,
			render_targets, visited_targets, out_pieces, inside_keep_together, escaped_pieces, FALSE, TRUE, FALSE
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
					if(!skip_root_offset && veilbreak_has_renderable_filters(appearance.filters))
						base_img = veilbreak_apply_filters(base_img, appearance.filters, render_targets, curdir, 1, 1)
					if(is_em_blocker)
						base_img.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 0,0,0,0)
						if(islist(eff_color) && length(eff_color) >= 16 && eff_color[16] < 1)
							var/blk_alpha = clamp(round(eff_color[16] * 255), 0, 255)
							if(blk_alpha < 255)
								base_img.Blend(rgb(255, 255, 255, blk_alpha), ICON_MULTIPLY)
					else
						base_img.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 1,1,1,0)
						if(em_strength < 1)
							var/em_alpha = clamp(round(em_strength * 255), 0, 255)
							base_img.Blend(rgb(255, 255, 255, em_alpha), ICON_MULTIPLY)
				else
					for(var/c_step in color_steps)
						veilbreak_apply_color(base_img, c_step)
					if(!skip_root_offset && veilbreak_has_renderable_filters(appearance.filters))
						base_img = veilbreak_apply_filters(base_img, appearance.filters, render_targets, curdir, 1, 1)

				var/list/pos = list(cur_x, cur_y)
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
				piece.is_emissive_mask = is_emissive && !is_em_blocker
				piece.is_emissive_blocker = is_em_blocker
				out_pieces += piece

	for(var/o in appearance.overlays)
		var/image/O = o
		if(!O)
			continue
		veilbreak_collect_appearance_pieces(
			image(O), cur_x, cur_y, sort_y, eff_plane, eff_layer,
			curdir, child_deficon, child_defstate, curblend, color_steps, eff_alpha, eff_transform,
			render_targets, visited_targets, out_pieces, inside_keep_together, escaped_pieces, FALSE, FALSE, FALSE
		)
