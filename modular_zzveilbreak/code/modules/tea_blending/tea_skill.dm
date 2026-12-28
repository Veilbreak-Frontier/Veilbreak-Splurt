// Persistent Tea Blending skill datum and legendary skill reward garment.

/datum/skill/tea_blending
	name = "Tea Blending"
	title = "Tea Master"
	desc = "The serene craft of curing botanicals, balancing aromas, and steeping restorative loose-leaf infusions."
	modifiers = list(
		SKILL_SPEED_MODIFIER = list(1, 0.9, 0.8, 0.7, 0.58, 0.45, 0.35),
		SKILL_PROFIT_MODIFIER = list(1, 1.1, 1.2, 1.35, 1.5, 1.7, 2.0),
	)
	skill_item_path = /obj/item/clothing/neck/cloak/skill_reward/tea_blending

/obj/item/clothing/neck/cloak/skill_reward/tea_blending
	name = "legendary tea master's haori"
	desc = "A flowing jade-and-gold silk haori embroidered with camellia blossoms and fragrant steam wisps. Awarded only to true masters of tea blending."
	icon = 'modular_zzveilbreak/icons/obj/knitting_cloak.dmi'
	worn_icon = 'modular_zzveilbreak/icons/mob/knitting_cloak_worn.dmi'
	icon_state = "knittercloak"
	color = "#4E8B63"
	associated_skill_path = /datum/skill/tea_blending

/datum/preferences
	var/tea_blending_skill_exp = 0
	var/tea_blending_loaded_slot = 0

/datum/preferences/load_character(slot, mob/living/carbon/human/explicit_target_mob)
	tea_blending_skill_exp = 0
	tea_blending_loaded_slot = 0
	. = ..()
	if(.)
		var/effective_slot = sanitize_integer(slot || default_slot, 1, max_save_slots, 1)
		tea_blending_loaded_slot = effective_slot
		var/saved = savefile?.get_entry("character[effective_slot]/tea_blending_skill_exp")
		if(isnum(saved) && saved > 0)
			tea_blending_skill_exp = clamp(saved, 0, SKILL_EXP_LEGENDARY * 4)

/datum/preferences/apply_prefs_to(mob/living/carbon/human/character, preview = FALSE, visuals_only = FALSE)
	. = ..()
	if(!preview && !visuals_only && istype(character) && character.mind && tea_blending_skill_exp > 0)
		character.mind.set_experience(/datum/skill/tea_blending, tea_blending_skill_exp, silent = TRUE)

/mob/living/carbon/human/mind_initialize()
	. = ..()
	var/datum/preferences/prefs = client?.prefs
	if(mind && prefs && prefs.tea_blending_skill_exp > 0)
		mind.set_experience(/datum/skill/tea_blending, prefs.tea_blending_skill_exp, silent = TRUE)

/proc/grant_tea_blending_xp(mob/living/user, amount)
	if(!istype(user) || !user.mind || amount <= 0)
		return
	user.mind.adjust_experience(/datum/skill/tea_blending, amount)
	var/datum/preferences/prefs = user.client?.prefs
	if(prefs && prefs.tea_blending_loaded_slot > 0)
		var/new_exp = user.mind.get_skill_exp(/datum/skill/tea_blending)
		prefs.tea_blending_skill_exp = new_exp
		prefs.savefile?.set_entry("character[prefs.tea_blending_loaded_slot]/tea_blending_skill_exp", new_exp)
		prefs.savefile?.save()

/proc/get_tea_max_ingredients(mob/living/user)
	if(!istype(user) || !user.mind)
		return 2
	var/lvl = user.mind.get_skill_level(/datum/skill/tea_blending)
	if(lvl >= SKILL_LEVEL_MASTER)
		return 4
	if(lvl >= SKILL_LEVEL_JOURNEYMAN)
		return 3
	return 2
