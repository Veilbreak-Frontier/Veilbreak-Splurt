// Plane normalization, matrix transforms, render_target indexing, and turf lighting helpers.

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
	return TRUE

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
	offset_out[1] += decompose.shift_x
	offset_out[2] += decompose.shift_y
	return img

/proc/veilbreak_index_render_targets(atom/root, list/targets_out, depth = 0)
	if(!root || depth > 5)
		return
	if(root.render_target)
		targets_out[root.render_target] = root
	for(var/image/ov as anything in root.overlays)
		if(ov?.render_target)
			targets_out[ov.render_target] = ov
	for(var/image/un as anything in root.underlays)
		if(un?.render_target)
			targets_out[un.render_target] = un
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
			if(p2.layer > p.layer)
				continue
			if(p2.layer < p.layer)
				break
			if(p2.sort_y <= p.sort_y)
				continue
			break
		sorted.Insert(j + 1, p)
		CHECK_TICK
	return sorted

/proc/veilbreak_shade_turf_slice(icon/slice_canvas, list/z_turfs, turf/center, xcomp, ycomp, z_depth = 0, list/dbg_out = null)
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
			if(!light || light.lum_power <= 0)
				continue
			var/atom/holder = light.current_holder
			var/dist = holder ? get_dist(T, holder) : 0
			var/falloff = clamp(1 - (dist / max(1, light.lumcount_range + 0.5)), 0.15, 1)
			var/strength = light.lum_power * falloff * 0.45
			var/lcolor = holder?.light_color || "#ffffff"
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
		var/icon/shade_icon = icon(LIGHTING_ICON, "")
		shade_icon.MapColors(
			sw_r, sw_g, sw_b, 0,
			se_r, se_g, se_b, 0,
			nw_r, nw_g, nw_b, 0,
			ne_r, ne_g, ne_b, 0,
			0, 0, 0, 1
		)
		var/icon/opaque_alpha = icon('icons/effects/alphacolors.dmi', "black")
		shade_icon.Blend(opaque_alpha, ICON_OR)
		// Force alpha=255 on all 32x32 pixels since LIGHTING_ICON stores NE corner weight in its alpha channel
		if(dbg_out)
			dbg_out += "\[TURF ([T.x],[T.y])\] [T.type] op=[T.opacity] init=[T.lighting_corners_initialised] SW=([round(sw_r,0.01)],[round(sw_g,0.01)],[round(sw_b,0.01)]) SE=([round(se_r,0.01)],[round(se_g,0.01)],[round(se_b,0.01)]) NW=([round(nw_r,0.01)],[round(nw_g,0.01)],[round(nw_b,0.01)]) NE=([round(ne_r,0.01)],[round(ne_g,0.01)],[round(ne_b,0.01)]) dyn=([round(dyn_r,0.01)],[round(dyn_g,0.01)],[round(dyn_b,0.01)])"
		slice_canvas.Blend(shade_icon, ICON_MULTIPLY, xo, yo)
