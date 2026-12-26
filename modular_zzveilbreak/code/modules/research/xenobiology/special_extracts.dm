/// Special mutation slime extracts, Living Fertiliser, Lavaland Steroid, and chemical reactions (ported from BeeStation)

/obj/item/slime_extract/darkgreen
	name = "dark green slime extract"
	icon = 'modular_zzveilbreak/icons/mob/slimes_special.dmi'
	icon_state = "dark-green-core"
	crossbreed_modification = "verdant"

/obj/item/slime_extract/darkgreen/activate(mob/living/carbon/human/user, datum/species/jelly/luminescent/species, activation_type)
	switch(activation_type)
		if(SLIME_ACTIVATE_MINOR)
			user.reagents?.add_reagent(/datum/reagent/plantnutriment/slimenutriment, 5)
			to_chat(user, span_notice("You activate [src], secreting rich living fertiliser into your bloodstream!"))
			return 20 SECONDS
		if(SLIME_ACTIVATE_MAJOR)
			var/seed_path = pick(subtypesof(/obj/item/seeds))
			var/obj/item/seeds/new_seed = new seed_path(user.drop_location())
			user.put_in_active_hand(new_seed)
			playsound(user, 'sound/effects/splat.ogg', 50, TRUE)
			user.visible_message(span_warning("[user] spits out [new_seed]!"), span_notice("You spit out [new_seed]!"))
			return 30 SECONDS

/obj/item/slime_extract/cobalt
	name = "cobalt slime extract"
	icon = 'modular_zzveilbreak/icons/mob/slimes_special.dmi'
	icon_state = "cobalt-core"
	crossbreed_modification = "hypercompressed"

/obj/item/slime_extract/cobalt/activate(mob/living/carbon/human/user, datum/species/jelly/luminescent/species, activation_type)
	switch(activation_type)
		if(SLIME_ACTIVATE_MINOR)
			for(var/mob/living/target in oviewers(2, user))
				var/throw_dir = get_dir(user, target)
				var/turf/edge = get_edge_target_turf(target, throw_dir)
				target.throw_at(edge, 3, 2)
			playsound(user, 'sound/effects/bang.ogg', 50, TRUE)
			to_chat(user, span_warning("You release a repulsive gravity pulse!"))
			return 30 SECONDS
		if(SLIME_ACTIVATE_MAJOR)
			for(var/mob/living/target in oviewers(4, user))
				target.throw_at(get_turf(user), 4, 2)
			playsound(user, 'sound/effects/gravhit.ogg', 50, TRUE)
			to_chat(user, span_warning("You release a crushing gravitational pull!"))
			return 45 SECONDS

/obj/item/slime_extract/darkgrey
	name = "dark grey slime extract"
	icon = 'modular_zzveilbreak/icons/mob/slimes_special.dmi'
	icon_state = "dark-grey-core"
	crossbreed_modification = "multitudinous"

/obj/item/slime_extract/darkgrey/activate(mob/living/carbon/human/user, datum/species/jelly/luminescent/species, activation_type)
	switch(activation_type)
		if(SLIME_ACTIVATE_MINOR)
			var/obj/item/slimepotion/lavasteroid/potion = new(user.drop_location())
			user.put_in_active_hand(potion)
			playsound(user, 'sound/effects/splat.ogg', 50, TRUE)
			user.visible_message(span_warning("[user] spits out [potion]!"), span_notice("You spit out [potion]!"))
			return 45 SECONDS
		if(SLIME_ACTIVATE_MAJOR)
			if(do_after(user, 4 SECONDS, target = user))
				var/mob/living/basic/mining/legion/spawner_made/summon = new(user.drop_location())
				if(!user.combat_mode)
					summon.add_ally(user)
				playsound(user, 'sound/effects/phasein.ogg', 75, TRUE)
				user.visible_message(span_danger("[user] disgorges [summon]!"), span_warning("You disgorge [summon]!"))
				return 60 SECONDS
			return 5 SECONDS

/obj/item/slime_extract/crimson
	name = "crimson slime extract"
	icon = 'modular_zzveilbreak/icons/mob/slimes_special.dmi'
	icon_state = "crimson-core"
	crossbreed_modification = "furious"

/obj/item/slime_extract/crimson/activate(mob/living/carbon/human/user, datum/species/jelly/luminescent/species, activation_type)
	switch(activation_type)
		if(SLIME_ACTIVATE_MINOR)
			user.reagents?.add_reagent(/datum/reagent/medicine/pyroxadone, 5)
			to_chat(user, span_notice("You activate [src], flooding your body with warm regenerative gel!"))
			return 25 SECONDS
		if(SLIME_ACTIVATE_MAJOR)
			var/chosen_shell = pick(
				/obj/item/ammo_casing/shotgun/dragonsbreath,
				/obj/item/ammo_casing/shotgun/pulseslug,
				/obj/item/ammo_casing/shotgun/ion,
				/obj/item/ammo_casing/shotgun/scatterlaser,
			)
			var/obj/item/shell = new chosen_shell(user.drop_location())
			user.put_in_active_hand(shell)
			playsound(user, 'sound/effects/splat.ogg', 50, TRUE)
			user.visible_message(span_warning("[user] spits out [shell]!"), span_notice("You spit out [shell]!"))
			return 35 SECONDS

/// Living Fertiliser reagent (Dark Green + Water)
/datum/reagent/plantnutriment/slimenutriment
	name = "Living Fertiliser"
	description = "A viscous fluid that clings to living tissue and speeds up plant production in exchange for yield."
	color = "#6ed8db"
	tox_prob = 17

/datum/reagent/plantnutriment/slimenutriment/on_hydroponics_apply(obj/machinery/hydroponics/mytray, mob/user)
	var/obj/item/seeds/myseed = mytray.myseed
	if(!isnull(myseed))
		myseed.adjust_production(-max(1, round(volume * 0.2)))
		myseed.adjust_yield(-round(volume * 0.1))
		myseed.adjust_instability(0.2)

/// Lavaland Steroid potion (Dark Grey + Plasma)
/obj/item/slimepotion/lavasteroid
	name = "lavaland steroid"
	desc = "A chemical concoction that changes the makeup of certain fauna native to Lavaland, bringing rare mutations to the surface."
	icon_state = "potred"

/obj/item/slimepotion/lavasteroid/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	. = ..()
	if(. & ITEM_INTERACT_ANY_BLOCKER)
		return .
	if(!isliving(interacting_with))
		return NONE
	var/mob/living/evolving_mob = interacting_with
	if(evolving_mob.stat == DEAD)
		to_chat(user, span_warning("[evolving_mob] is dead!"))
		return ITEM_INTERACT_BLOCKING

	var/new_monster_path
	if(istype(evolving_mob, /mob/living/basic/mining/goliath) && !istype(evolving_mob, /mob/living/basic/mining/goliath/ancient))
		new_monster_path = /mob/living/basic/mining/goliath/ancient
	else if(evolving_mob.type == /mob/living/basic/mining/watcher)
		new_monster_path = prob(50) ? /mob/living/basic/mining/watcher/icewing : /mob/living/basic/mining/watcher/magmawing
	else if(istype(evolving_mob, /mob/living/basic/mining/legion) && !istype(evolving_mob, /mob/living/basic/mining/legion/dwarf))
		new_monster_path = /mob/living/basic/mining/legion/dwarf

	if(isnull(new_monster_path))
		to_chat(user, span_warning("This creature won't respond to the potion!"))
		return ITEM_INTERACT_BLOCKING

	var/mob/living/new_monster = new new_monster_path(evolving_mob.drop_location())
	SET_FACTION_AND_ALLIES_FROM(new_monster, evolving_mob)
	evolving_mob.mind?.transfer_to(new_monster)
	user.visible_message(span_danger("[evolving_mob] sheds its form, emerging from a pile of gibs with fresh, mutated limbs!"))
	evolving_mob.gib(DROP_ALL_REMAINS)
	qdel(src)
	return ITEM_INTERACT_SUCCESS

/// Chemical reactions for the 4 special mutation extracts

// Dark Green
/datum/chemical_reaction/slime/slimeseed
	required_reagents = list(/datum/reagent/medicine/earthsblood = 1)
	required_container = /obj/item/slime_extract/darkgreen

/datum/chemical_reaction/slime/slimeseed/on_reaction(datum/reagents/holder, datum/equilibrium/reaction, created_volume)
	var/turf/target_turf = get_turf(holder.my_atom)
	playsound(target_turf, 'sound/effects/phasein.ogg', 100, TRUE)
	for(var/mob/living/carbon/viewer in viewers(target_turf, null))
		viewer.flash_act()
	var/chosen_seed = pick(subtypesof(/obj/item/seeds))
	new chosen_seed(target_turf)
	return ..()

/datum/chemical_reaction/slime/slimefertilise
	results = list(/datum/reagent/plantnutriment/slimenutriment = 1)
	required_reagents = list(/datum/reagent/water = 1)
	required_container = /obj/item/slime_extract/darkgreen

// Cobalt
/datum/chemical_reaction/slime/slimepush
	results = list(/datum/reagent/sorium = 5)
	required_reagents = list(/datum/reagent/toxin/plasma = 1)
	required_container = /obj/item/slime_extract/cobalt
	reaction_tags = REACTION_TAG_EASY | REACTION_TAG_SLIME | REACTION_TAG_DANGEROUS

/datum/chemical_reaction/slime/slimepush/on_reaction(datum/reagents/holder, datum/equilibrium/reaction, created_volume)
	holder.set_temperature(clamp(holder.chem_temp + 500, 0, CHEMICAL_MAXIMUM_TEMPERATURE))
	return ..()

/datum/chemical_reaction/slime/slimepull
	results = list(/datum/reagent/liquid_dark_matter = 5)
	required_reagents = list(/datum/reagent/blood = 1)
	required_container = /obj/item/slime_extract/cobalt
	reaction_tags = REACTION_TAG_EASY | REACTION_TAG_SLIME | REACTION_TAG_DANGEROUS

/datum/chemical_reaction/slime/slimepull/on_reaction(datum/reagents/holder, datum/equilibrium/reaction, created_volume)
	holder.set_temperature(clamp(holder.chem_temp + 500, 0, CHEMICAL_MAXIMUM_TEMPERATURE))
	return ..()

// Dark Grey
/datum/chemical_reaction/slime/slimesummonlegion
	required_reagents = list(/datum/reagent/blood = 1)
	required_container = /obj/item/slime_extract/darkgrey
	deletes_extract = FALSE
	reaction_tags = REACTION_TAG_EASY | REACTION_TAG_SLIME | REACTION_TAG_DANGEROUS

/datum/chemical_reaction/slime/slimesummonlegion/on_reaction(datum/reagents/holder, datum/equilibrium/reaction, created_volume)
	var/turf/target_turf = get_turf(holder.my_atom)
	target_turf.visible_message(span_danger("The slime extract begins to vibrate violently!"))
	addtimer(CALLBACK(src, PROC_REF(slime_legion), holder), 5 SECONDS)
	var/obj/item/slime_extract/extract = holder.my_atom
	if(extract.qdel_timer)
		deltimer(extract.qdel_timer)
		extract.qdel_timer = null
	..()
	if(extract.extract_uses <= 0)
		extract.qdel_timer = QDEL_IN(extract, 5.5 SECONDS)

/datum/chemical_reaction/slime/slimesummonlegion/proc/slime_legion(datum/reagents/holder)
	if(!holder?.my_atom)
		return
	var/turf/target_turf = get_turf(holder.my_atom)
	playsound(target_turf, 'sound/effects/phasein.ogg', 100, TRUE)
	target_turf.visible_message(span_danger("Skulls and ashen bone burst forth from the extract with a flash of light!"))
	for(var/mob/living/carbon/viewer in viewers(target_turf, null))
		viewer.flash_act()
	new /mob/living/basic/mining/legion/spawner_made(target_turf)

/datum/chemical_reaction/slime/lavasteroid
	required_reagents = list(/datum/reagent/toxin/plasma = 1)
	required_container = /obj/item/slime_extract/darkgrey

/datum/chemical_reaction/slime/lavasteroid/on_reaction(datum/reagents/holder, datum/equilibrium/reaction, created_volume)
	new /obj/item/slimepotion/lavasteroid(get_turf(holder.my_atom))
	return ..()

// Crimson
/datum/chemical_reaction/slime/techshell
	required_reagents = list(/datum/reagent/gunpowder = 5)
	required_container = /obj/item/slime_extract/crimson

/datum/chemical_reaction/slime/techshell/on_reaction(datum/reagents/holder, datum/equilibrium/reaction, created_volume)
	var/chosen_shell = pick(
		/obj/item/ammo_casing/shotgun/dragonsbreath,
		/obj/item/ammo_casing/shotgun/pulseslug,
		/obj/item/ammo_casing/shotgun/ion,
		/obj/item/ammo_casing/shotgun/scatterlaser,
	)
	new chosen_shell(get_turf(holder.my_atom))
	return ..()

/datum/chemical_reaction/slime/pyroxadone
	results = list(/datum/reagent/medicine/pyroxadone = 3)
	required_reagents = list(/datum/reagent/toxin/plasma = 1)
	required_container = /obj/item/slime_extract/crimson
