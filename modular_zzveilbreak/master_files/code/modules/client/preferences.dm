/atom/movable/screen/map_view/char_preview/update_body()
	..()

	var/static/list/height_label_to_num = list(
		"Shortest" = HUMAN_HEIGHT_SHORTEST,
		"Short" = HUMAN_HEIGHT_SHORT,
		"Average" = HUMAN_HEIGHT_MEDIUM,
		"Tall" = HUMAN_HEIGHT_TALL,
		"Taller" = HUMAN_HEIGHT_TALLER,
		"Tallest" = HUMAN_HEIGHT_TALLEST,
	)
	var/raw_height = preferences.read_preference(/datum/preference/choiced/mob_height)
	var/chosen_height = isnum(raw_height) ? raw_height : height_label_to_num[raw_height]

	if(isnull(chosen_height))
		chosen_height = HUMAN_HEIGHT_MEDIUM

	var/list/current_overlays = overlays.Copy()
	if(length(current_overlays))
		cut_overlays()
		for(var/character_overlay as anything in current_overlays)
			var/mutable_appearance/render_layer = new(character_overlay)

			if(chosen_height != HUMAN_HEIGHT_MEDIUM)
				if(hascall(body, "apply_height_filter"))
					body:apply_height_filter(render_layer)
					if(length(render_layer.overlays))
						var/list/new_overlays = list()
						for(var/sub_overlay as anything in render_layer.overlays)
							if(isnull(sub_overlay))
								continue
							var/mutable_appearance/sub_layer = new(sub_overlay)
							body:apply_height_filter(sub_layer)
							new_overlays += sub_layer
						render_layer.overlays = new_overlays
					if(length(render_layer.underlays))
						var/list/new_underlays = list()
						for(var/sub_underlay as anything in render_layer.underlays)
							if(isnull(sub_underlay))
								continue
							var/mutable_appearance/sub_layer = new(sub_underlay)
							body:apply_height_filter(sub_layer)
							new_underlays += sub_layer
						render_layer.underlays = new_underlays

			add_overlay(render_layer)
