//this fixes Khanivore and 28 Splurt body markings whose .dmi icon files or affected_bodyparts were misconfigured, and how were they misconfigured? they had species and GENDER locks.
/datum/body_marking/other/splurt
	recommended_species = null

/datum/body_marking/secondary/splurt
	recommended_species = null

/datum/body_marking/tertiary/splurt
	recommended_species = null

// Khanivore only has chest (_m/_f) and hand (_l_hand/_r_hand) states in markings_secondary.dmi
/datum/body_marking/secondary/splurt/khanivore
	affected_bodyparts = CHEST | HAND_LEFT | HAND_RIGHT

// Primary Splurt markings whose sprites live in markings_secondary.dmi
/datum/body_marking/other/splurt/bug3tone
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_secondary.dmi'

/datum/body_marking/other/splurt/noodledragon
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_secondary.dmi'

/datum/body_marking/other/splurt/pigeon
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_secondary.dmi'

// Primary Splurt markings whose sprites live in markings_tertiary.dmi
/datum/body_marking/other/splurt/blushnormal
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/other/splurt/blushsmall
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/other/splurt/blushsmall_alt
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/other/splurt/colouredlips
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/other/splurt/colourednose
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/other/splurt/foreheadmark
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/other/splurt/renamon
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/other/splurt/succubustattoo
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

// Primary Splurt markings whose sprites live in Skyrat's other_markings.dmi
/datum/body_marking/other/splurt/pilot_jaw
	icon = 'modular_skyrat/master_files/icons/mob/body_markings/other_markings.dmi'

// Secondary Splurt markings whose sprites live in markings_primary.dmi
/datum/body_marking/secondary/splurt/floof
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_primary.dmi'

/datum/body_marking/secondary/splurt/gloss
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_primary.dmi'

/datum/body_marking/secondary/splurt/toeclaws
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_primary.dmi'

// Secondary Splurt markings whose sprites live in markings_tertiary.dmi
/datum/body_marking/secondary/splurt/blushnormal
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/secondary/splurt/blushsmall
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/secondary/splurt/blushsmall_alt
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/secondary/splurt/colouredlips
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/secondary/splurt/colourednose
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/secondary/splurt/foreheadmark
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/secondary/splurt/owlbarn
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/secondary/splurt/owlhorned
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/secondary/splurt/renamon
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/secondary/splurt/succubustattoo
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

/datum/body_marking/secondary/splurt/wideeyes
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'

// Secondary Splurt markings whose sprites live in Skyrat's other_markings.dmi
/datum/body_marking/secondary/splurt/pilot_jaw
	icon = 'modular_skyrat/master_files/icons/mob/body_markings/other_markings.dmi'

// Tertiary Splurt markings whose sprites live in markings_primary.dmi / markings_secondary.dmi / other_markings.dmi
/datum/body_marking/tertiary/splurt/easternd
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_secondary.dmi'

/datum/body_marking/tertiary/splurt/floof
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_primary.dmi'

/datum/body_marking/tertiary/splurt/gloss
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_primary.dmi'

/datum/body_marking/tertiary/splurt/pilot_jaw
	icon = 'modular_skyrat/master_files/icons/mob/body_markings/other_markings.dmi'

/datum/body_marking/tertiary/splurt/sloog
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_secondary.dmi'

/datum/body_marking/tertiary/splurt/toeclaws
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_primary.dmi'


// Splurt horn, snout, and taur sprite fixes
/datum/sprite_accessory/horns/splurt/sylveon
	icon_state = "sylveon_bow"

/datum/sprite_accessory/horns/splurt_big
	relevent_layers = list(BODY_BEHIND_LAYER, BODY_ADJ_LAYER, BODY_FRONT_LAYER)

/datum/sprite_accessory/snouts/splurt/deer
	icon_state = "deer"

/datum/sprite_accessory/taur/synthliz/deer
	icon = 'modular_skyrat/master_files/icons/mob/sprite_accessory/taur.dmi'

/datum/sprite_accessory/snouts/splurt/easterndragon
	icon = 'modular_zubbers/icons/customization/snouts.dmi'

/datum/sprite_accessory/snouts/splurt/easterndragon/alt
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/mam_snouts.dmi'

/datum/sprite_accessory/snouts/splurt/easterndragon/alt2
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/mam_snouts.dmi'

/datum/sprite_accessory/snouts/splurt/feasterndragon
	icon = 'modular_zubbers/icons/customization/snouts.dmi'

// Splurt body markings whose affected_bodyparts claimed limbs missing from their .dmi
/datum/body_marking/other/splurt/shrike
	affected_bodyparts = ARM_LEFT

/datum/body_marking/secondary/splurt/abs_arms
	affected_bodyparts = CHEST | LEG_LEFT | LEG_RIGHT

/datum/body_marking/tertiary/splurt/deoxys
	affected_bodyparts = CHEST | HEAD | LEG_LEFT | ARM_RIGHT | LEG_RIGHT

/datum/body_marking/tertiary/splurt/floof
	affected_bodyparts = CHEST

/datum/body_marking/tertiary/splurt/gloss
	affected_bodyparts = CHEST | HEAD | ARM_LEFT | LEG_LEFT | ARM_RIGHT | LEG_RIGHT

/datum/body_marking/tertiary/splurt/owlbarn
	affected_bodyparts = HEAD

/datum/body_marking/tertiary/splurt/owlhorned
	affected_bodyparts = HEAD

/datum/body_marking/tertiary/splurt/pilot
	affected_bodyparts = HEAD

/datum/body_marking/tertiary/splurt/pilot_jaw
	affected_bodyparts = HEAD

/datum/body_marking/tertiary/splurt/raccalt
	affected_bodyparts = CHEST | HEAD | LEG_LEFT | LEG_RIGHT
