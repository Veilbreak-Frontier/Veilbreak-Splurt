/// Redgrub parasite mob, slime infestation status effect, redgrub cutlets, and Parasite virology symptom (ported from BeeStation)

/atom/movable/screen/alert/status_effect/grub
	name = "Infected"
	desc = "You have a redgrub infection, and can't reproduce or grow! If you don't find a source of heat, you will die!"
	icon = 'modular_zzveilbreak/icons/mob/redgrub.dmi'
	icon_state = "grub"

/datum/status_effect/slimegrub
	id = "grub_infection"
	duration = STATUS_EFFECT_PERMANENT
	status_type = STATUS_EFFECT_UNIQUE
	tick_interval = 0.2 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/grub
	var/adult = FALSE
	var/spawnbonus = 0
	var/deathcounter = 300
	var/list/diseases = list()

/datum/status_effect/slimegrub/on_apply()
	. = ..()
	if(!isslime(owner))
		return FALSE
	var/mob/living/basic/slime/slime_owner = owner
	if(slime_owner.life_stage == SLIME_LIFE_STAGE_ADULT)
		adult = TRUE
		if(slime_owner.amount_grown >= SLIME_EVOLUTION_THRESHOLD - 1)
			slime_owner.amount_grown = SLIME_EVOLUTION_THRESHOLD - 2
	deathcounter = 300 + (300 * adult)
	return TRUE

/datum/status_effect/slimegrub/tick(seconds_between_ticks)
	if(!isslime(owner))
		qdel(src)
		return
	var/mob/living/basic/slime/slime_owner = owner
	if(slime_owner.amount_grown >= SLIME_EVOLUTION_THRESHOLD - 1)
		slime_owner.amount_grown = SLIME_EVOLUTION_THRESHOLD - 2
	if(slime_owner.reagents?.has_reagent(/datum/reagent/consumable/capsaicin) || slime_owner.bodytemperature > BODYTEMP_HEAT_DAMAGE_LIMIT)
		if(prob(10))
			to_chat(slime_owner, span_notice("The searing heat purges the redgrub infestation from your cytoplasm!"))
			qdel(src)
		return

	deathcounter -= 2
	if(deathcounter <= 0)
		var/spawns = rand(1, 3 + (adult * 3))
		var/turf/spawn_turf = slime_owner.drop_location()
		for(var/i in 1 to (spawns + spawnbonus))
			var/mob/living/simple_animal/hostile/redgrub/grub = new(spawn_turf)
			grub.grub_diseases |= diseases
			grub.food += 15
		playsound(slime_owner, 'sound/effects/blob/attackblob.ogg', 60, TRUE)
		slime_owner.visible_message(span_warning("[slime_owner] is eaten from the inside by [spawns] redgrubs, leaving no trace!"))
		slime_owner.gib(DROP_ALL_REMAINS)

/datum/movespeed_modifier/grub_virus
	variable = TRUE

/mob/living/simple_animal/hostile/redgrub
	name = "redgrub"
	desc = "A parasite that feeds off of slime cytoplasm and other toxic substances. Its meat is a delicacy when cooked."
	icon = 'modular_zzveilbreak/icons/mob/redgrub.dmi'
	icon_state = "grub_1"
	icon_living = "grub_1"
	icon_dead = "grub_1_dead"
	mob_biotypes = MOB_ORGANIC | MOB_BEAST
	butcher_results = list(/obj/effect/decal/cleanable/insectguts = 1)
	damage_coeff = list(BRUTE = 1, BURN = 2, TOX = -1, STAMINA = 0, OXY = 0)
	turns_per_move = 5
	maxHealth = 4
	health = 4
	melee_damage_lower = 3
	melee_damage_upper = 3
	obj_damage = 0
	attack_verb_continuous = "bites"
	attack_verb_simple = "bite"
	attack_vis_effect = ATTACK_EFFECT_BITE
	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "pokes"
	response_disarm_simple = "poke"
	response_harm_continuous = "squishes"
	response_harm_simple = "squish"
	density = FALSE
	faction = list(FACTION_HOSTILE)
	attack_sound = 'sound/effects/blob/blobattack.ogg'
	pass_flags = PASSTABLE | PASSMOB
	mob_size = MOB_SIZE_TINY
	stat_attack = SOFT_CRIT
	gold_core_spawnable = NO_SPAWN
	atmos_requirements = list("min_oxy" = 0, "max_oxy" = 0, "min_plas" = 0, "max_plas" = 0, "min_co2" = 0, "max_co2" = 0, "min_n2" = 0, "max_n2" = 0)
	minbodytemp = 0
	maxbodytemp = 360
	death_message = "curls up and stops moving."
	var/patience = 30
	var/growthstage = 1
	var/food = 0
	var/hibernating = FALSE
	var/hibernationcounter = 0
	var/list/grub_diseases = list()

/mob/living/simple_animal/hostile/redgrub/proc/isslimetarget(mob/living/target_mob)
	return isjellyperson(target_mob)

/mob/living/simple_animal/hostile/redgrub/spawn_gibs()
	new /obj/effect/decal/cleanable/insectguts(drop_location())
	playsound(drop_location(), 'sound/effects/blob/blobattack.ogg', 60, TRUE)

/mob/living/simple_animal/hostile/redgrub/Initialize(mapload)
	. = ..()
	var/datum/disease/advance/random/grub_virus = new(rand(2, 4), 8)
	if(!locate(/datum/symptom/parasite) in grub_virus.symptoms)
		grub_virus.symptoms += new /datum/symptom/parasite()
		grub_virus.Refresh()
	grub_diseases += grub_virus
	food = rand(15, 50)
	ADD_TRAIT(src, TRAIT_VENTCRAWLER_ALWAYS, INNATE_TRAIT)

/mob/living/simple_animal/hostile/redgrub/FindTarget(list/possible_targets, HasTargetsList = FALSE)
	. = ..()
	if(. && !CanAttack(.))
		return null

/mob/living/simple_animal/hostile/redgrub/Life(seconds_per_tick = SSMOBS_DT, times_fired)
	. = ..()
	if(stat != CONSCIOUS)
		return
	switch(food)
		if(-INFINITY to 0)
			death()
			return
		if(1 to 9)
			if(growthstage >= 2)
				shrink()
			else if(!target && !hibernating)
				togglehibernation()
		if(10 to 15)
			if(growthstage >= 2)
				shrink()
		if(16 to 24)
			if(growthstage >= 3)
				shrink()
		if(25 to 35)
			if(growthstage >= 3)
				shrink()
			if(growthstage <= 1)
				grow()
		if(36 to 49)
			if(growthstage <= 1)
				grow()
		if(50 to INFINITY)
			if(growthstage <= 2)
				grow()
	if(!hibernating && !target && food > 0)
		food--
	if(hibernationcounter >= 10 && !target && !hibernating)
		togglehibernation()
	else if(target && hibernating)
		togglehibernation()
	else
		hibernationcounter++

/mob/living/simple_animal/hostile/redgrub/proc/togglehibernation()
	if(hibernating)
		hibernating = FALSE
		AIStatus = AI_ON
		hibernationcounter = 0
		if(target)
			visible_message(span_warning("[src] uncurls and starts moving towards [target]."))
		else
			visible_message(span_warning("[src] uncurls."))
		update_grub_icons()
	else
		visible_message(span_warning("[src] curls up and stops moving."))
		icon_state = icon_dead
		icon_living = icon_dead
		hibernating = TRUE
		AIStatus = AI_OFF

/mob/living/simple_animal/hostile/redgrub/proc/update_grub_icons()
	icon_state = "grub_[growthstage]"
	icon_living = "grub_[growthstage]"
	icon_dead = "grub_[growthstage]_dead"

/mob/living/simple_animal/hostile/redgrub/proc/grow()
	if(growthstage >= 3)
		return FALSE
	growthstage++
	maxHealth += 4
	health = min(maxHealth, health + 4)
	melee_damage_lower += 3
	melee_damage_upper += 3
	update_grub_icons()
	return TRUE

/mob/living/simple_animal/hostile/redgrub/proc/shrink()
	if(growthstage <= 1)
		return FALSE
	growthstage--
	maxHealth = max(4, maxHealth - 4)
	health = min(maxHealth, health)
	melee_damage_lower = max(3, melee_damage_lower - 3)
	melee_damage_upper = max(3, melee_damage_upper - 3)
	update_grub_icons()
	return TRUE

/mob/living/simple_animal/hostile/redgrub/CanAttack(atom/the_target)
	if(isliving(the_target) && (isslime(the_target) || isslimetarget(the_target)))
		return ..()
	return FALSE

/mob/living/simple_animal/hostile/redgrub/proc/infest_slime(mob/living/basic/slime/slime_victim, swallowed = FALSE)
	if(QDELETED(slime_victim) || slime_victim.stat == DEAD)
		return
	var/datum/status_effect/slimegrub/existing = slime_victim.has_status_effect(/datum/status_effect/slimegrub)
	if(existing)
		existing.diseases |= grub_diseases
		existing.deathcounter -= (40 * growthstage)
		existing.spawnbonus += 1
	else
		var/datum/status_effect/slimegrub/new_status = slime_victim.apply_status_effect(/datum/status_effect/slimegrub)
		if(new_status)
			new_status.diseases |= grub_diseases
	if(swallowed)
		slime_victim.visible_message(
			span_warning("[slime_victim] swallows [src] whole!"),
			span_userdanger("[src] burrows into your cytoplasm when you bite it!"),
		)
	else
		slime_victim.visible_message(
			span_danger("[src] burrows straight into [slime_victim]'s cytoplasm!"),
			span_userdanger("[src] burrows into your cytoplasm!"),
		)
	playsound(slime_victim, 'sound/effects/blob/blobattack.ogg', 60, TRUE)
	qdel(src)

/mob/living/simple_animal/hostile/redgrub/attacked_by(obj/item/I, mob/living/user, list/modifiers, list/attack_modifiers)
	return ..()

/mob/living/simple_animal/hostile/redgrub/AttackingTarget(atom/attacked_target)
	. = ..()
	if(!.)
		return
	if(isslime(target))
		food += 10
		if(growthstage >= 3)
			infest_slime(target, swallowed = FALSE)
		return
	if(isslimetarget(target))
		var/mob/living/carbon/human/jelly_victim = target
		food += 10
		if(growthstage >= 3)
			jelly_victim.visible_message(
				span_danger("[src] begins burrowing into [jelly_victim]!"),
				span_userdanger("[src] is trying to burrow into your cytoplasm!"),
			)
			if(jelly_victim.try_inject(src) && do_after(src, 1.5 SECONDS, target = jelly_victim))
				for(var/datum/disease/grub_disease in grub_diseases)
					jelly_victim.ForceContractDisease(grub_disease)
				to_chat(jelly_victim, span_userdanger("[src] burrows into your cytoplasm!"))
				playsound(drop_location(), 'sound/effects/blob/blobattack.ogg', 60, TRUE)
				qdel(src)

/mob/living/simple_animal/hostile/redgrub/death(gibbed)
	if(!gibbed)
		for(var/i in 1 to growthstage)
			var/obj/item/food/meat/rawcutlet/grub/meat = new(drop_location())
			if(LAZYLEN(grub_diseases))
				meat.AddComponent(/datum/component/infective, grub_diseases)
	return ..()

/// When a basic slime attacks a redgrub, it swallows the parasite and becomes infested
/mob/living/basic/slime/on_slime_pre_attack(mob/living/basic/slime/our_slime, atom/target, proximity, modifiers)
	if(istype(target, /mob/living/simple_animal/hostile/redgrub))
		if(HAS_TRAIT(our_slime, TRAIT_PACIFISM))
			return COMPONENT_HOSTILE_NO_ATTACK
		var/mob/living/simple_animal/hostile/redgrub/grub = target
		grub.infest_slime(our_slime, swallowed = TRUE)
		return COMPONENT_HOSTILE_NO_ATTACK
	return ..()

/// Raw and cooked Redgrub cutlets
/obj/item/food/meat/rawcutlet/grub
	name = "redgrub cutlet"
	desc = "A tough, slimy cut of raw redgrub. Very toxic and likely infectious, yet delicious when cooked."
	icon = 'modular_zzveilbreak/icons/mob/redgrub.dmi'
	icon_state = "grubmeat"
	meat_type = "redgrub"
	bite_consumption = 1
	food_reagents = list(
		/datum/reagent/consumable/nutriment = 1,
		/datum/reagent/toxin/slimejelly = 2,
	)
	tastes = list("slime" = 1, "grub" = 1)
	foodtypes = RAW | MEAT | TOXIC

/obj/item/food/meat/rawcutlet/grub/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/cutlet/grub, rand(35 SECONDS, 50 SECONDS), TRUE, TRUE)

/obj/item/food/meat/rawcutlet/grub/make_microwaveable()
	AddElement(/datum/element/microwavable, /obj/item/food/meat/cutlet/grub)

/obj/item/food/meat/cutlet/grub
	name = "redgrub rind"
	desc = "Cooking redgrub meat causes it to pop, rendering it non-toxic, crunchy, and deliciously sweet."
	icon = 'modular_zzveilbreak/icons/mob/redgrub.dmi'
	icon_state = "grubsteak"
	bite_consumption = 1
	food_reagents = list(
		/datum/reagent/consumable/nutriment = 1,
		/datum/reagent/medicine/regen_jelly = 1,
	)
	tastes = list("jelly" = 1, "sweet meat" = 1, "oil" = 1)
	foodtypes = MEAT

/// Parasite virology symptom that gestates redgrubs in hosts
/datum/symptom/parasite
	name = "Parasitic Gestation"
	desc = "The virus gestates parasitic redgrub larvae inside the host's bloodstream, feeding on toxins and slime cytoplasm."
	stealth = -3
	resistance = -2
	stage_speed = -2
	transmittable = -2
	level = 8
	severity = 5
	symptom_delay = 3
	var/list/grubs = list()
	var/toxheal = FALSE
	threshold_descs = list(
		"Stealth 2" = "The gestating larvae consume toxins in the host's bloodstream.",
		"Stage Speed 6" = "More larvae are born, and they mature faster.",
	)

/datum/symptom/parasite/Start(datum/disease/advance/advanced_disease)
	. = ..()
	if(!.)
		return
	if(advanced_disease.totalStealth() >= 2)
		toxheal = TRUE
	if(advanced_disease.totalStageSpeed() >= 6)
		power = 2
	if(advanced_disease.affected_mob)
		RegisterSignal(advanced_disease.affected_mob, COMSIG_LIVING_DEATH, PROC_REF(on_host_death), override = TRUE)

/datum/symptom/parasite/End(datum/disease/advance/A)
	. = ..()
	var/mob/living/carbon/host = A?.affected_mob
	if(!istype(host))
		QDEL_LIST(grubs)
		return
	UnregisterSignal(host, COMSIG_LIVING_DEATH)
	host.remove_movespeed_modifier(/datum/movespeed_modifier/grub_virus)
	for(var/mob/living/simple_animal/hostile/redgrub/grub in grubs)
		host.visible_message(
			span_warning("[host] vomits up a disgusting grub!"),
			span_userdanger("You vomit a large, slithering grub!"),
		)
		host.Paralyze(grub.growthstage * 1 SECONDS)
		grub.forceMove(host.drop_location())
		if(grub.hibernating)
			grub.togglehibernation()
		playsound(host, 'sound/effects/splat.ogg', 50, TRUE)
	grubs.Cut()

/datum/symptom/parasite/proc/on_host_death(mob/living/carbon/host, gibbed)
	SIGNAL_HANDLER
	for(var/mob/living/simple_animal/hostile/redgrub/grub in grubs)
		grub.forceMove(host.drop_location())
		if(grub.hibernating)
			grub.togglehibernation()
		playsound(host, 'sound/effects/splat.ogg', 50, TRUE)
	grubs.Cut()
	if(!gibbed && isjellyperson(host))
		for(var/i in 1 to rand(1, 3))
			new /mob/living/simple_animal/hostile/redgrub(host.drop_location())
		host.visible_message(span_warning("[host] is eaten alive by a swarm of redgrubs!"))
		host.gib(DROP_ALL_REMAINS)

/datum/symptom/parasite/Activate(datum/disease/advance/advanced_disease)
	. = ..()
	if(!.)
		return
	var/mob/living/carbon/host = advanced_disease.affected_mob
	if(!istype(host))
		return
	switch(advanced_disease.stage)
		if(1, 2)
			if(host.stat != DEAD)
				to_chat(host, span_warning("[pick("You feel something crawling in your veins!", "You feel an unpleasant throbbing.", "You hear something squishy in your ear.")]"))
		if(3 to 5)
			var/slowdown = 0
			var/is_jelly = isjellyperson(host)
			for(var/mob/living/simple_animal/hostile/redgrub/grub in grubs.Copy())
				var/efficacy = grub.growthstage * 0.5
				if(grub.growthstage >= 3 || grub.patience <= 0 || grub.stat != CONSCIOUS)
					host.visible_message(
						span_warning("[host] vomits up a disgusting grub!"),
						span_userdanger("You vomit a large, slithering grub!"),
					)
					host.Paralyze(grub.growthstage * 1 SECONDS)
					playsound(host, 'sound/effects/splat.ogg', 50, TRUE)
					grub.forceMove(host.drop_location())
					if(grub.hibernating)
						grub.togglehibernation()
					grubs -= grub
					continue
				slowdown = min(3, slowdown + efficacy)
				if((host.get_tox_loss() > 0 && toxheal) || is_jelly)
					host.adjust_tox_loss(-efficacy, forced = TRUE)
					if(grub.growthstage < (advanced_disease.stage - 2))
						grub.food += 1 * power
					grub.patience = round(rand(60, 120) / max(1, power))
				else
					grub.patience--

			if(((host.get_tox_loss() > (LAZYLEN(grubs) * (30 / max(1, power)))) || is_jelly) && prob(10 * power) && (LAZYLEN(grubs) < power * 2))
				var/mob/living/simple_animal/hostile/redgrub/new_grub = new(null)
				new_grub.food = 10
				new_grub.grub_diseases |= advanced_disease
				if(!new_grub.hibernating)
					new_grub.togglehibernation()
				grubs += new_grub

			if(LAZYLEN(grubs) && prob(round(LAZYLEN(grubs) * (6 / max(1, power)))) && host.stat != DEAD)
				to_chat(host, span_warning("You feel something squirming inside of you!"))

			if(slowdown > 0.5)
				host.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/grub_virus, multiplicative_slowdown = slowdown - 0.5)
			else
				host.remove_movespeed_modifier(/datum/movespeed_modifier/grub_virus)
