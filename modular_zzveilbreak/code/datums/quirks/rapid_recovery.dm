#define TRAIT_RAPID_RECOVERY "rapid_recovery"

/datum/quirk/rapid_recovery
	name = "Rapid Recovery"
	desc = "Your body recovers and replenishes internal fluids at four times the normal rate, halving recovery cooldowns."
	value = 0
	gain_text = span_purple("You feel a surge of vitality as your recovery rate doubles.")
	lose_text = span_notice("Your recovery rate returns to normal.")
	medical_record_text = "Patient exhibits accelerated fluid regeneration and recovery."
	mob_trait = TRAIT_RAPID_RECOVERY
	icon = FA_ICON_BOLT
	erp_quirk = TRUE

/datum/status_effect/body_fluid_regen/vagina/tick(seconds_between_ticks)
	. = ..()
	if(!QDELETED(src) && !QDELETED(owner) && HAS_TRAIT(owner, TRAIT_RAPID_RECOVERY))
		..()
		..()
		..()

/datum/status_effect/body_fluid_regen/testes/tick(seconds_between_ticks)
	. = ..()
	if(!QDELETED(src) && !QDELETED(owner) && HAS_TRAIT(owner, TRAIT_RAPID_RECOVERY))
		..()
		..()
		..()

/datum/status_effect/body_fluid_regen/breasts/tick(seconds_between_ticks)
	. = ..()
	if(!QDELETED(src) && !QDELETED(owner) && HAS_TRAIT(owner, TRAIT_RAPID_RECOVERY))
		..()
		..()
		..()

/mob/living/climax(manual = TRUE, mob/living/partner = null, datum/interaction/climax_interaction = null, interaction_position = null)
	var/prev_refractory = refractory_period
	. = ..()
	if(HAS_TRAIT(src, TRAIT_RAPID_RECOVERY) && refractory_period > prev_refractory && refractory_period > REALTIMEOFDAY)
		var/remaining = refractory_period - REALTIMEOFDAY
		refractory_period = REALTIMEOFDAY + (remaining * 0.5)

/datum/status_effect/climax_cooldown/on_apply()
	. = ..()
	if(. && !QDELETED(owner) && HAS_TRAIT(owner, TRAIT_RAPID_RECOVERY))
		duration = world.time + ((duration - world.time) * 0.5)
