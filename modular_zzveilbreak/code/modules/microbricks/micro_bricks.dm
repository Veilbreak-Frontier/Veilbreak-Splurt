/obj/item/stack/sheet/micro_bricks
	name = "micro bricks"
	singular_name = "micro brick"
	desc = "Studless interlocking bricks for building miniature dioramas."
	icon = 'modular_zzveilbreak/icons/obj/stack_objects.dmi'
	icon_state = "SmallBucket"
	merge_type = /obj/item/stack/sheet/micro_bricks

/obj/item/stack/sheet/micro_bricks/fifty
	amount = 50
/obj/item/stack/sheet/micro_bricks/twenty
	amount = 20
/obj/item/stack/sheet/micro_bricks/ten
	amount = 10
/obj/item/stack/sheet/micro_bricks/five
	amount = 5

/datum/supply_pack/costumes_toys/microbricks
	name = "Microbricks Crate"
	desc = "A crate of miniature building bricks for constructing tabletop cities."
	cost = CARGO_CRATE_VALUE * 3
	contains = list(/obj/item/stack/sheet/micro_bricks/fifty)
	crate_name = "microbricks crate"

/obj/item/stack/sheet/plastic/get_main_recipes()
	var/static/micro_bricks_recipe_added = FALSE
	if(!micro_bricks_recipe_added)
		micro_bricks_recipe_added = TRUE
		GLOB.plastic_recipes += new /datum/stack_recipe("micro bricks", /obj/item/stack/sheet/micro_bricks, req_amount = 1, res_amount = 5, max_res_amount = 15, crafting_flags = NONE)
	return ..()

/obj/structure/micro_brick
	icon = 'modular_zzveilbreak/icons/obj/small_world.dmi'
	anchored = FALSE
	var/buildstacktype = /obj/item/stack/sheet/micro_bricks
	var/buildstackamount = 1

/obj/structure/micro_brick/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/simple_rotation)
	RegisterSignal(src, COMSIG_ATOM_ATTACKBY, PROC_REF(on_attackby))
	RegisterSignal(src, COMSIG_ATOM_ATTACK_HAND, PROC_REF(handatacc))

/obj/structure/micro_brick/proc/on_attackby(datum/source, obj/item/item, mob/user, params)
	SIGNAL_HANDLER
	if(try_crush_microbricks(user))
		return COMPONENT_NO_AFTERATTACK

	if(istype(item, /obj/item/moon) && istype(src, /obj/structure/micro_brick/small_house))
		to_chat(user, span_warning("Oh no! Exposed to the moonlight, [src] transforms into a warehouse!"))
		var/obj/structure/micro_brick/small_warehouse/warehouse = new(loc)
		warehouse.setDir(dir)
		warehouse.anchored = anchored
		qdel(src)
		return COMPONENT_NO_AFTERATTACK

	if(istype(item, /obj/item/stack/medical/wrap/sticky_tape))
		var/obj/item/stack/tape = item
		if(tape.use(1))
			to_chat(user, span_notice("You glue the bricks to the floor."))
			anchored = TRUE
		return COMPONENT_NO_AFTERATTACK

	if(istype(item, /obj/item/crowbar))
		to_chat(user, span_notice("You pry the bricks from the floor."))
		anchored = FALSE
		return COMPONENT_NO_AFTERATTACK

/obj/structure/micro_brick/proc/handatacc(datum/source, mob/user, list/modifiers)
	SIGNAL_HANDLER
	if(try_crush_microbricks(user))
		return COMPONENT_CANCEL_ATTACK_CHAIN

/obj/structure/micro_brick/proc/try_crush_microbricks(mob/stomper)
	var/mob/living/living_stomper = stomper
	if(!istype(living_stomper) || !living_stomper.combat_mode)
		return FALSE
	to_chat(stomper, "You crush the microbrick structure, what a monster!")

	playsound(src, pick('modular_zzveilbreak/sound/effects/bricks_1.ogg', 'modular_zzveilbreak/sound/effects/bricks_2.ogg'), 30, 0)
	//I Stepped on these legos that i bought. and it hurts :( -Summer
	qdel(src)
	return TRUE

/obj/structure/micro_brick/road_fourway
	name = "Road fourway"
	desc = "roundabouts are better!"
	icon_state = "roadfourway"
	resistance_flags = FLAMMABLE
	max_integrity = 100
	integrity_failure = 30
	buildstackamount = 2

/obj/structure/micro_brick/road_threeway
	name = "Road threeway"
	desc = "Ill take the back you get the front."
	icon_state = "roadthreeway"
	resistance_flags = FLAMMABLE
	max_integrity = 100
	integrity_failure = 30
	buildstackamount = 1

/obj/structure/micro_brick/road_straight
	name = "Road straight"
	desc = "Is it gay if the balls touch?"
	icon_state = "roadstraight"
	resistance_flags = FLAMMABLE
	max_integrity = 100
	integrity_failure = 30
	buildstackamount = 1

/obj/structure/micro_brick/Road_turn
	name = "Road turn"
	desc = "Bending the Rules."
	//i cannot find a joke for this :(
	icon_state = "roadturn"
	resistance_flags = FLAMMABLE
	max_integrity = 100
	integrity_failure = 30
	buildstackamount = 1

/obj/structure/micro_brick/small_house
	name = "Small houses"
	desc = "Lets hope this household does their taxes!"
	icon_state = "smallhouses"
	resistance_flags = FLAMMABLE
	max_integrity = 100
	integrity_failure = 30
	buildstackamount = 5

/obj/structure/micro_brick/small_business
	name = "Small business"
	desc = "A place for not many 9's with how many 5's"
	icon_state = "smallbusiness"
	resistance_flags = FLAMMABLE
	max_integrity = 100
	integrity_failure = 30
	buildstackamount = 5

/obj/structure/micro_brick/small_warehouse
	name = "Small warehouse"
	desc = "The house has been exposed to the moon light and is now a warehouse!"
	// https://i.redd.it/4ke5819c2ib61.jpg
	icon_state = "warehouse"
	resistance_flags = FLAMMABLE
	max_integrity = 100
	integrity_failure = 30
	buildstackamount = 5

/obj/structure/micro_brick/small_museum
	name = "Small museum"
	desc = "A place to store old and small relics found around the station "
	icon_state = "smallmuseum"
	resistance_flags = FLAMMABLE
	max_integrity = 100
	integrity_failure = 30
	buildstackamount = 5

/obj/item/moon
	name = "Small moon"
	icon_state = "smallmoon"
	icon = 'modular_zzveilbreak/icons/obj/small_world.dmi'
	desc = "You now have the power of the moon on your side"
	throwforce = 0
	throw_speed = 3
	throw_range = 7
	force = 0
	w_class = WEIGHT_CLASS_TINY


GLOBAL_LIST_INIT(micro_bricks_recipes, list(
	new /datum/stack_recipe("Road fourway", /obj/structure/micro_brick/road_fourway, 2, time = 0.2 SECONDS, crafting_flags = CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND, category = CAT_MISC),
	new /datum/stack_recipe("Road threeway", /obj/structure/micro_brick/road_threeway, 2, time = 0.2 SECONDS, crafting_flags = CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND, category = CAT_MISC),
	new /datum/stack_recipe("Road straight", /obj/structure/micro_brick/road_straight, 2, time = 0.2 SECONDS, crafting_flags = CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND, category = CAT_MISC),
	new /datum/stack_recipe("Road turn", /obj/structure/micro_brick/Road_turn, 2, time = 0.2 SECONDS, crafting_flags = CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND, category = CAT_MISC),
	new /datum/stack_recipe("Small houses", /obj/structure/micro_brick/small_house, 5, time = 0.2 SECONDS, crafting_flags = CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND, category = CAT_MISC),
	new /datum/stack_recipe("Small business", /obj/structure/micro_brick/small_business, 5, time = 0.2 SECONDS, crafting_flags = CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND, category = CAT_MISC),
	new /datum/stack_recipe("Small warehouse", /obj/structure/micro_brick/small_warehouse, 5, time = 0.2 SECONDS, crafting_flags = CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND, category = CAT_MISC),
	new /datum/stack_recipe("Small museum", /obj/structure/micro_brick/small_museum, 5, time = 0.2 SECONDS, crafting_flags = CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND, category = CAT_MISC),
	new /datum/stack_recipe("Small moon", /obj/item/moon, 5, time = 0.2 SECONDS, crafting_flags = NONE, category = CAT_MISC),
))

/obj/item/stack/sheet/micro_bricks/get_main_recipes()
	. = ..()
	. += GLOB.micro_bricks_recipes
