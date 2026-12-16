// Plane normalization, matrix transforms, filter application, render_target indexing, and turf lighting helpers.

/datum/veilbreak_render_piece
	var/icon/icon_obj
	var/plane = GAME_PLANE
	var/layer = OBJ_LAYER
	var/sort_y = 0
	var/blend_mode = BLEND_DEFAULT
	var/x = 1
	var/y = 1
	var/unlit = FALSE
	var/is_emissive_mask = FALSE
	var/is_emissive_blocker = FALSE
	var/list/sub_pieces

/proc/veilbreak_true_plane(plane_val)
	if(plane_val == FLOAT_PLANE)
		return FLOAT_PLANE
	var/true_plane = PLANE_TO_TRUE(plane_val)
	if(!isnull(true_plane))
		return true_plane
	var/normalized = plane_val
	while(normalized < LOWEST_EVER_PLANE)
		normalized += PLANE_RANGE
	while(normalized > HIGHEST_EVER_PLANE)
		normalized -= PLANE_RANGE
	return normalized

/proc/veilbreak_is_ignored_plane(plane_val)
	var/true_plane = veilbreak_true_plane(plane_val)
	switch(true_plane)
		if(
			FIELD_OF_VISION_BLOCKER_PLANE,
			CLICKCATCHER_PLANE,
			WEATHER_MASK_PLANE,
			DISPLACEMENT_PLANE,
			LIGHTING_PLANE,
			O_LIGHTING_VISUAL_PLANE,
			RENDER_PLANE_TURF_LIGHTING,
			RENDER_PLANE_EMISSIVE,
			RENDER_PLANE_EMISSIVE_BLOOM_MASK,
			RENDER_PLANE_EMISSIVE_BLOOM,
			RENDER_PLANE_SPECULAR_MASK,
			RENDER_PLANE_O_LIGHTING,
			RENDER_PLANE_LIGHTING,
			RENDER_PLANE_LIGHT_MASK,
			RENDER_PLANE_SPECULAR,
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

/proc/veilbreak_is_flat_plane(true_plane)
	switch(true_plane)
		if(
			PLANE_SPACE_PARALLAX,
			PLANE_SPACE,
			RENDER_PLANE_TRANSPARENT,
			TRANSPARENT_FLOOR_PLANE,
			FLOOR_PLANE,
			WALL_PLANE
		)
			return TRUE
	return FALSE

/proc/veilbreak_is_light_overlay_icon(icon_ref)
	if(!icon_ref)
		return FALSE
	var/icon_path = "[icon_ref]"
	return findtext(icon_path, "icons/effects/light_overlays/") || findtext(icon_path, "light_cone.dmi")

/proc/veilbreak_is_emissive_blocker(color_val)
	if(istext(color_val))
		var/lc = lowertext(color_val)
		return (lc == "#000000" || lc == "#000" || lc == "#000000ff" || lc == "#00000000")
	if(!islist(color_val) || length(color_val) < 16)
		return FALSE
	if(color_val[1] != 0 || color_val[6] != 0 || color_val[11] != 0)
		return FALSE
	if(length(color_val) >= 18 && (color_val[17] != 0 || color_val[18] != 0))
		return FALSE
	if(length(color_val) >= 19 && color_val[19] != 0)
		return FALSE
	return TRUE

/proc/veilbreak_emissive_strength(color_val)
	if(islist(color_val) && length(color_val) >= 18)
		return clamp(max(color_val[17], color_val[18]), 0, 1)
	if(istext(color_val))
		return veilbreak_is_emissive_blocker(color_val) ? 0 : 1
	return 1

/proc/veilbreak_apply_color(icon/img, color_val)
	if(!img || !color_val)
		return
	if(islist(color_val))
		if(length(color_val) >= 20 && (color_val[17] || color_val[18] || color_val[19] || color_val[20]))
			var/icon/mask = icon(img)
			mask.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,255, 1,1,1,0)
			img.MapColors(arglist(color_val))
			img.Blend(mask, ICON_MULTIPLY)
		else
			img.MapColors(arglist(color_val))
	else
		img.Blend(color_val, ICON_MULTIPLY)

/proc/veilbreak_has_renderable_filters(list/filter_list)
	if(!filter_list)
		return FALSE
	var/list/items = islist(filter_list) ? filter_list : list(filter_list)
	for(var/f in items)
		if(!f)
			continue
		var/type = f:type
		if(type == "color" || type == "alpha" || type == "layer" || type == "outline")
			return TRUE
	return FALSE

/proc/veilbreak_resolve_filter_icon(filter_icon, render_source_key, list/render_targets, defdir, list/visited_targets = null)
	if(isicon(filter_icon))
		return icon(filter_icon, "", SOUTH, 1)
	if(istext(filter_icon) && fexists(filter_icon))
		return icon(icon(filter_icon, "", SOUTH), "", SOUTH, 1)
	if(render_source_key && render_targets?[render_source_key] && !(render_source_key in visited_targets))
		var/target = render_targets[render_source_key]
		if(!target)
			return null
		var/icon_ref = target:icon
		if(!icon_ref || !(isicon(icon_ref) || (istext(icon_ref) && fexists(icon_ref))))
			return null
		var/state = target:icon_state
		if(!icon_exists(icon_ref, state))
			if(icon_exists(icon_ref, ""))
				state = ""
			else
				return null
		var/dir = (!target:dir || target:dir == SOUTH) ? (defdir || SOUTH) : target:dir
		if(dir != SOUTH && !length(icon_states(icon(icon_ref, state, NORTH))))
			dir = SOUTH
		var/icon/result = icon(icon(icon_ref, state, dir), "", SOUTH, 1)
		if(result)
			if(target:alpha < 255)
				result.Blend(rgb(255, 255, 255, target:alpha), ICON_MULTIPLY)
			if(target:color)
				veilbreak_apply_color(result, target:color)
		return result
	return null

/proc/veilbreak_apply_filters(icon/img, list/filter_list, list/render_targets, defdir, pivot_x = 1, pivot_y = 1)
	if(!img || !filter_list)
		return img
	var/list/items = islist(filter_list) ? filter_list : list(filter_list)
	for(var/f in items)
		if(!f)
			continue
		var/type = f:type
		switch(type)
			if("color")
				veilbreak_apply_color(img, f:color)
			if("alpha")
				var/icon/mask = veilbreak_resolve_filter_icon(f:icon, f:render_source, render_targets, defdir)
				if(!mask)
					continue
				mask.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 1,1,1,0)
				var/icon/temp = icon('icons/blanks/96x96.dmi', "nothing")
				temp.Scale(img.Width(), img.Height())
				var/x = pivot_x + round(f:x || 0)
				var/y = pivot_y + round(f:y || 0)
				temp.Blend(mask, ICON_OVERLAY, x, y)
				if(f:flags & MASK_INVERSE)
					temp.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,-1, 1,1,1,1)
				img.Blend(temp, ICON_MULTIPLY)
			if("layer")
				var/icon/overlay = veilbreak_resolve_filter_icon(f:icon, f:render_source, render_targets, defdir)
				if(!overlay)
					continue
				if(f:color)
					veilbreak_apply_color(overlay, f:color)
				var/x = pivot_x + round(f:x || 0)
				var/y = pivot_y + round(f:y || 0)
				var/mode = f:blend_mode || BLEND_OVERLAY
				if(mode == BLEND_INSET_OVERLAY)
					var/icon/mask = icon(img)
					mask.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 1,1,1,0)
					var/icon/temp = icon('icons/blanks/96x96.dmi', "nothing")
					temp.Scale(img.Width(), img.Height())
					temp.Blend(overlay, ICON_OVERLAY, x, y)
					temp.Blend(mask, ICON_MULTIPLY)
					img.Blend(temp, ICON_OVERLAY)
				else
					img.Blend(overlay, blendMode2iconMode(mode), x, y)
			if("outline")
				var/size = clamp(round(f:size || 1), 1, 2)
				var/color = f:color || "#ffffff"
				var/icon/mask = icon(img)
				mask.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,255, 1,1,1,0)
				var/icon/temp = icon('icons/blanks/96x96.dmi', "nothing")
				temp.Scale(img.Width(), img.Height())
				temp.Blend(mask, ICON_OR, 1 + size, 1)
				temp.Blend(mask, ICON_OR, 1 - size, 1)
				temp.Blend(mask, ICON_OR, 1, 1 + size)
				temp.Blend(mask, ICON_OR, 1, 1 - size)
				if(size >= 2)
					temp.Blend(mask, ICON_OR, 2, 2)
					temp.Blend(mask, ICON_OR, 0, 2)
					temp.Blend(mask, ICON_OR, 2, 0)
					temp.Blend(mask, ICON_OR, 0, 0)
				veilbreak_apply_color(temp, color)
				img.Blend(temp, ICON_UNDERLAY)
	return img

/proc/veilbreak_is_identity_matrix(matrix/M)
	return !M || (abs(M.a - 1) < 0.001 && abs(M.b) < 0.001 && abs(M.c) < 0.001 && abs(M.d) < 0.001 && abs(M.e - 1) < 0.001 && abs(M.f) < 0.001)

/proc/veilbreak_scale_nearest(icon/img, w, h)
	var/old_w = img.Width()
	var/old_h = img.Height()
	if(w == old_w && h == old_h)
		return icon(img)
	var/icon/out = icon('icons/blanks/96x96.dmi', "nothing")
	out.Scale(w, h)
	var/sx = old_w / w
	var/sy = old_h / h
	for(var/y in 1 to h)
		var/oy = clamp(round((y - 0.5) * sy + 0.5), 1, old_h)
		var/color = null
		var/start = 1
		for(var/x in 1 to w)
			var/ox = clamp(round((x - 0.5) * sx + 0.5), 1, old_w)
			var/px = img.GetPixel(ox, oy)
			if(px != color)
				if(color)
					out.DrawBox(color, start, y, x - 1, y)
				color = px
				start = x
		if(color)
			out.DrawBox(color, start, y, w, y)
	return out

/proc/veilbreak_scale_subpiece_on_grid(icon/img, src_x, src_y, canvas_size, scale_x, scale_y, list/pos_out)
	if(!img)
		return null
	var/old_w = img.Width()
	var/old_h = img.Height()
	var/new_w = max(1, round(canvas_size * abs(scale_x)))
	var/new_h = max(1, round(canvas_size * abs(scale_y)))
	var/sx = canvas_size / new_w
	var/sy = canvas_size / new_h
	var/src_x2 = src_x + old_w - 1
	var/src_y2 = src_y + old_h - 1

	var/list/x_map = list()
	var/x1 = 0
	for(var/x in 1 to new_w)
		var/ox = clamp(round((x - 0.5) * sx + 0.5), 1, canvas_size)
		if(scale_x < 0)
			ox = canvas_size + 1 - ox
		if(ox >= src_x && ox <= src_x2)
			if(!x1)
				x1 = x
			x_map += (ox - src_x + 1)

	var/list/y_map = list()
	var/y1 = 0
	for(var/y in 1 to new_h)
		var/oy = clamp(round((y - 0.5) * sy + 0.5), 1, canvas_size)
		if(scale_y < 0)
			oy = canvas_size + 1 - oy
		if(oy >= src_y && oy <= src_y2)
			if(!y1)
				y1 = y
			y_map += (oy - src_y + 1)

	var/w = length(x_map)
	var/h = length(y_map)
	if(!w || !h)
		return null

	var/icon/out = icon('icons/blanks/96x96.dmi', "nothing")
	out.Scale(w, h)
	for(var/y in 1 to h)
		var/oy = y_map[y]
		var/color = null
		var/start = 1
		for(var/x in 1 to w)
			var/ox = x_map[x]
			var/px = img.GetPixel(ox, oy)
			if(px != color)
				if(color)
					out.DrawBox(color, start, y, x - 1, y)
				color = px
				start = x
		if(color)
			out.DrawBox(color, start, y, w, y)

	pos_out[1] += x1 - 1
	pos_out[2] += y1 - 1
	return out

/proc/veilbreak_apply_matrix(icon/img, matrix/M, list/offset_out)
	if(!img || veilbreak_is_identity_matrix(M))
		return img
	var/datum/decompose_matrix/decompose = M.decompose()
	if(abs(decompose.scale_x - 1) > 0.001 || abs(decompose.scale_y - 1) > 0.001)
		var/pre_w = img.Width()
		var/pre_h = img.Height()
		img = veilbreak_scale_nearest(img, max(1, round(pre_w * abs(decompose.scale_x))), max(1, round(pre_h * abs(decompose.scale_y))))
		if(decompose.scale_x < 0)
			img.Flip(EAST)
		if(decompose.scale_y < 0)
			img.Flip(NORTH)
		offset_out[1] -= FLOOR((img.Width() - pre_w) / 2, 1)
		offset_out[2] -= FLOOR((img.Height() - pre_h) / 2, 1)
	if(abs(decompose.rotation) > 0.1)
		var/sq = max(img.Width(), img.Height(), 64)
		if((sq - img.Width()) % 2)
			sq++
		var/pad_x = FLOOR((sq - img.Width()) / 2, 1)
		var/pad_y = FLOOR((sq - img.Height()) / 2, 1)
		var/icon/rot_canvas = icon('icons/blanks/96x96.dmi', "nothing")
		rot_canvas.Scale(sq, sq)
		rot_canvas.Blend(img, ICON_OVERLAY, 1 + pad_x, 1 + pad_y)
		rot_canvas.Turn(decompose.rotation)
		offset_out[1] -= pad_x
		offset_out[2] -= pad_y
		img = rot_canvas
	offset_out[1] = round(offset_out[1] + decompose.shift_x)
	offset_out[2] = round(offset_out[2] + decompose.shift_y)
	return img

/proc/veilbreak_index_render_targets(atom/root, list/targets_out, depth = 0)
	if(!root || depth > 5)
		return
	if(root:render_target)
		targets_out[root:render_target] = root
	for(var/image/ov as anything in root:overlays)
		if(!ov)
			continue
		if(ov.render_target)
			targets_out[ov.render_target] = ov
		if(length(ov.overlays) || length(ov.underlays))
			veilbreak_index_render_targets(ov, targets_out, depth + 1)
	for(var/image/un as anything in root:underlays)
		if(!un)
			continue
		if(un.render_target)
			targets_out[un.render_target] = un
		if(length(un.overlays) || length(un.underlays))
			veilbreak_index_render_targets(un, targets_out, depth + 1)
	if(isatom(root))
		var/list/vc = isturf(root) ? root:vis_contents : (ismovable(root) ? root:vis_contents : null)
		for(var/atom/V as anything in vc)
			veilbreak_index_render_targets(V, targets_out, depth + 1)

/proc/veilbreak_sort_pieces(list/pieces)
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
			if(p.sort_y > 0 && p2.sort_y > 0)
				var/t1 = FLOOR(p.sort_y / ICON_SIZE_Y, 1)
				var/t2 = FLOOR(p2.sort_y / ICON_SIZE_Y, 1)
				if(t2 < t1)
					continue
				if(t2 > t1)
					break
			if(p2.layer > p.layer)
				continue
			if(p2.layer < p.layer)
				break
			if(p2.sort_y < p.sort_y)
				continue
			break
		sorted.Insert(j + 1, p)
		CHECK_TICK
	return sorted

/proc/veilbreak_shade_turf_slice(icon/slice_canvas, list/z_turfs, turf/center, xcomp, ycomp, z_depth = 0)
	var/depth_mult = (0.9 ** z_depth)
	for(var/turf/T as anything in z_turfs)
		var/xo = (T.x - center.x) * ICON_SIZE_X + xcomp
		var/yo = (T.y - center.y) * ICON_SIZE_Y + ycomp
		if(!T.lighting_object)
			if(depth_mult < 0.99)
				var/d_val = clamp(round(depth_mult * 255), 11, 255)
				var/icon/depth_icon = icon('icons/effects/alphacolors.dmi', "white")
				depth_icon.Blend(rgb(d_val, d_val, d_val), ICON_MULTIPLY)
				slice_canvas.Blend(depth_icon, ICON_MULTIPLY, xo, yo)
			continue

		// Compute dynamic overlay_lighting contribution at this tile
		var/dyn_r = 0
		var/dyn_g = 0
		var/dyn_b = 0
		for(var/datum/component/overlay_lighting/light as anything in T.collect_dynamic_lightsources())
			if(!light || light.lum_power <= 0 || !light.currently_displaying)
				continue
			var/atom/holder = light.current_holder
			var/dist = holder ? get_dist(T, holder) : 0
			var/falloff = clamp(1 - (dist / max(1, light.lumcount_range + 0.5)), 0.15, 1)
			var/strength = light.lum_power * falloff * 0.45
			var/atom/source = light.parent
			var/lcolor = (istext(light.visible_mask?.color) ? light.visible_mask.color : null) || source?.light_color || holder?.light_color || "#ffffff"
			var/list/rgb_vals = rgb2num(lcolor)
			if(length(rgb_vals) >= 3)
				dyn_r += (rgb_vals[1] / 255) * strength
				dyn_g += (rgb_vals[2] / 255) * strength
				dyn_b += (rgb_vals[3] / 255) * strength

		var/datum/lighting_corner/sw = T.lighting_corner_SW
		var/datum/lighting_corner/se = T.lighting_corner_SE
		var/datum/lighting_corner/nw = T.lighting_corner_NW
		var/datum/lighting_corner/ne = T.lighting_corner_NE
		var/uninit = (!sw && !se && !nw && !ne)

		var/sw_r = clamp((uninit ? 1 : (sw ? sw.cache_r : 0.045)) + dyn_r, 0.045, 1) * depth_mult
		var/sw_g = clamp((uninit ? 1 : (sw ? sw.cache_g : 0.045)) + dyn_g, 0.045, 1) * depth_mult
		var/sw_b = clamp((uninit ? 1 : (sw ? sw.cache_b : 0.06)) + dyn_b, 0.06, 1) * depth_mult

		var/se_r = clamp((uninit ? 1 : (se ? se.cache_r : 0.045)) + dyn_r, 0.045, 1) * depth_mult
		var/se_g = clamp((uninit ? 1 : (se ? se.cache_g : 0.045)) + dyn_g, 0.045, 1) * depth_mult
		var/se_b = clamp((uninit ? 1 : (se ? se.cache_b : 0.06)) + dyn_b, 0.06, 1) * depth_mult

		var/nw_r = clamp((uninit ? 1 : (nw ? nw.cache_r : 0.045)) + dyn_r, 0.045, 1) * depth_mult
		var/nw_g = clamp((uninit ? 1 : (nw ? nw.cache_g : 0.045)) + dyn_g, 0.045, 1) * depth_mult
		var/nw_b = clamp((uninit ? 1 : (nw ? nw.cache_b : 0.06)) + dyn_b, 0.06, 1) * depth_mult

		var/ne_r = clamp((uninit ? 1 : (ne ? ne.cache_r : 0.045)) + dyn_r, 0.045, 1) * depth_mult
		var/ne_g = clamp((uninit ? 1 : (ne ? ne.cache_g : 0.045)) + dyn_g, 0.045, 1) * depth_mult
		var/ne_b = clamp((uninit ? 1 : (ne ? ne.cache_b : 0.06)) + dyn_b, 0.06, 1) * depth_mult

		// Exact 4-corner bilinear gradient matching /atom/movable/lighting_object/update()
		var/icon/shade_icon = icon(LIGHTING_ICON, "", SOUTH, 1)
		shade_icon.MapColors(
			sw_r, sw_g, sw_b, 0,
			se_r, se_g, se_b, 0,
			nw_r, nw_g, nw_b, 0,
			ne_r, ne_g, ne_b, 0,
			0, 0, 0, 1
		)
		slice_canvas.Blend(shade_icon, ICON_MULTIPLY, xo, yo)
