// Atom/vis_contents traversal and multi-Z per-slice camera rendering pipeline.

/proc/veilbreak_collect_atom_pieces(
	atom/A,
	center_x,
	center_y,
	xcomp,
	ycomp,
	see_ghosts,
	list/render_targets,
	list/out_pieces,
	parent_bx = null,
	parent_by = null,
	atom/vis_parent = null,
	parent_sy = null
)
	if(!A || istype(A, /atom/movable/lighting_object) || istype(A, /obj/effect/abstract/light_middleman) || istype(A, /atom/movable/render_step))
		return
	if(istype(A, /obj/effect/abstract) && !A.render_target)
		return
	if(HAS_TRAIT(A, TRAIT_INVISIBLE_TO_CAMERA))
		if(!see_ghosts)
			return
	else if(A.invisibility && !(see_ghosts && isobserver(A)))
		return

	var/atom/movable/AM = ismovable(A) ? A : null
	var/bx = isnull(parent_bx) ? ((A.x - center_x) * ICON_SIZE_X + xcomp) : parent_bx
	var/by = isnull(parent_by) ? ((A.y - center_y) * ICON_SIZE_Y + ycomp) : parent_by
	if(isnull(parent_bx) && AM)
		bx += AM.step_x
		by += AM.step_y

	var/eff_plane = A.plane
	var/eff_layer = A.layer
	var/eff_dir = A.dir
	var/eff_icon = A.icon
	var/matrix/parent_tx = null
	var/parent_alpha = 255

	if(vis_parent)
		var/vflags = AM ? AM.vis_flags : NONE
		if((vflags & VIS_INHERIT_PLANE) || eff_plane == FLOAT_PLANE)
			eff_plane = vis_parent.plane
		if((vflags & VIS_INHERIT_LAYER) || eff_layer == FLOAT_LAYER)
			eff_layer = vis_parent.layer + 0.0001
		if(vflags & VIS_INHERIT_DIR)
			eff_dir = vis_parent.dir
		if((vflags & VIS_INHERIT_ICON) && !eff_icon)
			eff_icon = vis_parent.icon
		if(!(A.appearance_flags & RESET_TRANSFORM))
			var/matrix/vtx = vis_parent.transform
			if(vtx && (vtx.a != 1 || vtx.b != 0 || vtx.c != 0 || vtx.d != 0 || vtx.e != 1 || vtx.f != 0))
				parent_tx = vtx
		if(!(A.appearance_flags & RESET_ALPHA))
			parent_alpha = vis_parent.alpha

	if(veilbreak_is_ignored_plane(eff_plane))
		return

	var/sy = isnull(parent_sy) ? (((vis_parent ? vis_parent.y : A.y) * ICON_SIZE_Y) + (vis_parent ? (vis_parent.pixel_y + vis_parent.pixel_z) : (A.pixel_y + A.pixel_z))) : parent_sy

	var/skip_base = isopenspaceturf(A) && (A.icon_state == "pure_white" || A.icon_state == "invisible")
	if(!skip_base)
		veilbreak_collect_appearance_pieces(
			A, bx, by, sy, eff_plane, eff_layer, eff_dir, eff_icon, A.icon_state, A.blend_mode,
			list(), parent_alpha, parent_tx, render_targets, null, out_pieces
		)
	else
		for(var/u in A.underlays)
			if(u)
				veilbreak_collect_appearance_pieces(image(u), bx, by, sy, eff_plane, eff_layer, eff_dir, eff_icon, "", A.blend_mode, list(), parent_alpha, parent_tx, render_targets, null, out_pieces, FALSE, null, FALSE, TRUE, FALSE)
		for(var/o in A.overlays)
			if(o)
				veilbreak_collect_appearance_pieces(image(o), bx, by, sy, eff_plane, eff_layer, eff_dir, eff_icon, "", A.blend_mode, list(), parent_alpha, parent_tx, render_targets, null, out_pieces, FALSE, null, FALSE, FALSE, FALSE)

	var/list/vc = isturf(A) ? A:vis_contents : (AM ? AM.vis_contents : null)
	if(length(vc))
		var/child_bx = bx + A.pixel_x + A.pixel_w
		var/child_by = by + A.pixel_y + A.pixel_z
		for(var/atom/V as anything in vc)
			veilbreak_collect_atom_pieces(
				V, center_x, center_y, xcomp, ycomp, see_ghosts,
				render_targets, out_pieces, child_bx, child_by, A, sy
			)

/obj/item/camera/proc/veilbreak_camera_get_icon(list/turfs, turf/center, width, height)
	var/psize_x = width * ICON_SIZE_X
	var/psize_y = height * ICON_SIZE_Y
	var/pad = 128
	var/xcomp = FLOOR(psize_x / 2, 1) - 15 + pad
	var/ycomp = FLOOR(psize_y / 2, 1) - 15 + pad

	var/list/render_targets = list()
	var/list/turfs_by_z = list()
	var/list/z_order = list()
	for(var/turf/T as anything in turfs)
		var/z_key = "[T.z]"
		if(!turfs_by_z[z_key])
			turfs_by_z[z_key] = list()
			z_order += z_key
		turfs_by_z[z_key] += T
		veilbreak_index_render_targets(T, render_targets)
		for(var/atom/movable/content_atom as anything in T)
			veilbreak_index_render_targets(content_atom, render_targets)

	var/icon/res = icon('icons/blanks/96x96.dmi', "nothing")
	res.Scale(psize_x, psize_y)

	for(var/idx = z_order.len, idx >= 1, --idx)
		var/list/z_turfs = turfs_by_z[z_order[idx]]
		var/list/pieces = list()
		for(var/turf/T as anything in z_turfs)
			veilbreak_collect_atom_pieces(T, center.x, center.y, xcomp, ycomp, see_ghosts, render_targets, pieces)
			if(T.loc?.icon_state)
				veilbreak_collect_atom_pieces(
					T.loc, center.x, center.y, xcomp, ycomp, see_ghosts, render_targets, pieces,
					(T.x - center.x) * ICON_SIZE_X + xcomp,
					(T.y - center.y) * ICON_SIZE_Y + ycomp,
					null,
					T.y * ICON_SIZE_Y
				)
			for(var/atom/movable/content_atom as anything in T)
				veilbreak_collect_atom_pieces(content_atom, center.x, center.y, xcomp, ycomp, see_ghosts, render_targets, pieces)
			CHECK_TICK

		var/list/sorted = veilbreak_sort_pieces(pieces)
		var/icon/slice_canvas = icon('icons/blanks/96x96.dmi', "nothing")
		slice_canvas.Scale(psize_x + pad * 2, psize_y + pad * 2)
		var/list/unlit_pieces = list()
		var/list/emissive_pieces = list()
		var/has_emissive = FALSE

		for(var/datum/veilbreak_render_piece/p as anything in sorted)
			if(p.is_emissive_mask || p.is_emissive_blocker)
				emissive_pieces += p
				if(p.is_emissive_mask)
					has_emissive = TRUE
				continue
			if(p.unlit)
				unlit_pieces += p
				continue
			if(length(p.sub_pieces))
				for(var/datum/veilbreak_render_piece/sp as anything in p.sub_pieces)
					if(sp.icon_obj)
						slice_canvas.Blend(sp.icon_obj, blendMode2iconMode(sp.blend_mode), sp.x, sp.y)
				QDEL_LIST(p.sub_pieces)
			else if(p.icon_obj)
				slice_canvas.Blend(p.icon_obj, blendMode2iconMode(p.blend_mode), p.x, p.y)
			CHECK_TICK

		var/icon/emissive_unlit = null
		if(has_emissive)
			var/icon/em_mask = icon('icons/effects/alphacolors.dmi', "white")
			em_mask.Blend("#000000", ICON_MULTIPLY)
			em_mask.Scale(psize_x + pad * 2, psize_y + pad * 2)
			for(var/datum/veilbreak_render_piece/ep as anything in emissive_pieces)
				if(ep.icon_obj)
					em_mask.Blend(ep.icon_obj, ICON_OVERLAY, ep.x, ep.y)
			em_mask.MapColors(0,0,0,1, 0,0,0,0, 0,0,0,0, 0,0,0,0, 1,1,1,0)
			emissive_unlit = icon(slice_canvas)
			emissive_unlit.Blend(em_mask, ICON_MULTIPLY)

		veilbreak_shade_turf_slice(slice_canvas, z_turfs, center, xcomp, ycomp, idx - 1)

		if(emissive_unlit)
			slice_canvas.Blend(emissive_unlit, ICON_OVERLAY)

		for(var/datum/veilbreak_render_piece/up as anything in unlit_pieces)
			if(length(up.sub_pieces))
				for(var/datum/veilbreak_render_piece/sp as anything in up.sub_pieces)
					if(sp.icon_obj)
						slice_canvas.Blend(sp.icon_obj, blendMode2iconMode(sp.blend_mode), sp.x, sp.y)
				QDEL_LIST(up.sub_pieces)
			else if(up.icon_obj)
				slice_canvas.Blend(up.icon_obj, blendMode2iconMode(up.blend_mode), up.x, up.y)
		QDEL_LIST(sorted)

		slice_canvas.Crop(1 + pad, 1 + pad, psize_x + pad, psize_y + pad)
		res.Blend(slice_canvas, ICON_OVERLAY, 1, 1)

	if(print_monochrome)
		res.GrayScale()

	return res
