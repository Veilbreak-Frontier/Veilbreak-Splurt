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
	atom/vis_parent = null
)
	if(!A || istype(A, /atom/movable/lighting_object) || istype(A, /obj/effect/abstract/light_middleman) || istype(A, /atom/movable/render_step))
		return
	if(istype(A, /obj/effect/abstract) && !A.render_target)
		return
	if(A.invisibility && !(see_ghosts && (isobserver(A) || HAS_TRAIT(A, TRAIT_INVISIBLE_TO_CAMERA))))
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
			parent_tx = vis_parent.transform
		parent_alpha = vis_parent.alpha

	if(veilbreak_is_ignored_plane(eff_plane))
		return

	var/sy = ((vis_parent ? vis_parent.y : A.y) * ICON_SIZE_Y) + (vis_parent ? (vis_parent.pixel_y + vis_parent.pixel_z) : (A.pixel_y + A.pixel_z))

	var/atom_color = istype(A, /obj/machinery/light) ? A.light_color : null
	if(ishuman(A) && A:dna?.species?.id == "holosynth")
		var/mob/living/carbon/human/holo_human = A
		var/color_hex = holo_human?.dna?.features?["holo_color"]
		var/hr = 125
		var/hg = 180
		var/hb = 225
		if(length(color_hex) >= 7)
			hr = hex2num(copytext(color_hex, 2, 4))
			hg = hex2num(copytext(color_hex, 4, 6))
			hb = hex2num(copytext(color_hex, 6, 8))
		atom_color = rgb(hr, hg, hb)
		parent_alpha = round(parent_alpha * 0.6)

	var/skip_base = isopenspaceturf(A) && A.icon_state == "pure_white"
	if(!skip_base)
		veilbreak_collect_appearance_pieces(
			A, bx, by, sy, eff_plane, eff_layer, eff_dir, eff_icon, A.icon_state, A.blend_mode,
			atom_color, parent_alpha, parent_tx, render_targets, null, out_pieces
		)
	else
		for(var/u in A.underlays)
			if(u)
				veilbreak_collect_appearance_pieces(image(u), bx, by, sy, eff_plane, eff_layer - 0.0001, eff_dir, eff_icon, "", A.blend_mode, null, parent_alpha, parent_tx, render_targets, null, out_pieces)
		for(var/o in A.overlays)
			if(o)
				veilbreak_collect_appearance_pieces(image(o), bx, by, sy, eff_plane, eff_layer + 0.0001, eff_dir, eff_icon, "", A.blend_mode, null, parent_alpha, parent_tx, render_targets, null, out_pieces)

	var/list/vc = isturf(A) ? A:vis_contents : (AM ? AM.vis_contents : null)
	if(length(vc))
		var/child_bx = bx + A.pixel_x + A.pixel_w
		var/child_by = by + A.pixel_y + A.pixel_z
		for(var/atom/V as anything in vc)
			veilbreak_collect_atom_pieces(
				V, center_x, center_y, xcomp, ycomp, see_ghosts,
				render_targets, out_pieces, child_bx, child_by, A
			)

/obj/item/camera/proc/veilbreak_camera_get_icon(list/turfs, turf/center, datum/turf_reservation/clone_area, list/dbg_out = null)
	var/psize_x = clone_area.width * ICON_SIZE_X
	var/psize_y = clone_area.height * ICON_SIZE_Y
	var/xcomp = FLOOR(psize_x / 2, 1) - 15
	var/ycomp = FLOOR(psize_y / 2, 1) - 15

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
				veilbreak_collect_atom_pieces(T.loc, center.x, center.y, xcomp, ycomp, see_ghosts, render_targets, pieces)
			for(var/atom/movable/content_atom as anything in T)
				veilbreak_collect_atom_pieces(content_atom, center.x, center.y, xcomp, ycomp, see_ghosts, render_targets, pieces, null, null, null, dbg_out)
			CHECK_TICK

		var/list/sorted = veilbreak_sort_pieces(pieces)
		var/icon/slice_canvas = icon('icons/blanks/96x96.dmi', "nothing")
		slice_canvas.Scale(psize_x, psize_y)
		var/list/unlit_pieces = list()
		var/list/emissive_pieces = list()

		for(var/datum/veilbreak_render_piece/p as anything in sorted)
			if(p.is_emissive_mask)
				emissive_pieces += p
				continue
			if(p.unlit)
				unlit_pieces += p
				continue
			slice_canvas.Blend(p.icon_obj, blendMode2iconMode(p.blend_mode), p.x, p.y)
			CHECK_TICK

		var/icon/emissive_unlit = null
		if(length(emissive_pieces))
			var/icon/em_mask = icon('icons/blanks/96x96.dmi', "nothing")
			em_mask.Scale(psize_x, psize_y)
			for(var/datum/veilbreak_render_piece/ep as anything in emissive_pieces)
				em_mask.Blend(ep.icon_obj, ICON_OVERLAY, ep.x, ep.y)
			emissive_unlit = icon(slice_canvas)
			emissive_unlit.Blend(em_mask, ICON_MULTIPLY)

		if(dbg_out)
			dbg_out += "\[SLICE z=[z_order[idx]]\] pieces=[length(sorted)] em_masks=[length(emissive_pieces)] unlit=[length(unlit_pieces)] rtargets=[length(render_targets)]"
			for(var/datum/veilbreak_render_piece/dp as anything in sorted)
				dbg_out += "  PIECE p=[dp.plane] l=[dp.layer] sy=[dp.sort_y] xy=([dp.x],[dp.y]) bm=[dp.blend_mode] unlit=[dp.unlit] em=[dp.is_emissive_mask]"
		veilbreak_shade_turf_slice(slice_canvas, z_turfs, center, xcomp, ycomp, idx - 1, dbg_out)

		if(emissive_unlit)
			slice_canvas.Blend(emissive_unlit, ICON_OVERLAY)

		for(var/datum/veilbreak_render_piece/up as anything in unlit_pieces)
			slice_canvas.Blend(up.icon_obj, blendMode2iconMode(up.blend_mode), up.x, up.y)
		QDEL_LIST(sorted)

		res.Blend(slice_canvas, ICON_OVERLAY, 1, 1)

	if(print_monochrome)
		res.GrayScale()

	return res
