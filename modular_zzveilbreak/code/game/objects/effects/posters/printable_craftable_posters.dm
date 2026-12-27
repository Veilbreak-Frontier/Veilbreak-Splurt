// Modular printable & craftable posters:
// 1) Registers ALL posters (standard, motivational, demotivational, fluff, Splurt, Skyrat, and
//    contraband) into SSlibrary.printable_posters so any Library Management Computer can print all of them.
// 2) Adds a craftable Blank Poster Roll (/obj/item/poster/blank) made from 4 sheets of paper that
//    lets the user pick any poster design in-hand.

/proc/get_poster_category_tag(obj/structure/sign/poster/poster_type)
	if(ispath(poster_type, /obj/structure/sign/poster/contraband))
		return "Contraband"
	if(ispath(poster_type, /obj/structure/sign/poster/traitor))
		return "Syndicate"
	if(ispath(poster_type, /obj/structure/sign/poster/official))
		return "Official"
	return "Custom"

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

// Craftable blank poster roll (4 sheets of paper -> pick any poster in-hand)
/datum/crafting_recipe/blank_poster
	name = "Blank Poster Roll"
	result = /obj/item/poster/blank
	reqs = list(/obj/item/paper = 4)
	time = 2 SECONDS
	category = CAT_MISC

/obj/item/poster/blank
	name = "blank poster roll"
	desc = "A large blank roll of heavy space-resistant paper. Use it in-hand to choose and sketch a poster design."
	icon = 'icons/obj/poster.dmi'
	icon_state = "rolled_poster_legit"
	poster_type = /obj/structure/sign/poster/greenscreen

/obj/item/poster/blank/Initialize(mapload, obj/structure/sign/poster/new_poster_structure)
	. = ..()
	name = "blank poster roll"
	desc = "A large blank roll of heavy space-resistant paper. Use it in-hand to choose and sketch a poster design."
	icon_state = "rolled_poster_legit"

/obj/item/poster/blank/examine(mob/user)
	. = ..()
	. += span_notice("Use this in your hand to choose what poster design to print or draw onto it.")

/obj/item/poster/blank/interact_with_atom(turf/closed/wall_structure, mob/living/user, list/modifiers)
	if(isclosedturf(wall_structure))
		balloon_alert(user, "choose a design first!")
		return ITEM_INTERACT_BLOCKING
	return ..()

/obj/item/poster/blank/attack_self(mob/user)
	. = ..()
	if(.)
		return
	var/list/choices = sort_list(SSlibrary.printable_posters.Copy())
	choices["Greenscreen"] = /obj/structure/sign/poster/greenscreen
	var/chosen_label = tgui_input_list(user, "Select a poster design:", "Poster Design", choices)
	if(!chosen_label || QDELETED(src) || user.get_active_held_item() != src)
		return

	var/obj/structure/sign/poster/selected_type = choices[chosen_label]
	if(!selected_type)
		return
	var/obj/item/poster/finished = new /obj/item/poster(get_turf(user), new selected_type)
	var/obj/item/shard/trap = locate() in contents
	if(trap)
		trap.forceMove(finished)
	qdel(src)
	user.put_in_active_hand(finished)
	to_chat(user, span_notice("You finish preparing [finished]."))
