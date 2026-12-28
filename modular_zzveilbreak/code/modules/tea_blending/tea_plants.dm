// New tea & aromatic botanical varieties for Hydroponics and Tea Blending.

/obj/item/seeds/tea/Initialize(mapload, nogenes)
	. = ..()
	if(!mutatelist)
		mutatelist = list(/obj/item/seeds/tea/astra)
	mutatelist |= list(
		/obj/item/seeds/tea/chamomile,
		/obj/item/seeds/tea/rooibos,
		/obj/item/seeds/tea/white_tea,
		/obj/item/seeds/tea/lapsang,
		/obj/item/seeds/tea/ginkgo,
		/obj/item/seeds/tea/oolong,
		/obj/item/seeds/tea/matcha,
		/obj/item/seeds/tea/puerh,
		/obj/item/seeds/tea/honeybush,
		/obj/item/seeds/tea/yerba_mate,
		/obj/item/seeds/tea/genmaicha,
		/obj/item/seeds/tea/bergamot,
		/obj/item/seeds/tea/sencha,
		/obj/item/seeds/tea/void_tea,
		/obj/item/seeds/tea/darjeeling,
		/obj/item/seeds/tea/hojicha,
		/obj/item/seeds/tea/cinderleaf,
	)

/obj/item/seeds/herbs/Initialize(mapload, nogenes)
	. = ..()
	if(!mutatelist)
		mutatelist = list()
	mutatelist |= list(
		/obj/item/seeds/herbs/mint,
		/obj/item/seeds/herbs/lemongrass,
		/obj/item/seeds/herbs/tulsi,
		/obj/item/seeds/herbs/cardamom,
		/obj/item/seeds/herbs/ginger,
		/obj/item/seeds/herbs/cinnamon,
	)

/obj/item/seeds/poppy/Initialize(mapload, nogenes)
	. = ..()
	if(!mutatelist)
		mutatelist = list()
	mutatelist |= list(
		/obj/item/seeds/poppy/lavender,
		/obj/item/seeds/poppy/hibiscus,
		/obj/item/seeds/poppy/osmanthus,
		/obj/item/seeds/poppy/elderflower,
		/obj/item/seeds/poppy/echinacea,
		/obj/item/seeds/poppy/chrysanthemum,
		/obj/item/seeds/poppy/passionflower,
	)

/obj/item/seeds/poppy/lily/Initialize(mapload, nogenes)
	. = ..()
	if(!mutatelist)
		mutatelist = list()
	mutatelist |= list(
		/obj/item/seeds/poppy/lily/jasmine,
		/obj/item/seeds/poppy/lily/blue_lotus,
		/obj/item/seeds/poppy/lily/butterfly_pea,
	)

// Chamomile
/obj/item/seeds/tea/chamomile
	name = "chamomile seed pack"
	desc = "These seeds grow into delicate daisy-like chamomile blossoms prized for calming herbal infusions."
	icon_state = "seed-teaaspera"
	icon_grow = "teaaspera-grow"
	icon_harvest = "teaaspera-harvest"
	species = "chamomile"
	plantname = "Chamomile Patch"
	product = /obj/item/food/grown/tea/chamomile
	lifespan = 25
	maturation = 4
	production = 4
	yield = 6
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.05, /datum/reagent/consumable/sugar = 0.05)

/obj/item/food/grown/tea/chamomile
	seed = /obj/item/seeds/tea/chamomile
	name = "chamomile blossoms"
	desc = "Fragrant golden-centered chamomile flowers with a sweet, apple-like scent. Dry them for soothing tea."
	icon_state = "tea_aspera_leaves"
	color = "#F3DF8A"
	dry_grind = TRUE
	tastes = list("honeyed chamomile" = 1, "sweet apple" = 1)

// Spiced Rooibos
/obj/item/seeds/tea/rooibos
	name = "rooibos seed pack"
	desc = "These seeds grow into needle-leafed redbush shrubs that steep into a naturally sweet, copper-red tea."
	icon_state = "seed-teaastra"
	icon_grow = "teaastra-grow"
	icon_harvest = "teaastra-harvest"
	species = "rooibos"
	plantname = "Redbush Shrub"
	product = /obj/item/food/grown/tea/rooibos
	lifespan = 35
	endurance = 25
	maturation = 5
	production = 5
	yield = 5
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.06, /datum/reagent/medicine/salglu_solution = 0.05)

/obj/item/food/grown/tea/rooibos
	seed = /obj/item/seeds/tea/rooibos
	name = "red rooibos needles"
	desc = "Fine aromatic needles from a redbush shrub. Dry them to brew a rich, earthy, caffeine-free tea."
	icon_state = "tea_astra_leaves"
	color = "#C85A32"
	dry_grind = TRUE
	tastes = list("warm rooibos" = 1, "vanilla bark" = 1)

// Silver Needle White Tea
/obj/item/seeds/tea/white_tea
	name = "silver needle seed pack"
	desc = "Rare, prized tea buds covered in fine silvery down that brew into a silky, honey-sweet infusion."
	icon_state = "seed-teaastra"
	icon_grow = "teaastra-grow"
	icon_harvest = "teaastra-harvest"
	species = "whitetea"
	plantname = "Silver Needle Bush"
	product = /obj/item/food/grown/tea/white_tea
	lifespan = 25
	maturation = 6
	production = 6
	yield = 4
	mutatelist = null
	rarity = PLANT_MODERATELY_RARE
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.08, /datum/reagent/consumable/honey = 0.05)

/obj/item/food/grown/tea/white_tea
	seed = /obj/item/seeds/tea/white_tea
	name = "silver needle buds"
	desc = "Delicate silvery-white tea buds with a subtle melon and wildflower honey aroma."
	icon_state = "tea_astra_leaves"
	color = "#E8EFE6"
	dry_grind = TRUE
	tastes = list("silky white tea" = 1, "wildflower honey" = 1)

// Smoked Lapsang
/obj/item/seeds/tea/lapsang
	name = "lapsang souchong seed pack"
	desc = "Hearty mountain tea bushes whose broad leaves carry a rich, resinous pine-smoke aroma when dried."
	icon_state = "seed-teaaspera"
	icon_grow = "teaaspera-grow"
	icon_harvest = "teaaspera-harvest"
	species = "lapsang"
	plantname = "Lapsang Tea Bush"
	product = /obj/item/food/grown/tea/lapsang
	lifespan = 30
	endurance = 30
	maturation = 5
	production = 5
	yield = 5
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.05, /datum/reagent/toxin/teapowder = 0.12)

/obj/item/food/grown/tea/lapsang
	seed = /obj/item/seeds/tea/lapsang
	name = "lapsang tea leaves"
	desc = "Broad, dark tea leaves with a deep, smoky pinewood fragrance."
	icon_state = "tea_aspera_leaves"
	color = "#5C3A2E"
	dry_grind = TRUE
	tastes = list("smoky lapsang" = 1, "toasted pine" = 1)

// Peppermint
/obj/item/seeds/herbs/mint
	name = "peppermint seed pack"
	desc = "These seeds grow into vigorous, cooling peppermint leaves."
	icon_state = "seed-herbs"
	icon_grow = "herbs-grow"
	icon_dead = "herbs-dead"
	species = "peppermint"
	plantname = "Peppermint Bush"
	product = /obj/item/food/grown/herbs/mint
	yield = 6
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/consumable/menthol = 0.08)

/obj/item/food/grown/herbs/mint
	seed = /obj/item/seeds/herbs/mint
	name = "peppermint sprigs"
	desc = "Crisp, intensely refreshing peppermint leaves. Dry them for invigorating herbal blends."
	icon_state = "herbs"
	color = "#7CE0A3"
	dry_grind = TRUE
	tastes = list("cool peppermint" = 1)

// Lemongrass
/obj/item/seeds/herbs/lemongrass
	name = "lemongrass seed pack"
	desc = "Tall, fragrant citrus-scented grass stalks prized for bright, uplifting herbal infusions."
	icon_state = "seed-herbs"
	icon_grow = "herbs-grow"
	icon_dead = "herbs-dead"
	species = "lemongrass"
	plantname = "Lemongrass Clump"
	product = /obj/item/food/grown/herbs/lemongrass
	yield = 6
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.06)

/obj/item/food/grown/herbs/lemongrass
	seed = /obj/item/seeds/herbs/lemongrass
	name = "lemongrass stalks"
	desc = "Aromatic pale-green stalks bursting with bright, sweet lemon-ginger fragrance."
	icon_state = "herbs"
	color = "#C8E66B"
	dry_grind = TRUE
	tastes = list("bright lemongrass" = 1, "sweet citrus" = 1)

// Holy Tulsi (Sacred Basil)
/obj/item/seeds/herbs/tulsi
	name = "holy tulsi seed pack"
	desc = "Sacred purple-stemmed basil prized for its warm clove-and-pepper aroma and restorative properties."
	icon_state = "seed-herbs"
	icon_grow = "herbs-grow"
	icon_dead = "herbs-dead"
	species = "tulsi"
	plantname = "Holy Tulsi Bush"
	product = /obj/item/food/grown/herbs/tulsi
	yield = 5
	mutatelist = null
	rarity = PLANT_MODERATELY_RARE
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.08, /datum/reagent/medicine/salglu_solution = 0.05)

/obj/item/food/grown/herbs/tulsi
	seed = /obj/item/seeds/herbs/tulsi
	name = "holy tulsi leaves"
	desc = "Velvety purple-tinged basil leaves with a warm, comforting clove and sweet spice scent."
	icon_state = "herbs"
	color = "#8A5E9E"
	dry_grind = TRUE
	tastes = list("warm tulsi" = 1, "sweet clove" = 1)

// Lavender
/obj/item/seeds/poppy/lavender
	name = "lavender seed pack"
	desc = "These seeds grow into fragrant purple lavender spikes."
	icon_state = "seed-poppy"
	icon_grow = "poppy-grow"
	icon_harvest = "poppy-harvest"
	species = "lavender"
	plantname = "Lavender Bush"
	product = /obj/item/food/grown/flower/poppy/lavender
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.04, /datum/reagent/medicine/c2/libital = 0.1)

/obj/item/food/grown/flower/poppy/lavender
	seed = /obj/item/seeds/poppy/lavender
	name = "lavender sprig"
	desc = "Velvety violet flower spikes with a deeply relaxing floral perfume."
	icon_state = "poppy"
	color = "#A988E0"
	dry_grind = TRUE
	tastes = list("floral lavender" = 1)

// Hibiscus
/obj/item/seeds/poppy/hibiscus
	name = "hibiscus seed pack"
	desc = "These seeds grow into vibrant crimson hibiscus blossoms."
	icon_state = "seed-geranium"
	icon_grow = "geranium-grow"
	icon_harvest = "geranium-harvest"
	species = "hibiscus"
	plantname = "Hibiscus Shrub"
	product = /obj/item/food/grown/flower/poppy/hibiscus
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.08, /datum/reagent/consumable/sugar = 0.05)

/obj/item/food/grown/flower/poppy/hibiscus
	seed = /obj/item/seeds/poppy/hibiscus
	name = "hibiscus blossom"
	desc = "Deep ruby petals that brew into a tart, jewel-toned cranberry-like infusion."
	icon_state = "geranium"
	color = "#C92A42"
	dry_grind = TRUE
	tastes = list("tart hibiscus" = 1, "berry" = 1)

// Osmanthus
/obj/item/seeds/poppy/osmanthus
	name = "osmanthus seed pack"
	desc = "These seeds grow into clusters of tiny golden-apricot osmanthus blossoms."
	icon_state = "seed-poppy"
	icon_grow = "poppy-grow"
	icon_harvest = "poppy-harvest"
	species = "osmanthus"
	plantname = "Osmanthus Tree"
	product = /obj/item/food/grown/flower/poppy/osmanthus
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.05, /datum/reagent/consumable/honey = 0.06)

/obj/item/food/grown/flower/poppy/osmanthus
	seed = /obj/item/seeds/poppy/osmanthus
	name = "osmanthus blossoms"
	desc = "Golden-orange blossoms with an enchanting honeyed apricot and peach perfume."
	icon_state = "poppy"
	color = "#F2A93B"
	dry_grind = TRUE
	tastes = list("sweet osmanthus" = 1, "ripe apricot" = 1)

// Night-Blooming Jasmine
/obj/item/seeds/poppy/lily/jasmine
	name = "jasmine seed pack"
	desc = "These seeds grow into sweet, intoxicatingly fragrant jasmine blossoms."
	icon_state = "seed-lily"
	icon_grow = "lily-grow"
	icon_harvest = "lily-harvest"
	species = "jasmine"
	plantname = "Jasmine Vine"
	product = /obj/item/food/grown/flower/poppy/lily/jasmine
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.05, /datum/reagent/consumable/honey = 0.05)

/obj/item/food/grown/flower/poppy/lily/jasmine
	seed = /obj/item/seeds/poppy/lily/jasmine
	name = "jasmine blossoms"
	desc = "Delicate white star-shaped flowers prized for perfuming fine green and white teas."
	icon_state = "lily"
	color = "#FFF9E6"
	dry_grind = TRUE
	tastes = list("sweet jasmine" = 1)

// Blue Lotus
/obj/item/seeds/poppy/lily/blue_lotus
	name = "blue lotus seed pack"
	desc = "Tranquil sapphire water-lily blossoms prized by dreamers and mystics."
	icon_state = "seed-lily"
	icon_grow = "lily-grow"
	icon_harvest = "lily-harvest"
	species = "bluelotus"
	plantname = "Blue Lotus"
	product = /obj/item/food/grown/flower/poppy/lily/blue_lotus
	mutatelist = null
	rarity = PLANT_MODERATELY_RARE
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.06, /datum/reagent/medicine/synaptizine = 0.05)

/obj/item/food/grown/flower/poppy/lily/blue_lotus
	seed = /obj/item/seeds/poppy/lily/blue_lotus
	name = "blue lotus blossom"
	desc = "Luminous sapphire-and-gold lotus petals with a serene, ethereal aquatic fragrance."
	icon_state = "lily"
	color = "#5B8CE8"
	dry_grind = TRUE
	tastes = list("serene blue lotus" = 1, "sweet nectar" = 1)

// Ginkgo Leaf (Concussion & Brain Clarity)
/obj/item/seeds/tea/ginkgo
	name = "ginkgo seed pack"
	desc = "Ancient fan-leafed ginkgo saplings prized for restoring memory, focus, and recovering from head trauma."
	icon_state = "seed-teaastra"
	icon_grow = "teaastra-grow"
	icon_harvest = "teaastra-harvest"
	species = "ginkgo"
	plantname = "Ginkgo Sapling"
	product = /obj/item/food/grown/tea/ginkgo
	lifespan = 35
	maturation = 5
	production = 5
	yield = 5
	mutatelist = null
	rarity = PLANT_MODERATELY_RARE
	reagents_add = list(/datum/reagent/medicine/mannitol = 0.08, /datum/reagent/consumable/nutriment/vitamin = 0.05)

/obj/item/food/grown/tea/ginkgo
	seed = /obj/item/seeds/tea/ginkgo
	name = "golden ginkgo leaves"
	desc = "Fan-shaped golden-green ginkgo leaves used in restorative clarity teas."
	icon_state = "tea_astra_leaves"
	color = "#D4C84A"
	dry_grind = TRUE
	tastes = list("earthy ginkgo" = 1, "sweet nut" = 1)

// Elderflower (Soothing & Detoxifying)
/obj/item/seeds/poppy/elderflower
	name = "elderflower seed pack"
	desc = "Clusters of creamy-white elderberry blossoms prized for soothing fevers and purging toxins."
	icon_state = "seed-lily"
	icon_grow = "lily-grow"
	icon_harvest = "lily-harvest"
	species = "elderflower"
	plantname = "Elderflower Bush"
	product = /obj/item/food/grown/flower/poppy/elderflower
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.08, /datum/reagent/consumable/honey = 0.04)

/obj/item/food/grown/flower/poppy/elderflower
	seed = /obj/item/seeds/poppy/elderflower
	name = "elderflower umbel"
	desc = "Fragrant lacy white blossoms with a sweet muscat-berry scent."
	icon_state = "lily"
	color = "#F5F0D8"
	dry_grind = TRUE
	tastes = list("sweet elderflower" = 1, "muscat grape" = 1)

// Echinacea Coneflower (Restorative Bruise & Immune Remedy)
/obj/item/seeds/poppy/echinacea
	name = "echinacea seed pack"
	desc = "Vibrant magenta coneflowers prized by herbalists for mending bruises and deep fatigue."
	icon_state = "seed-geranium"
	icon_grow = "geranium-grow"
	icon_harvest = "geranium-harvest"
	species = "echinacea"
	plantname = "Echinacea Patch"
	product = /obj/item/food/grown/flower/poppy/echinacea
	mutatelist = null
	reagents_add = list(/datum/reagent/medicine/c2/libital = 0.1, /datum/reagent/consumable/nutriment/vitamin = 0.06)

/obj/item/food/grown/flower/poppy/echinacea
	seed = /obj/item/seeds/poppy/echinacea
	name = "echinacea blossom"
	desc = "Spiky copper-centered magenta petals with a warm, tingling herbal taste."
	icon_state = "geranium"
	color = "#D65A9E"
	dry_grind = TRUE
	tastes = list("tingling echinacea" = 1, "honeyed herb" = 1)

// Roasted Oolong
/obj/item/seeds/tea/oolong
	name = "oolong seed pack"
	desc = "Twisted mountain tea leaves prized for their toasted caramel and honey-orchid fragrance."
	icon_state = "seed-teaaspera"
	icon_grow = "teaaspera-grow"
	icon_harvest = "teaaspera-harvest"
	species = "oolong"
	plantname = "Oolong Tea Bush"
	product = /obj/item/food/grown/tea/oolong
	lifespan = 30
	maturation = 5
	production = 5
	yield = 5
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.06, /datum/reagent/toxin/teapowder = 0.1)

/obj/item/food/grown/tea/oolong
	seed = /obj/item/seeds/tea/oolong
	name = "twisted oolong leaves"
	desc = "Rolled amber-green tea leaves with a rich toasted caramel and orchid aroma."
	icon_state = "tea_aspera_leaves"
	color = "#B8843B"
	dry_grind = TRUE
	tastes = list("toasted oolong" = 1, "honey orchid" = 1)

// Ceremonial Matcha
/obj/item/seeds/tea/matcha
	name = "shade-grown matcha seed pack"
	desc = "Vibrant emerald shade-grown tea bushes that steep into a rich, velvety jade infusion."
	icon_state = "seed-teaastra"
	icon_grow = "teaastra-grow"
	icon_harvest = "teaastra-harvest"
	species = "matcha"
	plantname = "Shade-Grown Matcha Bush"
	product = /obj/item/food/grown/tea/matcha
	lifespan = 25
	maturation = 6
	production = 5
	yield = 4
	mutatelist = null
	rarity = PLANT_MODERATELY_RARE
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.08, /datum/reagent/toxin/teapowder = 0.12)

/obj/item/food/grown/tea/matcha
	seed = /obj/item/seeds/tea/matcha
	name = "emerald matcha leaves"
	desc = "Intensely green shade-grown tea leaves that brew into a bright jade liquor or creamy green latte."
	icon_state = "tea_astra_leaves"
	color = "#4EB857"
	dry_grind = TRUE
	tastes = list("velvety matcha" = 1, "sweet umami" = 1)

// Aged Pu-erh
/obj/item/seeds/tea/puerh
	name = "pu-erh seed pack"
	desc = "Broad-leafed ancient tea trees whose dark leaves develop a deep woodland-earth and sweet fig character."
	icon_state = "seed-teaaspera"
	icon_grow = "teaaspera-grow"
	icon_harvest = "teaaspera-harvest"
	species = "puerh"
	plantname = "Ancient Pu-erh Tree"
	product = /obj/item/food/grown/tea/puerh
	lifespan = 40
	endurance = 30
	maturation = 6
	production = 6
	yield = 5
	mutatelist = null
	rarity = PLANT_MODERATELY_RARE
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.06, /datum/reagent/consumable/nutriment/vitamin = 0.06)

/obj/item/food/grown/tea/puerh
	seed = /obj/item/seeds/tea/puerh
	name = "dark pu-erh leaves"
	desc = "Deep mahogany tea leaves prized for soothing digestion and clearing toxins."
	icon_state = "tea_aspera_leaves"
	color = "#542E1E"
	dry_grind = TRUE
	tastes = list("earthy pu-erh" = 1, "sweet dried fig" = 1)

// Honeybush
/obj/item/seeds/tea/honeybush
	name = "honeybush seed pack"
	desc = "Golden-flowered mountain shrubs related to rooibos, bursting with sweet wildflower honey and apricot aroma."
	icon_state = "seed-teaastra"
	icon_grow = "teaastra-grow"
	icon_harvest = "teaastra-harvest"
	species = "honeybush"
	plantname = "Honeybush Shrub"
	product = /obj/item/food/grown/tea/honeybush
	lifespan = 30
	maturation = 4
	production = 4
	yield = 6
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/honey = 0.08, /datum/reagent/consumable/nutriment/vitamin = 0.05)

/obj/item/food/grown/tea/honeybush
	seed = /obj/item/seeds/tea/honeybush
	name = "honeybush twigs"
	desc = "Fragrant amber-gold honeybush shoots that steep into a naturally sweet, throat-soothing infusion."
	icon_state = "tea_astra_leaves"
	color = "#E09A38"
	dry_grind = TRUE
	tastes = list("wildflower honeybush" = 1, "warm apricot" = 1)

// Golden Chrysanthemum
/obj/item/seeds/poppy/chrysanthemum
	name = "chrysanthemum seed pack"
	desc = "Sunlit golden flower heads prized for cooling heat, soothing burns, and easing eye strain."
	icon_state = "seed-poppy"
	icon_grow = "poppy-grow"
	icon_harvest = "poppy-harvest"
	species = "chrysanthemum"
	plantname = "Chrysanthemum Patch"
	product = /obj/item/food/grown/flower/poppy/chrysanthemum
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.06, /datum/reagent/consumable/honey = 0.04)

/obj/item/food/grown/flower/poppy/chrysanthemum
	seed = /obj/item/seeds/poppy/chrysanthemum
	name = "golden chrysanthemum"
	desc = "Crisp, sunlit golden petals with a sweet, cooling floral aroma."
	icon_state = "poppy"
	color = "#F2C438"
	dry_grind = TRUE
	tastes = list("crisp chrysanthemum" = 1, "light honey" = 1)

// Starlight Butterfly Pea
/obj/item/seeds/poppy/lily/butterfly_pea
	name = "butterfly pea seed pack"
	desc = "Deep indigo blossoms that brew cobalt blue and shift toward luminous violet when paired with citrus."
	icon_state = "seed-lily"
	icon_grow = "lily-grow"
	icon_harvest = "lily-harvest"
	species = "butterflypea"
	plantname = "Butterfly Pea Vine"
	product = /obj/item/food/grown/flower/poppy/lily/butterfly_pea
	mutatelist = null
	rarity = PLANT_MODERATELY_RARE
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.06)

/obj/item/food/grown/flower/poppy/lily/butterfly_pea
	seed = /obj/item/seeds/poppy/lily/butterfly_pea
	name = "butterfly pea blossoms"
	desc = "Velvety cobalt-indigo blossoms with a sweet, earthy pea-flower aroma."
	icon_state = "lily"
	color = "#3B5BDB"
	dry_grind = TRUE
	tastes = list("earthy butterfly pea" = 1, "sweet nectar" = 1)

// Yerba Mate
/obj/item/seeds/tea/yerba_mate
	name = "yerba mate seed pack"
	desc = "South American holly saplings whose toasted leaves brew a brisk, woodsy, energizing infusion."
	icon_state = "seed-teaaspera"
	icon_grow = "teaaspera-grow"
	icon_harvest = "teaaspera-harvest"
	species = "yerbamate"
	plantname = "Yerba Mate Tree"
	product = /obj/item/food/grown/tea/yerba_mate
	lifespan = 35
	maturation = 5
	production = 5
	yield = 5
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.06, /datum/reagent/toxin/teapowder = 0.12)

/obj/item/food/grown/tea/yerba_mate
	seed = /obj/item/seeds/tea/yerba_mate
	name = "yerba mate leaves"
	desc = "Crushed woodland holly leaves with an earthy, invigorating mate aroma."
	icon_state = "tea_aspera_leaves"
	color = "#5E8C4A"
	dry_grind = TRUE
	tastes = list("woodsy yerba mate" = 1, "toasted herb" = 1)

// Genmaicha (Toasted Rice Tea)
/obj/item/seeds/tea/genmaicha
	name = "genmaicha seed pack"
	desc = "Fragrant green tea bushes cultivated alongside sweet toasted grain kernels for a nutty, popcorn-scented brew."
	icon_state = "seed-teaastra"
	icon_grow = "teaastra-grow"
	icon_harvest = "teaastra-harvest"
	species = "genmaicha"
	plantname = "Genmaicha Tea Bush"
	product = /obj/item/food/grown/tea/genmaicha
	lifespan = 25
	maturation = 4
	production = 4
	yield = 6
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment = 0.08, /datum/reagent/consumable/nutriment/vitamin = 0.04)

/obj/item/food/grown/tea/genmaicha
	seed = /obj/item/seeds/tea/genmaicha
	name = "genmaicha toasted leaves"
	desc = "Crisp green tea leaves speckled with golden puffed rice kernels."
	icon_state = "tea_astra_leaves"
	color = "#B5A854"
	dry_grind = TRUE
	tastes = list("toasted rice" = 1, "nutty green tea" = 1)

// Bergamot (Earl Grey Leaf)
/obj/item/seeds/tea/bergamot
	name = "bergamot tea seed pack"
	desc = "Aromatic citrus-scented tea bushes whose leaves carry the classic bright perfume of Earl Grey."
	icon_state = "seed-teaastra"
	icon_grow = "teaastra-grow"
	icon_harvest = "teaastra-harvest"
	species = "bergamot"
	plantname = "Bergamot Tea Bush"
	product = /obj/item/food/grown/tea/bergamot
	lifespan = 30
	maturation = 5
	production = 5
	yield = 5
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.06, /datum/reagent/toxin/teapowder = 0.08)

/obj/item/food/grown/tea/bergamot
	seed = /obj/item/seeds/tea/bergamot
	name = "bergamot-scented tea leaves"
	desc = "Silky dark-green leaves bursting with bright citrus-blossom bergamot oil."
	icon_state = "tea_astra_leaves"
	color = "#689E6E"
	dry_grind = TRUE
	tastes = list("fragrant bergamot" = 1, "citrus blossom" = 1)

// Sencha (Steamed Spring Green)
/obj/item/seeds/tea/sencha
	name = "sencha seed pack"
	desc = "Sun-drenched spring tea bushes prized for their crisp, sweet, grassy-fresh liquor."
	icon_state = "seed-teaastra"
	icon_grow = "teaastra-grow"
	icon_harvest = "teaastra-harvest"
	species = "sencha"
	plantname = "Sencha Tea Bush"
	product = /obj/item/food/grown/tea/sencha
	lifespan = 25
	maturation = 4
	production = 4
	yield = 6
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.08, /datum/reagent/toxin/teapowder = 0.08)

/obj/item/food/grown/tea/sencha
	seed = /obj/item/seeds/tea/sencha
	name = "spring sencha leaves"
	desc = "Needle-rolled emerald tea leaves with a clean, sweet spring-meadow aroma."
	icon_state = "tea_astra_leaves"
	color = "#5EC468"
	dry_grind = TRUE
	tastes = list("crisp spring sencha" = 1, "sweet grass" = 1)

// Cardamom Pods (Spiced Chai)
/obj/item/seeds/herbs/cardamom
	name = "cardamom seed pack"
	desc = "Aromatic spice shrubs producing fragrant green pods essential for authentic masala chai."
	icon_state = "seed-herbs"
	icon_grow = "herbs-grow"
	icon_dead = "herbs-dead"
	species = "cardamom"
	plantname = "Cardamom Shrub"
	product = /obj/item/food/grown/herbs/cardamom
	yield = 5
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.05, /datum/reagent/consumable/capsaicin = 0.03)

/obj/item/food/grown/herbs/cardamom
	seed = /obj/item/seeds/herbs/cardamom
	name = "green cardamom pods"
	desc = "Fragrant emerald spice pods with a sweet, warm eucalyptus-and-citrus aroma."
	icon_state = "herbs"
	color = "#8FBD6A"
	dry_grind = TRUE
	tastes = list("warm cardamom" = 1, "sweet spice" = 1)

// Void-Kissed Silverleaf
/obj/item/seeds/tea/void_tea
	name = "void-kissed silverleaf seed pack"
	desc = "Rare, starlight-veined tea leaves mutated from Tea Astra that steep into an abyssal violet elixir."
	icon_state = "seed-teaastra"
	icon_grow = "teaastra-grow"
	icon_harvest = "teaastra-harvest"
	species = "voidtea"
	plantname = "Void-Kissed Silverleaf Bush"
	product = /obj/item/food/grown/tea/void_tea
	lifespan = 30
	maturation = 6
	production = 6
	yield = 4
	mutatelist = null
	rarity = PLANT_MODERATELY_RARE
	reagents_add = list(/datum/reagent/medicine/mannitol = 0.06, /datum/reagent/consumable/nutriment/vitamin = 0.06)

/obj/item/food/grown/tea/void_tea
	seed = /obj/item/seeds/tea/void_tea
	name = "void-kissed silverleaf tips"
	desc = "Velvety obsidian-indigo tea tips veined with faint starlight."
	icon_state = "tea_astra_leaves"
	color = "#5E3B9E"
	dry_grind = TRUE
	tastes = list("cosmic starlight" = 1, "velvety dark tea" = 1)

// Darjeeling First Flush
/obj/item/seeds/tea/darjeeling
	name = "darjeeling seed pack"
	desc = "High-altitude mountain tea bushes prized for their bright floral muscatel and white-grape aroma."
	icon_state = "seed-teaastra"
	icon_grow = "teaastra-grow"
	icon_harvest = "teaastra-harvest"
	species = "darjeeling"
	plantname = "Darjeeling Tea Bush"
	product = /obj/item/food/grown/tea/darjeeling
	lifespan = 30
	maturation = 5
	production = 5
	yield = 5
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.08, /datum/reagent/toxin/teapowder = 0.09)

/obj/item/food/grown/tea/darjeeling
	seed = /obj/item/seeds/tea/darjeeling
	name = "darjeeling first-flush tips"
	desc = "Delicate golden-tipped tea leaves with a crisp floral muscatel fragrance."
	icon_state = "tea_astra_leaves"
	color = "#C9A84C"
	dry_grind = TRUE
	tastes = list("floral darjeeling" = 1, "sweet muscatel" = 1)

// Hojicha (Roasted Twig Tea)
/obj/item/seeds/tea/hojicha
	name = "hojicha seed pack"
	desc = "Roasted green tea twigs and stems prized for their warm toasted hazelnut and caramel aroma."
	icon_state = "seed-teaaspera"
	icon_grow = "teaaspera-grow"
	icon_harvest = "teaaspera-harvest"
	species = "hojicha"
	plantname = "Hojicha Tea Bush"
	product = /obj/item/food/grown/tea/hojicha
	lifespan = 30
	maturation = 4
	production = 4
	yield = 6
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.05, /datum/reagent/consumable/sugar = 0.05)

/obj/item/food/grown/tea/hojicha
	seed = /obj/item/seeds/tea/hojicha
	name = "roasted hojicha twigs"
	desc = "Amber-brown roasted tea leaves and twigs with a cozy caramel and hazelnut scent."
	icon_state = "tea_aspera_leaves"
	color = "#8F5A32"
	dry_grind = TRUE
	tastes = list("roasted hojicha" = 1, "toasted hazelnut" = 1)

// Ashen Cinderleaf (Lavaland Ember Tea)
/obj/item/seeds/tea/cinderleaf
	name = "ashen cinderleaf seed pack"
	desc = "Heat-forged crimson-ash tea bushes adapted to volcanic vents, brewing a smoky ember-cinnamon liquor."
	icon_state = "seed-teaaspera"
	icon_grow = "teaaspera-grow"
	icon_harvest = "teaaspera-harvest"
	species = "cinderleaf"
	plantname = "Ashen Cinderleaf Bush"
	product = /obj/item/food/grown/tea/cinderleaf
	lifespan = 35
	endurance = 40
	maturation = 6
	production = 6
	yield = 4
	mutatelist = null
	rarity = PLANT_MODERATELY_RARE
	reagents_add = list(/datum/reagent/consumable/capsaicin = 0.04, /datum/reagent/consumable/nutriment/vitamin = 0.06)

/obj/item/food/grown/tea/cinderleaf
	seed = /obj/item/seeds/tea/cinderleaf
	name = "ashen cinderleaf tips"
	desc = "Charcoal-rimmed crimson tea leaves radiating a warm ember and spiced clove aroma."
	icon_state = "tea_aspera_leaves"
	color = "#A83228"
	dry_grind = TRUE
	tastes = list("smoky cinderleaf" = 1, "warm ember spice" = 1)

// Ginger Root
/obj/item/seeds/herbs/ginger
	name = "ginger root seed pack"
	desc = "Aromatic golden rhizomes prized for warming, purifying, and stomach-settling herbal infusions."
	icon_state = "seed-herbs"
	icon_grow = "herbs-grow"
	icon_dead = "herbs-dead"
	species = "ginger"
	plantname = "Ginger Plant"
	product = /obj/item/food/grown/herbs/ginger
	yield = 5
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/nutriment/vitamin = 0.06, /datum/reagent/consumable/nutriment/vitamin = 0.04)

/obj/item/food/grown/herbs/ginger
	seed = /obj/item/seeds/herbs/ginger
	name = "sliced ginger root"
	desc = "Fragrant golden-cream ginger slices with a bright, zesty warmth."
	icon_state = "herbs"
	color = "#E3C16F"
	dry_grind = TRUE
	tastes = list("zesty ginger" = 1, "warm spice" = 1)

// Cinnamon Bark
/obj/item/seeds/herbs/cinnamon
	name = "cinnamon cassia seed pack"
	desc = "Fragrant spice shrubs whose curled inner bark quills bring sweet bakery warmth to any tea blend."
	icon_state = "seed-herbs"
	icon_grow = "herbs-grow"
	icon_dead = "herbs-dead"
	species = "cinnamon"
	plantname = "Cinnamon Shrub"
	product = /obj/item/food/grown/herbs/cinnamon
	yield = 5
	mutatelist = null
	reagents_add = list(/datum/reagent/consumable/sugar = 0.06, /datum/reagent/consumable/nutriment/vitamin = 0.04)

/obj/item/food/grown/herbs/cinnamon
	seed = /obj/item/seeds/herbs/cinnamon
	name = "cinnamon bark quills"
	desc = "Rolled reddish-brown cinnamon quills bursting with sweet, warm spice."
	icon_state = "herbs"
	color = "#A64B2A"
	dry_grind = TRUE
	tastes = list("sweet cinnamon" = 1, "warm cassia" = 1)

// Passionflower
/obj/item/seeds/poppy/passionflower
	name = "passionflower seed pack"
	desc = "Intricate violet-and-white climbing blossoms prized by herbalists for deep tranquility."
	icon_state = "seed-poppy"
	icon_grow = "poppy-grow"
	icon_harvest = "poppy-harvest"
	species = "passionflower"
	plantname = "Passionflower Vine"
	product = /obj/item/food/grown/flower/poppy/passionflower
	mutatelist = null
	reagents_add = list(/datum/reagent/medicine/c2/libital = 0.08, /datum/reagent/consumable/nutriment/vitamin = 0.05)

/obj/item/food/grown/flower/poppy/passionflower
	seed = /obj/item/seeds/poppy/passionflower
	name = "passionflower blossom"
	desc = "Striking twilight-violet blossoms with a serene, sweet-earthy perfume."
	icon_state = "poppy"
	color = "#7E52C4"
	dry_grind = TRUE
	tastes = list("tranquil passionflower" = 1, "sweet nectar" = 1)
