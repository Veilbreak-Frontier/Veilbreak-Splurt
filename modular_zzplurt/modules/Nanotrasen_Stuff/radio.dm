/obj/item/encryptionkey/headset_iaa
	name = "\proper the internal affairs radio encryption key"
	icon = 'icons/map_icons/items/encryptionkey.dmi'
	icon_state = "/obj/item/encryptionkey/headset_iaa"
	post_init_icon_state = "cypherkey_centcom"
	special_channels = RADIO_SPECIAL_CENTCOM
	channels = list(RADIO_CHANNEL_IAA = 1, RADIO_CHANNEL_CENTCOM = 1, RADIO_CHANNEL_COMMAND = 1)
	greyscale_config = /datum/greyscale_config/encryptionkey_centcom
	greyscale_colors = "#2597C4#D3D3D3"

/obj/item/encryptionkey/headset_iaa/head
	name = "Nanotrasen executive's radio encryption key"
	special_channels = RADIO_SPECIAL_CENTCOM
	channels = list(RADIO_CHANNEL_IAA = 1, RADIO_CHANNEL_CENTCOM = 1, RADIO_CHANNEL_COMMAND = 1)
	greyscale_colors = "#2597C4#FFD351"

/obj/item/encryptionkey/heads/ntc
	name = "\proper the Nanotrasen consultant's radio encryption key"
	icon = 'icons/map_icons/items/encryptionkey.dmi'
	icon_state = "/obj/item/encryptionkey/head/ntc"
	post_init_icon_state = "cypherkey_centcom"
	special_channels = RADIO_SPECIAL_CENTCOM
	channels = list(RADIO_CHANNEL_IAA = 1, RADIO_CHANNEL_CENTCOM = 1, RADIO_CHANNEL_COMMAND = 1)
	greyscale_config = /datum/greyscale_config/encryptionkey_centcom
	greyscale_colors = "#2597C4#FFD351"

/obj/item/radio/headset/nanotrasen
	name = "\proper the Nanotrasen internal affairs headset"
	desc = "An official Nanotrasen affairs headset."
	icon = 'modular_zzplurt/icons/obj/clothing/headsets.dmi'
	worn_icon = 'modular_zzplurt/icons/mob/clothing/ears.dmi'
	icon_state = "nano_headset"
	worn_icon_state = "nano_headset"
	keyslot = /obj/item/encryptionkey/headset_iaa

/obj/item/radio/headset/heads/nanotrasen
	name = "\proper the Nanotrasen headset"
	desc = "You shouldn't have this."

/obj/item/radio/headset/heads/ntc
	name = "\proper the Nanotrasen consultant's headset"
	desc = "An official Nanotrasen affairs headset, this one is worn by an executive of the NTIA."
	icon = 'modular_zzplurt/icons/obj/clothing/headsets.dmi'
	worn_icon = 'modular_zzplurt/icons/mob/clothing/ears.dmi'
	icon_state = "nano_headset"
	worn_icon_state = "nano_headset"
	keyslot = /obj/item/encryptionkey/heads/ntc
	keyslot2 = /obj/item/encryptionkey/headset_cent

/obj/item/radio/headset/heads/nanotrasen_consultant
	parent_type = /obj/item/radio/headset/heads/ntc

/obj/item/radio/headset/heads/ntc/alt
	name = "\proper the Nanotrasen consultant's bowman headset"
	desc = "An official Nanotrasen affairs headset, this one is worn by an executive of the NTIA. Protects ears from flashbangs."
	icon_state = "nano_headset_alt"
	worn_icon_state = "nano_headset_alt"
	keyslot = /obj/item/encryptionkey/heads/ntc
	keyslot2 = /obj/item/encryptionkey/headset_cent

/obj/item/radio/headset/heads/nanotrasen/alt/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/wearertargeting/earprotection)
