// Gives Tajarans feline fangs and the "Go Feral" toggle action to bite in unarmed combat.

/datum/species/tajaran
	mutant_organs = list(
		/obj/item/organ/fangs/cat,
	)

/datum/species/tajaran/create_pref_unique_perks()
	. = ..()
	. += list(
		list(
			SPECIES_PERK_TYPE = SPECIES_POSITIVE_PERK,
			SPECIES_PERK_ICON = FA_ICON_ANGRY,
			SPECIES_PERK_NAME = "Feral Bite",
			SPECIES_PERK_DESC = "Tajarans possess sharp feline fangs and can toggle feral mode to bite targets with unarmed attacks.",
		),
	)
