// Modular ore vent overrides:
// 1) Prevents ore vents from spawning too close together or double-triggering overlapping wave defenses.
// 2) Tunes wave counts (3 small / 5 medium / 7 large) for solo miners on low-pop between ashstorms.
#define ORE_VENT_MIN_SPACING 10
#define ORE_VENT_ACTIVE_WAVE_EXCLUSION 6
#define VEILBREAK_VENT_WAVES_SMALL 3
#define VEILBREAK_VENT_WAVES_MEDIUM 5
#define VEILBREAK_VENT_WAVES_LARGE 7

/obj/structure/ore_vent
	var/wave_starting = FALSE
	wave_timer = VEILBREAK_VENT_WAVES_SMALL

/obj/structure/ore_vent/vent_size_setup(random = FALSE, force_size, map_loading)
	. = ..()
	switch(boulder_size)
		if(BOULDER_SIZE_LARGE)
			wave_timer = VEILBREAK_VENT_WAVES_LARGE
		if(BOULDER_SIZE_MEDIUM)
			wave_timer = VEILBREAK_VENT_WAVES_MEDIUM
		else
			wave_timer = VEILBREAK_VENT_WAVES_SMALL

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
#undef VEILBREAK_VENT_WAVES_SMALL
#undef VEILBREAK_VENT_WAVES_MEDIUM
#undef VEILBREAK_VENT_WAVES_LARGE
