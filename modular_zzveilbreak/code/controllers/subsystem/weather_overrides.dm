// Modular weather interval overrides:
// Extends the interval between ashstorms to 10-20 minutes (including initial roundstart grace period)
// so solo miners on low-pop have ample time to clear ore vents between storms, while keeping barometers accurate.
#define VEILBREAK_ASHSTORM_COOLDOWN_LOWER (10 MINUTES)
#define VEILBREAK_ASHSTORM_COOLDOWN_UPPER (20 MINUTES)

/datum/controller/subsystem/weather/Initialize()
	. = ..()
	for(var/z in eligible_zlevels.Copy())
		var/list/possible_weather = eligible_zlevels[z]
		if(!islist(possible_weather) || !(/datum/weather/particle/ash_storm in possible_weather))
			continue
		eligible_zlevels -= z
		var/initial_delay = rand(VEILBREAK_ASHSTORM_COOLDOWN_LOWER, VEILBREAK_ASHSTORM_COOLDOWN_UPPER)
		next_hit_by_zlevel["[z]"] = addtimer(CALLBACK(src, PROC_REF(make_eligible), z, possible_weather), initial_delay, TIMER_UNIQUE|TIMER_STOPPABLE)

/datum/controller/subsystem/weather/fire(resumed = FALSE)
	var/list/pre_eligible = eligible_zlevels.Copy()
	. = ..()
	for(var/z in pre_eligible)
		if(z in eligible_zlevels)
			continue
		var/list/possible_weather = pre_eligible[z]
		if(!islist(possible_weather) || !(/datum/weather/particle/ash_storm in possible_weather))
			continue
		var/old_timer = next_hit_by_zlevel["[z]"]
		if(old_timer)
			deltimer(old_timer)
		var/rand_time = rand(VEILBREAK_ASHSTORM_COOLDOWN_LOWER, VEILBREAK_ASHSTORM_COOLDOWN_UPPER)
		next_hit_by_zlevel["[z]"] = addtimer(CALLBACK(src, PROC_REF(make_eligible), z, possible_weather), rand_time + initial(/datum/weather/particle/ash_storm::weather_duration_upper), TIMER_UNIQUE|TIMER_STOPPABLE)

/datum/controller/subsystem/weather/remove_weather_objects(list/old_objects, z_level)
	. = ..()
	var/alist/holders_by_plane = z_particles[z_level]
	if(isnull(holders_by_plane))
		return
	for(var/plane in holders_by_plane)
		if(QDELETED(holders_by_plane[plane]) || (holders_by_plane[plane] in old_objects))
			holders_by_plane -= plane

#undef VEILBREAK_ASHSTORM_COOLDOWN_LOWER
#undef VEILBREAK_ASHSTORM_COOLDOWN_UPPER
