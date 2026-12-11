// Veilbreak modular item: Voidshard

#define VOIDSHARD_PRIMED_OUTLINE_FILTER "voidshard_primed_outline"
#define VOIDSHARD_DETONATION_DELAY (10 SECONDS)
#define VOIDSHARD_WARN_STAGE_INITIAL 1
#define VOIDSHARD_WARN_STAGE_MID 2
#define VOIDSHARD_WARN_STAGE_CRITICAL 3
#define VOIDSHARD_WARN_STAGE_IMMINENT 4

/obj/item/voidshard
	name = "Voidshard"
	desc = "One of the big reasons why the company is here. You can feel that it both sucks the light around and glows faintly. Wonder why they want it?"
	icon = 'modular_zzveilbreak/icons/item_icons/voidshard.dmi'
	icon_state = "voidshard"
	w_class = WEIGHT_CLASS_TINY // Small item
	light_range = 1.5 // Faint glow radius
	light_power = 0.5 // Faint glow intensity
	light_color = "#8a2be2" // Soft purple glow
	/// Whether this voidshard is currently primed to detonate.
	var/bomb_primed = FALSE
	/// How long after priming before this voidshard detonates.
	var/det_time = VOIDSHARD_DETONATION_DELAY
	/// World time when a primed voidshard will detonate.
	var/target_time = 0
	/// Active stoppable timer IDs for detonation and warning stages.
	var/list/timers

/obj/item/voidshard/Destroy()
	clear_priming_state()
	return ..()

/obj/item/voidshard/examine(mob/user)
	. = ..()
	if(bomb_primed)
		var/remaining = max(1, ceil((target_time - world.time) / 10))
		. += span_userdanger("IT IS VIOLENTLY DESTABILIZING AND ABOUT TO EXPLODE IN ~[remaining] SECOND[remaining == 1 ? "" : "S"]! Activate it in hand to stabilize it!")
	else
		. += span_warning("It hums faintly with volatile void energy — striking it or activating it in hand looks dangerous.")

GAME_VERB_SRC_DESC(/obj/item/voidshard, prime_bomb, usr, "Prime Voidshard Bomb", "Begin the unstable void reaction. Detonates after a short delay.", "Object")
	if(!usr.can_perform_action(src, FORBID_TELEKINESIS_REACH))
		return
	if(bomb_primed)
		to_chat(usr, span_danger("\The [src] is already primed!"))
		return
	prime(usr)

// Explode if hit by anything
/obj/item/voidshard/attackby(obj/item/attacking_item, mob/user, list/modifiers, list/attack_modifiers)
	if(..())
		return TRUE
	if(bomb_primed)
		to_chat(user, span_userdanger("\The [src] is already violently destabilizing!"))
		return TRUE
	prime(user, struck = TRUE)
	return TRUE

// Activate in-hand with use item action
/obj/item/voidshard/attack_self(mob/user, modifiers)
	if(..())
		return TRUE
	if(bomb_primed)
		stabilize(user)
	else
		prime(user)
	return TRUE

/// Begins the unstable void reaction and schedules escalating warnings and detonation.
/obj/item/voidshard/proc/prime(mob/user, struck = FALSE)
	if(bomb_primed || QDELETED(src))
		return FALSE
	bomb_primed = TRUE
	target_time = world.time + det_time
	if(user)
		add_fingerprint(user)
	log_bomber(user, struck ? "struck and primed a" : "primed a", src, "for detonation")
	LAZYADD(timers, addtimer(CALLBACK(src, PROC_REF(detonate)), det_time, TIMER_STOPPABLE))
	trigger_warning_stage(VOIDSHARD_WARN_STAGE_INITIAL, user, struck)
	return TRUE

/// Halts an active void reaction and restores normal appearance and lighting.
/obj/item/voidshard/proc/stabilize(mob/user)
	if(!bomb_primed)
		return FALSE
	clear_priming_state()
	if(user)
		add_fingerprint(user)
	log_bomber(user, "stabilized a primed", src, message_admins = FALSE)
	playsound(src, 'sound/effects/magic/void_deflect1.ogg', 65, TRUE)
	balloon_alert_to_viewers("stabilized")
	if(user)
		user.visible_message(
			span_notice("[user] stabilizes \the [src]. Its violent vibration subsides."),
			self_message = span_notice("You stabilize \the [src]. It stops vibrating."),
			blind_message = span_hear("A sharp void whine abruptly dies down."),
		)
	else
		var/atom/carrier = get_atom_on_turf(src) || src
		carrier.visible_message(
			span_notice("\The [src] stabilizes and stops vibrating."),
			blind_message = span_hear("A sharp void whine abruptly dies down."),
		)
	return TRUE

/// Clears timers, filters, animations, and lighting overrides associated with priming.
/obj/item/voidshard/proc/clear_priming_state()
	bomb_primed = FALSE
	target_time = 0
	for(var/id in timers)
		deltimer(id)
	LAZYCLEARLIST(timers)
	remove_filter(VOIDSHARD_PRIMED_OUTLINE_FILTER)
	animate(src, transform = matrix(), time = 0)
	set_light(initial(light_range), initial(light_power), initial(light_color))

/// Detonates the primed voidshard if still active.
/obj/item/voidshard/proc/detonate()
	if(!bomb_primed || QDELETED(src))
		return
	clear_priming_state()
	var/turf/epicenter = get_turf(src)
	if(epicenter)
		new /obj/effect/temp_visual/void_tear(epicenter)
		apply_void_blast_damage(epicenter)
		explosion(src, devastation_range = 0, heavy_impact_range = 4, light_impact_range = 6, flame_range = 0)
	if(!QDELETED(src))
		qdel(src)

/// Applies non-gibbing blast damage near the epicenter so close targets are crit or killed intact.
/obj/item/voidshard/proc/apply_void_blast_damage(turf/epicenter)
	for(var/mob/living/victim in view(2, epicenter))
		if(QDELETED(victim) || victim.stat == DEAD || HAS_TRAIT(victim, TRAIT_BOMBIMMUNE))
			continue
		var/dist = get_dist(epicenter, victim)
		var/damage = 0
		switch(dist)
			if(0)
				damage = 50
			if(1)
				damage = 35
			if(2)
				damage = 15
			else
				continue
		var/armor = clamp(victim.getarmor(null, BOMB), 0, 100)
		damage = round(damage * (1 - armor * 0.005))
		if(damage > 0)
			victim.take_overall_damage(damage, damage)
		to_chat(victim, span_userdanger("A violent surge of unstable void energy tears through you!"))

/// Sends a warning message to everyone who can see or hear the shard or its carrier.
/obj/item/voidshard/proc/broadcast_warning(message, self_message, blind_message, mob/user)
	var/atom/carrier = get_atom_on_turf(src)
	if(!carrier)
		return
	if(carrier == src)
		if(user && self_message)
			visible_message(message, blind_message = blind_message, ignored_mobs = list(user))
			to_chat(user, self_message)
		else
			visible_message(message, blind_message = blind_message)
	else if(ismob(carrier))
		carrier.visible_message(message, self_message = self_message || message, blind_message = blind_message)
	else
		carrier.visible_message(message, blind_message = blind_message)

/// Updates light, outline glow, and shake animation intensity for the given warning stage.
/obj/item/voidshard/proc/apply_primed_visuals(stage)
	var/l_range = 3.5
	var/l_power = 2
	var/l_color = "#c832ff"
	var/size = 2
	var/time = 0.4 SECONDS
	var/scale = 1.06
	var/shift = 1
	var/duration = 0.15 SECONDS

	switch(stage)
		if(VOIDSHARD_WARN_STAGE_MID)
			l_range = 4.5
			l_power = 3
			l_color = "#ff2a85"
			size = 2
			time = 0.25 SECONDS
			scale = 1.12
			shift = 1.5
			duration = 0.1 SECONDS
		if(VOIDSHARD_WARN_STAGE_CRITICAL)
			l_range = 6
			l_power = 4.5
			l_color = "#ff1133"
			size = 3
			time = 0.12 SECONDS
			scale = 1.2
			shift = 2
			duration = 0.06 SECONDS
		if(VOIDSHARD_WARN_STAGE_IMMINENT)
			l_range = 7
			l_power = 6
			l_color = "#ffffff"
			size = 3
			time = 0.08 SECONDS
			scale = 1.28
			shift = 2.5
			duration = 0.05 SECONDS

	set_light(l_range, l_power, l_color)
	remove_filter(VOIDSHARD_PRIMED_OUTLINE_FILTER)
	add_filter(VOIDSHARD_PRIMED_OUTLINE_FILTER, 2, outline_filter(size = size, color = l_color))
	var/outline = get_filter(VOIDSHARD_PRIMED_OUTLINE_FILTER)
	if(outline)
		animate(outline, alpha = 255, time = time, loop = -1)
		animate(alpha = 80, time = time)

	var/matrix/M = matrix()
	M.Scale(scale)
	M.Translate(shift, shift * 0.5)
	var/matrix/N = matrix()
	N.Scale(max(0.85, 2 - scale))
	N.Translate(-shift, -shift * 0.5)
	animate(src, transform = M, time = duration, loop = -1)
	animate(transform = N, time = duration)

/// Emits escalating visual, audio, balloon, and chat alerts leading up to detonation.
/obj/item/voidshard/proc/trigger_warning_stage(stage, mob/user, struck = FALSE)
	if(!bomb_primed || QDELETED(src))
		return
	apply_primed_visuals(stage)

	var/remaining = max(1, round((target_time - world.time) / 10))
	var/turf/T = get_turf(src)
	var/atom/carrier = get_atom_on_turf(src)
	var/prefix = (carrier && carrier != src) ? (ismob(carrier) ? " on [carrier]" : " inside [carrier]") : ""

	switch(stage)
		if(VOIDSHARD_WARN_STAGE_INITIAL)
			if(T)
				do_sparks(3, FALSE, T)
			playsound(src, 'sound/effects/magic/cosmic_energy.ogg', 80, TRUE, extrarange = 3)
			balloon_alert_to_viewers("DESTABILIZING! ([remaining]s)")
			var/action = struck ? "vibrates violently as it's struck and begins to destabilize" : "begins vibrating ominously and flaring with unstable void energy"
			var/message = span_userdanger("\The [src][prefix] [action]! IT IS GOING TO EXPLODE in [remaining] seconds!")
			var/self_message = span_userdanger("\The [src] [action]! IT IS GOING TO EXPLODE in [remaining] seconds! Activate it in your hand to stabilize it!")
			var/blind_message = span_hear("You hear a sharp, escalating void hum nearby!")
			broadcast_warning(message, self_message, blind_message, user)
			LAZYADD(timers, addtimer(CALLBACK(src, PROC_REF(trigger_warning_stage), VOIDSHARD_WARN_STAGE_MID), det_time * 0.4, TIMER_STOPPABLE))

		if(VOIDSHARD_WARN_STAGE_MID)
			if(T)
				do_sparks(4, FALSE, T)
				new /obj/effect/temp_visual/void_tear(T)
			playsound(src, 'sound/items/weapons/armbomb.ogg', 85, TRUE, extrarange = 4)
			playsound(src, 'sound/effects/magic/cosmic_energy.ogg', 75, TRUE, extrarange = 3)
			balloon_alert_to_viewers("GOING CRITICAL! ([remaining]s)")
			broadcast_warning(
				span_userdanger("\The [src][prefix] flares blindingly crimson and crackles with rift energy — [remaining] SECONDS TO DETONATION!"),
				span_userdanger("\The [src] flares blindingly crimson in your grasp — [remaining] SECONDS TO DETONATION! Activate it in hand or throw it!"),
				span_hear("You hear frantic, rising void crackles nearby!"),
			)
			LAZYADD(timers, addtimer(CALLBACK(src, PROC_REF(trigger_warning_stage), VOIDSHARD_WARN_STAGE_CRITICAL), det_time * 0.3, TIMER_STOPPABLE))

		if(VOIDSHARD_WARN_STAGE_CRITICAL)
			if(T)
				do_sparks(6, FALSE, T)
				new /obj/effect/temp_visual/void_tear(T)
			playsound(src, 'sound/effects/magic/lightning_chargeup.ogg', 95, TRUE, extrarange = 5)
			balloon_alert_to_viewers("DETONATING IN [remaining]s!")
			broadcast_warning(
				span_userdanger("CRITICAL: \The [src][prefix] SHRIEKS AS IT NEARS DETONATION ([remaining] SECONDS)!"),
				span_userdanger("CRITICAL: \The [src] SHRIEKS IN YOUR HAND — DETONATING IN [remaining] SECONDS!"),
				span_userdanger("A deafening void shriek tears through the air — something is about to explode!"),
			)
			LAZYADD(timers, addtimer(CALLBACK(src, PROC_REF(trigger_warning_stage), VOIDSHARD_WARN_STAGE_IMMINENT), det_time * 0.2, TIMER_STOPPABLE))

		if(VOIDSHARD_WARN_STAGE_IMMINENT)
			if(T)
				new /obj/effect/temp_visual/void_tear(T)
			playsound(src, 'sound/machines/beep/triple_beep.ogg', 100, FALSE, extrarange = 5)
			balloon_alert_to_viewers("DETONATING NOW!")

#undef VOIDSHARD_PRIMED_OUTLINE_FILTER
#undef VOIDSHARD_DETONATION_DELAY
#undef VOIDSHARD_WARN_STAGE_INITIAL
#undef VOIDSHARD_WARN_STAGE_MID
#undef VOIDSHARD_WARN_STAGE_CRITICAL
#undef VOIDSHARD_WARN_STAGE_IMMINENT
