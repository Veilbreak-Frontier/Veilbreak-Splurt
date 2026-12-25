/obj/item/seeds/chili/Initialize(mapload)
	. = ..()
	LAZYOR(mutatelist, /obj/item/seeds/chili/pink_pepper)

/obj/item/seeds/chili/pink_pepper
	name = "pink pepper seed pack"
	desc = "These seeds grow into vibrant pink pepper plants."
	icon_state = "seed-chili"
	color = "#FF77BB"
	species = "pinkpepper"
	plantname = "Pink Pepper Plants"
	product = /obj/item/food/grown/pink_pepper
	lifespan = 25
	maturation = 5
	production = 5
	yield = 3
	potency = 20
	rarity = PLANT_MODERATELY_RARE
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = null
	reagents_add = list(
		/datum/reagent/drug/aphrodisiac/crocin = 0.15,
		/datum/reagent/drug/aphrodisiac/belly_enlarger = 0.08,
		/datum/reagent/drug/aphrodisiac/butt_enlarger = 0.08,
		/datum/reagent/consumable/nutriment/vitamin = 0.04,
		/datum/reagent/consumable/nutriment = 0.04,
	)

/obj/item/food/grown/pink_pepper
	seed = /obj/item/seeds/chili/pink_pepper
	name = "pink pepper"
	desc = "A bright pink pepper with a surprisingly sweet, warming kick."
	icon_state = "chilipepper"
	color = "#FF77BB"
	bite_consumption_mod = 2
	foodtypes = VEGETABLES
	wine_power = 30

/obj/item/seeds/watermelon/Initialize(mapload)
	. = ..()
	LAZYOR(mutatelist, /obj/item/seeds/watermelon/milkmelon)

/obj/item/seeds/watermelon/milkmelon
	name = "milkmelon seed pack"
	desc = "These seeds grow into pale, creamy milkmelon vines."
	icon_state = "seed-watermelon"
	color = "#FFF4FA"
	species = "milkmelon"
	plantname = "Milkmelon Vines"
	product = /obj/item/food/grown/melonlike/milkmelon
	lifespan = 45
	endurance = 35
	instability = 20
	rarity = PLANT_MODERATELY_RARE
	genes = list(/datum/plant_gene/trait/repeated_harvest)
	mutatelist = null
	reagents_add = list(
		/datum/reagent/drug/aphrodisiac/succubus_milk = 0.12,
		/datum/reagent/consumable/breast_milk = 0.15,
		/datum/reagent/consumable/nutriment/vitamin = 0.04,
		/datum/reagent/consumable/nutriment = 0.1,
	)

/obj/item/food/grown/melonlike/milkmelon
	seed = /obj/item/seeds/watermelon/milkmelon
	name = "milkmelon"
	desc = "A pale-rinded melon filled with rich, creamy nectar."
	icon_state = "watermelon"
	inhand_icon_state = "watermelon"
	color = "#FFF4FA"
	bite_consumption_mod = 2
	w_class = WEIGHT_CLASS_NORMAL
	foodtypes = FRUIT
	wine_power = 40

	fire_resistant_chestplate_type = /obj/item/clothing/suit/armor/durability/watermelon/fire_resist
	chestplate_type = /obj/item/clothing/suit/armor/durability/watermelon
	fire_resistant_helmet_type = /obj/item/clothing/head/helmet/durability/watermelon/fire_resist
	helmet_type = /obj/item/clothing/head/helmet/durability/watermelon
	pulp_type = /obj/item/food/watermelonmush
	slice_type = /obj/item/food/watermelonslice

/obj/item/food/grown/melonlike/milkmelon/juice_typepath()
	return /datum/reagent/consumable/breast_milk
