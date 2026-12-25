#ifndef SLEEPER_AGENT
#define SLEEPER_AGENT 0
#endif
#ifndef FULLY_ENTHRALLED
#define FULLY_ENTHRALLED 3
#endif

// Overrides R.U.T.T. to rapidly fill the Interact With pleasure bar (preventing old-verb dryfires)
// and restores classic slow-metabolizing, gradual-onset MKUltra behavior.

/datum/reagent/drug/aphrodisiac/rutt
	maximum_pleasure = 48

/datum/reagent/drug/aphrodisiac/rutt/on_mob_life(mob/living/carbon/human/exposed_mob, seconds_per_tick, times_fired)
	if(!ishuman(exposed_mob))
		return ..()
	if(!(exposed_mob.client?.prefs.read_preference(/datum/preference/toggle/erp/aphro)))
		return ..()
	if(exposed_mob.has_status_effect(/datum/status_effect/climax) || !exposed_mob?.client?.prefs?.read_preference(/datum/preference/toggle/erp))
		return ..()

	var/lust_tolerance = exposed_mob.dna?.features?["lust_tolerance"] || 1
	var/arousal_gain = max(arousal_adjust_amount * 2, 10) * seconds_per_tick
	exposed_mob.adjust_arousal(arousal_gain)

	var/pleasure_gain = clamp(14 + (current_cycle * 3), 14, maximum_pleasure) * lust_tolerance * seconds_per_tick
	exposed_mob.adjust_pleasure(pleasure_gain)

	switch(current_cycle)
		if(3)
			to_chat(exposed_mob, span_userlove("A hot wave of R.U.T.T. surges through your body..."))
		if(8)
			to_chat(exposed_mob, span_userlove("Your pleasure spikes uncontrollably, pushing you right to the edge!"))

	if(current_cycle >= 6 && SPT_PROB(20, seconds_per_tick))
		exposed_mob.try_lewd_autoemote(pick("drool", "shiver", "twitch"))

	// Deliberately never call exposed_mob.climax(manual = FALSE) so adjust_pleasure() triggers a full climax.
	var/saved_cycle = current_cycle
	current_cycle = 1
	. = ..()
	current_cycle = saved_cycle

// Classic slow-metabolizing, gradual-onset MKUltra overrides
/datum/reagent/mkultra
	metabolization_rate = REAGENTS_METABOLISM * 0.15

/datum/reagent/mkultra/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	if(purity < 0.5 || isnull(data["enchanter"]))
		metabolization_rate = 1
		return ..()
	metabolization_rate = initial(metabolization_rate)
	if(affected_mob != data["enchanter"])
		var/datum/status_effect/mkultra/status = affected_mob.has_status_effect(/datum/status_effect/mkultra)
		if(!status)
			affected_mob.apply_status_effect(/datum/status_effect/mkultra, data["enchanter"], FALSE, 20)
		else if(status.progress < 400)
			// Slow gradual buildup instead of jumping all at once
			status.progress += (0.35 * seconds_per_tick)
	return ..()

/datum/status_effect/mkultra/on_creation(mob/living/new_owner, mob/enchanter, mindshield = FALSE, progrogress_override = 20, permanent = FALSE, blacklist, title)
	. = ..()
	if(!permanent && progrogress_override == 50)
		progress = 20

/datum/status_effect/mkultra/tick(seconds_between_ticks)
	// Keep passive progression gradual so MKUltra creeps in slowly over time
	var/prev_progress = progress
	. = ..()
	if(!permanent && progress > prev_progress)
		var/gained = progress - prev_progress
		progress = prev_progress + (gained * 0.55)

/datum/status_effect/chem/enthrall/tick(seconds_between_ticks)
	var/prev_tally = enthrall_tally
	. = ..()
	if(QDELETED(src) || QDELETED(owner))
		return
	// Remove fast automatic decay when the reagent finishes metabolizing so it lingers until resisted
	if(!owner.reagents.has_reagent(/datum/reagent/mkultra) && !HAS_TRAIT(owner, TRAIT_PET_SKILLCHIP))
		if(phase < FULLY_ENTHRALLED && phase != SLEEPER_AGENT)
			delta_resist = max(0, delta_resist - 2)
	// Slow down rapid tally jumps so enthralment takes hold gradually
	if(enthrall_tally > prev_tally)
		var/delta = enthrall_tally - prev_tally
		enthrall_tally = prev_tally + round(delta * 0.45, 0.1)

#undef SLEEPER_AGENT
#undef FULLY_ENTHRALLED
