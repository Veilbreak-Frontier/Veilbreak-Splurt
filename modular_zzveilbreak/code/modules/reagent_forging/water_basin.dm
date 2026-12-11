//this restores the water basin structure and wood crafting recipe for making clay and fishing
/obj/structure/reagent_water_basin
	name = "water basin"
	desc = "A basin full of water, ready for soaking sand into clay."
	icon = 'modular_skyrat/modules/reagent_forging/icons/obj/forge_structures.dmi'
	icon_state = "water_basin"
	anchored = TRUE
	density = TRUE
	custom_materials = list(/datum/material/wood = SHEET_MATERIAL_AMOUNT * 5)

	/// Tracks if you can fish from this basin
	var/datum/component/fishing_spot/fishable

/obj/structure/reagent_water_basin/Initialize(mapload)
	. = ..()
	if(!mapload)
		anchored = FALSE

/obj/structure/reagent_water_basin/Destroy()
	QDEL_NULL(fishable)
	return ..()

/obj/structure/reagent_water_basin/examine(mob/user)
	. = ..()
	if(!fishable)
		. += span_notice("[src] can be upgraded through a bluespace crystal or a journeyman smithy!")
	else
		. += span_notice("[src] looks to be a bottomless basin of water... You can even see fish swimming around down there!")
	. += span_notice("Using <b>sand</b> on [src] will turn it into <b>clay</b>.")
	. += span_notice("You can deconstruct it with a <b>wrench</b>.")

/obj/structure/reagent_water_basin/attack_hand(mob/living/user, list/modifiers)
	. = ..()
	attempt_upgrade(user)

/obj/structure/reagent_water_basin/attack_robot(mob/living/user)
	. = ..()
	attempt_upgrade(user)

/obj/structure/reagent_water_basin/proc/attempt_upgrade(mob/living/user)
	var/smithing_skill = user.mind?.get_skill_level(/datum/skill/smithing)
	if(smithing_skill < SKILL_LEVEL_JOURNEYMAN || fishable)
		return

	balloon_alert(user, "the water deepens!")
	fishable = AddComponent(/datum/component/fishing_spot, /datum/fish_source/water_basin)

/obj/structure/reagent_water_basin/attackby(obj/item/attacking_item, mob/living/user, params)
	if(istype(attacking_item, /obj/item/stack/ore/glass))
		var/obj/item/stack/ore/glass/glass_obj = attacking_item
		if(!glass_obj.use(1))
			return TRUE

		new /obj/item/stack/clay(get_turf(src))
		user.mind?.adjust_experience(/datum/skill/production, 1)
		balloon_alert(user, "made clay")
		return TRUE

	if(istype(attacking_item, /obj/item/stack/ore/bluespace_crystal))
		if(fishable)
			return TRUE
		var/obj/item/stack/ore/bluespace_crystal/bs_crystal = attacking_item
		if(!bs_crystal.use(1))
			return TRUE

		balloon_alert(user, "the water deepens!")
		fishable = AddComponent(/datum/component/fishing_spot, /datum/fish_source/water_basin)
		return TRUE

	return ..()

/obj/structure/reagent_water_basin/wrench_act(mob/living/user, obj/item/tool)
	tool.play_tool_sound(src)
	new /obj/item/stack/sheet/mineral/wood(get_turf(src), 5)
	qdel(src)
	return TRUE

/obj/item/stack/sheet/mineral/wood/get_main_recipes()
	. = ..()
	for(var/datum/stack_recipe/recipe in .)
		if(recipe.result_type == /obj/structure/reagent_water_basin)
			return
	. += new /datum/stack_recipe(
		"water basin",
		/obj/structure/reagent_water_basin,
		5,
		time = 2 SECONDS,
		crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND,
		category = CAT_TOOLS,
	)
