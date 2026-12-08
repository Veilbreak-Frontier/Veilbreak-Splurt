/// Oxygen-independent bonfire spawned by orangespace warped runes
/obj/structure/bonfire/bluespace
	name = "bluespace bonfire"
	desc = "A self-sustaining bluespace bonfire that burns even in vacuum."

/obj/structure/bonfire/bluespace/check_oxygen()
	return TRUE

/obj/effect/warped_rune/orangespace/do_effect(mob/user)
	var/obj/structure/bonfire/bluespace/fire = new(rune_turf)
	fire.start_burning()
	return ..()

/// Bluespace warped rune: open the shared pocket storage UI for the user (BeeStation #14918)
/obj/effect/warped_rune/bluespace/do_effect(mob/user)
	if(!GLOB.blue_storage)
		GLOB.blue_storage = new(null)
	GLOB.blue_storage.forceMove(loc)
	GLOB.blue_storage.atom_storage?.show_contents(user)
	playsound(rune_turf, dir_sound, 20, TRUE)
	return ..()

/// Blackspace warped rune: prevent infinite re-enchanting and apply a random starborne enchantment
/obj/effect/warped_rune/blackspace/attack_hand(mob/living/user, list/modifiers)
	to_chat(user, span_brass("[src] demands a weapon to enhance."))

/obj/effect/warped_rune/blackspace/attackby(obj/item/attacking_item, mob/living/user, list/modifiers, list/attack_modifiers)
	if(!isliving(user))
		return ..()
	if(HAS_TRAIT(attacking_item, TRAIT_WARPED_ENHANCED))
		to_chat(user, span_brass("[attacking_item] has already been enhanced!"))
		return
	to_chat(user, span_brass("You begin placing [attacking_item] onto [src]."))
	if(do_after(user, 6 SECONDS, target = attacking_item))
		if(HAS_TRAIT(attacking_item, TRAIT_WARPED_ENHANCED))
			to_chat(user, span_brass("[attacking_item] has already been enhanced!"))
			return
		if(isitem(attacking_item) && !isclothing(attacking_item) && attacking_item.force)
			upgrade_weapon(attacking_item, user)
			do_effect(user)
			return
		to_chat(user, span_brass("You cannot upgrade [attacking_item]."))

/obj/effect/warped_rune/blackspace/upgrade_weapon(obj/item/I, mob/living/user)
	ADD_TRAIT(I, TRAIT_WARPED_ENHANCED, WARPED_RUNE_TRAIT)
	I.add_atom_colour(rgb(243, 227, 183), ADMIN_COLOUR_PRIORITY)
	var/static/list/possible_components = subtypesof(/datum/component/enchantment)
	I.AddComponent(pick(possible_components))
	to_chat(user, span_notice("[I] glows with a brilliant starborne light!"))

/// Rainbow warped rune: shared pocket-dimension room (BeeStation warped_room)
GLOBAL_DATUM(warped_room, /datum/map_template/warped_room)

/area/warped_room
	name = "warped room"
	icon = 'icons/area/areas_ruins.dmi'
	icon_state = "hilbertshotel"
	requires_power = FALSE
	default_gravity = STANDARD_GRAVITY
	area_flags = HIDDEN_AREA | NOTELEPORT
	area_flags_mapping = UNIQUE_AREA

/obj/effect/warped_room_exit
	name = "warped rune"
	icon = 'icons/obj/science/slimecrossing.dmi'
	icon_state = "rune_rainbow"
	desc = "Use this rune if you want to leave this place. You will have to leave eventually."
	move_resist = INFINITY
	anchored = TRUE
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

/datum/map_template/warped_room
	name = "Warped room"
	mappath = "modular_zzveilbreak/maps/templates/warped_room.dmm"
	var/obj/effect/warped_room_exit/exit_rune
	var/list/rainbow_runes = list()
	var/generating = FALSE

/obj/item/slimecross/warping/rainbow
	effect_desc = "Draws a rune that can be activated to teleport whoever is standing on it into a shared pocket dimension."

/obj/effect/warped_rune/rainbowspace
	desc = "This is where I go when I want to be alone. Yet they keep clawing at the walls until everything crumbles."

/obj/effect/warped_rune/rainbowspace/Initialize(mapload)
	. = ..()
	if(isnull(GLOB.warped_room))
		GLOB.warped_room = new()
		INVOKE_ASYNC(src, PROC_REF(generate_warped_room))
	GLOB.warped_room.rainbow_runes += src

/obj/effect/warped_rune/rainbowspace/Destroy()
	GLOB.warped_room?.rainbow_runes -= src
	return ..()

/obj/effect/warped_rune/rainbowspace/proc/generate_warped_room()
	if(!GLOB.warped_room || GLOB.warped_room.generating || !isnull(GLOB.warped_room.exit_rune))
		return
	GLOB.warped_room.generating = TRUE
	var/datum/turf_reservation/room_reservation = SSmapping.request_turf_block_reservation(GLOB.warped_room.width, GLOB.warped_room.height, 1)
	if(!room_reservation || !length(room_reservation.bottom_left_turfs))
		GLOB.warped_room.generating = FALSE
		return
	var/turf/bottom_left = room_reservation.bottom_left_turfs[1]
	GLOB.warped_room.load(bottom_left)
	GLOB.warped_room.exit_rune = new(locate(bottom_left.x + 3, bottom_left.y + 6, bottom_left.z))
	GLOB.warped_room.generating = FALSE

/obj/effect/warped_rune/rainbowspace/do_effect(mob/user)
	if(isnull(GLOB.warped_room?.exit_rune))
		generate_warped_room()
	var/turf/destination = get_turf(GLOB.warped_room?.exit_rune) || find_safe_turf()
	if(!destination)
		to_chat(user, span_warning("The rune flickers but finds nowhere safe to send you."))
		return ..()
	var/tp_mob = FALSE
	for(var/mob/living/carbon/human/customer in rune_turf)
		do_sparks(3, FALSE, rune_turf)
		customer.forceMove(destination)
		tp_mob = TRUE
	if(tp_mob)
		playsound(rune_turf, dir_sound, 20, TRUE)
	return ..()

/obj/effect/warped_room_exit/attack_hand(mob/living/user, list/modifiers)
	. = ..()
	var/turf/exit_turf
	var/tp_mob = FALSE
	for(var/mob/living/carbon/human/customer in get_turf(src))
		do_sparks(3, FALSE, get_turf(src))
		if(!exit_turf)
			var/list/valid_runes = list()
			if(GLOB.warped_room?.rainbow_runes)
				for(var/obj/effect/warped_rune/rune as anything in GLOB.warped_room.rainbow_runes)
					if(!QDELETED(rune) && rune.rune_turf)
						valid_runes += rune
			if(length(valid_runes))
				var/obj/effect/warped_rune/chosen_rune = pick(valid_runes)
				exit_turf = chosen_rune.rune_turf
			else
				exit_turf = find_safe_turf()
		if(exit_turf)
			customer.forceMove(exit_turf)
			tp_mob = TRUE
	if(tp_mob)
		playsound(get_turf(src), 'sound/effects/phasein.ogg', 20, TRUE)
