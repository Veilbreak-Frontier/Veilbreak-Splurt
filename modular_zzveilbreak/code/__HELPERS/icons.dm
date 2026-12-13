// Fixes black camera photos caused by LIGHTING_ICON's 4x5 vertex color matrix having zero alpha on three corners, which zeroes out photo alpha under ICON_MULTIPLY.
// Replaces lighting_object flattening in getFlatIcon() with an opaque RGB-tinted tile averaged from the four corner lighting values.

/proc/getFlatIcon(image/appearance, defdir, deficon, defstate, defblend, start = TRUE, no_anim = FALSE, parentcolor)
	if(start && appearance?.icon == LIGHTING_ICON)
		var/icon/light_tile = icon('icons/effects/alphacolors.dmi', "white")
		if(appearance.icon_state == "lighting_dark")
			light_tile.Blend("#000000", ICON_MULTIPLY)
			return light_tile
		if(islist(appearance.color) && length(appearance.color) >= 16)
			var/list/c = appearance.color
			var/avg_r = clamp(round(((c[1] + c[5] + c[9] + c[13]) / 4) * 255), 0, 255)
			var/avg_g = clamp(round(((c[2] + c[6] + c[10] + c[14]) / 4) * 255), 0, 255)
			var/avg_b = clamp(round(((c[3] + c[7] + c[11] + c[15]) / 4) * 255), 0, 255)
			light_tile.Blend(rgb(avg_r, avg_g, avg_b), ICON_MULTIPLY)
			return light_tile
	return ..()
