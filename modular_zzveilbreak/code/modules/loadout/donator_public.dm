/// VEILBREAK: Donator-tier and ckey-locked loadout items, condos, accessories, custom items, and save slots are available to all players.

/datum/loadout_item/New(category)
	. = ..()
	donator_tier = DONATOR_TIER_NONE
	donator_only = FALSE
	ckeywhitelist = null

/datum/map_template/condo/New()
	. = ..()
	donator_tier = DONATOR_TIER_NONE
	ckeywhitelist = null

/datum/sprite_accessory/New()
	. = ..()
	ckey_whitelist = null

/datum/preference/toggle/mutant_toggle/head_acc/is_accessible(datum/preferences/preferences)
	return ..(preferences)

/datum/preference/toggle/mutant_toggle/neck_acc/is_accessible(datum/preferences/preferences)
	return ..(preferences)

/obj/item/card/fuzzy_license/attackby(obj/item/used, mob/living/user, params)
	if(istype(used, /obj/item/pen) || istype(used, /obj/item/toy/crayon))
		var/choice = input(user, "Select the license type", "License Type Selection") as null|anything in possible_types
		if(!isnull(choice))
			name = "license to [choice]"

/datum/preferences/refresh_membership(byond_member)
	. = ..()
	max_save_slots = 100

/datum/controller/subsystem/player_ranks/update_prefs_donator_status(datum/preferences/prefs)
	. = ..()
	if(prefs)
		prefs.max_save_slots = 100
