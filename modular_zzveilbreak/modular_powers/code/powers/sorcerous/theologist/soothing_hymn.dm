/*
	Passively heals nearby listeners' brute, burn, and toxin damage while the user plays a song on an actual musical instrument.
	Does not heal the performer, does not generate or cost Piety, and excludes non-instruments (jukeboxes, headphones, circuit-autoplayed synths, internal vocal synths, etc.).
*/
/datum/power/theologist/soothing_hymn
	name = "Soothing Hymn"
	desc = "Your convictions carry through every melody you perform. While playing a song on a handheld or stationary musical instrument, other living creatures within 7 tiles who can hear your music passively heal up to 0.6 total damage per second, split evenly across brute, burn, and toxin damage.\
	\nDoes not heal yourself or synthetic bodyparts, does not work with jukeboxes, headphones, or automated playback, and neither generates nor costs Piety. Scales with healing modifiers."
	security_record_text = "Subject's live instrumental performances gradually mend the physical injuries and toxins of nearby listeners."
	security_threat = POWER_THREAT_MINOR
	value = 3
	power_flags = POWER_HUMAN_ONLY | POWER_PROCESSES | POWER_HEALING

	required_powers = list(/datum/power/theologist_root)
	required_allow_subtypes = TRUE

	menu_icon = 'icons/obj/art/musician.dmi'
	menu_icon_state = "holy_violin"

	/// Base total healing per second granted to each eligible listener before healing modifiers.
	var/healing_amount = 0.6
	/// Maximum hearing distance (in tiles from the instrument) for listeners to receive healing.
	var/target_range = 7
	/// Currently active instrument songs being played directly by power_holder.
	var/list/datum/song/songs
	/// Musical note particle effect displayed on power_holder while actively performing.
	var/obj/effect/abstract/particle_holder/particle_holder

/datum/power/theologist/soothing_hymn/add(client/client_source)
	. = ..()
	RegisterSignal(power_holder, COMSIG_ATOM_STARTING_INSTRUMENT, PROC_REF(on_starting_instrument))
	RegisterSignal(power_holder, COMSIG_ATOM_DISPEL, PROC_REF(on_dispel))

/datum/power/theologist/soothing_hymn/post_add()
	. = ..()
	if(!power_holder)
		return
	for(var/datum/song/song as anything in SSinstruments?.songs)
		if(is_valid_song(song, check_player = TRUE))
			track_song(song)

/datum/power/theologist/soothing_hymn/remove()
	clear_tracked_songs()
	QDEL_NULL(particle_holder)
	if(power_holder)
		UnregisterSignal(power_holder, list(
			COMSIG_ATOM_STARTING_INSTRUMENT,
			COMSIG_ATOM_DISPEL,
		))
	return ..()

/datum/power/theologist/soothing_hymn/should_process()
	. = ..()
	if(!.)
		return FALSE
	return LAZYLEN(songs) > 0

/// Checks whether an atom is a genuine handheld or stationary musical instrument (excluding headphones, jukeboxes, internal synths, etc.).
/datum/power/theologist/soothing_hymn/proc/is_valid_instrument(atom/target)
	if(QDELETED(target))
		return FALSE
	if(istype(target, /obj/item/instrument))
		if(istype(target, /obj/item/instrument/piano_synth/headphones))
			return FALSE
		return TRUE
	if(istype(target, /obj/structure/musician))
		return TRUE
	return FALSE

/// Returns TRUE if the compiled song contains at least one playable note rather than only silent rests.
/datum/power/theologist/soothing_hymn/proc/song_has_notes(datum/song/song)
	if(!length(song?.compiled_chords))
		return FALSE
	for(var/list/chord as anything in song.compiled_chords)
		if(length(chord) > 1)
			return TRUE
	return FALSE

/// Validates that a song is actively playing from a real instrument and (after startup) played by power_holder rather than an automated circuit.
/datum/power/theologist/soothing_hymn/proc/is_valid_song(datum/song/song, check_player = TRUE)
	if(QDELETED(song) || !song.playing || song.volume <= 0)
		return FALSE
	if(check_player && song.music_player != power_holder)
		return FALSE
	if(!is_valid_instrument(song.parent))
		return FALSE
	if(!song_has_notes(song))
		return FALSE
	return TRUE

/// Starts tracking a newly played instrument song on power_holder.
/datum/power/theologist/soothing_hymn/proc/on_starting_instrument(datum/source, datum/song/starting_song)
	SIGNAL_HANDLER
	if(!is_valid_song(starting_song, check_player = FALSE))
		return
	track_song(starting_song)

/// Registers stop/deletion hooks for a validated song and refreshes processing/VFX.
/datum/power/theologist/soothing_hymn/proc/track_song(datum/song/song)
	if(song in songs)
		return
	LAZYADD(songs, song)
	RegisterSignal(song.parent, COMSIG_INSTRUMENT_END, PROC_REF(on_instrument_end), override = TRUE)
	RegisterSignal(song.parent, COMSIG_QDELETING, PROC_REF(on_instrument_qdeleting), override = TRUE)
	update_process()
	update_particles()

/// Stops tracking a song and unregisters signals from its instrument if no other tracked song uses it.
/datum/power/theologist/soothing_hymn/proc/untrack_song(datum/song/song)
	if(!(song in songs))
		return
	var/atom/parent = song?.parent
	LAZYREMOVE(songs, song)
	if(parent)
		UnregisterSignal(parent, list(COMSIG_INSTRUMENT_END, COMSIG_QDELETING))
	update_process()
	update_particles()

/// Clears all tracked songs when the power is removed.
/datum/power/theologist/soothing_hymn/proc/clear_tracked_songs()
	if(!LAZYLEN(songs))
		return
	for(var/datum/song/song as anything in songs.Copy())
		if(song?.parent)
			UnregisterSignal(song.parent, list(COMSIG_INSTRUMENT_END, COMSIG_QDELETING))
	songs = null

/// Signal handler when a tracked instrument finishes or stops playing.
/datum/power/theologist/soothing_hymn/proc/on_instrument_end(atom/source, finished)
	SIGNAL_HANDLER
	for(var/datum/song/song as anything in songs?.Copy())
		if(QDELETED(song) || song.parent == source || !song.playing)
			untrack_song(song)

/// Signal handler when a tracked instrument is deleted.
/datum/power/theologist/soothing_hymn/proc/on_instrument_qdeleting(atom/source)
	SIGNAL_HANDLER
	for(var/datum/song/song as anything in songs?.Copy())
		if(QDELETED(song) || song.parent == source)
			untrack_song(song)

/// Dispelling the performer interrupts their active hymn immediately.
/datum/power/theologist/soothing_hymn/proc/on_dispel(datum/source, atom/dispeller)
	SIGNAL_HANDLER
	if(!can_perform_hymn())
		return NONE
	var/stopped = FALSE
	for(var/datum/song/song as anything in songs?.Copy())
		if(!QDELETED(song) && song.playing && song.music_player == power_holder)
			song.stop_playing(FALSE)
			stopped = TRUE
		untrack_song(song)
	if(!stopped)
		return NONE
	to_chat(power_holder, span_warning("Your hymn abruptly falls flat as its restorative resonance is dispelled!"))
	return DISPEL_RESULT_DISPELLED

/// Returns TRUE while the holder is conscious, unincapacitated, unsilenced, and actively playing at least one tracked instrument.
/datum/power/theologist/soothing_hymn/proc/can_perform_hymn()
	if(QDELETED(power_holder) || !LAZYLEN(songs))
		return FALSE
	if(power_holder.stat >= SOFT_CRIT || power_holder.incapacitated || HAS_TRAIT(power_holder, TRAIT_RESONANCE_SILENCED))
		return FALSE
	return TRUE

/// Shows or hides subtle holy note particles while actively performing a restorative hymn.
/datum/power/theologist/soothing_hymn/proc/update_particles()
	if(can_perform_hymn())
		if(QDELETED(particle_holder))
			particle_holder = new(power_holder, /particles/musical_notes/holy)
	else if(!QDELETED(particle_holder))
		QDEL_NULL(particle_holder)
	else
		particle_holder = null

/datum/power/theologist/soothing_hymn/process(seconds_per_tick)
	if(!can_perform_hymn())
		update_particles()
		return

	var/list/mob/living/targets = list()
	for(var/datum/song/song as anything in songs?.Copy())
		if(!is_valid_song(song, check_player = TRUE))
			untrack_song(song)
			continue

		// Skip prolonged multi-second silent rests so 1-note + long-silence songs cannot heal silently.
		var/count = length(song.compiled_chords)
		var/index = song.current_chord > 1 ? (song.current_chord - 1) : count
		if(index >= 1 && index <= count)
			var/list/chord = song.compiled_chords[index]
			if(length(chord) <= 1 && (song.elapsed_delay * world.tick_lag) > 3 SECONDS)
				continue

		if((world.time - MUSICIAN_HEARCHECK_MINDELAY) > song.last_hearcheck)
			song.do_hearcheck()

		for(var/mob/M as anything in song.hearing_mobs)
			if(!isliving(M) || M == power_holder || (M in targets))
				continue
			var/dist = song.hearing_mobs[M]
			if(dist > target_range)
				continue
			var/mob/living/listener = M
			if(listener.stat == DEAD || !listener.can_hear())
				continue
			if(issilicon(listener))
				continue
			if(!iscarbon(listener) && (listener.mob_biotypes & (MOB_ROBOTIC | MOB_SPIRIT)))
				continue
			if(listener.can_block_resonance(charge_cost = 0))
				continue
			targets += listener

	update_particles()
	if(!length(targets))
		return

	for(var/mob/living/listener as anything in targets)
		var/healing_multiplier = get_healing_multiplier(listener)
		if(healing_multiplier <= 0)
			continue
		heal_listener(listener, healing_amount * healing_multiplier * seconds_per_tick)

/// Computes combined additive and multiplicative healing modifiers for a listener.
/datum/power/theologist/soothing_hymn/proc/get_healing_multiplier(mob/living/target)
	var/healing_multiplier = 1
	if(!(power_flags & POWER_HEALING) || !power_holder)
		return healing_multiplier

	var/list/additive_healing_modifiers = list()
	var/list/multiplicative_healing_modifiers = list()
	SEND_SIGNAL(power_holder, COMSIG_POWER_HEALING_MODIFIERS, target, additive_healing_modifiers, multiplicative_healing_modifiers)

	for(var/additive_healing_modifier in additive_healing_modifiers)
		healing_multiplier += additive_healing_modifier

	var/combined_multiplicative_factor = 1
	for(var/multiplicative_healing_modifier in multiplicative_healing_modifiers)
		combined_multiplicative_factor *= (1 + multiplicative_healing_modifier)
	healing_multiplier *= combined_multiplicative_factor

	return max(0, healing_multiplier)

/// Distributes the tick's healing budget across damaged organic brute, organic burn, and toxin tracks without wasting excess budget.
/datum/power/theologist/soothing_hymn/proc/heal_listener(mob/living/listener, remaining)
	if(!listener || remaining <= 0 || HAS_TRAIT(listener, TRAIT_GODMODE))
		return 0

	var/brute_damage = 0
	var/burn_damage = 0
	if(iscarbon(listener))
		var/mob/living/carbon/C = listener
		for(var/obj/item/bodypart/BP as anything in C.get_bodyparts())
			if(!(BP.bodytype & BODYTYPE_ORGANIC))
				continue
			brute_damage += BP.brute_dam
			burn_damage += BP.burn_dam
	else
		brute_damage = listener.getBruteLoss()
		burn_damage = listener.getFireLoss()

	var/tox_damage = listener.getToxLoss()
	if(brute_damage <= 0 && burn_damage <= 0 && tox_damage <= 0)
		return 0

	var/brute_to_heal = 0
	var/burn_to_heal = 0
	var/damage = 0
	for(var/i in 1 to 3)
		var/count = (brute_damage > brute_to_heal) + (burn_damage > burn_to_heal) + (tox_damage > damage)
		if(!count || remaining <= 0)
			break
		var/share = remaining / count
		if(brute_damage > brute_to_heal)
			var/actual_healing = min(share, brute_damage - brute_to_heal)
			brute_to_heal += actual_healing
			remaining -= actual_healing
		if(burn_damage > burn_to_heal)
			var/actual_healing = min(share, burn_damage - burn_to_heal)
			burn_to_heal += actual_healing
			remaining -= actual_healing
		if(tox_damage > damage)
			var/actual_healing = min(share, tox_damage - damage)
			damage += actual_healing
			remaining -= actual_healing

	var/actual_healing = 0
	if(brute_to_heal > 0 || burn_to_heal > 0)
		actual_healing += listener.heal_overall_damage(brute = brute_to_heal, burn = burn_to_heal, required_bodytype = BODYTYPE_ORGANIC, updating_health = FALSE)
	if(damage > 0)
		actual_healing += listener.adjustToxLoss(-damage, updating_health = FALSE, forced = TRUE)

	if(actual_healing > 0)
		listener.updatehealth()
		new /obj/effect/temp_visual/heal(get_turf(listener), POWER_COLOR_THEOLOGIST)

	return actual_healing
