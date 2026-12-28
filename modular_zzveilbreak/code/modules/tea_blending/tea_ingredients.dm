// Core tea leaves, herbs, flowers, mood events, blend synergies, and custom blended tea reagent.

#define TEA_EFFECT_CALM "calm"
#define TEA_EFFECT_RELAXED "relaxed"
#define TEA_EFFECT_ENERGIZED "energized"
#define TEA_EFFECT_HAPPY "happy"
#define TEA_EFFECT_BUZZED "buzzed"
#define TEA_EFFECT_ROMANTIC "romantic"
#define TEA_EFFECT_GLOWING "glowing"
#define TEA_EFFECT_CHILLED "chilled"
#define TEA_EFFECT_SPICED "spiced"
#define TEA_EFFECT_HEALING "healing"
#define TEA_EFFECT_DREAMY "dreamy"
#define TEA_EFFECT_SOBERING "sobering"
#define TEA_EFFECT_STAMINA "stamina"
#define TEA_EFFECT_SOOTHING_THROAT "soothing_throat"
#define TEA_EFFECT_VOID_TOUCHED "void_touched"
#define TEA_EFFECT_SOOTHE_BURNS "soothe_burns"
#define TEA_EFFECT_MEND_BRUISES "mend_bruises"
#define TEA_EFFECT_DETOX "detox"
#define TEA_EFFECT_MEND_CONCUSSION "mend_concussion"
#define TEA_EFFECT_BLOOD_TONIC "blood_tonic"

/datum/mood_event/tea_calm
	description = "A warm, calming cup of tea has quieted my racing thoughts."
	mood_change = 2
	timeout = 6 MINUTES

/datum/mood_event/tea_relaxed
	description = "Soothing herbal warmth has melted the tension from my shoulders."
	mood_change = 3
	timeout = 6 MINUTES

/datum/mood_event/tea_energized
	description = "A crisp, invigorating brew has left me wide awake and focused."
	mood_change = 2
	timeout = 6 MINUTES

/datum/mood_event/tea_happy
	description = "That fragrant cup of tea tasted like pure joy."
	mood_change = 4
	timeout = 7 MINUTES

/datum/mood_event/tea_buzzed
	description = "A heady, aromatic infusion has given me a pleasant, cozy buzz."
	mood_change = 3
	timeout = 6 MINUTES

/datum/mood_event/tea_romantic
	description = "A sweet, heady floral brew has left me feeling warm and flushed."
	mood_change = 3
	timeout = 6 MINUTES

/datum/mood_event/tea_glowing
	description = "Sipping luminescent tea feels strangely magical."
	mood_change = 2
	timeout = 6 MINUTES

/datum/mood_event/tea_chilled
	description = "A crisp, cooling infusion has refreshed me from head to toe."
	mood_change = 2
	timeout = 6 MINUTES

/datum/mood_event/tea_spiced
	description = "A fiery, spiced brew has warmed me right to my core."
	mood_change = 2
	timeout = 6 MINUTES

/datum/mood_event/tea_healing
	description = "A rich, restorative herbal infusion is mending my aches."
	mood_change = 3
	timeout = 6 MINUTES

/datum/mood_event/tea_dreamy
	description = "A whimsical, otherworldly tea has filled my head with daydreaming."
	mood_change = 3
	timeout = 6 MINUTES

/datum/mood_event/tea_sobering
	description = "A sharp, clarifying brew has cleared the fog right out of my head."
	mood_change = 2
	timeout = 6 MINUTES

/datum/mood_event/tea_stamina
	description = "A hearty, revitalizing brew has given me a strong second wind."
	mood_change = 2
	timeout = 6 MINUTES

/datum/mood_event/tea_soothing_throat
	description = "Warm, silky nectar has soothed my throat and voice."
	mood_change = 2
	timeout = 6 MINUTES

/datum/mood_event/tea_void_touched
	description = "A taste of cosmic starlight lingers on my tongue."
	mood_change = 3
	timeout = 6 MINUTES

/datum/tea_ingredient
	var/id
	var/name
	var/plant_type
	var/aroma_note
	var/taste_note
	var/liquor_color = "#B5651D"
	var/effect_tag = TEA_EFFECT_CALM
	var/potency = 1

// Core Tea Leaves & Bushes
/datum/tea_ingredient/tea_aspera
	id = "tea_aspera"
	name = "Tea Aspera"
	plant_type = /obj/item/food/grown/tea
	aroma_note = "brisk toasted tea leaves"
	taste_note = "classic brisk black tea"
	liquor_color = "#9C4A1A"
	effect_tag = TEA_EFFECT_ENERGIZED
	potency = 1

/datum/tea_ingredient/tea_astra
	id = "tea_astra"
	name = "Tea Astra"
	plant_type = /obj/item/food/grown/tea/astra
	aroma_note = "bright astral green tea"
	taste_note = "crisp grassy green tea"
	liquor_color = "#7EA84E"
	effect_tag = TEA_EFFECT_ENERGIZED
	potency = 2

/datum/tea_ingredient/white_tea
	id = "white_tea"
	name = "Silver Needle White Tea"
	plant_type = /obj/item/food/grown/tea/white_tea
	aroma_note = "silky honeyed white tea buds"
	taste_note = "delicate sweet white tea"
	liquor_color = "#E3D9B8"
	effect_tag = TEA_EFFECT_SOOTHING_THROAT
	potency = 2

/datum/tea_ingredient/lapsang
	id = "lapsang"
	name = "Smoked Lapsang"
	plant_type = /obj/item/food/grown/tea/lapsang
	aroma_note = "rich campfire pine smoke"
	taste_note = "bold smoky black tea"
	liquor_color = "#6E3524"
	effect_tag = TEA_EFFECT_STAMINA
	potency = 2

/datum/tea_ingredient/chamomile
	id = "chamomile"
	name = "Chamomile"
	plant_type = /obj/item/food/grown/tea/chamomile
	aroma_note = "warm honeyed apple blossoms"
	taste_note = "sweet golden chamomile"
	liquor_color = "#E3B842"
	effect_tag = TEA_EFFECT_CALM
	potency = 2

/datum/tea_ingredient/rooibos
	id = "rooibos"
	name = "Spiced Rooibos"
	plant_type = /obj/item/food/grown/tea/rooibos
	aroma_note = "sweet roasted redbush bark"
	taste_note = "earthy copper rooibos"
	liquor_color = "#B83D24"
	effect_tag = TEA_EFFECT_RELAXED
	potency = 2

/datum/tea_ingredient/oolong
	id = "oolong"
	name = "Roasted Oolong"
	plant_type = /obj/item/food/grown/tea/oolong
	aroma_note = "toasted caramel and honey orchid"
	taste_note = "silky amber oolong"
	liquor_color = "#C97E2E"
	effect_tag = TEA_EFFECT_STAMINA
	potency = 2

/datum/tea_ingredient/matcha
	id = "matcha"
	name = "Ceremonial Matcha"
	plant_type = /obj/item/food/grown/tea/matcha
	aroma_note = "vibrant shade-grown jade tea"
	taste_note = "velvety sweet umami matcha"
	liquor_color = "#3EB849"
	effect_tag = TEA_EFFECT_ENERGIZED
	potency = 3

/datum/tea_ingredient/puerh
	id = "puerh"
	name = "Aged Pu-erh"
	plant_type = /obj/item/food/grown/tea/puerh
	aroma_note = "deep woodland earth and sweet fig"
	taste_note = "rich mahogany pu-erh"
	liquor_color = "#592818"
	effect_tag = TEA_EFFECT_DETOX
	potency = 3

/datum/tea_ingredient/honeybush
	id = "honeybush"
	name = "Honeybush"
	plant_type = /obj/item/food/grown/tea/honeybush
	aroma_note = "wildflower honey and warm apricot"
	taste_note = "naturally sweet honeybush"
	liquor_color = "#D98A2B"
	effect_tag = TEA_EFFECT_SOOTHING_THROAT
	potency = 2

/datum/tea_ingredient/chrysanthemum
	id = "chrysanthemum"
	name = "Golden Chrysanthemum"
	plant_type = /obj/item/food/grown/flower/poppy/chrysanthemum
	aroma_note = "crisp sunlit chrysanthemum blossoms"
	taste_note = "cooling golden chrysanthemum"
	liquor_color = "#EBC034"
	effect_tag = TEA_EFFECT_SOOTHE_BURNS
	potency = 2

/datum/tea_ingredient/butterfly_pea
	id = "butterfly_pea"
	name = "Starlight Butterfly Pea"
	plant_type = /obj/item/food/grown/flower/poppy/lily/butterfly_pea
	aroma_note = "sweet cobalt starlight nectar"
	taste_note = "velvety indigo pea-flower"
	liquor_color = "#365CE0"
	effect_tag = TEA_EFFECT_VOID_TOUCHED
	potency = 2

/datum/tea_ingredient/yerba_mate
	id = "yerba_mate"
	name = "Yerba Mate"
	plant_type = /obj/item/food/grown/tea/yerba_mate
	aroma_note = "woodsy toasted yerba mate"
	taste_note = "brisk earthy mate"
	liquor_color = "#6E8F3B"
	effect_tag = TEA_EFFECT_STAMINA
	potency = 2

/datum/tea_ingredient/genmaicha
	id = "genmaicha"
	name = "Toasted Genmaicha"
	plant_type = /obj/item/food/grown/tea/genmaicha
	aroma_note = "warm toasted rice and green tea"
	taste_note = "nutty roasted grain tea"
	liquor_color = "#B8A642"
	effect_tag = TEA_EFFECT_CALM
	potency = 2

/datum/tea_ingredient/bergamot
	id = "bergamot"
	name = "Bergamot Tea Leaf"
	plant_type = /obj/item/food/grown/tea/bergamot
	aroma_note = "bright citrus-blossom bergamot"
	taste_note = "aromatic Earl Grey citrus"
	liquor_color = "#9E5E24"
	effect_tag = TEA_EFFECT_HAPPY
	potency = 2

/datum/tea_ingredient/sencha
	id = "sencha"
	name = "Spring Sencha"
	plant_type = /obj/item/food/grown/tea/sencha
	aroma_note = "fresh steamed spring meadow"
	taste_note = "crisp sweet green sencha"
	liquor_color = "#68B84E"
	effect_tag = TEA_EFFECT_SOBERING
	potency = 2

/datum/tea_ingredient/cardamom
	id = "cardamom"
	name = "Green Cardamom"
	plant_type = /obj/item/food/grown/herbs/cardamom
	aroma_note = "sweet warm cardamom spice"
	taste_note = "fragrant chai spice"
	liquor_color = "#8C7A3B"
	effect_tag = TEA_EFFECT_SPICED
	potency = 2

/datum/tea_ingredient/void_tea
	id = "void_tea"
	name = "Void-Kissed Silverleaf"
	plant_type = /obj/item/food/grown/tea/void_tea
	aroma_note = "abyssal starlight and ozone"
	taste_note = "velvety cosmic tea"
	liquor_color = "#5B36A8"
	effect_tag = TEA_EFFECT_MEND_CONCUSSION
	potency = 3

/datum/tea_ingredient/darjeeling
	id = "darjeeling"
	name = "Darjeeling First Flush"
	plant_type = /obj/item/food/grown/tea/darjeeling
	aroma_note = "floral muscatel and white grape"
	taste_note = "crisp high-altitude darjeeling"
	liquor_color = "#C99A3E"
	effect_tag = TEA_EFFECT_ENERGIZED
	potency = 2

/datum/tea_ingredient/hojicha
	id = "hojicha"
	name = "Roasted Hojicha"
	plant_type = /obj/item/food/grown/tea/hojicha
	aroma_note = "toasted hazelnut and warm caramel"
	taste_note = "cozy roasted twig tea"
	liquor_color = "#8A4F28"
	effect_tag = TEA_EFFECT_RELAXED
	potency = 2

/datum/tea_ingredient/cinderleaf
	id = "cinderleaf"
	name = "Ashen Cinderleaf"
	plant_type = /obj/item/food/grown/tea/cinderleaf
	aroma_note = "volcanic ember and spiced clove"
	taste_note = "rich smoky cinderleaf"
	liquor_color = "#9E2A22"
	effect_tag = TEA_EFFECT_BLOOD_TONIC
	potency = 3

/datum/tea_ingredient/ginger
	id = "ginger"
	name = "Sliced Ginger Root"
	plant_type = /obj/item/food/grown/herbs/ginger
	aroma_note = "zesty golden ginger warmth"
	taste_note = "bright spicy ginger"
	liquor_color = "#D9B24C"
	effect_tag = TEA_EFFECT_DETOX
	potency = 2

/datum/tea_ingredient/cinnamon
	id = "cinnamon"
	name = "Cinnamon Bark"
	plant_type = /obj/item/food/grown/herbs/cinnamon
	aroma_note = "sweet warm cassia cinnamon"
	taste_note = "fragrant spiced cinnamon"
	liquor_color = "#A34524"
	effect_tag = TEA_EFFECT_SPICED
	potency = 2

/datum/tea_ingredient/passionflower
	id = "passionflower"
	name = "Passionflower"
	plant_type = /obj/item/food/grown/flower/poppy/passionflower
	aroma_note = "serene twilight passionflower"
	taste_note = "tranquil sweet blossom"
	liquor_color = "#7B52BF"
	effect_tag = TEA_EFFECT_CALM
	potency = 2

// Herbs & Flowers
/datum/tea_ingredient/herbs
	id = "herbs"
	name = "Garden Herbs"
	plant_type = /obj/item/food/grown/herbs
	aroma_note = "savory culinary herbs"
	taste_note = "earthy garden herbs"
	liquor_color = "#6E8F4E"
	effect_tag = TEA_EFFECT_CALM
	potency = 1

/datum/tea_ingredient/peppermint
	id = "peppermint"
	name = "Peppermint"
	plant_type = /obj/item/food/grown/herbs/mint
	aroma_note = "cool crisp peppermint"
	taste_note = "refreshing menthol mint"
	liquor_color = "#6AB88A"
	effect_tag = TEA_EFFECT_CHILLED
	potency = 2

/datum/tea_ingredient/lemongrass
	id = "lemongrass"
	name = "Lemongrass"
	plant_type = /obj/item/food/grown/herbs/lemongrass
	aroma_note = "bright sweet lemongrass"
	taste_note = "zesty lemon-ginger grass"
	liquor_color = "#C4D95B"
	effect_tag = TEA_EFFECT_SOBERING
	potency = 2

/datum/tea_ingredient/tulsi
	id = "tulsi"
	name = "Holy Tulsi"
	plant_type = /obj/item/food/grown/herbs/tulsi
	aroma_note = "warm clove-scented sacred basil"
	taste_note = "spiced honey basil"
	liquor_color = "#8E5A82"
	effect_tag = TEA_EFFECT_MEND_BRUISES
	potency = 2

/datum/tea_ingredient/lavender
	id = "lavender"
	name = "Lavender"
	plant_type = /obj/item/food/grown/flower/poppy/lavender
	aroma_note = "velvety mountain lavender"
	taste_note = "soothing floral lavender"
	liquor_color = "#916CC9"
	effect_tag = TEA_EFFECT_RELAXED
	potency = 2

/datum/tea_ingredient/hibiscus
	id = "hibiscus"
	name = "Hibiscus"
	plant_type = /obj/item/food/grown/flower/poppy/hibiscus
	aroma_note = "tangy ruby hibiscus petals"
	taste_note = "tart jewel-red hibiscus"
	liquor_color = "#B81D3A"
	effect_tag = TEA_EFFECT_HAPPY
	potency = 2

/datum/tea_ingredient/osmanthus
	id = "osmanthus"
	name = "Osmanthus Blossoms"
	plant_type = /obj/item/food/grown/flower/poppy/osmanthus
	aroma_note = "honeyed apricot blossoms"
	taste_note = "velvety golden apricot"
	liquor_color = "#E8A238"
	effect_tag = TEA_EFFECT_SOOTHING_THROAT
	potency = 2

/datum/tea_ingredient/jasmine
	id = "jasmine"
	name = "Jasmine"
	plant_type = /obj/item/food/grown/flower/poppy/lily/jasmine
	aroma_note = "heady night-blooming jasmine"
	taste_note = "silky perfumed jasmine"
	liquor_color = "#E6D89C"
	effect_tag = TEA_EFFECT_ROMANTIC
	potency = 2

/datum/tea_ingredient/blue_lotus
	id = "blue_lotus"
	name = "Blue Lotus"
	plant_type = /obj/item/food/grown/flower/poppy/lily/blue_lotus
	aroma_note = "serene sapphire water-lily"
	taste_note = "ethereal aquatic lotus"
	liquor_color = "#5482D6"
	effect_tag = TEA_EFFECT_MEND_CONCUSSION
	potency = 2

/datum/tea_ingredient/rose
	id = "rose"
	name = "Rose Petals"
	plant_type = /obj/item/food/grown/flower/rose
	aroma_note = "sweet garden rosebuds"
	taste_note = "velvety rosewater"
	liquor_color = "#D14B6A"
	effect_tag = TEA_EFFECT_ROMANTIC
	potency = 2

/datum/tea_ingredient/poppy
	id = "poppy"
	name = "Poppy Petals"
	plant_type = /obj/item/food/grown/flower/poppy
	aroma_note = "drowsy crimson poppy"
	taste_note = "mellow nutty poppy"
	liquor_color = "#A83232"
	effect_tag = TEA_EFFECT_RELAXED
	potency = 1

/datum/tea_ingredient/geranium
	id = "geranium"
	name = "Geranium Petals"
	plant_type = /obj/item/food/grown/flower/poppy/geranium
	aroma_note = "rosy citrus geranium"
	taste_note = "bright herbal blossom"
	liquor_color = "#D96B84"
	effect_tag = TEA_EFFECT_CALM
	potency = 1

/datum/tea_ingredient/lily
	id = "lily"
	name = "White Lily"
	plant_type = /obj/item/food/grown/flower/poppy/lily
	aroma_note = "pure sweet lily nectar"
	taste_note = "delicate floral lily"
	liquor_color = "#EDE4C8"
	effect_tag = TEA_EFFECT_CALM
	potency = 1

/datum/tea_ingredient/harebell
	id = "harebell"
	name = "Harebell"
	plant_type = /obj/item/food/grown/flower/harebell
	aroma_note = "sweet wildflower nectar"
	taste_note = "light meadow honey"
	liquor_color = "#7C95D6"
	effect_tag = TEA_EFFECT_HAPPY
	potency = 1

/datum/tea_ingredient/sunflower
	id = "sunflower"
	name = "Sunflower Petals"
	plant_type = /obj/item/food/grown/flower/sunflower
	aroma_note = "warm toasted seeds and sunshine"
	taste_note = "bright golden sunflower"
	liquor_color = "#E0A82E"
	effect_tag = TEA_EFFECT_HAPPY
	potency = 1

/datum/tea_ingredient/moonflower
	id = "moonflower"
	name = "Moonflower"
	plant_type = /obj/item/food/grown/flower/moonflower
	aroma_note = "cool silvery midnight nectar"
	taste_note = "dreamy moonlit nectar"
	liquor_color = "#7E6BC4"
	effect_tag = TEA_EFFECT_DREAMY
	potency = 2

GLOBAL_LIST_INIT(tea_ingredients_by_id, init_tea_ingredients())

/proc/init_tea_ingredients()
	var/list/map = list()
	for(var/t as anything in subtypesof(/datum/tea_ingredient))
		var/datum/tea_ingredient/ing = new t()
		map[ing.id] = ing
	return map

/proc/find_tea_ingredient_for_item(obj/item/food/grown/plant)
	if(!istype(plant))
		return null
	var/datum/tea_ingredient/best_match = null
	var/best_depth = -1
	for(var/id in GLOB.tea_ingredients_by_id)
		var/datum/tea_ingredient/ing = GLOB.tea_ingredients_by_id[id]
		if(istype(plant, ing.plant_type))
			var/specificity = length(splittext("[ing.plant_type]", "/"))
			if(specificity > best_depth)
				best_depth = specificity
				best_match = ing
	return best_match

/proc/check_tea_blend_synergy(list/ingredient_ids)
	if(!islist(ingredient_ids) || length(ingredient_ids) < 2)
		return null
	if(("chamomile" in ingredient_ids) && ("lavender" in ingredient_ids))
		return "Tranquil Lullaby Synergy"
	if(("tea_astra" in ingredient_ids) && ("jasmine" in ingredient_ids))
		return "Imperial Dragon Pearl Synergy"
	if(("rooibos" in ingredient_ids) && ("vanilla" in ingredient_ids))
		return "Velvet Redbush Chai Synergy"
	if(("peppermint" in ingredient_ids) && ("lemongrass" in ingredient_ids))
		return "Glacial Meadow Clarity Synergy"
	if(("white_tea" in ingredient_ids) && ("osmanthus" in ingredient_ids))
		return "Golden Autumn Blossom Synergy"
	if(("lapsang" in ingredient_ids) && ("cocoa" in ingredient_ids))
		return "Fireside Mocha Ember Synergy"
	if(("blue_lotus" in ingredient_ids) && ("moonflower" in ingredient_ids))
		return "Astral Midnight Dream Synergy"
	if(("hibiscus" in ingredient_ids) && ("rose" in ingredient_ids))
		return "Crimson Velvet Bouquet Synergy"
	if(("puerh" in ingredient_ids) && ("chrysanthemum" in ingredient_ids))
		return "Imperial Chrysanthemum Pu-erh Synergy"
	if(("oolong" in ingredient_ids) && ("osmanthus" in ingredient_ids))
		return "High Mountain Orchid-Apricot Synergy"
	if(("matcha" in ingredient_ids) && ("vanilla" in ingredient_ids))
		return "Jade Velvet Matcha Synergy"
	if(("butterfly_pea" in ingredient_ids) && (("lemon" in ingredient_ids) || ("lime" in ingredient_ids)))
		return "Color-Shifting Astral Violet Synergy"
	if(("tea_aspera" in ingredient_ids) && ("bergamot" in ingredient_ids))
		return "Classic Captain's Earl Grey Synergy"
	if(("tea_aspera" in ingredient_ids) && ("cardamom" in ingredient_ids))
		return "Spiced Frontier Masala Chai Synergy"
	if(("matcha" in ingredient_ids) && ("genmaicha" in ingredient_ids))
		return "Toasted Matcha-Genmaicha Synergy"
	if(("void_tea" in ingredient_ids) && ("blue_lotus" in ingredient_ids))
		return "Abyssal Astral Clarity Synergy"
	if(("apple" in ingredient_ids) && ("cinnamon" in ingredient_ids))
		return "Orchard Spiced Apple-Cinnamon Synergy"
	if(("ginger" in ingredient_ids) && ("lemon" in ingredient_ids))
		return "Golden Ginger-Lemon Remedy Synergy"
	if(("hojicha" in ingredient_ids) && ("korta_nut" in ingredient_ids))
		return "Toasted Hazelnut-Hojicha Synergy"
	if(("chamomile" in ingredient_ids) && ("passionflower" in ingredient_ids))
		return "Midnight Serenity Synergy"
	return null

/datum/reagent/consumable/drink/custom_blended_tea
	name = "Artisanal Blended Tea"
	description = "A fragrant, freshly steeped loose-leaf tea infusion."
	color = "#B5651D"
	nutriment_factor = 1
	taste_description = "fragrant brewed tea"
	var/aroma_emote_cd = 0

/datum/glass_style/drinking_glass/custom_blended_tea
	required_drink_type = /datum/reagent/consumable/drink/custom_blended_tea
	name = "cup of blended tea"
	desc = "A steaming cup of custom-blended loose-leaf tea."
	icon_state = "tea"

/datum/reagent/consumable/drink/custom_blended_tea/on_new(list/reagent_data)
	. = ..()
	if(islist(reagent_data))
		var/base_name = reagent_data["blend_name"] || "Artisanal Blended Tea"
		if(reagent_data["is_latte"])
			base_name = "[base_name] Latte"
		name = base_name
		if(reagent_data["blend_color"])
			color = reagent_data["blend_color"]
		var/aroma = reagent_data["aroma_summary"] || "fragrant tea leaves"
		var/sweet_note = reagent_data["sweetened"] ? " lightly sweetened with honey," : ""
		var/synergy_note = reagent_data["synergy"] ? " ([reagent_data["synergy"]])" : ""
		description = "A fragrant, freshly steeped infusion of [name],[sweet_note] carrying notes of [aroma].[synergy_note]"
		taste_description = reagent_data["sweetened"] ? "sweet [aroma]" : "[aroma]"

/datum/reagent/consumable/drink/custom_blended_tea/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	. = ..()
	if(!ishuman(M))
		return
	var/mob/living/carbon/human/drinker = M
	var/list/effects = data?["effects"]
	var/potency = max(1, data?["potency"] || 1)
	var/scale = seconds_per_tick * (0.5 + (potency * 0.25))

	if(!islist(effects) || !(TEA_EFFECT_CHILLED in effects))
		drinker.adjust_bodytemperature(2 * seconds_per_tick, max_temp = BODYTEMP_NORMAL + 10)

	if(islist(effects))
		for(var/eff in effects)
			switch(eff)
				if(TEA_EFFECT_CALM)
					drinker.adjust_jitter(-4 SECONDS * scale)
					drinker.adjust_hallucinations(-3 * scale)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_calm)
				if(TEA_EFFECT_RELAXED)
					drinker.adjust_stamina_loss(-2.5 * scale)
					drinker.heal_overall_damage(0.2 * scale, 0.2 * scale)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_relaxed)
				if(TEA_EFFECT_ENERGIZED)
					drinker.adjust_stamina_loss(-3.5 * scale)
					drinker.AdjustSleeping(-1 SECONDS * scale)
					drinker.adjust_drowsiness(-2 SECONDS * scale)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_energized)
				if(TEA_EFFECT_HAPPY)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_happy)
				if(TEA_EFFECT_BUZZED)
					drinker.adjust_dizzy(1.5 * scale)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_buzzed)
				if(TEA_EFFECT_ROMANTIC)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_romantic)
					if(prob(8 * seconds_per_tick))
						to_chat(drinker, span_pink("A cozy, sweet warmth spreads through your chest."))
				if(TEA_EFFECT_GLOWING)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_glowing)
					drinker.set_light_range_power_color(2, 1.2, color)
					addtimer(CALLBACK(drinker, TYPE_PROC_REF(/atom, update_light)), 8 SECONDS, TIMER_UNIQUE)
				if(TEA_EFFECT_CHILLED)
					drinker.adjust_bodytemperature(-5 * scale, min_temp = BODYTEMP_NORMAL - 15)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_chilled)
				if(TEA_EFFECT_SPICED)
					drinker.adjust_bodytemperature(6 * scale, max_temp = BODYTEMP_NORMAL + 25)
					drinker.adjust_stamina_loss(-1.5 * scale)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_spiced)
				if(TEA_EFFECT_HEALING)
					drinker.heal_overall_damage(0.6 * scale, 0.6 * scale)
					if(!HAS_TRAIT(drinker, TRAIT_TOXINLOVER))
						drinker.adjust_tox_loss(-0.5 * scale)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_healing)
				if(TEA_EFFECT_DREAMY)
					drinker.adjust_hallucinations(2 * scale)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_dreamy)
				if(TEA_EFFECT_SOBERING)
					drinker.adjust_drunk_effect(-2 * scale)
					drinker.adjust_dizzy(-3 * scale)
					drinker.adjust_confusion(-2 * scale)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_sobering)
				if(TEA_EFFECT_STAMINA)
					drinker.adjust_stamina_loss(-5 * scale)
					drinker.adjust_oxy_loss(-2 * scale)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_stamina)
				if(TEA_EFFECT_SOOTHING_THROAT)
					drinker.adjust_stutter(-3 SECONDS * scale)
					drinker.adjust_slurring(-3 SECONDS * scale)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_soothing_throat)
				if(TEA_EFFECT_VOID_TOUCHED)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_void_touched)
					drinker.set_light_range_power_color(2, 1.4, "#9B6CE8")
					addtimer(CALLBACK(drinker, TYPE_PROC_REF(/atom, update_light)), 8 SECONDS, TIMER_UNIQUE)
					if(prob(6 * seconds_per_tick))
						to_chat(drinker, span_purple("A cool ripple of starlight hums behind your eyes."))
				if(TEA_EFFECT_SOOTHE_BURNS)
					var/skill_mult = 0.5 + (max(1, data?["crafter_skill"] || 1) * 0.35)
					drinker.adjust_fire_loss(-0.75 * scale * skill_mult)
					drinker.adjust_bodytemperature(-4 * scale, min_temp = BODYTEMP_NORMAL)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_healing)
				if(TEA_EFFECT_MEND_BRUISES)
					var/skill_mult = 0.5 + (max(1, data?["crafter_skill"] || 1) * 0.35)
					drinker.adjust_brute_loss(-0.75 * scale * skill_mult)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_healing)
				if(TEA_EFFECT_DETOX)
					var/skill_mult = 0.5 + (max(1, data?["crafter_skill"] || 1) * 0.35)
					// Slime-safe: only lowers positive toxloss directly, never injects antitoxin reagents
					if(HAS_TRAIT(drinker, TRAIT_TOXINLOVER))
						drinker.heal_overall_damage(0.35 * scale * skill_mult, 0.35 * scale * skill_mult)
						drinker.adjust_blood_volume(1.5 * scale * skill_mult)
					else if(drinker.get_tox_loss() > 0)
						drinker.adjust_tox_loss(-0.85 * scale * skill_mult)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_sobering)
				if(TEA_EFFECT_MEND_CONCUSSION)
					var/skill_mult = 0.5 + (max(1, data?["crafter_skill"] || 1) * 0.4)
					drinker.adjust_organ_loss(ORGAN_SLOT_BRAIN, -0.85 * scale * skill_mult)
					drinker.adjust_dizzy(-3 * scale)
					drinker.adjust_confusion(-3 * scale)
					if(prob(15 * seconds_per_tick) && (data?["crafter_skill"] || 1) >= SKILL_LEVEL_JOURNEYMAN)
						drinker.cure_trauma_type(/datum/brain_trauma/mild/concussion, TRAUMA_RESILIENCE_BASIC)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_calm)
				if(TEA_EFFECT_BLOOD_TONIC)
					var/skill_mult = 0.5 + (max(1, data?["crafter_skill"] || 1) * 0.35)
					drinker.adjust_oxy_loss(-1.2 * scale * skill_mult)
					if(!HAS_TRAIT(drinker, TRAIT_NOBLOOD) && drinker.blood_volume < BLOOD_VOLUME_NORMAL)
						drinker.blood_volume = min(drinker.blood_volume + (2.5 * scale * skill_mult), BLOOD_VOLUME_NORMAL)
					drinker.add_mood_event("tea_effect", /datum/mood_event/tea_stamina)
