/// Enhanced slime scanner output displaying transformative effects, redgrub infestations, and special mutations
/obj/item/slime_scanner/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!isliving(interacting_with))
		return NONE
	if(!user.can_read(src))
		return ITEM_INTERACT_BLOCKING
	if(!isslime(interacting_with))
		to_chat(user, span_warning("This device can only scan slimes!"))
		return ITEM_INTERACT_BLOCKING
	var/mob/living/basic/slime/scanned_slime = interacting_with
	playsound(src, SFX_INDUSTRIAL_SCAN, 20, TRUE, -2, TRUE, FALSE)
	slime_scan_modular(scanned_slime, user)
	return ITEM_INTERACT_SUCCESS

/datum/action/innate/slime_scan/Activate()
	if(!target || !isliving(owner))
		return
	var/mob/living/living_owner = owner
	var/turf/eye_turf = get_turf(living_owner.remote_control)
	var/obj/machinery/computer/camera_advanced/xenobio/xeno_console = target

	if(!xeno_console.validate_turf(living_owner, eye_turf))
		return

	for(var/mob/living/basic/slime/scanned_slime in eye_turf)
		slime_scan_modular(scanned_slime, living_owner)

/obj/machinery/computer/camera_advanced/xenobio/ctrl_click_slime(mob/living/user, mob/living/basic/slime/target_slime)
	if(!validate_turf(user, get_turf(target_slime)))
		return

	slime_scan_modular(target_slime, user)

/proc/slime_scan_modular(mob/living/basic/slime/scanned_slime, mob/living/user)
	var/list/to_render = list()
	to_render += "<b>Slime scan results:</b>"
	to_render += "\n[span_notice("[scanned_slime.slime_type.colour] [scanned_slime.life_stage] slime")]"
	to_render += "\nNutrition: [scanned_slime.nutrition]/[SLIME_MAX_NUTRITION]"

	if(scanned_slime.nutrition < SLIME_STARVE_NUTRITION)
		to_render += "\n[span_warning("Warning: slime is starving!")]"
	else if(scanned_slime.nutrition < SLIME_HUNGER_NUTRITION)
		to_render += "\n[span_warning("Warning: slime is hungry")]"

	to_render += "\nElectric charge strength: [scanned_slime.powerlevel]\nHealth: [round(scanned_slime.health / scanned_slime.maxHealth, 0.01) * 100]%"

	to_render += "\nPossible mutation[scanned_slime.slime_type.mutations.len > 1 ? "s" : ""]: "
	var/list/mutation_text = list()
	for(var/datum/slime_type/key as anything in scanned_slime.slime_type.mutations)
		mutation_text += initial(key.colour)

	if(!mutation_text.len)
		to_render += " None detected."
	else
		to_render += "[mutation_text.Join(", ")]"
	to_render += "\nGenetic instability: [scanned_slime.mutation_chance] % chance of mutation attempt on splitting."

	if(scanned_slime.cores > 1)
		to_render += "\nMultiple cores detected"
	to_render += "\nGrowth progress: [scanned_slime.amount_grown]/[SLIME_EVOLUTION_THRESHOLD]"

	if(scanned_slime.has_status_effect(/datum/status_effect/slimegrub))
		to_render += "\n[span_boldwarning("Redgrub infestation detected. Quarantine immediately.")]"
		to_render += "\nRedgrubs can be purged from a slime using capsaicin oil or extreme heat."

	if(scanned_slime.crossbreed_modification)
		to_render += "\n[span_notice("Core mutation in progress: [scanned_slime.crossbreed_modification]")]"
		to_render += "\n[span_notice("Progress in core mutation: [scanned_slime.applied_crossbreed_amount] / [SLIME_EXTRACT_CROSSING_REQUIRED]")]"

	if(scanned_slime.transformeffects != SLIME_EFFECT_DEFAULT)
		var/list/effect_names = list()
		if(scanned_slime.transformeffects & SLIME_EFFECT_GREY)
			effect_names += "grey"
		if(scanned_slime.transformeffects & SLIME_EFFECT_ORANGE)
			effect_names += "orange"
		if(scanned_slime.transformeffects & SLIME_EFFECT_PURPLE)
			effect_names += "purple"
		if(scanned_slime.transformeffects & SLIME_EFFECT_BLUE)
			effect_names += "blue"
		if(scanned_slime.transformeffects & SLIME_EFFECT_METAL)
			effect_names += "metal"
		if(scanned_slime.transformeffects & SLIME_EFFECT_YELLOW)
			effect_names += "yellow"
		if(scanned_slime.transformeffects & SLIME_EFFECT_DARK_PURPLE)
			effect_names += "dark purple"
		if(scanned_slime.transformeffects & SLIME_EFFECT_DARK_BLUE)
			effect_names += "dark blue"
		if(scanned_slime.transformeffects & SLIME_EFFECT_SILVER)
			effect_names += "silver"
		if(scanned_slime.transformeffects & SLIME_EFFECT_BLUESPACE)
			effect_names += "bluespace"
		if(scanned_slime.transformeffects & SLIME_EFFECT_SEPIA)
			effect_names += "sepia"
		if(scanned_slime.transformeffects & SLIME_EFFECT_CERULEAN)
			effect_names += "cerulean"
		if(scanned_slime.transformeffects & SLIME_EFFECT_PYRITE)
			effect_names += "pyrite"
		if(scanned_slime.transformeffects & SLIME_EFFECT_RED)
			effect_names += "red"
		if(scanned_slime.transformeffects & SLIME_EFFECT_GREEN)
			effect_names += "green"
		if(scanned_slime.transformeffects & SLIME_EFFECT_PINK)
			effect_names += "pink"
		if(scanned_slime.transformeffects & SLIME_EFFECT_GOLD)
			effect_names += "gold"
		if(scanned_slime.transformeffects & SLIME_EFFECT_OIL)
			effect_names += "oil"
		if(scanned_slime.transformeffects & SLIME_EFFECT_BLACK)
			effect_names += "black"
		if(scanned_slime.transformeffects & SLIME_EFFECT_LIGHT_PINK)
			effect_names += "light pink"
		if(scanned_slime.transformeffects & SLIME_EFFECT_ADAMANTINE)
			effect_names += "adamantine"
		if(scanned_slime.transformeffects & SLIME_EFFECT_RAINBOW)
			effect_names += "rainbow"
		to_render += span_notice("\nTransformative extract effect detected: [effect_names.Join(", ")].")

	if(scanned_slime.special_mutation && scanned_slime.special_mutation_type)
		to_render += span_notice("\nThis slime has achieved the criteria for a special mutation! On split, it will become [initial(scanned_slime.special_mutation_type.colour)] slimes.")

	to_chat(user, boxed_message(jointext(to_render, "")))
