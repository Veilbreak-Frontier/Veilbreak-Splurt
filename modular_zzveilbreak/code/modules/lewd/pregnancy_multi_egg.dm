// Scales oviposition clutch size (1 to 4 eggs) using the recipient's pregnancy fertility chance and total deposited fluid volume.
// Also allows additional fertile climaxes during an active pregnancy to increase clutch size up to the cap.

/datum/status_effect/pregnancy
	var/egg_count = 1
	var/fertility_rate = 0
	var/created_time = 0

/datum/status_effect/pregnancy/on_creation(mob/living/new_owner, mob/living/mother, mob/living/father, baby_type, egg_type)
	. = ..()
	if(QDELETED(src))
		return
	created_time = world.time
	var/client/preference_source = GET_CLIENT(new_owner)
	if(preference_source)
		fertility_rate = preference_source.prefs.read_preference(/datum/preference/numeric/pregnancy/chance)
	calculate_initial_clutch(new_owner, father)

/datum/status_effect/pregnancy/proc/calculate_initial_clutch(mob/living/gestator, mob/living/father)
	var/total_fluid = 0
	if(ishuman(father))
		var/mob/living/carbon/human/human_daddy = father
		var/obj/item/organ/genital/testicles/testies = human_daddy.get_organ_slot(ORGAN_SLOT_TESTICLES)
		if(istype(testies))
			total_fluid += max(testies.cumshot_size, testies.reagents?.total_volume || 0)
	if(ishuman(gestator))
		var/mob/living/carbon/human/human_momma = gestator
		var/obj/item/organ/genital/vag = human_momma.get_organ_slot(ORGAN_SLOT_VAGINA)
		var/obj/item/organ/genital/anus = human_momma.get_organ_slot(ORGAN_SLOT_ANUS)
		total_fluid += (vag?.reagents?.total_volume || 0) + (anus?.reagents?.total_volume || 0)

	// Base 1 egg + 1 extra roll per 15u above 10u, weighted by fertility_rate, capped at 4 eggs
	var/extra_rolls = clamp(FLOOR(max(0, total_fluid - 10) / 15, 1), 0, 3)
	for(var/i in 1 to extra_rolls)
		if(egg_count >= 4)
			break
		if(prob(fertility_rate * 0.6))
			egg_count++

/datum/status_effect/pregnancy/proc/try_add_clutch_egg(mob/living/father, added_volume = 0)
	if(egg_count >= 4 || pregnancy_stage >= 5)
		return FALSE
	var/volume_factor = clamp(1 + (added_volume / 20), 1, 2)
	if(prob(min(fertility_rate * 0.5 * volume_factor, 95)))
		egg_count++
		if(pregnancy_flags & PREGNANCY_FLAG_BELLY_INFLATION)
			var/obj/item/organ/genital/belly/belly = owner?.get_organ_slot(ORGAN_SLOT_BELLY)
			if(istype(belly) && belly.genital_size < 5)
				belly.set_size(belly.genital_size + 1)
		to_chat(owner, span_warning("You feel a heavy, fuller shift inside your womb as another egg begins to form!"))
		return TRUE
	return FALSE

/datum/status_effect/pregnancy/tick(seconds_between_ticks)
	// Intercept right before labor completion (pregnancy_progress + tick >= pregnancy_duration at stage 5)
	if(pregnancy_stage >= 5 && (pregnancy_progress + (seconds_between_ticks SECONDS)) >= pregnancy_duration)
		var/egg_species = "animal"
		if(ishuman(owner) && ispath(baby_type, /mob/living/carbon/human))
			var/mob/living/carbon/human/human_momma = owner
			egg_species = LOWER_TEXT(human_momma.dna.species.name)
		else
			egg_species = LOWER_TEXT(initial(baby_type.name))

		if(egg_count > 1)
			owner.visible_message(
				span_nicegreen("[owner] gives birth to [egg_count] [egg_species] eggs!"),
				span_nicegreen("You give birth to [egg_count] [egg_species] eggs!"),
			)
		else
			owner.visible_message(
				span_nicegreen("[owner] gives birth to \a [egg_species] egg!"),
				span_nicegreen("You give birth to \a [egg_species] egg!"),
			)

		var/obj/item/organ/genital/belly/belly = owner.get_organ_slot(ORGAN_SLOT_BELLY)
		if(istype(belly) && !isnull(previous_belly_size))
			belly.set_size(previous_belly_size)

		var/turf/drop_turf = get_turf(owner)
		for(var/i in 1 to egg_count)
			lay_egg(drop_turf, egg_species, egg_skin, i)

		owner.add_mood_event("preggers", /datum/mood_event/pregnant_relief)
		if(!QDELETED(src))
			qdel(src)
		return

	return ..()

/datum/component/pregnant/Initialize(mob/living/baby_boy, mother_name, father_name, baby_name, datum/dna/mother_dna, datum/dna/father_dna, genetic_distribution)
	. = ..()
	if(mother_dna && src.mother_dna)
		mother_dna.copy_dna(src.mother_dna)

/datum/status_effect/pregnancy/lay_egg(atom/location, egg_species, egg_skin = src.egg_skin, clutch_index = 1)
	var/atom/movable/egg = new egg_type(location)
	if(clutch_index > 1)
		egg.pixel_x += rand(-8, 8)
		egg.pixel_y += rand(-6, 6)
	if(istype(egg, /obj/item/food/egg/oviposition))
		var/obj/item/food/egg/oviposition/actually_an_egg = egg
		actually_an_egg.name = "[egg_species || "nondescript"] egg"
		if(egg_skin)
			var/egg_icon_state = GLOB.pregnancy_egg_skins[egg_skin]
			if(egg_icon_state)
				actually_an_egg.icon_state = egg_icon_state
				actually_an_egg.base_icon_state = egg_icon_state
				actually_an_egg.update_appearance(UPDATE_ICON)
	if(ispath(baby_type, /mob/living))
		var/mob/living/offspring = new baby_type(egg)
		var/child_name = baby_name ? (clutch_index > 1 ? "[baby_name] #[clutch_index]" : baby_name) : null
		egg.AddComponent(/datum/component/pregnant, offspring, mother_name, father_name, child_name, mother_dna, father_dna, pregnancy_genetic_distribution)

/datum/interaction/lewd/post_climax(mob/living/cumming, mob/living/came_in, position)
	. = ..()
	if(!ishuman(cumming) || !ishuman(came_in))
		return
	var/datum/status_effect/pregnancy/existing_preg = came_in.has_status_effect(/datum/status_effect/pregnancy)
	if(!existing_preg || existing_preg.created_time == world.time)
		return
	if(HAS_TRAIT(cumming, TRAIT_INFERTILE) || HAS_TRAIT(came_in, TRAIT_INFERTILE))
		return
	var/mob/living/carbon/human/human_daddy = cumming
	var/obj/item/organ/genital/testicles/testies = human_daddy.get_organ_slot(ORGAN_SLOT_TESTICLES)
	if(istype(testies) && testies.cumshot_size > 0)
		existing_preg.try_add_clutch_egg(cumming, testies.cumshot_size)
