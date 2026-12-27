// Modular pizza-style progressive slicing component for cakes, pies, cheese wheels, bread loaves, and baked trays.
// - Left-click with a cutting tool slices the whole food in place so players can take pieces one by one.
// - Right-click with a cutting tool (or left-clicking again after sliced) separates all remaining pieces at once.
// - Visually masks out taken slices using radial wedge masks (piecake_masks.dmi) or loaf/pan masks (loaf_masks.dmi).

/datum/component/progressive_slice
	var/slice_type
	var/slices_left = 5
	var/total_slices = 5
	var/sliced = FALSE
	var/mask_icon = 'modular_zzveilbreak/icons/obj/piecake_masks.dmi'
	var/list/cutting_tools = list(TOOL_KNIFE, TOOL_SAW, TOOL_SCALPEL)
	var/mutable_appearance/edge_overlay

/datum/component/progressive_slice/Initialize(slice_type, yield = 5, mask_icon = 'modular_zzveilbreak/icons/obj/piecake_masks.dmi', list/cutting_tools)
	if(!isobj(parent) || !slice_type)
		return COMPONENT_INCOMPATIBLE
	src.slice_type = slice_type
	src.total_slices = max(1, yield)
	src.slices_left = src.total_slices
	if(mask_icon)
		src.mask_icon = mask_icon
	if(length(cutting_tools))
		src.cutting_tools = cutting_tools

	var/obj/item/food/target = parent
	target.register_context()

	RegisterSignal(parent, COMSIG_ATOM_REQUESTING_CONTEXT_FROM_ITEM, PROC_REF(on_add_context))
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))
	RegisterSignal(parent, COMSIG_ATOM_ITEM_INTERACTION, PROC_REF(on_item_interaction))
	RegisterSignal(parent, COMSIG_ATOM_ITEM_INTERACTION_SECONDARY, PROC_REF(on_item_interaction_secondary))
	RegisterSignal(parent, COMSIG_ATOM_ATTACK_HAND, PROC_REF(on_attack_hand))

/datum/component/progressive_slice/proc/on_add_context(datum/source, list/context, obj/item/held_item, mob/user)
	SIGNAL_HANDLER
	if(istype(held_item) && (held_item.tool_behaviour in cutting_tools))
		context[SCREENTIP_CONTEXT_LMB] = sliced ? "Slice apart" : "Slice"
		context[SCREENTIP_CONTEXT_RMB] = "Slice apart"
		return CONTEXTUAL_SCREENTIP_SET
	if(sliced)
		context[SCREENTIP_CONTEXT_LMB] = "Take Slice"
		return CONTEXTUAL_SCREENTIP_SET
	return NONE

/datum/component/progressive_slice/proc/on_examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(!sliced)
		examine_list += span_notice("You can slice this with a knife to take out individual pieces by hand, or right-click to cut it completely apart.")
	else
		examine_list += span_notice("It has been sliced into [slices_left] remaining [slices_left == 1 ? "piece" : "pieces"]. Click with an empty hand to take a slice.")

/datum/component/progressive_slice/proc/on_item_interaction(datum/source, mob/living/user, obj/item/tool, list/modifiers)
	SIGNAL_HANDLER
	if(!istype(tool))
		return NONE
	if(!(tool.tool_behaviour in cutting_tools))
		if(sliced && istype(tool, /obj/item/food))
			to_chat(user, span_warning("You can't add toppings to [parent] after it has already been sliced!"))
			return ITEM_INTERACT_BLOCKING
		return NONE
	if(!sliced)
		slice_whole(user, tool)
		return ITEM_INTERACT_SUCCESS
	tool.play_tool_sound(parent)
	user.visible_message(span_notice("[user] separates [parent] into individual slices with [tool]."))
	cut_apart()
	return ITEM_INTERACT_SUCCESS

/datum/component/progressive_slice/proc/on_item_interaction_secondary(datum/source, mob/living/user, obj/item/tool, list/modifiers)
	SIGNAL_HANDLER
	if(!istype(tool) || !(tool.tool_behaviour in cutting_tools))
		return NONE
	tool.play_tool_sound(parent)
	user.visible_message(span_notice("[user] separates [parent] into individual slices with [tool]."))
	cut_apart()
	return ITEM_INTERACT_SUCCESS

/datum/component/progressive_slice/proc/on_attack_hand(datum/source, mob/user, list/modifiers)
	SIGNAL_HANDLER
	if(!sliced)
		return NONE
	user.visible_message(span_notice("[user] takes a slice of [parent]."), span_notice("You take a slice of [parent]."))
	produce_slice(user)
	return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/component/progressive_slice/proc/slice_whole(mob/user, obj/item/tool)
	if(sliced)
		return
	var/obj/item/food/target = parent
	tool?.play_tool_sound(target)
	sliced = TRUE
	user?.visible_message(span_notice("[user] cuts [target] into [slices_left] slices with [tool]."))
	target.interaction_flags_item &= ~INTERACT_ITEM_ATTACK_HAND_PICKUP
	target.appearance_flags |= KEEP_TOGETHER
	var/mutable_appearance/cut_overlay = mutable_appearance(mask_icon, "cut_lines")
	cut_overlay.blend_mode = BLEND_INSET_OVERLAY
	target.add_overlay(cut_overlay)

/datum/component/progressive_slice/proc/cut_apart()
	for(var/_ in 1 to slices_left)
		produce_slice(no_update = TRUE)

/datum/component/progressive_slice/proc/produce_slice(mob/user, no_update = FALSE)
	var/obj/item/food/target = parent
	if(QDELETED(target) || slices_left <= 0)
		return
	var/turf/our_turf = get_turf(target)
	var/obj/item/food/slice = new slice_type(our_turf)
	if(HAS_TRAIT(target, TRAIT_FOOD_SILVER))
		ADD_TRAIT(slice, TRAIT_FOOD_SILVER, INNATE_TRAIT)
	if(HAS_TRAIT(target, TRAIT_HANDMADE))
		ADD_TRAIT(slice, TRAIT_HANDMADE, GET_TRAIT_SOURCES(target, TRAIT_HANDMADE)[1])
	slice.pixel_x += rand(-6, 6)
	slice.pixel_y += rand(-6, 6)
	user?.put_in_active_hand(slice)

	if(target.reagents && slice.reagents)
		slice.reagents.remove_all()
		target.reagents.trans_to(slice, amount = target.reagents.total_volume / slices_left, no_react = TRUE)

	slices_left--
	if(slices_left <= 0)
		qdel(target)
		return
	if(no_update)
		return
	var/max_mask = (mask_icon == 'modular_zzveilbreak/icons/obj/piecake_masks.dmi' && total_slices >= 6) ? 5 : 4
	var/mask_num = clamp(round((slices_left / total_slices) * (max_mask + 1)), 1, max_mask)
	target.remove_filter("progressiveslices")
	target.add_filter("progressiveslices", 1, alpha_mask_filter(icon = icon(mask_icon, "[mask_num]slices")))
	if(edge_overlay)
		target.cut_overlay(edge_overlay)
	edge_overlay = mutable_appearance(mask_icon, "edge_[mask_num]slices")
	edge_overlay.blend_mode = BLEND_INSET_OVERLAY
	target.add_overlay(edge_overlay)

// Cakes (radial wedge mask)
/obj/item/food/cake/make_processable()
	if(slice_type)
		AddComponent(/datum/component/progressive_slice, slice_type, yield, 'modular_zzveilbreak/icons/obj/piecake_masks.dmi')

// Pies (radial wedge mask)
/obj/item/food/pie/make_processable()
	if(slice_type)
		AddComponent(/datum/component/progressive_slice, slice_type, yield, 'modular_zzveilbreak/icons/obj/piecake_masks.dmi')

// Cheese wheels (radial wedge mask -> 5 cheese wedges)
/obj/item/food/cheese/wheel/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/cheese/wedge, 5, 'modular_zzveilbreak/icons/obj/piecake_masks.dmi', list(TOOL_KNIFE))

// Bread loaves (loaf slice mask)
/obj/item/food/bread/make_processable()
	if(slice_type)
		AddComponent(/datum/component/progressive_slice, slice_type, yield, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi')

/obj/item/food/bread/reispan/make_processable()
	if(slice_type)
		AddComponent(/datum/component/progressive_slice, slice_type, yield, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi')

// Baked moussaka trays (rectangular pan portion mask)
/obj/item/food/moussaka/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/moussaka_slice, 4, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi', list(TOOL_KNIFE))

// ============================================================================
// Newly sliceable pies + custom slice items (plain, cream, berry clafoutis,
// beary pie, amanita pie, and plump pie)
// ============================================================================

/obj/item/food/pie/plain
	slice_type = /obj/item/food/pieslice/plain

/obj/item/food/pieslice/plain
	name = "plain pie slice"
	desc = "A slice of simple, delicious pie."
	icon = 'modular_zzveilbreak/icons/obj/new_pie_slices.dmi'
	icon_state = "plainpie_slice"
	food_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/vitamin = 0.5,
	)
	tastes = list("pie" = 1)
	foodtypes = GRAIN | DAIRY

/obj/item/food/pieslice/plain/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, null, CUSTOM_INGREDIENT_ICON_FILL, max_ingredients = 8)

/obj/item/food/pie/cream
	slice_type = /obj/item/food/pieslice/cream

/obj/item/food/pieslice/cream
	name = "banana cream pie slice"
	desc = "A creamy, banana-packed slice of clownish delight."
	icon = 'modular_zzveilbreak/icons/obj/new_pie_slices.dmi'
	icon_state = "creampie_slice"
	food_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/banana = 1,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	tastes = list("pie" = 1, "banana" = 1)
	foodtypes = GRAIN | DAIRY | SUGAR | FRUIT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pie/berryclafoutis
	slice_type = /obj/item/food/pieslice/berryclafoutis

/obj/item/food/pieslice/berryclafoutis
	name = "berry clafoutis slice"
	desc = "A custardy slice baked full of sweet berries."
	icon = 'modular_zzveilbreak/icons/obj/new_pie_slices.dmi'
	icon_state = "berryclafoutis_slice"
	food_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/berryjuice = 1,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	tastes = list("sweetness" = 1, "pie" = 1, "berries" = 1)
	foodtypes = GRAIN | DAIRY | SUGAR | FRUIT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pie/bearypie
	slice_type = /obj/item/food/pieslice/bearypie

/obj/item/food/pieslice/bearypie
	name = "beary pie slice"
	desc = "A hearty, savory slice of bear meat pie."
	icon = 'modular_zzveilbreak/icons/obj/new_pie_slices.dmi'
	icon_state = "bearypie_slice"
	food_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 2,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	tastes = list("pie" = 1, "meat" = 1, "salmon" = 1)
	foodtypes = GRAIN | DAIRY | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pie/amanita_pie
	slice_type = /obj/item/food/pieslice/amanita_pie

/obj/item/food/pieslice/amanita_pie
	name = "amanita pie slice"
	desc = "A suspiciously colorful slice of mushroom pie."
	icon = 'modular_zzveilbreak/icons/obj/new_pie_slices.dmi'
	icon_state = "amanitapie_slice"
	food_reagents = list(
		/datum/reagent/consumable/nutriment = 1.2,
		/datum/reagent/toxin/amatoxin = 0.6,
		/datum/reagent/drug/mushroomhallucinogen = 0.2,
		/datum/reagent/consumable/nutriment/vitamin = 0.8,
	)
	tastes = list("pie" = 1, "mushroom" = 1)
	foodtypes = GRAIN | DAIRY | VEGETABLES | TOXIC
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pie/plump_pie
	slice_type = /obj/item/food/pieslice/plump_pie

/obj/item/food/pieslice/plump_pie
	name = "plump pie slice"
	desc = "A savory slice of plump helmet mushroom pie."
	icon = 'modular_zzveilbreak/icons/obj/new_pie_slices.dmi'
	icon_state = "plumppie_slice"
	food_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	tastes = list("pie" = 1, "mushroom" = 1)
	foodtypes = GRAIN | DAIRY | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

// ============================================================================
// Progressive slicing for Green Lasagne Al Forno, Beef Wellington, and Korta Wellington
// ============================================================================

/obj/item/food/green_lasagne/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/green_lasagne_slice, 6, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/beef_wellington/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/beef_wellington_slice, 3, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/korta_wellington/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/korta_wellington_slice, 3, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi', list(TOOL_KNIFE))

// ============================================================================
// Progressive slicing for Meatloaf, Roast Dinners, Spekkoek, Brownie Sheets,
// Big Baked Rice, Headcheese, Kamaboko, Piru Loaf, Sirisai Flatbread, and Haggis
// ============================================================================

/obj/item/food/meatloaf/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/meatloaf_slice, 4, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/roast_dinner/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/roast_slice, 3, 'modular_zzveilbreak/icons/obj/piecake_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/roast_dinner_lizzy/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/roast_slice_lizzy, 3, 'modular_zzveilbreak/icons/obj/piecake_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/roast_dinner_tofu/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/roast_slice_tofu, 3, 'modular_zzveilbreak/icons/obj/piecake_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/cake/spekkoek/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/cakeslice/spekkoek, 5, 'modular_zzveilbreak/icons/obj/piecake_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/brownie_sheet/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/brownie, 4, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/peanut_butter_brownie_sheet/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/peanut_butter_brownie, 4, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/big_baked_rice/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/lil_baked_rice, 6, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/headcheese/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/headcheese_slice, 5, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/kamaboko/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/kamaboko_slice, 4, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/piru_loaf/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/breadslice/piru, 4, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/sirisai_flatbread/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/sirisai_flatbread_slice, 4, 'modular_zzveilbreak/icons/obj/loaf_masks.dmi', list(TOOL_KNIFE))

/obj/item/food/snacks/store/bread/haggis/make_processable()
	AddComponent(/datum/component/progressive_slice, /obj/item/food/snacks/breadslice/haggis, 5, 'modular_zzveilbreak/icons/obj/piecake_masks.dmi', list(TOOL_KNIFE))
