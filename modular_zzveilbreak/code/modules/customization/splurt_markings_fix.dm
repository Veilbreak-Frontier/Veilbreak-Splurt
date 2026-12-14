// Fixes Splurt body markings, all 14 Splurt horn variants, and Splurt cobra frills.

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

// Pilot Jaw uses icon_state = "pilotjaw" (no underscore) in markings_primary.dmi & markings_tertiary.dmi
/datum/body_marking/other/splurt/pilot_jaw
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_primary.dmi'
	icon_state = "pilotjaw"
	affected_bodyparts = HEAD

/datum/body_marking/secondary/splurt/pilot_jaw
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_primary.dmi'
	icon_state = "pilotjaw"
	affected_bodyparts = HEAD

/datum/body_marking/tertiary/splurt/pilot_jaw
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_tertiary.dmi'
	icon_state = "pilotjaw"
	affected_bodyparts = HEAD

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

// Tertiary Splurt markings whose sprites live in markings_primary.dmi / markings_secondary.dmi
/datum/body_marking/tertiary/splurt/easternd
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_secondary.dmi'

/datum/body_marking/tertiary/splurt/floof
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_primary.dmi'

/datum/body_marking/tertiary/splurt/gloss
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_primary.dmi'

/datum/body_marking/tertiary/splurt/sloog
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_secondary.dmi'

/datum/body_marking/tertiary/splurt/toeclaws
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/markings_primary.dmi'

// Expand affected_bodyparts to match all limbs present in the Splurt marking DMIs
/datum/body_marking/other/splurt/moth
	affected_bodyparts = CHEST | ARM_LEFT | ARM_RIGHT | LEG_LEFT | LEG_RIGHT

/datum/body_marking/secondary/splurt/bee
	affected_bodyparts = CHEST | ARM_LEFT | ARM_RIGHT | LEG_LEFT | LEG_RIGHT

/datum/body_marking/secondary/splurt/bee_fluff
	affected_bodyparts = CHEST | ARM_LEFT | ARM_RIGHT | LEG_LEFT | LEG_RIGHT

/datum/body_marking/tertiary/splurt/bee_fluff
	affected_bodyparts = CHEST | ARM_LEFT | ARM_RIGHT

/datum/body_marking/other/splurt/gloss
	affected_bodyparts = HEAD | CHEST | ARM_LEFT | ARM_RIGHT | LEG_LEFT | LEG_RIGHT

/datum/body_marking/other/splurt/raccalt
	affected_bodyparts = HEAD | CHEST | ARM_LEFT | ARM_RIGHT | LEG_LEFT | LEG_RIGHT

/datum/body_marking/secondary/splurt/raccalt
	affected_bodyparts = HEAD | ARM_LEFT | ARM_RIGHT | HAND_LEFT | HAND_RIGHT | LEG_LEFT | LEG_RIGHT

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

/datum/body_marking/tertiary/splurt/raccalt
	affected_bodyparts = CHEST | HEAD | LEG_LEFT | LEG_RIGHT

// ALL 14 SPLURT HORNS: build_icon_state() automatically prepends "m_horns_" and appends "_[EXTERNAL_*]"
/datum/sprite_accessory/horns/splurt
	relevent_layers = list(EXTERNAL_BEHIND, EXTERNAL_ADJACENT, EXTERNAL_FRONT)

/datum/sprite_accessory/horns/splurt_big
	relevent_layers = list(EXTERNAL_BEHIND, EXTERNAL_ADJACENT, EXTERNAL_FRONT)

/datum/sprite_accessory/horns/splurt_big/sloogbobbers
	icon_state = "sloogbobbers"

/datum/sprite_accessory/horns/splurt/demon
	icon_state = "demon"

/datum/sprite_accessory/horns/splurt/sylveon
	icon_state = "sylveon_bow"

/datum/sprite_accessory/horns/splurt/albedo
	icon_state = "albedo"

/datum/sprite_accessory/horns/splurt/dragonlong
	icon_state = "dragonlong"

/datum/sprite_accessory/horns/splurt/alienbobbers
	icon_state = "alienbobbers"

/datum/sprite_accessory/horns/splurt/crippledbull
	icon_state = "crippledbull"

/datum/sprite_accessory/horns/splurt/hollowpoint
	icon_state = "hollowpoint"

/datum/sprite_accessory/horns/splurt/ticketrack
	icon_state = "ticketrack"

/datum/sprite_accessory/horns/splurt/hopefulhorns
	icon_state = "hopefulhorns"

/datum/sprite_accessory/horns/splurt/analyticalantlers
	icon_state = "analyticalantlers"

/datum/sprite_accessory/horns/splurt/spidersspikes
	icon_state = "spidersspikes"

/datum/sprite_accessory/horns/splurt/broadcurls
	icon_state = "broadcurls"

/datum/sprite_accessory/horns/splurt/halo
	icon_state = "halo"

// SPLURT COBRA FRILLS: build_icon_state() automatically prepends "m_frills_" and appends "_[EXTERNAL_*]"
/datum/sprite_accessory/frills/splurt
	relevent_layers = list(EXTERNAL_BEHIND, EXTERNAL_ADJACENT, EXTERNAL_FRONT)

/datum/sprite_accessory/frills/splurt/cobrahood
	icon_state = "cobrahood"

/datum/sprite_accessory/frills/splurt/cobraslim
	icon_state = "cobraslim"

/datum/sprite_accessory/frills/splurt/cobrahood_alt
	icon_state = "cobrahood_alt"

// Sylveon (Splurt) wings use m_wings_sylveon_bow_* states in wings.dmi
/datum/sprite_accessory/wings/splurt/sylveon
	icon_state = "sylveon_bow"
	color_src = USE_MATRIXED_COLORS

// Splurt snout & taur sprite fixes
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
