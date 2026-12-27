// Modular fixes for SynTech normalizer items: handles both oversized and undersized wearers,
// preserves exact pre-normalized size/quirks, tracks stacked normalizers, and verifies uniform wear.

/mob/living
	/// List of currently active normalizer items worn by this mob.
	var/list/active_normalizers
	/// Exact current_size recorded right before the first normalizer activated.
	var/pre_normalized_size = RESIZE_DEFAULT_SIZE
	/// Whether the wearer had /datum/quirk/oversized right before normalization.
	var/pre_normalized_oversized = FALSE

/obj/item/clothing/proc/register_normalizer(mob/living/carbon/human/resizer)
	if(!ishuman(resizer))
		return
	LAZYINITLIST(resizer.active_normalizers)
	if(src in resizer.active_normalizers)
		return
	resizer.active_normalizers += src
	if(resizer.normalized)
		return
	if(resizer.current_size == RESIZE_DEFAULT_SIZE && !resizer.get_quirk(/datum/quirk/oversized))
		return

	resizer.pre_normalized_size = resizer.current_size
	resizer.pre_normalized_oversized = !!resizer.get_quirk(/datum/quirk/oversized)

	playsound(resizer, 'sound/effects/magic.ogg', 50, TRUE)
	flash_lighting_fx(3, 3, LIGHT_COLOR_PURPLE)
	resizer.visible_message(
		span_warning("A flash of purple light engulfs [resizer], before they change to normal!"),
		span_notice("You feel warm for a moment, before everything scales to normal size..."),
	)
	if(resizer.pre_normalized_oversized)
		resizer.remove_quirk(/datum/quirk/oversized)
	if(resizer.current_size != RESIZE_DEFAULT_SIZE)
		resizer.update_size(RESIZE_DEFAULT_SIZE)
	resizer.normalized = TRUE

/obj/item/clothing/proc/unregister_normalizer(mob/living/carbon/human/resizer)
	if(!ishuman(resizer))
		return
	LAZYREMOVE(resizer.active_normalizers, src)
	if(length(resizer.active_normalizers))
		return
	if(!resizer.normalized)
		return

	playsound(resizer, 'sound/items/weapons/emitter2.ogg', 50, TRUE)
	flash_lighting_fx(3, 3, LIGHT_COLOR_YELLOW)
	resizer.visible_message(
		span_warning("Golden light engulfs [resizer], and they return to their natural height!"),
		span_notice("Energy rushes through your body, and you return to your natural size."),
	)
	if(resizer.pre_normalized_oversized && !resizer.get_quirk(/datum/quirk/oversized))
		resizer.add_quirk(/datum/quirk/oversized, announce = FALSE)
	if(!resizer.get_quirk(/datum/quirk/oversized))
		var/target_size = resizer.pre_normalized_size || resizer.client?.prefs?.read_preference(/datum/preference/numeric/body_size) || RESIZE_DEFAULT_SIZE
		if(resizer.current_size != target_size)
			resizer.update_size(target_size)
	resizer.normalized = FALSE
	resizer.pre_normalized_size = RESIZE_DEFAULT_SIZE
	resizer.pre_normalized_oversized = FALSE

// Neck normalizers (pendant, choker, collar)
/obj/item/clothing/neck/syntech/equipped(mob/living/user, slot)
	. = ..()
	if(ishuman(user))
		if(slot == ITEM_SLOT_NECK)
			register_normalizer(user)
		else
			unregister_normalizer(user)

/obj/item/clothing/neck/syntech/dropped(mob/living/user, slot)
	. = ..()
	if(ishuman(user))
		unregister_normalizer(user)

/obj/item/clothing/neck/syntech/Destroy()
	if(ishuman(loc))
		unregister_normalizer(loc)
	return ..()

// Glove/wrist normalizers (ring, wristband)
/obj/item/clothing/gloves/ring/syntech/equipped(mob/living/user, slot)
	. = ..()
	if(ishuman(user))
		if(slot == ITEM_SLOT_GLOVES)
			register_normalizer(user)
		else
			unregister_normalizer(user)

/obj/item/clothing/gloves/ring/syntech/dropped(mob/living/user, slot)
	. = ..()
	if(ishuman(user))
		unregister_normalizer(user)

/obj/item/clothing/gloves/ring/syntech/Destroy()
	if(ishuman(loc))
		unregister_normalizer(loc)
	return ..()

// Accessory normalizer (safety pin — only active when its attached uniform is actually worn)
/obj/item/clothing/accessory/syntech/accessory_equipped(obj/item/clothing/under/clothes, mob/living/user)
	. = ..()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/human_target = user
	if(human_target.get_item_by_slot(ITEM_SLOT_ICLOTHING) == clothes)
		register_normalizer(human_target)
	else
		unregister_normalizer(human_target)

/obj/item/clothing/accessory/syntech/accessory_dropped(obj/item/clothing/under/clothes, mob/living/user)
	. = ..()
	if(ishuman(user))
		unregister_normalizer(user)

/obj/item/clothing/accessory/syntech/Destroy()
	var/obj/item/clothing/under/clothes = loc
	if(istype(clothes) && ishuman(clothes.loc))
		unregister_normalizer(clothes.loc)
	return ..()
