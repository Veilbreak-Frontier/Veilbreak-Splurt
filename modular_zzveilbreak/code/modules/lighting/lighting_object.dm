// Sets the alpha column across all four vertex rows in lighting_object's color matrix so getFlatIcon() preserves photo alpha under ICON_MULTIPLY.
// Without this, three of the four corner masks have zero alpha and camera_get_icon() blacks out the entire photo.

/atom/movable/lighting_object/update()
	. = ..()
	if(islist(color))
		var/list/old_color = color
		if(length(old_color) == 20)
			var/list/new_color = old_color.Copy()
			new_color[17] = 1
			new_color[18] = 1
			new_color[19] = 1
			new_color[20] = 1
			color = new_color
