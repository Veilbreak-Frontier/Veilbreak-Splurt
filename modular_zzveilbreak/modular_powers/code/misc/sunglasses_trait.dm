/// Sunglasses trait for Action Movie Syndrome (ported from DopplerShift).

/obj/item/clothing/glasses/sunglasses/Initialize(mapload)
	. = ..()
	attach_clothing_traits(TRAIT_WEARING_SUNGLASSES)

/obj/item/clothing/glasses/hud/health/sunglasses/Initialize(mapload)
	. = ..()
	attach_clothing_traits(TRAIT_WEARING_SUNGLASSES)

/obj/item/clothing/glasses/hud/diagnostic/sunglasses/Initialize(mapload)
	. = ..()
	attach_clothing_traits(TRAIT_WEARING_SUNGLASSES)

/obj/item/clothing/glasses/hud/security/sunglasses/Initialize(mapload)
	. = ..()
	attach_clothing_traits(TRAIT_WEARING_SUNGLASSES)

/obj/item/clothing/glasses/hud/spacecop/Initialize(mapload)
	. = ..()
	attach_clothing_traits(TRAIT_WEARING_SUNGLASSES)

/obj/item/clothing/glasses/hud/ar/aviator/Initialize(mapload)
	. = ..()
	attach_clothing_traits(TRAIT_WEARING_SUNGLASSES)

/obj/item/clothing/glasses/osi/Initialize(mapload)
	. = ..()
	attach_clothing_traits(TRAIT_WEARING_SUNGLASSES)

/obj/item/clothing/glasses/overwatch/Initialize(mapload)
	. = ..()
	attach_clothing_traits(TRAIT_WEARING_SUNGLASSES)
