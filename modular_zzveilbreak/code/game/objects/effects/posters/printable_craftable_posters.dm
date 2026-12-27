// Modular printable & craftable posters:
// 1) Registers ALL posters (standard, motivational, demotivational, fluff, Splurt, Skyrat, and
//    contraband) into SSlibrary.printable_posters so any Library Management Computer can print all of them.
// 2) Builds a batched 96x96 spritesheet (/datum/asset/spritesheet_batched/posters) of every poster.
// 3) Adds a craftable Blank Poster Roll (/obj/item/poster/blank) made from 4 sheets of paper that
//    opens the visual PosterDesigner gallery TGUI so players can preview and click the poster they want.

/proc/get_poster_category_tag(obj/structure/sign/poster/poster_type)
	if(ispath(poster_type, /obj/structure/sign/poster/contraband))
		return "Contraband"
	if(ispath(poster_type, /obj/structure/sign/poster/traitor))
		return "Syndicate"
	if(ispath(poster_type, /obj/structure/sign/poster/official))
		return "Official"
	return "Custom"

/datum/asset/spritesheet_batched/posters
	name = "posters"

/datum/asset/spritesheet_batched/posters/create_spritesheets()
	var/datum/icon_transformer/transform = new()
	transform.scale(96, 96)

	var/list/seen_keys = list()
	var/list/all_poster_types = subtypesof(/obj/structure/sign/poster) + list(/obj/structure/sign/poster/greenscreen)
	for(var/obj/structure/sign/poster/poster_type as anything in all_poster_types)
		var/target_icon = initial(poster_type.icon)
		var/target_state = initial(poster_type.icon_state)
		if(!target_icon || !target_state)
			continue
		var/sprite_key = sanitize_css_class_name("[target_icon]-[target_state]")
		if(seen_keys[sprite_key])
			continue
		seen_keys[sprite_key] = TRUE
		if(!(target_state in icon_states(target_icon)))
			continue
		insert_icon(sprite_key, uni_icon(target_icon, target_state, transform = transform))

/datum/controller/subsystem/library/prepare_official_posters()
	. = ..()
	for(var/obj/structure/sign/poster/poster_type as anything in subtypesof(/obj/structure/sign/poster))
		if(initial(poster_type.never_random) || initial(poster_type.ruined))
			continue
		if(initial(poster_type.pixel_x) != 0 || initial(poster_type.pixel_y) != 0)
			continue
		if(!initial(poster_type.icon_state))
			continue
		if(ispath(poster_type, /obj/structure/sign/poster/wanted) || ispath(poster_type, /obj/structure/sign/poster/abductor))
			continue
		var/poster_name = initial(poster_type.name)
		if((poster_name in printable_posters) && printable_posters[poster_name] != poster_type)
			poster_name = "[poster_name] ([get_poster_category_tag(poster_type)])"
		if((poster_name in printable_posters) && printable_posters[poster_name] != poster_type)
			poster_name = "[poster_name] #[length(printable_posters) + 1]"
		printable_posters[poster_name] = poster_type

// Craftable blank poster roll (4 sheets of paper -> open visual poster gallery UI in-hand)
/datum/crafting_recipe/blank_poster
	name = "Blank Poster Roll"
	result = /obj/item/poster/blank
	reqs = list(/obj/item/paper = 4)
	time = 2 SECONDS
	category = CAT_MISC

/obj/item/poster/blank
	name = "blank poster roll"
	desc = "A large blank roll of heavy space-resistant paper. Use it in-hand to choose a poster design."
	icon = 'icons/obj/poster.dmi'
	icon_state = "rolled_poster_legit"
	poster_type = /obj/structure/sign/poster/greenscreen

/obj/item/poster/blank/Initialize(mapload, obj/structure/sign/poster/new_poster_structure)
	. = ..()
	name = "blank poster roll"
	desc = "A large blank roll of heavy space-resistant paper. Use it in-hand to choose a poster design."
	icon_state = "rolled_poster_legit"

/obj/item/poster/blank/examine(mob/user)
	. = ..()
	. += span_notice("Use this in your hand to browse and select a poster design.")

/obj/item/poster/blank/interact_with_atom(turf/closed/wall_structure, mob/living/user, list/modifiers)
	if(isclosedturf(wall_structure))
		balloon_alert(user, "choose a design first!")
		return ITEM_INTERACT_BLOCKING
	return ..()

/obj/item/poster/blank/attack_self(mob/user)
	. = ..()
	if(.)
		return
	ui_interact(user)

/obj/item/poster/blank/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/poster/blank/ui_assets(mob/user)
	return list(get_asset_datum(/datum/asset/spritesheet_batched/posters))

/obj/item/poster/blank/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PosterDesigner", "Poster Designer")
		ui.open()

/obj/item/poster/blank/ui_static_data(mob/user)
	var/list/data = list()
	var/list/poster_entries = list()
	var/list/sorted_names = sort_list(SSlibrary.printable_posters.Copy())
	for(var/poster_name in sorted_names)
		var/obj/structure/sign/poster/ptype = SSlibrary.printable_posters[poster_name]
		if(!ispath(ptype))
			continue
		var/target_icon = initial(ptype.icon)
		var/target_state = initial(ptype.icon_state)
		poster_entries += list(list(
			"name" = poster_name,
			"desc" = initial(ptype.desc),
			"category" = get_poster_category_tag(ptype),
			"sprite" = sanitize_css_class_name("[target_icon]-[target_state]"),
		))
	var/obj/structure/sign/poster/gs = /obj/structure/sign/poster/greenscreen
	poster_entries += list(list(
		"name" = "Greenscreen",
		"desc" = initial(gs.desc),
		"category" = "Custom",
		"sprite" = sanitize_css_class_name("[initial(gs.icon)]-[initial(gs.icon_state)]"),
	))
	data["posters"] = poster_entries
	return data

/obj/item/poster/blank/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(action != "select_poster")
		return FALSE
	var/mob/user = ui.user
	if(!user || QDELETED(src) || user.get_active_held_item() != src)
		return FALSE
	var/chosen_label = params["name"]
	var/obj/structure/sign/poster/selected_type
	if(chosen_label == "Greenscreen")
		selected_type = /obj/structure/sign/poster/greenscreen
	else
		selected_type = SSlibrary.printable_posters[chosen_label]
	if(!ispath(selected_type))
		return FALSE

	var/obj/item/poster/finished = new /obj/item/poster(get_turf(user), new selected_type)
	var/obj/item/shard/trap = locate() in contents
	if(trap)
		trap.forceMove(finished)
	qdel(src)
	user.put_in_active_hand(finished)
	to_chat(user, span_notice("You finish preparing [finished]."))
	return TRUE
