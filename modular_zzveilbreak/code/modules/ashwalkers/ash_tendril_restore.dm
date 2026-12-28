// Restores Ashwalker home tendril passive healing when resting/standing nearby,
// full mutant bodypart & appearance restoration on interact/revival, and #97041 stat compatibility.

/obj/effect/mob_spawn/ghost_role/human/ash_walker
	allow_custom_character = GHOSTROLE_TAKE_PREFS_SPECIES | GHOSTROLE_TAKE_PREFS_APPEARANCE

/obj/structure/lavaland/ash_walker
	COOLDOWN_DECLARE(ashwalker_heal_cd)

/proc/restore_ashwalker_body(mob/living/carbon/human/target)
	if(!istype(target))
		return

	var/saved_name = target.real_name
	target.revive(ADMIN_HEAL_ALL)

	if(target.client?.prefs)
		target.client.prefs.safe_transfer_prefs_to_with_damage(target, visuals_only = TRUE)

	if(!isashwalker(target))
		target.set_species(/datum/species/lizard/ashwalker)
	else
		target.dna.species.regenerate_organs(target, target.dna.species, replace_current = TRUE)

	if(saved_name)
		target.fully_replace_character_name(null, saved_name)

	target.dna?.update_dna_identity()
	target.updateappearance()
	target.update_body()

/obj/structure/lavaland/ash_walker/process(seconds_per_tick)
	. = ..()
	for(var/mob/living/carbon/human/nearby_ashie in view(src, 2))
		if(IS_UNCONSCIOUS_OR_CRIT(nearby_ashie))
			continue
		if(!isashwalker(nearby_ashie) && !nearby_ashie.mind?.has_antag_datum(/datum/antagonist/ashwalker))
			continue
		var/heal_mult = (nearby_ashie.body_position == LYING_DOWN) ? 2.5 : 1.0
		nearby_ashie.heal_overall_damage(2 * heal_mult, 2 * heal_mult)
		nearby_ashie.adjustToxLoss(-2 * heal_mult)
		nearby_ashie.adjustOxyLoss(-3 * heal_mult)
		if(nearby_ashie.blood_volume < BLOOD_VOLUME_NORMAL)
			nearby_ashie.blood_volume = min(nearby_ashie.blood_volume + (5 * heal_mult), BLOOD_VOLUME_NORMAL)

/obj/structure/lavaland/ash_walker/attack_hand(mob/living/user, list/modifiers)
	if(!ishuman(user))
		return ..()

	var/mob/living/carbon/human/human_user = user
	if(isashwalker(human_user) || human_user.mind?.has_antag_datum(/datum/antagonist/ashwalker))
		if(!COOLDOWN_FINISHED(src, ashwalker_heal_cd))
			balloon_alert(human_user, "the tendril is still gathering strength...")
			return TRUE

		balloon_alert_to_viewers("[src] envelops [human_user] in warm, pulsing tendrils...")
		playsound(src, 'sound/effects/magic/enter_blood.ogg', 50, TRUE)
		if(!do_after(human_user, 3 SECONDS, target = src))
			balloon_alert(human_user, "interrupted!")
			return TRUE

		COOLDOWN_START(src, ashwalker_heal_cd, 10 SECONDS)
		restore_ashwalker_body(human_user)
		playsound(src, 'sound/effects/magic/exit_blood.ogg', 60, TRUE)
		to_chat(human_user, span_notice("The Necropolis tendril knits your flesh and restores your true form."))
		return TRUE

	return ..()

/obj/structure/lavaland/ash_walker/consume()
	for(var/mob/living/viewable_living in view(src, 1))
		if(viewable_living.loc == src)
			continue
		if(!IS_UNCONSCIOUS_OR_CRIT(viewable_living))
			continue

		if((isashwalker(viewable_living) || viewable_living.mind?.has_antag_datum(/datum/antagonist/ashwalker)) && (viewable_living.ckey || viewable_living.get_ghost(FALSE, TRUE)))
			viewable_living.unequip_everything()
			revive_ashwalker(viewable_living)
			return

	return ..()

/obj/structure/reviving_ashwalker_egg/do_revive()
	var/mob/living/living_inside = locate() in contents
	if(!living_inside)
		qdel(src)
		return

	if(ishuman(living_inside))
		restore_ashwalker_body(living_inside)
	else
		living_inside.revive(ADMIN_HEAL_ALL)

	living_inside.forceMove(get_turf(src))
	living_inside.mind?.grab_ghost()
	living_inside.balloon_alert_to_viewers("[living_inside] breaks out of [src]!")
	playsound(get_turf(src), 'sound/effects/magic/exit_blood.ogg', 75, TRUE)
	qdel(src)
