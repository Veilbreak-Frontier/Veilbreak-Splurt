// Chastity variant of the Portal Fleshlight & Panties box set with a paired key.
// Locked chastity portal panties are indestructible, cannot be removed by the wearer or anyone stripping them,
// seal off physical groin access while keeping the paired portal active, and can be cut off (or melted shut) with welders/cauteries.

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
	Beware: attempting to cut the lock off with a welder or cautery risks fusing the mechanism shut permanently.<br>\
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
	var/lock_melted = FALSE

/obj/item/clothing/sextoy/portal_panties/locked/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ITEM_PRE_UNEQUIP, PROC_REF(on_pre_unequip))

/obj/item/clothing/sextoy/portal_panties/locked/proc/on_pre_unequip(datum/source, force, atom/newloc, no_move, invdrop, silent)
	SIGNAL_HANDLER
	if(locked && !force)
		if(!silent && ismob(loc))
			if(lock_melted)
				to_chat(loc, span_userdanger("[src]'s lock is fused into solid slag — removal is completely impossible!"))
			else
				to_chat(loc, span_warning("[src] is locked! You need the matching key to unlock it before removing it."))
		return COMPONENT_ITEM_BLOCK_UNEQUIP
	return NONE

/obj/item/clothing/sextoy/portal_panties/locked/examine(mob/user)
	. = ..()
	if(lock_melted)
		. += span_userdanger("Its integrated chastity lock has been melted into a solid, warped mass of slag — removal is completely impossible!")
	else if(locked)
		. += span_warning("A heavy integrated chastity lock is built into the waistband — it is visibly LOCKED.")
	else
		. += span_notice("A heavy integrated chastity lock is built into the waistband — it is currently unlocked.")

/obj/item/clothing/sextoy/portal_panties/locked/proc/set_locked(to_lock, mob/user)
	if(lock_melted)
		if(user)
			to_chat(user, span_userdanger("[src]'s keyhole is melted shut — the key won't even enter the lock!"))
		return FALSE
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
	return TRUE

/obj/item/clothing/sextoy/portal_panties/locked/attackby(obj/item/W, mob/user, list/modifiers, list/attack_modifiers)
	if(istype(W, /obj/item/key/portal_panties))
		var/obj/item/key/portal_panties/key = W
		if(key.key_id == REF(src))
			set_locked(!locked, user)
		else
			to_chat(user, span_warning("This key doesn't fit [src]'s lock!"))
		return
	return ..()

/obj/item/clothing/sextoy/portal_panties/locked/proc/on_ooc_escape(datum/source)
	SIGNAL_HANDLER
	locked = FALSE
	lock_melted = FALSE
	REMOVE_TRAIT(src, TRAIT_NODROP, TRAIT_NODROP)
	if(ishuman(loc))
		var/mob/living/carbon/human/H = loc
		H.dropItemToGround(src, force = TRUE)

/obj/item/clothing/sextoy/portal_panties/locked/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(istype(user))
		RegisterSignal(user, COMSIG_OOC_ESCAPE, PROC_REF(on_ooc_escape), override = TRUE)
	if(locked && equipped_slot)
		ADD_TRAIT(src, TRAIT_NODROP, TRAIT_NODROP)
		to_chat(user, span_warning("[src] snaps shut, locking into place!"))

/obj/item/clothing/sextoy/portal_panties/locked/lewd_equipped(mob/living/carbon/human/user, slot, initial)
	. = ..()
	if(istype(user))
		RegisterSignal(user, COMSIG_OOC_ESCAPE, PROC_REF(on_ooc_escape), override = TRUE)
	if(locked && equipped_slot)
		ADD_TRAIT(src, TRAIT_NODROP, TRAIT_NODROP)
		to_chat(user, span_warning("[src] snaps shut, locking into place!"))

/obj/item/clothing/sextoy/portal_panties/locked/dropped(mob/living/carbon/human/user)
	if(istype(user))
		UnregisterSignal(user, COMSIG_OOC_ESCAPE)
	if(!locked)
		REMOVE_TRAIT(src, TRAIT_NODROP, TRAIT_NODROP)
	. = ..()
	if(locked && ismob(loc) && equipped_slot)
		ADD_TRAIT(src, TRAIT_NODROP, TRAIT_NODROP)

/obj/item/clothing/sextoy/portal_panties/locked/click_alt(mob/user)
	if(locked && equipped_slot)
		to_chat(user, span_warning("[src] is locked! You cannot unlink the portal while the chastity lock is engaged."))
		return CLICK_ACTION_BLOCKING
	return ..()

/obj/item/clothing/sextoy/portal_panties/locked/attack_hand(mob/user)
	if(loc == user && equipped_slot && locked)
		if(lock_melted)
			to_chat(user, span_userdanger("[src]'s lock is melted shut — removal is impossible!"))
		else
			to_chat(user, span_warning("[src] is locked! You need the matching key to unlock it before removing it."))
		return
	return ..()

/obj/item/clothing/sextoy/portal_panties/locked/mouse_drop_dragged(atom/over_object, mob/user, src_location, over_location, params)
	if(loc == user && equipped_slot && locked && istype(over_object, /atom/movable/screen/inventory/hand))
		if(lock_melted)
			to_chat(user, span_userdanger("[src]'s lock is melted shut — removal is impossible!"))
		else
			to_chat(user, span_warning("[src] is locked! You need the matching key to unlock it before removing it."))
		return
	return ..()

/obj/item/clothing/sextoy/portal_panties/locked/proc/get_cut_removal_chance(obj/item/tool)
	if(istype(tool, /obj/item/cautery/advanced))
		return 98
	if(istype(tool, /obj/item/cautery))
		return 60
	if(tool.tool_behaviour == TOOL_CAUTERY)
		return 98
	if(istype(tool, /obj/item/weldingtool/abductor))
		return 90
	if(istype(tool, /obj/item/weldingtool/experimental))
		return 85
	if(istype(tool, /obj/item/weldingtool/electric))
		return 75
	if(istype(tool, /obj/item/weldingtool/hugetank))
		return 65
	if(istype(tool, /obj/item/weldingtool/largetank))
		return 50
	if(istype(tool, /obj/item/weldingtool/mini))
		return 20
	if(istype(tool, /obj/item/weldingtool))
		return 35
	if(tool.tool_behaviour == TOOL_WELDER)
		return 20
	return 0

/obj/item/clothing/sextoy/portal_panties/locked/proc/attempt_cut_off(mob/living/user, obj/item/tool)
	if(!locked)
		to_chat(user, span_notice("[src] is already unlocked."))
		return FALSE
	if(lock_melted)
		to_chat(user, span_userdanger("[src]'s lock has already been melted into solid slag — removal is impossible!"))
		return TRUE
	var/chance = get_cut_removal_chance(tool)
	if(chance <= 0)
		return FALSE
	if(!tool.tool_start_check(user, amount = 3))
		return TRUE

	var/mob/living/carbon/human/wearer = ishuman(loc) ? loc : null
	user.visible_message(
		span_warning("[user] begins cutting through [src]'s lock with [tool]..."),
		span_notice("You begin cutting through [src]'s lock with [tool] ([chance]% success chance)..."),
	)
	if(!tool.use_tool(src, user, 6 SECONDS, amount = 3, volume = 60))
		to_chat(user, span_warning("You are interrupted while cutting [src]'s lock."))
		return TRUE

	if(prob(chance))
		set_locked(FALSE, user)
		user.visible_message(
			span_nicegreen("[user] cuts through [src]'s lock with [tool], freeing it!"),
			span_nicegreen("You cut through [src]'s lock with [tool]!"),
		)
		if(wearer)
			wearer.dropItemToGround(src, force = TRUE)
	else
		if(prob(35))
			lock_melted = TRUE
			user.visible_message(
				span_userdanger("[tool] overheats and fuses [src]'s lock into melted slag!"),
				span_userdanger("[tool] slips and melts [src]'s lock into solid slag — removal is now impossible!"),
			)
			if(wearer && wearer != user)
				to_chat(wearer, span_userdanger("Heat radiates from [src] as [tool] fuses the lock shut!"))
		else
			user.visible_message(
				span_warning("[tool] slips against [src]'s casing, throwing sparks!"),
				span_warning("[tool] slips against [src]'s casing without breaking the lock!"),
			)
		if(wearer)
			wearer.apply_damage(5, BURN, BODY_ZONE_CHEST)
			to_chat(wearer, span_userdanger("Sparks burn you as [tool] slips against [src]!"))
	return TRUE

/obj/item/clothing/sextoy/portal_panties/locked/welder_act(mob/living/user, obj/item/tool)
	if(locked)
		return attempt_cut_off(user, tool)
	return ..()

/obj/item/clothing/sextoy/portal_panties/locked/tool_act(mob/living/user, obj/item/tool, list/modifiers)
	if(locked && tool.tool_behaviour == TOOL_CAUTERY)
		return attempt_cut_off(user, tool)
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

/mob/living/carbon/human/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ATOM_EXAMINE, PROC_REF(veilbreak_examine_chastity_portal), override = TRUE)

/mob/living/carbon/human/proc/veilbreak_examine_chastity_portal(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	for(var/obj/item/clothing/sextoy/portal_panties/locked/P in contents)
		if(!P.equipped_slot)
			continue
		var/is_visible = (P.equipped_slot == ITEM_SLOT_MASK) || ((!w_uniform || !(w_uniform.body_parts_covered & GROIN)) && (!wear_suit || !(wear_suit.body_parts_covered & GROIN)))
		if(!is_visible)
			continue
		if(P.lock_melted)
			examine_list += span_userdanger("[p_They()] [p_are()] wearing \a [P] whose chastity lock has been melted into solid slag — removal is completely impossible!")
		else if(P.locked)
			examine_list += span_warning("[p_They()] [p_are()] wearing \a [P] — the integrated chastity lock is visibly LOCKED.")
		else
			examine_list += span_notice("[p_They()] [p_are()] wearing \a [P] — its integrated chastity lock is currently unlocked.")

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

/mob/living/carbon/human/proc/find_locked_portal_panties_for_zone(zone)
	for(var/obj/item/clothing/sextoy/portal_panties/locked/P in contents)
		if(!P.locked || !P.equipped_slot)
			continue
		if(zone == BODY_ZONE_PRECISE_MOUTH && P.equipped_slot == ITEM_SLOT_MASK)
			return P
		if(zone == BODY_ZONE_PRECISE_GROIN && (P.equipped_slot in list(ITEM_SLOT_UNDERWEAR, ORGAN_SLOT_PENIS, ORGAN_SLOT_VAGINA, ORGAN_SLOT_ANUS)))
			return P
	return null

/mob/living/carbon/human/welder_act(mob/living/user, obj/item/tool)
	var/obj/item/clothing/sextoy/portal_panties/locked/P = find_locked_portal_panties_for_zone(user.zone_selected)
	if(P)
		return P.attempt_cut_off(user, tool)
	return ..()

/mob/living/carbon/human/tool_act(mob/living/user, obj/item/tool, list/modifiers)
	if(tool.tool_behaviour == TOOL_CAUTERY)
		var/obj/item/clothing/sextoy/portal_panties/locked/P = find_locked_portal_panties_for_zone(user.zone_selected)
		if(P)
			return P.attempt_cut_off(user, tool)
	return ..()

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
