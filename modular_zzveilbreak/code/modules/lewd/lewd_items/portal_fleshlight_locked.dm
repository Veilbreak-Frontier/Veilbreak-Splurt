// Chastity variant of the Portal Fleshlight & Panties box set with a paired key.
// Locked chastity portal panties are indestructible, cannot be removed by the wearer or anyone stripping them,
// and seal off physical groin access while keeping the paired portal active.

/obj/item/storage/box/portal_fleshlight/locked
	name = "Chastity Portal Fleshlight and Panties"
	desc = "A reinforced silver box with Silver Love Co embossed and a small keyhole emblem on the lid."
	custom_price = 30

/obj/item/storage/box/portal_fleshlight/locked/Initialize(mapload)
	. = ..()
	atom_storage.max_slots = 4

/obj/item/storage/box/portal_fleshlight/locked/PopulateContents()
	new /obj/item/clothing/sextoy/portal_fleshlight(src)
	var/obj/item/clothing/sextoy/portal_panties/locked/panties = new(src)
	var/obj/item/key/portal_panties/key = new(src)
	key.key_id = REF(panties)
	new /obj/item/paper/fluff/portal_fleshlight/locked(src)

/obj/item/paper/fluff/portal_fleshlight/locked
	name = "Chastity Portal Set Instructions"
	default_raw_text = {"Thank you for purchasing the Silver Love Chastity Portal Set!<br>\
	Pair the portal fleshlight with the chastity portal panties as usual, then have your partner wear the panties.<br>\
	Use the included silver key on the panties at any time to lock or unlock them. While locked, the panties cannot be removed by the wearer or anyone else and block all direct physical access to the wearer's groin—leaving only the linked portal open.<br>\
	Keep the key somewhere safe!<br>\
	<br>\
	Wilhelmina Steiner."}

/obj/item/key/portal_panties
	name = "chastity portal key"
	desc = "A small reinforced silver key embossed with the Silver Love Co emblem."
	icon = 'modular_skyrat/modules/modular_items/lewd_items/icons/obj/lewd_items/lewd_items.dmi'
	icon_state = "collar_key_metal"
	base_icon_state = "collar_key"
	w_class = WEIGHT_CLASS_TINY
	resistance_flags = INDESTRUCTIBLE | FIRE_PROOF | ACID_PROOF | LAVA_PROOF | FREEZE_PROOF
	interaction_flags_click = NEED_DEXTERITY
	var/key_id = null

/obj/item/clothing/sextoy/portal_panties/locked
	name = "chastity portal panties"
	desc = "A pair of reinforced bluespace portal panties fitted with an integrated chastity lock. Needs to be paired with a portal fleshlight before use."
	resistance_flags = INDESTRUCTIBLE | FIRE_PROOF | ACID_PROOF | LAVA_PROOF | FREEZE_PROOF
	var/locked = FALSE

/obj/item/clothing/sextoy/portal_panties/locked/examine(mob/user)
	. = ..()
	. += span_warning("A heavy integrated chastity lock is built into the waistband — it is currently [locked ? "LOCKED" : "unlocked"].")

/obj/item/clothing/sextoy/portal_panties/locked/proc/set_locked(to_lock, mob/user)
	locked = !!to_lock
	if(locked)
		if(ismob(loc) && equipped_slot)
			ADD_TRAIT(src, TRAIT_NODROP, TRAIT_NODROP)
		if(user)
			to_chat(user, span_warning("[src] locks into place with a heavy magnetic click!"))
		if(ismob(loc) && loc != user)
			to_chat(loc, span_warning("You hear a heavy click as [src] locks tightly into place!"))
	else
		REMOVE_TRAIT(src, TRAIT_NODROP, TRAIT_NODROP)
		if(user)
			to_chat(user, span_notice("[src] unlocks with a soft clunk."))
		if(ismob(loc) && loc != user)
			to_chat(loc, span_notice("You hear a soft clunk as [src] unlocks."))
	playsound(src, 'sound/machines/click.ogg', 50, TRUE)

/obj/item/clothing/sextoy/portal_panties/locked/attackby(obj/item/W, mob/user, list/modifiers, list/attack_modifiers)
	if(istype(W, /obj/item/key/portal_panties))
		var/obj/item/key/portal_panties/key = W
		if(key.key_id == REF(src))
			set_locked(!locked, user)
		else
			to_chat(user, span_warning("This key doesn't fit [src]'s lock!"))
		return
	return ..()

/obj/item/clothing/sextoy/portal_panties/locked/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(locked && equipped_slot)
		ADD_TRAIT(src, TRAIT_NODROP, TRAIT_NODROP)
		to_chat(user, span_warning("[src] snaps shut around you, locked tightly in place!"))

/obj/item/clothing/sextoy/portal_panties/locked/lewd_equipped(mob/living/carbon/human/user, slot, initial)
	. = ..()
	if(locked && equipped_slot)
		ADD_TRAIT(src, TRAIT_NODROP, TRAIT_NODROP)
		to_chat(user, span_warning("[src] snaps shut around you, locked tightly in place!"))

/obj/item/clothing/sextoy/portal_panties/locked/dropped(mob/living/carbon/human/user)
	REMOVE_TRAIT(src, TRAIT_NODROP, TRAIT_NODROP)
	return ..()

/obj/item/clothing/sextoy/portal_panties/locked/can_unequip(mob/M, slot, silent = FALSE, mob/user, force = FALSE)
	if(locked && !force)
		if(!silent)
			var/mob/notify = user || M
			if(notify)
				if(user && user != M)
					to_chat(notify, span_warning("[src] on [M] is locked shut and refuses to budge!"))
				else
					to_chat(notify, span_warning("[src] is locked! You need the matching key to unlock it before removing it."))
		return FALSE
	return ..()

/obj/item/clothing/sextoy/portal_panties/locked/attack_hand(mob/user)
	if(loc == user && equipped_slot && locked)
		to_chat(user, span_warning("[src] is locked! You need the matching key to unlock it before removing it."))
		return
	return ..()

/obj/item/clothing/sextoy/portal_panties/locked/mouse_drop_dragged(atom/over_object, mob/user, src_location, over_location, params)
	if(loc == user && equipped_slot && locked && istype(over_object, /atom/movable/screen/inventory/hand))
		to_chat(user, span_warning("[src] is locked! You need the matching key to unlock it before removing it."))
		return
	return ..()

/obj/item/clothing/sextoy/portal_panties/locked/ex_act(severity, target)
	return

/obj/item/clothing/sextoy/portal_panties/locked/acid_act(acidpwr, acid_volume)
	return FALSE

/obj/item/clothing/sextoy/portal_panties/locked/fire_act(exposed_temperature, exposed_volume)
	return

/obj/item/clothing/sextoy/portal_panties/locked/blob_act(obj/structure/blob/B)
	return

/obj/item/clothing/sextoy/portal_panties/locked/singularity_act(current_size)
	return 0

/obj/item/key/portal_panties/ex_act(severity, target)
	return

/obj/item/key/portal_panties/acid_act(acidpwr, acid_volume)
	return FALSE

/obj/item/key/portal_panties/fire_act(exposed_temperature, exposed_volume)
	return

/obj/item/key/portal_panties/blob_act(obj/structure/blob/B)
	return

/obj/item/key/portal_panties/singularity_act(current_size)
	return 0

/mob/living/carbon/human/proc/has_locked_portal_panties_covering_groin()
	var/list/slots_to_check = list(
		get_item_by_slot(ITEM_SLOT_UNDERWEAR),
		get_organ_slot(ORGAN_SLOT_PENIS),
		get_organ_slot(ORGAN_SLOT_VAGINA),
		get_organ_slot(ORGAN_SLOT_ANUS),
	)
	for(var/obj/item/clothing/sextoy/portal_panties/locked/P in contents)
		if(P.locked && (P.equipped_slot in list(ITEM_SLOT_UNDERWEAR, ORGAN_SLOT_PENIS, ORGAN_SLOT_VAGINA, ORGAN_SLOT_ANUS)))
			return TRUE
	for(var/obj/item/clothing/sextoy/portal_panties/locked/P in slots_to_check)
		if(P.locked)
			return TRUE
	return FALSE

/mob/living/carbon/human/is_bottomless()
	if(has_locked_portal_panties_covering_groin())
		return FALSE
	return ..()

/mob/living/carbon/human/has_penis(required_state = REQUIRE_GENITAL_ANY)
	if(required_state == REQUIRE_GENITAL_EXPOSED && has_locked_portal_panties_covering_groin())
		return FALSE
	return ..()

/mob/living/carbon/human/has_vagina(required_state = REQUIRE_GENITAL_ANY)
	if(required_state == REQUIRE_GENITAL_EXPOSED && has_locked_portal_panties_covering_groin())
		return FALSE
	return ..()

/mob/living/carbon/human/has_anus(required_state = REQUIRE_GENITAL_ANY)
	if(required_state == REQUIRE_GENITAL_EXPOSED && has_locked_portal_panties_covering_groin())
		return FALSE
	return ..()
