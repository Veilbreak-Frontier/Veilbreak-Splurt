/mob/living/proc/allows_size_alteration()
	if(!client)
		return TRUE
	return !!client.prefs?.read_preference(/datum/preference/toggle/erp/allow_size_alteration)

/obj/projectile/sizelaser/shrinkray/on_hit(atom/target, blocked = 0, pierce_hit)
	if(isliving(target))
		var/mob/living/living = target
		if(!living.allows_size_alteration())
			living.balloon_alert_to_viewers("size alteration blocked!")
			return BULLET_ACT_HIT
	return ..()

/obj/projectile/sizelaser/growthray/on_hit(atom/target, blocked = 0, pierce_hit)
	if(isliving(target))
		var/mob/living/living = target
		if(!living.allows_size_alteration())
			living.balloon_alert_to_viewers("size alteration blocked!")
			return BULLET_ACT_HIT
	return ..()

/datum/reagent/growthchem/on_mob_life(mob/living/M, seconds_per_tick, times_fired)
	if(istype(M) && !M.allows_size_alteration())
		return FALSE
	return ..()

/datum/reagent/shrinkchem/on_mob_life(mob/living/M, seconds_per_tick, times_fired)
	if(istype(M) && !M.allows_size_alteration())
		return FALSE
	return ..()

/datum/chemical_reaction/shrinkchem
	required_reagents = list(
		/datum/reagent/sizechem = 0.15,
		/datum/reagent/consumable/frostoil = 0.15,
		/datum/reagent/drug/aphrodisiac/camphor = 0.30,
	)

/obj/item/gun/energy/laser/sizeray
	desc = "A specialized energy emitter capable of safely altering cellular volume between 0.25x and 6.0x scale."

/datum/design/sizeray
	name = "Size Ray"
	desc = "An experimental bluespace emitter capable of stepping living targets between 0.25x and 6.0x scale."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = SHEET_MATERIAL_AMOUNT * 5,
		/datum/material/glass = SHEET_MATERIAL_AMOUNT * 3,
		/datum/material/silver = SHEET_MATERIAL_AMOUNT * 2,
		/datum/material/gold = SHEET_MATERIAL_AMOUNT,
		/datum/material/uranium = SHEET_MATERIAL_AMOUNT,
	)
	build_path = /obj/item/gun/energy/laser/sizeray
	category = list(
		RND_CATEGORY_EQUIPMENT + RND_SUBCATEGORY_EQUIPMENT_CHEMISTRY,
	)
	departmental_flags = DEPARTMENT_BITFLAG_SCIENCE | DEPARTMENT_BITFLAG_MEDICAL

/datum/techweb_node/bluespace_basic/New()
	unlocked_designs += list(
		/datum/design/sizeray,
	)
	return ..()

/datum/component/interactable/New(...)
	. = ..()
	preference_paths["allow_size_alteration"] = /datum/preference/toggle/erp/allow_size_alteration
