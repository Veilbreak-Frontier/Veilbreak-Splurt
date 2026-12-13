// Modular sprite fixes for Splurt items, clothing, headsets, and weapon skin variations.

// ERT med-sec HUD sunglasses (sunhudmed worn state lives in tg's eyes.dmi, not Skyrat's)
/obj/item/clothing/glasses/hud/medsechud/sunglasses
	worn_icon = 'icons/mob/clothing/eyes.dmi'

// Nanotrasen Consultant headsets (missing modular headset DMI path)
/obj/item/radio/headset/heads/nanotrasen_consultant
	icon = 'modular_zzplurt/icons/obj/clothing/headsets.dmi'

/obj/item/radio/headset/heads/nanotrasen_consultant/alt
	icon = 'modular_zzplurt/icons/obj/clothing/headsets.dmi'

// PKA skin variations keep inhand_icon_state = "kineticgun", so restore tg's guns inhand DMIs
/obj/item/gun/energy/recharge/kinetic_accelerator/glock
	lefthand_file = 'icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/guns_righthand.dmi'

/obj/item/gun/energy/recharge/kinetic_accelerator/railgun
	lefthand_file = 'icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/guns_righthand.dmi'

/obj/item/gun/energy/recharge/kinetic_accelerator/repeater
	lefthand_file = 'icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/guns_righthand.dmi'

/obj/item/gun/energy/recharge/kinetic_accelerator/shockwave
	lefthand_file = 'icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/guns_righthand.dmi'

/obj/item/gun/energy/recharge/kinetic_accelerator/shotgun
	lefthand_file = 'icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/guns_righthand.dmi'

// Dagoth Ur announcer Linux case-sensitivity fix (Ionstorm.ogg / Meteors.ogg -> lowercase on disk)
/datum/centcom_announcer/dagoth_ur/New()
	. = ..()
	event_sounds[ANNOUNCER_IONSTORM] = 'modular_zzplurt/sound/announcer/dagoth/ionstorm.ogg'
	event_sounds[ANNOUNCER_METEORS] = 'modular_zzplurt/sound/announcer/dagoth/meteors.ogg'
