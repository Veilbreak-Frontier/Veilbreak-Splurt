// GAGS configs, Tea Tin, Gaiwan, Mesh Tea Infuser, crafting recipes, and Cargo supply pack.

/datum/greyscale_config/tea_tin
	name = "Loose-Leaf Tea Tin"
	icon_file = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	json_config = 'modular_zzveilbreak/code/modules/GAGS/json_configs/items/tea_tin.json'

/datum/greyscale_config/gaiwan
	name = "Porcelain Gaiwan"
	icon_file = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	json_config = 'modular_zzveilbreak/code/modules/GAGS/json_configs/items/gaiwan.json'

/datum/greyscale_config/tea_pouch
	name = "Tea Leaf Pouch"
	icon_file = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	json_config = 'modular_zzveilbreak/code/modules/GAGS/json_configs/items/tea_pouch.json'

/datum/greyscale_config/tea_infuser
	name = "Mesh Tea Infuser"
	icon_file = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	json_config = 'modular_zzveilbreak/code/modules/GAGS/json_configs/items/tea_infuser.json'

/obj/item/tea_tin
	name = "loose-leaf tea tin"
	desc = "An airtight brushed-metal canister for blending and storing dried tea leaves, petals, and spices. Use dried botanicals on it to craft a custom blend, or use a pen/crayon to customize its name and label color."
	icon = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	icon_state = "tea_tin"
	post_init_icon_state = "tea_tin"
	inhand_icon_state = "tea_tin"
	lefthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_lefthand.dmi'
	righthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	greyscale_config = /datum/greyscale_config/tea_tin
	greyscale_colors = "#9AA4B0#CFD6DF#4E8B63"
	var/blend_name = "House Loose-Leaf Blend"
	var/custom_notes
	var/gift_note
	var/body_color = "#9AA4B0"
	var/lid_color = "#CFD6DF"
	var/label_color = "#4E8B63"
	var/scoops = 0
	var/max_scoops = 20
	var/list/ingredient_ids = list()
	var/crafter_name

/obj/item/tea_tin/Initialize(mapload)
	. = ..()
	register_context()
	refresh_tin_gags()

/obj/item/tea_tin/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	if(scoops > 0 || length(ingredient_ids))
		context[SCREENTIP_CONTEXT_ALT_LMB] = "Empty tea tin"
		return CONTEXTUAL_SCREENTIP_SET

/obj/item/tea_tin/proc/refresh_tin_gags()
	set_greyscale(colors = list(body_color, lid_color, label_color))

/obj/item/tea_tin/proc/reset_blend()
	scoops = 0
	ingredient_ids.Cut()
	name = initial(name)
	blend_name = initial(blend_name)
	custom_notes = null
	crafter_name = null
	label_color = initial(label_color)
	refresh_tin_gags()

/obj/item/tea_tin/click_alt(mob/user)
	if(scoops <= 0 && !length(ingredient_ids))
		return CLICK_ACTION_BLOCKING
	reset_blend()
	playsound(src, 'sound/items/handling/paper_pickup.ogg', 25, TRUE)
	balloon_alert(user, "emptied tea tin")
	return CLICK_ACTION_SUCCESS

/obj/item/tea_tin/proc/get_blend_color()
	if(!length(ingredient_ids))
		return "#B5651D"
	var/r_sum = 0
	var/g_sum = 0
	var/b_sum = 0
	var/count = 0
	for(var/id in ingredient_ids)
		var/datum/tea_ingredient/ing = GLOB.tea_ingredients_by_id[id]
		if(!ing)
			continue
		var/list/rgb = rgb2num(ing.liquor_color)
		if(length(rgb) >= 3)
			r_sum += rgb[1]
			g_sum += rgb[2]
			b_sum += rgb[3]
			count++
	if(!count)
		return "#B5651D"
	if(("butterfly_pea" in ingredient_ids) && (("lemon" in ingredient_ids) || ("lime" in ingredient_ids) || ("hibiscus" in ingredient_ids)))
		return "#9E3BE0"
	return rgb(round(r_sum / count), round(g_sum / count), round(b_sum / count))

/obj/item/tea_tin/proc/get_aroma_summary()
	var/list/notes = list()
	for(var/id in ingredient_ids)
		var/datum/tea_ingredient/ing = GLOB.tea_ingredients_by_id[id]
		if(ing)
			notes += ing.aroma_note
	return length(notes) ? english_list(notes) : "toasted tea leaves"

/obj/item/tea_tin/proc/get_effects_list()
	var/list/effs = list()
	for(var/id in ingredient_ids)
		var/datum/tea_ingredient/ing = GLOB.tea_ingredients_by_id[id]
		if(ing && !(ing.effect_tag in effs))
			effs += ing.effect_tag
	return effs

/obj/item/tea_tin/proc/get_total_potency()
	var/total = 0
	for(var/id in ingredient_ids)
		var/datum/tea_ingredient/ing = GLOB.tea_ingredients_by_id[id]
		if(ing)
			total += ing.potency
	return max(1, total)

/obj/item/tea_tin/examine(mob/user)
	. = ..()
	. += span_notice("Contains <b>[scoops]/[max_scoops]</b> scoops of loose-leaf tea.")
	if(length(ingredient_ids))
		var/list/names = list()
		for(var/id in ingredient_ids)
			var/datum/tea_ingredient/ing = GLOB.tea_ingredients_by_id[id]
			if(ing)
				names += ing.name
		. += span_info("Botanicals: [english_list(names)].")
		. += span_info("Aroma profile: <i>[get_aroma_summary()]</i>.")
		var/synergy = check_tea_blend_synergy(ingredient_ids)
		if(synergy)
			. += span_boldnotice("Harmonic Synergy: [synergy] (+1 Potency)")
	if(custom_notes)
		. += span_info("Tasting notes: [custom_notes]")
	if(gift_note)
		. += span_notice("A gift tag on the lid reads: [gift_note]")
	if(crafter_name)
		. += span_notice("Blended by [crafter_name].")
	if(scoops > 0 || length(ingredient_ids))
		. += span_info("<b>Alt-click</b> to empty the tin for a new blend.")

/obj/item/tea_tin/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/food/grown))
		var/obj/item/food/grown/plant = tool
		var/datum/tea_ingredient/ing = find_tea_ingredient_for_item(plant)
		if(!ing)
			balloon_alert(user, "not suitable for tea!")
			return ITEM_INTERACT_SUCCESS
		if(!HAS_TRAIT(plant, TRAIT_DRIED))
			balloon_alert(user, "dry it on a drying rack first!")
			return ITEM_INTERACT_SUCCESS
		if(scoops >= max_scoops)
			balloon_alert(user, "tin is full!")
			return ITEM_INTERACT_SUCCESS
		if(scoops <= 0 && length(ingredient_ids))
			reset_blend()

		var/max_types = get_tea_max_ingredients(user)
		if(!(ing.id in ingredient_ids) && length(ingredient_ids) >= max_types)
			balloon_alert(user, "max [max_types] botanicals at your skill!")
			return ITEM_INTERACT_SUCCESS

		var/speed_mod = user.mind ? user.mind.get_skill_modifier(/datum/skill/tea_blending, SKILL_SPEED_MODIFIER) : 1
		balloon_alert(user, "crumbling [ing.name]...")
		playsound(src, 'sound/items/handling/paper_pickup.ogg', 35, TRUE)
		if(!do_after(user, max(0.8 SECONDS, 2 SECONDS * speed_mod), target = src))
			return ITEM_INTERACT_SUCCESS

		if(!(ing.id in ingredient_ids))
			ingredient_ids += ing.id
		scoops = min(max_scoops, scoops + 4)
		crafter_name = user.real_name
		label_color = get_blend_color()
		qdel(plant)
		grant_tea_blending_xp(user, 12)
		refresh_tin_gags()
		to_chat(user, span_notice("You crumble the dried [ing.name] into [src], releasing notes of [ing.aroma_note]."))
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/pen))
		var/choice = tgui_input_list(user, "What would you like to write on [src]?", "Customize Tea Tin", list("Blend Name", "Tasting Notes", "Gift Dedication"))
		if(!choice || QDELETED(src) || !user.is_holding(tool) || !user.Adjacent(src))
			return ITEM_INTERACT_SUCCESS
		switch(choice)
			if("Blend Name")
				var/new_name = tgui_input_text(user, "Name your custom tea blend:", "Label Tea Tin", blend_name, max_length = MAX_NAME_LEN)
				if(!isnull(new_name) && trim(new_name) && !QDELETED(src))
					blend_name = trim(new_name)
					name = "tea tin ([blend_name])"
					balloon_alert(user, "labeled tin")
			if("Tasting Notes")
				var/notes = tgui_input_text(user, "Write tasting notes for this blend:", "Tasting Notes", custom_notes, max_length = 120)
				if(!isnull(notes) && !QDELETED(src))
					custom_notes = trim(notes)
					balloon_alert(user, custom_notes ? "updated tasting notes" : "cleared tasting notes")
			if("Gift Dedication")
				var/dedication = tgui_input_text(user, "Write a gift tag message for the lid:", "Tea Tin Gift Tag", gift_note, max_length = 80)
				if(!isnull(dedication) && !QDELETED(src))
					gift_note = trim(dedication)
					balloon_alert(user, gift_note ? "added gift tag" : "removed gift tag")
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/toy/crayon))
		var/obj/item/toy/crayon/crayon = tool
		label_color = crayon.paint_color || "#4E8B63"
		refresh_tin_gags()
		balloon_alert(user, "colored tin label")
		return ITEM_INTERACT_SUCCESS

	return ..()

/obj/item/tea_tin/proc/build_reagent_data(mob/living/brewer)
	var/crafter_lvl = 1
	var/skill_bonus = 0
	if(istype(brewer) && brewer.mind)
		crafter_lvl = max(1, brewer.mind.get_skill_level(/datum/skill/tea_blending))
		skill_bonus = round(crafter_lvl / 2)
	var/synergy = check_tea_blend_synergy(ingredient_ids)
	if(synergy)
		skill_bonus += 1
	return list(
		"blend_name" = blend_name,
		"blend_color" = get_blend_color(),
		"aroma_summary" = get_aroma_summary(),
		"effects" = get_effects_list(),
		"potency" = get_total_potency() + skill_bonus,
		"crafter_skill" = crafter_lvl,
		"synergy" = synergy,
	)

// Curated GAGS-colored starter tins for Cargo / Bartender / Botany
/obj/item/tea_tin/earl_grey
	name = "tea tin (Astral Citrus Blend)"
	blend_name = "Astral Citrus Blend"
	body_color = "#324256"
	lid_color = "#C8D2DE"
	label_color = "#4C86C6"
	greyscale_colors = "#324256#C8D2DE#4C86C6"
	scoops = 16
	ingredient_ids = list("tea_astra", "orange", "lavender")

/obj/item/tea_tin/chamomile_mint
	name = "tea tin (Midnight Chamomile Mint)"
	blend_name = "Midnight Chamomile Mint"
	body_color = "#E5DEC9"
	lid_color = "#D4AF37"
	label_color = "#5E9B6E"
	greyscale_colors = "#E5DEC9#D4AF37#5E9B6E"
	scoops = 16
	ingredient_ids = list("chamomile", "peppermint", "lavender")

/obj/item/tea_tin/velvet_rose
	name = "tea tin (Velvet Jasmine Rose)"
	blend_name = "Velvet Jasmine Rose"
	body_color = "#422430"
	lid_color = "#DFC3CA"
	label_color = "#C93B62"
	greyscale_colors = "#422430#DFC3CA#C93B62"
	scoops = 16
	ingredient_ids = list("jasmine", "rose", "hibiscus")

// Traditional Lidded Gaiwan Steeping Vessel (GAGS celadon saucer + warm porcelain bowl)
/obj/item/reagent_containers/cup/gaiwan
	name = "porcelain gaiwan"
	desc = "A traditional lidded steeping bowl with a saucer. Scoop loose-leaf tea from a tea tin into it, add water, and use it in-hand to steep fragrant infusions."
	icon = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	icon_state = "gaiwan"
	post_init_icon_state = "gaiwan"
	inhand_icon_state = "gaiwan"
	lefthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_lefthand.dmi'
	righthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_righthand.dmi'
	greyscale_config = /datum/greyscale_config/gaiwan
	greyscale_colors = "#A8C8B8#F7F5EE"
	volume = 60
	amount_per_transfer_from_this = 15
	possible_transfer_amounts = list(5, 10, 15, 20, 30)
	var/steeps_remaining = 0
	var/list/loaded_blend_data

/obj/item/reagent_containers/cup/gaiwan/celadon
	name = "celadon porcelain gaiwan"
	greyscale_colors = "#7FA892#CBE0D4"

/obj/item/reagent_containers/cup/gaiwan/cobalt
	name = "cobalt-trimmed porcelain gaiwan"
	greyscale_colors = "#3E6299#F5F7FA"

/obj/item/reagent_containers/cup/gaiwan/update_icon_state()
	icon_state = (steeps_remaining > 0 && reagents?.total_volume > 0) ? "gaiwan_steaming" : "gaiwan"
	return ..()

/obj/item/reagent_containers/cup/gaiwan/examine(mob/user)
	. = ..()
	if(steeps_remaining > 0 && islist(loaded_blend_data))
		. += span_notice("Loaded with <b>[loaded_blend_data["blend_name"]]</b> ([steeps_remaining] steep(s) remaining). Add water or milk (plus optional honey/sugar) and use in-hand to steep.")
		. += span_info("<b>Alt-click</b> to dump out the tea leaves.")
	else
		. += span_notice("Empty of leaves. Use a loose-leaf tea tin on it to load a scoop of tea.")

/obj/item/reagent_containers/cup/gaiwan/click_alt(mob/user)
	if(steeps_remaining <= 0 && !islist(loaded_blend_data))
		return CLICK_ACTION_BLOCKING
	steeps_remaining = 0
	loaded_blend_data = null
	update_appearance()
	playsound(src, 'sound/items/handling/paper_pickup.ogg', 25, TRUE)
	balloon_alert(user, "emptied tea leaves")
	return CLICK_ACTION_SUCCESS

/obj/item/reagent_containers/cup/gaiwan/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/tea_tin))
		var/obj/item/tea_tin/tin = tool
		if(tin.scoops <= 0)
			balloon_alert(user, "tea tin is empty!")
			return ITEM_INTERACT_SUCCESS
		var/loaded_name = tin.blend_name
		loaded_blend_data = tin.build_reagent_data(user)
		tin.scoops--
		if(tin.scoops <= 0)
			tin.reset_blend()
		steeps_remaining = 3
		playsound(src, 'sound/items/handling/paper_pickup.ogg', 30, TRUE)
		balloon_alert(user, "loaded [loaded_name] (3 steeps)")
		update_appearance()
		return ITEM_INTERACT_SUCCESS
	return ..()

/obj/item/reagent_containers/cup/gaiwan/attack_self(mob/user)
	if(steeps_remaining <= 0 || !islist(loaded_blend_data))
		return ..()

	var/water_vol = reagents.get_reagent_amount(/datum/reagent/water)
	var/milk_vol = reagents.get_reagent_amount(/datum/reagent/consumable/milk)
	var/base_vol = water_vol + milk_vol
	if(base_vol < 10)
		balloon_alert(user, "needs at least 10u water or milk to steep!")
		return TRUE

	var/speed_mod = user.mind ? user.mind.get_skill_modifier(/datum/skill/tea_blending, SKILL_SPEED_MODIFIER) : 1
	balloon_alert(user, "steeping [loaded_blend_data["blend_name"]]...")
	playsound(src, 'sound/effects/slosh.ogg', 30, TRUE)
	if(!do_after(user, max(1 SECONDS, 3 SECONDS * speed_mod), target = src))
		return TRUE

	var/list/brew_data = loaded_blend_data.Copy()
	if(milk_vol >= water_vol && milk_vol > 0)
		brew_data["is_latte"] = TRUE
		var/list/rgb = rgb2num(brew_data["blend_color"] || "#B5651D")
		if(length(rgb) >= 3)
			brew_data["blend_color"] = rgb(min(255, round((rgb[1] + 245) / 2)), min(255, round((rgb[2] + 240) / 2)), min(255, round((rgb[3] + 230) / 2)))

	var/honey_vol = reagents.get_reagent_amount(/datum/reagent/consumable/honey)
	var/sugar_vol = reagents.get_reagent_amount(/datum/reagent/consumable/sugar)
	if(honey_vol > 0 || sugar_vol > 0)
		brew_data["sweetened"] = TRUE
		brew_data["potency"] = (brew_data["potency"] || 1) + 1
		if(honey_vol > 0)
			reagents.remove_reagent(/datum/reagent/consumable/honey, min(honey_vol, 5))
		if(sugar_vol > 0)
			reagents.remove_reagent(/datum/reagent/consumable/sugar, min(sugar_vol, 5))

	if(water_vol > 0)
		reagents.remove_reagent(/datum/reagent/water, water_vol)
	if(milk_vol > 0)
		reagents.remove_reagent(/datum/reagent/consumable/milk, milk_vol)
	reagents.add_reagent(/datum/reagent/consumable/drink/custom_blended_tea, base_vol, brew_data)
	steeps_remaining--
	grant_tea_blending_xp(user, 15)
	update_appearance()

	var/aroma = brew_data["aroma_summary"] || "warm tea leaves"
	var/brew_label = brew_data["is_latte"] ? "[brew_data["blend_name"]] Latte" : brew_data["blend_name"]
	var/steep_stage = "first flush"
	if(steeps_remaining == 1)
		steep_stage = "second steep"
	else if(steeps_remaining <= 0)
		steep_stage = "gentle final steep"
	visible_message(
		span_notice("Fragrant steam rises from [user]'s [src], carrying notes of [aroma]."),
		span_boldnotice("You complete a [steep_stage] of [brew_label] ([steeps_remaining] steep(s) left on these leaves)."),
	)
	return TRUE

// Mesh Tea Infuser Ball (GAGS stainless mesh + steel chain)
/obj/item/tea_infuser
	name = "mesh tea infuser"
	desc = "A perforated stainless-steel tea ball on a chain. Scoop loose-leaf tea from a tea tin into it, then dip it into any cup or teapot filled with water."
	icon = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	icon_state = "tea_infuser"
	post_init_icon_state = "tea_infuser"
	inhand_icon_state = "tea_infuser"
	lefthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_lefthand.dmi'
	righthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_righthand.dmi'
	greyscale_config = /datum/greyscale_config/tea_infuser
	greyscale_colors = "#C4CCD4#8C95A0"
	w_class = WEIGHT_CLASS_TINY
	var/loaded = FALSE
	var/list/loaded_blend_data

/obj/item/tea_infuser/examine(mob/user)
	. = ..()
	if(loaded && islist(loaded_blend_data))
		. += span_notice("Packed with <b>[loaded_blend_data["blend_name"]]</b>. Dip into a cup of water to steep.")
	else
		. += span_notice("Empty. Use a loose-leaf tea tin on it to pack a scoop.")

/obj/item/tea_infuser/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/tea_tin))
		var/obj/item/tea_tin/tin = tool
		if(tin.scoops <= 0)
			balloon_alert(user, "tea tin is empty!")
			return ITEM_INTERACT_SUCCESS
		var/packed_name = tin.blend_name
		loaded_blend_data = tin.build_reagent_data(user)
		tin.scoops--
		if(tin.scoops <= 0)
			tin.reset_blend()
		loaded = TRUE
		balloon_alert(user, "packed [packed_name]")
		return ITEM_INTERACT_SUCCESS
	return ..()

/obj/item/tea_infuser/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(istype(interacting_with, /obj/item/reagent_containers/cup))
		if(!loaded || !islist(loaded_blend_data))
			balloon_alert(user, "infuser is empty!")
			return ITEM_INTERACT_SUCCESS
		var/obj/item/reagent_containers/cup/cup = interacting_with
		var/water_vol = cup.reagents?.get_reagent_amount(/datum/reagent/water)
		if(water_vol < 5)
			balloon_alert(user, "cup needs water!")
			return ITEM_INTERACT_SUCCESS

		balloon_alert(user, "steeping tea...")
		if(!do_after(user, 2 SECONDS, target = cup))
			return ITEM_INTERACT_SUCCESS

		cup.reagents.remove_reagent(/datum/reagent/water, water_vol)
		cup.reagents.add_reagent(/datum/reagent/consumable/drink/custom_blended_tea, water_vol, loaded_blend_data.Copy())
		loaded = FALSE
		loaded_blend_data = null
		grant_tea_blending_xp(user, 10)
		cup.update_appearance()
		playsound(cup, 'sound/effects/slosh.ogg', 25, TRUE)
		balloon_alert(user, "steeped!")
		return ITEM_INTERACT_SUCCESS
	return ..()

// Crafting Recipes
/datum/crafting_recipe/tea_tin
	name = "Loose-Leaf Tea Tin"
	result = /obj/item/tea_tin
	reqs = list(/obj/item/stack/sheet/iron = 1)
	time = 3 SECONDS
	category = CAT_MISC

/datum/crafting_recipe/porcelain_gaiwan
	name = "Porcelain Gaiwan"
	result = /obj/item/reagent_containers/cup/gaiwan
	reqs = list(/obj/item/stack/sheet/glass = 1, /obj/item/stack/sheet/mineral/sandstone = 1)
	time = 4 SECONDS
	category = CAT_MISC

/datum/crafting_recipe/mesh_tea_infuser
	name = "Mesh Tea Infuser"
	result = /obj/item/tea_infuser
	reqs = list(/obj/item/stack/rods = 1)
	time = 2.5 SECONDS
	category = CAT_MISC

// Craftable drawstring tea pouch + pre-stocked starter variant
/obj/item/storage/bag/tea
	name = "tea leaf pouch"
	desc = "A woven drawstring pouch stamped with a botanical leaf emblem for gathering dried tea leaves, flowers, tins, infusers, and seed packs."
	icon = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	icon_state = "tea_pouch"
	post_init_icon_state = "tea_pouch"
	inhand_icon_state = "tea_pouch"
	lefthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_lefthand.dmi'
	righthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	greyscale_config = /datum/greyscale_config/tea_pouch
	greyscale_colors = "#D6C4A2#407E54#3E8452"

/obj/item/storage/bag/tea/Initialize(mapload)
	. = ..()
	atom_storage.max_slots = 16
	atom_storage.max_total_storage = 32
	atom_storage.allow_quick_gather = TRUE
	atom_storage.set_holdable(list(
		/obj/item/food/grown,
		/obj/item/tea_tin,
		/obj/item/tea_infuser,
		/obj/item/seeds,
		/obj/item/pen,
		/obj/item/toy/crayon,
	))

/obj/item/storage/bag/tea/starter
	name = "tea leaf starter pouch"
	desc = "A fragrant drawstring pouch filled with pre-dried loose-leaf tea varieties and blossoms, ready to crumble into a tea tin."

/obj/item/storage/bag/tea/starter/PopulateContents()
	var/list/starter_plants = list(
		/obj/item/food/grown/tea,
		/obj/item/food/grown/tea/astra,
		/obj/item/food/grown/tea/white_tea,
		/obj/item/food/grown/tea/lapsang,
		/obj/item/food/grown/tea/ginkgo,
		/obj/item/food/grown/tea/oolong,
		/obj/item/food/grown/tea/matcha,
		/obj/item/food/grown/tea/puerh,
		/obj/item/food/grown/tea/honeybush,
		/obj/item/food/grown/tea/yerba_mate,
		/obj/item/food/grown/tea/genmaicha,
		/obj/item/food/grown/tea/bergamot,
		/obj/item/food/grown/tea/sencha,
		/obj/item/food/grown/tea/void_tea,
		/obj/item/food/grown/tea/darjeeling,
		/obj/item/food/grown/tea/hojicha,
		/obj/item/food/grown/tea/cinderleaf,
		/obj/item/food/grown/tea/chamomile,
		/obj/item/food/grown/tea/rooibos,
		/obj/item/food/grown/herbs/mint,
		/obj/item/food/grown/herbs/lemongrass,
		/obj/item/food/grown/herbs/tulsi,
		/obj/item/food/grown/herbs/cardamom,
		/obj/item/food/grown/herbs/ginger,
		/obj/item/food/grown/herbs/cinnamon,
		/obj/item/food/grown/flower/poppy/lavender,
		/obj/item/food/grown/flower/poppy/hibiscus,
		/obj/item/food/grown/flower/poppy/osmanthus,
		/obj/item/food/grown/flower/poppy/elderflower,
		/obj/item/food/grown/flower/poppy/echinacea,
		/obj/item/food/grown/flower/poppy/chrysanthemum,
		/obj/item/food/grown/flower/poppy/passionflower,
		/obj/item/food/grown/flower/poppy/lily/jasmine,
		/obj/item/food/grown/flower/poppy/lily/blue_lotus,
		/obj/item/food/grown/flower/poppy/lily/butterfly_pea,
	)
	for(var/plant_path in starter_plants)
		var/obj/item/food/grown/dried_leaf = new plant_path(src)
		ADD_TRAIT(dried_leaf, TRAIT_DRIED, INNATE_TRAIT)
		dried_leaf.name = "dried [initial(dried_leaf.name)]"

/datum/crafting_recipe/tea_pouch
	name = "Tea Leaf Pouch"
	result = /obj/item/storage/bag/tea
	reqs = list(/obj/item/stack/sheet/cloth = 3)
	time = 4 SECONDS
	category = CAT_MISC

// Personal Goodies order (buyable with personal credits by any crewmember)
/datum/supply_pack/goody/tea_starter
	name = "Tea Blending Starter Kit"
	desc = "A complete personal tea-blending kit containing a pouch of pre-dried leaves of every tea variety, two empty tea tins, a porcelain gaiwan, a mesh infuser, and seed packs to grow your own mix-ins."
	cost = PAYCHECK_CREW * 2
	crate_type = /obj/structure/closet/crate
	crate_name = "tea blending starter crate"
	contains = list(
		/obj/item/storage/bag/tea/starter = 1,
		/obj/item/book/manual/tea_blending = 1,
		/obj/item/reagent_containers/cup/gaiwan/celadon = 1,
		/obj/item/tea_infuser = 1,
		/obj/item/tea_tin = 2,
		/obj/item/seeds/tea = 1,
		/obj/item/seeds/tea/chamomile = 1,
		/obj/item/seeds/tea/rooibos = 1,
		/obj/item/seeds/herbs/mint = 1,
		/obj/item/seeds/poppy/lavender = 1,
		/obj/item/seeds/poppy/hibiscus = 1,
		/obj/item/seeds/poppy/lily/jasmine = 1,
	)

// Bulk station order under Cargo's Organic / Food & Drink category
/datum/supply_pack/organic/tea_blending
	name = "Artisanal Tea Blending Crate"
	desc = "Bulk tea service crate containing porcelain gaiwans, mesh infusers, pre-blended and empty tea tins, a pre-dried leaf pouch, and botanical seed packs."
	cost = 1400
	crate_name = "artisanal tea crate"
	crate_type = /obj/structure/closet/crate
	contains = list(
		/obj/item/storage/bag/tea/starter = 1,
		/obj/item/book/manual/tea_blending = 1,
		/obj/item/reagent_containers/cup/gaiwan/celadon = 1,
		/obj/item/reagent_containers/cup/gaiwan/cobalt = 1,
		/obj/item/tea_infuser = 2,
		/obj/item/tea_tin = 2,
		/obj/item/tea_tin/earl_grey = 1,
		/obj/item/tea_tin/chamomile_mint = 1,
		/obj/item/tea_tin/velvet_rose = 1,
		/obj/item/seeds/tea = 1,
		/obj/item/seeds/tea/chamomile = 1,
		/obj/item/seeds/tea/rooibos = 1,
		/obj/item/seeds/herbs/mint = 1,
		/obj/item/seeds/poppy/lavender = 1,
		/obj/item/seeds/poppy/hibiscus = 1,
		/obj/item/seeds/poppy/lily/jasmine = 1,
	)

// Contextual screentips for Tea Tins and Gaiwans
/obj/item/tea_tin/Initialize(mapload)
	. = ..()
	register_context()

/obj/item/tea_tin/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	if(istype(held_item, /obj/item/food/grown))
		context[SCREENTIP_CONTEXT_LMB] = "Add dried botanical"
		return CONTEXTUAL_SCREENTIP_SET
	if(istype(held_item, /obj/item/pen))
		context[SCREENTIP_CONTEXT_LMB] = "Label / add notes"
		return CONTEXTUAL_SCREENTIP_SET
	if(istype(held_item, /obj/item/toy/crayon))
		context[SCREENTIP_CONTEXT_LMB] = "Color tin label"
		return CONTEXTUAL_SCREENTIP_SET
	return NONE

/obj/item/reagent_containers/cup/gaiwan/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	var/changed = FALSE
	if(istype(held_item, /obj/item/tea_tin))
		context[SCREENTIP_CONTEXT_LMB] = "Load tea leaves"
		changed = TRUE
	if(steeps_remaining > 0)
		context[SCREENTIP_CONTEXT_ALT_LMB] = "Dump tea leaves"
		changed = TRUE
	return changed ? CONTEXTUAL_SCREENTIP_SET : NONE


// Loadout entry under Pocket / Miscellaneous (empty pouch so players still source/dry leaves in-round)
/datum/loadout_item/pocket/tea_pouch
	name = "Tea Leaf Pouch"
	group = "Miscellaneous"
	item_path = /obj/item/storage/bag/tea
	loadout_flags = LOADOUT_FLAG_ALLOW_NAMING
