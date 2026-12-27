// Sets loadout category limits: 3 for clothing categories, 3 for inhand, and 4 for Other/Toys,
// while ensuring extra loadout items in the same slot go into the backpack instead of overwriting.

/datum/loadout_category
	/// Maximum number of loadout items selectable in this category.
	var/category_max_allowed = 1

/datum/loadout_category/New()
	. = ..()
	if(category_max_allowed > 1)
		category_info = "([category_max_allowed] allowed)"

/datum/loadout_category/handle_duplicate_entires(
	datum/preference_middleware/loadout/manager,
	datum/loadout_item/conflicting_item,
	datum/loadout_item/added_item,
	list/datum/loadout_item/all_loadout_items,
)
	if(category_max_allowed <= 1)
		manager.deselect_item(conflicting_item)
		return TRUE

	var/list/datum/loadout_item/same_category = list()
	for(var/datum/loadout_item/existing in all_loadout_items)
		if(existing.category == src)
			same_category += existing

	if(length(same_category) >= category_max_allowed)
		manager.deselect_item(same_category[1])
	return TRUE

// Clothing-related categories: 3 allowed
/datum/loadout_category/head
	category_max_allowed = 3

/datum/loadout_category/glasses
	category_max_allowed = 3

/datum/loadout_category/neck
	category_max_allowed = 3

/datum/loadout_category/accessories
	category_max_allowed = 3

/datum/loadout_category/accessories/handle_duplicate_entires(
	datum/preference_middleware/loadout/manager,
	datum/loadout_item/conflicting_item,
	datum/loadout_item/added_item,
	list/datum/loadout_item/all_loadout_items,
)
	var/list/datum/loadout_item/same_category = list()
	for(var/datum/loadout_item/existing in all_loadout_items)
		if(existing.category == src)
			same_category += existing
	if(length(same_category) >= category_max_allowed)
		manager.deselect_item(same_category[1])
	return TRUE

/datum/loadout_category/suits
	category_max_allowed = 3

/datum/loadout_category/shoes
	category_max_allowed = 3

/datum/loadout_category/belts
	category_max_allowed = 3

/datum/loadout_category/ears
	category_max_allowed = 3

/datum/loadout_category/gloves
	category_max_allowed = 3

/datum/loadout_category/mask
	category_max_allowed = 3

/datum/loadout_category/uniform
	category_max_allowed = 3

// Inhand category: 3 allowed
/datum/loadout_category/inhands
	category_max_allowed = 3

// Misc & Toys categories: 4 allowed
/datum/loadout_category/pocket
	category_max_allowed = 4

/datum/loadout_category/pocket/handle_duplicate_entires(
	datum/preference_middleware/loadout/manager,
	datum/loadout_item/conflicting_item,
	datum/loadout_item/added_item,
	list/datum/loadout_item/all_loadout_items,
)
	var/list/datum/loadout_item/same_category = list()
	for(var/datum/loadout_item/existing in all_loadout_items)
		if(existing.category == src)
			same_category += existing
	if(length(same_category) >= category_max_allowed)
		manager.deselect_item(same_category[1])
	return TRUE

/datum/loadout_category/toys
	category_max_allowed = 4

/datum/loadout_category/toys/handle_duplicate_entires(
	datum/preference_middleware/loadout/manager,
	datum/loadout_item/conflicting_item,
	datum/loadout_item/added_item,
	list/datum/loadout_item/all_loadout_items,
)
	var/list/datum/loadout_item/same_category = list()
	for(var/datum/loadout_item/existing in all_loadout_items)
		if(existing.category == src)
			same_category += existing
	if(length(same_category) >= category_max_allowed)
		manager.deselect_item(same_category[1])
	return TRUE

// Ensure shoes also preserve prior items into backpack_contents when stacking multiple loadout shoes
/datum/loadout_item/shoes/insert_path_into_outfit(datum/outfit/outfit, mob/living/carbon/human/equipper, visuals_only, loadout_placement_preference)
	if(istype(outfit, /datum/outfit/job/clown))
		LAZYADD(outfit.backpack_contents, item_path)
		return
	if(outfit.shoes && (loadout_placement_preference != LOADOUT_OVERRIDE_JOB || (outfit.shoes in GLOB.all_loadout_datums)))
		LAZYADD(outfit.backpack_contents, outfit.shoes)
	outfit.shoes = item_path

// Ensure selecting 2+ loadout items in the same clothing slot never deletes an earlier loadout item when LOADOUT_OVERRIDE_JOB is active
/datum/loadout_item/head/insert_path_into_outfit(datum/outfit/outfit, mob/living/carbon/human/equipper, visuals_only = FALSE, loadout_placement_preference)
	if(equipper.dna?.species?.outfit_important_for_life)
		if(!visuals_only)
			to_chat(equipper, "Your loadout helmet was not equipped directly due to your species outfit.")
			LAZYADD(outfit.backpack_contents, item_path)
		return
	if(outfit.head && (loadout_placement_preference != LOADOUT_OVERRIDE_JOB || (outfit.head in GLOB.all_loadout_datums)))
		LAZYADD(outfit.backpack_contents, outfit.head)
	outfit.head = item_path

/datum/loadout_item/glasses/insert_path_into_outfit(datum/outfit/outfit, mob/living/carbon/human/equipper, visuals_only = FALSE, loadout_placement_preference)
	if(outfit.glasses && (loadout_placement_preference != LOADOUT_OVERRIDE_JOB || (outfit.glasses in GLOB.all_loadout_datums)))
		LAZYADD(outfit.backpack_contents, outfit.glasses)
	outfit.glasses = item_path

/datum/loadout_item/neck/insert_path_into_outfit(datum/outfit/outfit, mob/living/carbon/human/equipper, visuals_only = FALSE, loadout_placement_preference)
	if(outfit.neck && (loadout_placement_preference != LOADOUT_OVERRIDE_JOB || (outfit.neck in GLOB.all_loadout_datums)))
		LAZYADD(outfit.backpack_contents, outfit.neck)
	outfit.neck = item_path

/datum/loadout_item/suit/insert_path_into_outfit(datum/outfit/outfit, mob/living/carbon/human/equipper, visuals_only, loadout_placement_preference)
	if(outfit.suit && (loadout_placement_preference != LOADOUT_OVERRIDE_JOB || (outfit.suit in GLOB.all_loadout_datums)))
		LAZYADD(outfit.backpack_contents, outfit.suit)
	outfit.suit = item_path

/datum/loadout_item/belts/insert_path_into_outfit(datum/outfit/outfit, mob/living/carbon/human/equipper, visuals_only, loadout_placement_preference)
	if(outfit.belt && (loadout_placement_preference != LOADOUT_OVERRIDE_JOB || (outfit.belt in GLOB.all_loadout_datums)))
		LAZYADD(outfit.backpack_contents, outfit.belt)
	outfit.belt = item_path

/datum/loadout_item/ears/insert_path_into_outfit(datum/outfit/outfit, mob/living/carbon/human/equipper, visuals_only, loadout_placement_preference)
	if(outfit.ears && (loadout_placement_preference != LOADOUT_OVERRIDE_JOB || (outfit.ears in GLOB.all_loadout_datums)))
		LAZYADD(outfit.backpack_contents, outfit.ears)
	outfit.ears = item_path

/datum/loadout_item/gloves/insert_path_into_outfit(datum/outfit/outfit, mob/living/carbon/human/equipper, visuals_only, loadout_placement_preference)
	if(equipper.dna?.species?.outfit_important_for_life)
		if(!visuals_only)
			to_chat(equipper, "Your loadout gloves were not equipped directly due to your species outfit.")
			LAZYADD(outfit.backpack_contents, item_path)
		return
	if(outfit.gloves && (loadout_placement_preference != LOADOUT_OVERRIDE_JOB || (outfit.gloves in GLOB.all_loadout_datums)))
		LAZYADD(outfit.backpack_contents, outfit.gloves)
	outfit.gloves = item_path

/datum/loadout_item/mask/insert_path_into_outfit(datum/outfit/outfit, mob/living/carbon/human/equipper, visuals_only, loadout_placement_preference)
	if(outfit.mask && (loadout_placement_preference != LOADOUT_OVERRIDE_JOB || (outfit.mask in GLOB.all_loadout_datums)))
		LAZYADD(outfit.backpack_contents, outfit.mask)
	outfit.mask = item_path

/datum/loadout_item/uniform/insert_path_into_outfit(datum/outfit/outfit, mob/living/carbon/human/equipper, visuals_only, loadout_placement_preference)
	if(equipper.dna?.species?.outfit_important_for_life)
		if(!visuals_only)
			to_chat(equipper, "Your loadout uniform was not equipped directly due to your species outfit.")
			LAZYADD(outfit.backpack_contents, item_path)
		return
	if(outfit.uniform && (loadout_placement_preference == LOADOUT_OVERRIDE_CASE || loadout_placement_preference != LOADOUT_OVERRIDE_JOB || (outfit.uniform in GLOB.all_loadout_datums)))
		LAZYADD(outfit.backpack_contents, outfit.uniform)
	else
		outfit.modified_outfit_slots |= ITEM_SLOT_ICLOTHING
	outfit.uniform = item_path
