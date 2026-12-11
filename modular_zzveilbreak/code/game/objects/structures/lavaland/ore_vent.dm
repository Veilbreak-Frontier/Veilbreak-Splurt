//this fixes ore vents spawning too close together and double-triggering or overlapping wave defenses
#define ORE_VENT_MIN_SPACING 10
#define ORE_VENT_ACTIVE_WAVE_EXCLUSION 6

/obj/structure/ore_vent
	var/wave_starting = FALSE

/obj/structure/ore_vent/pre_wave_defense(mob/user, spawn_drone = TRUE, mech_scan = FALSE)
	if(wave_starting || !COOLDOWN_FINISHED(src, wave_cooldown) || node)
		return FALSE
	if(has_nearby_active_wave())
		balloon_alert(user, "nearby vent active!")
		return FALSE
	wave_starting = TRUE
	. = ..()
	wave_starting = FALSE

/obj/structure/ore_vent/proc/has_nearby_active_wave()
	for(var/obj/structure/ore_vent/other in range(ORE_VENT_ACTIVE_WAVE_EXCLUSION, src))
		if(other == src)
			continue
		if(other.wave_starting || other.node || !COOLDOWN_FINISHED(other, wave_cooldown))
			return TRUE
	return FALSE

/obj/structure/ore_vent/boss/handle_wave_conclusion()
	node = new /mob/living/basic/node_drone(loc)
	node.arrive(src)
	SSblackbox.record_feedback("tally", "ore_vent_mobs_killed", 1, summoned_boss)
	COOLDOWN_RESET(src, wave_cooldown)
	return ..()

/obj/structure/ore_vent/random/Initialize(mapload)
	if(!unique_vent)
		for(var/obj/structure/ore_vent/other in range(ORE_VENT_MIN_SPACING, src))
			if(other != src && !QDELETED(other))
				SSore_generation.possible_vents -= src
				return INITIALIZE_HINT_QDEL
	return ..()

#undef ORE_VENT_MIN_SPACING
#undef ORE_VENT_ACTIVE_WAVE_EXCLUSION
