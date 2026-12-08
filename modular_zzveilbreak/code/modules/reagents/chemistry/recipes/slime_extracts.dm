/// BeeStation slime extract reaction parity
/// (Preserves Veilbreak's 6 Green species mutation toxins while matching BeeStation for Gold, Silver, Orange, Yellow, Black, Oil, and Adamantine)

// Gold: 1u plasma cost & 5 hostile spawns, remove spider extract spawn reaction
/datum/chemical_reaction/slime/slimemobspawn
	required_reagents = list(/datum/reagent/toxin/plasma = 1)

/datum/chemical_reaction/slime/slimemobspawn/summon_mobs(datum/reagents/holder, turf/T)
	T.visible_message(span_danger("The slime extract begins to vibrate violently!"))
	addtimer(CALLBACK(src, PROC_REF(chemical_mob_spawn), holder, 5, "Gold Slime", HOSTILE_SPAWN), 5 SECONDS)

/datum/chemical_reaction/slime/slimemobspawn/spider/New()
	. = ..()
	qdel(src)

/datum/chemical_reaction/slime/slimemobspawn/spider/pre_reaction_other_checks(datum/reagents/holder)
	return FALSE

// Silver: single random food/drink item, 5% fried, no grill, no scatter
/datum/chemical_reaction/slime/slimebork/on_reaction(datum/reagents/holder, datum/equilibrium/reaction, created_volume)
	//BORK BORK BORK
	var/turf/T = get_turf(holder.my_atom)

	playsound(T, 'sound/effects/phasein.ogg', 100, TRUE)

	for(var/mob/living/carbon/C in viewers(T, null))
		C.flash_act()

	var/chosen = getbork()
	var/obj/item/food_item = new chosen(T)
	ADD_TRAIT(food_item, TRAIT_FOOD_SILVER, INNATE_TRAIT)
	if(prob(5))//Fry it!
		food_item.AddElement(/datum/element/fried_item, rand(15, 60) SECONDS)
	use_slime_core(holder)

// Orange: 1u plasma cost
/datum/chemical_reaction/slime/slimefire
	required_reagents = list(/datum/reagent/toxin/plasma = 1)

// Yellow: 1u blood cost & (3, 7) EMP radius
/datum/chemical_reaction/slime/slimeoverload
	required_reagents = list(/datum/reagent/blood = 1)

/datum/chemical_reaction/slime/slimeoverload/on_reaction(datum/reagents/holder, datum/equilibrium/reaction, created_volume)
	var/turf/turf = get_turf(holder.my_atom)
	var/lastkey = holder.my_atom.fingerprintslast
	empulse(turf, 3, 7, emp_source = src)
	if(lastkey)
		var/mob/toucher = get_mob_by_key(lastkey)
		toucher?.log_message("triggered EMP reaction at [AREACOORD(turf)].", LOG_GAME, log_globally = FALSE)
	use_slime_core(holder)

// Black: 5u advanced mutation toxin output
/datum/chemical_reaction/slime/slimemutate2
	results = list(/datum/reagent/aslimetoxin = 5)

// Oil: 1u plasma cost & (0, 2, 3) explosion
/datum/chemical_reaction/slime/slimeexplosion
	required_reagents = list(/datum/reagent/toxin/plasma = 1)

/datum/chemical_reaction/slime/slimeexplosion/boom(datum/reagents/holder)
	if(holder?.my_atom)
		explosion(holder.my_atom, devastation_range = 0, heavy_impact_range = 2, light_impact_range = 3, explosion_cause = src)

// Adamantine: 1u plasma cost
/datum/chemical_reaction/slime/adamantine
	required_reagents = list(/datum/reagent/toxin/plasma = 1)
