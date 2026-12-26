// Implements the themed Tail inventory HUD slot (ITEM_SLOT_TAIL) in the main toggleable
// inventory, tail-organ locking and auto-drop on removal, examine descriptions, and tail items.

#define ITEM_SLOT_TAIL (ITEM_SLOT_EXTRA | (1<<5))
#define TAIL_LAYER -14.8
#define ui_tail "WEST+2:10,SOUTH:5"

GLOBAL_LIST_INIT(tail_slot_ui_styles, list(
	"Midnight" = 'modular_zzveilbreak/icons/hud/tail_midnight.dmi',
	"Retro" = 'modular_zzveilbreak/icons/hud/tail_retro.dmi',
	"Plasmafire" = 'modular_zzveilbreak/icons/hud/tail_plasmafire.dmi',
	"Slimecore" = 'modular_zzveilbreak/icons/hud/tail_slimecore.dmi',
	"Operative" = 'modular_zzveilbreak/icons/hud/tail_operative.dmi',
	"Clockwork" = 'modular_zzveilbreak/icons/hud/tail_clockwork.dmi',
	"Glass" = 'modular_zzveilbreak/icons/hud/tail_glass.dmi',
	'icons/hud/screen_midnight.dmi' = 'modular_zzveilbreak/icons/hud/tail_midnight.dmi',
	'icons/hud/screen_retro.dmi' = 'modular_zzveilbreak/icons/hud/tail_retro.dmi',
	'icons/hud/screen_plasmafire.dmi' = 'modular_zzveilbreak/icons/hud/tail_plasmafire.dmi',
	'icons/hud/screen_slimecore.dmi' = 'modular_zzveilbreak/icons/hud/tail_slimecore.dmi',
	'icons/hud/screen_operative.dmi' = 'modular_zzveilbreak/icons/hud/tail_operative.dmi',
	'icons/hud/screen_clockwork.dmi' = 'modular_zzveilbreak/icons/hud/tail_clockwork.dmi',
	'icons/hud/screen_glass.dmi' = 'modular_zzveilbreak/icons/hud/tail_glass.dmi',
))

/proc/tail_slot_ui_style(ui_style)
	return GLOB.tail_slot_ui_styles[ui_style] || 'modular_zzveilbreak/icons/hud/tail_midnight.dmi'

/datum/inventory_slot/human/tail
	name = "tail"
	slot_id = ITEM_SLOT_TAIL
	icon_state = "tail"
	icon_full = "template"
	screen_loc = ui_tail
	screen_group = HUD_GROUP_TOGGLEABLE_INVENTORY
	inherit_style = FALSE

/datum/inventory_slot/human/tail/create_element(datum/hud/hud)
	var/style_key = hud.ui_style || hud.mymob?.client?.prefs?.read_preference(/datum/preference/choiced/ui_style)
	var/atom/movable/screen/inventory/inv_box = hud.add_screen_object(screen_type, HUD_KEY_ITEM_SLOT(slot_id), screen_group, tail_slot_ui_style(style_key), screen_loc)
	inv_box.name = name
	inv_box.icon_state = icon_state
	inv_box.icon_full = icon_full
	inv_box.icon_empty = icon_state
	inv_box.slot_id = slot_id
	return inv_box

/datum/hud/human/create_inventory_slots()
	. = ..()
	var/datum/inventory_slot/tail_slot = GLOB.inventory_slot_datums[/datum/inventory_slot/human/tail]
	if(tail_slot)
		inventory_slots[ITEM_SLOT_TAIL] = tail_slot
		if(!screen_objects[HUD_KEY_ITEM_SLOT(ITEM_SLOT_TAIL)])
			tail_slot.create_element(src)
		if(mymob)
			tail_slot.update_inventory_slot(src, mymob)

/datum/hud/update_ui_style(new_ui_style)
	var/atom/movable/screen/inventory/tail_inv = screen_objects[HUD_KEY_ITEM_SLOT(ITEM_SLOT_TAIL)]
	if(istype(tail_inv))
		tail_inv.icon = tail_slot_ui_style(new_ui_style)
	return ..()

/mob/living/carbon/human
	var/obj/item/w_tail = null

/mob/living/carbon/human/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_CARBON_GAIN_ORGAN, PROC_REF(on_tail_organ_changed))
	RegisterSignal(src, COMSIG_CARBON_LOSE_ORGAN, PROC_REF(on_tail_organ_changed))
	RegisterSignal(src, COMSIG_ATOM_EXAMINE, PROC_REF(on_tail_slot_examine))

/mob/living/carbon/human/proc/on_tail_organ_changed(datum/source, obj/item/organ/organ, special)
	SIGNAL_HANDLER
	if(!istype(organ, /obj/item/organ/tail) && !istype(organ, /obj/item/organ/taur_body))
		return
	if(!has_functional_tail() && w_tail)
		dropItemToGround(w_tail, force = TRUE)
	hud_used?.update_locked_slots()

/mob/living/carbon/human/proc/on_tail_slot_examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(!w_tail)
		return
	var/line = "[capitalize(p_they())] [p_are()] wearing [icon2html(w_tail, user)] \a [w_tail] on [p_their()] tail."
	var/blank_idx = examine_list.Find("")
	if(blank_idx)
		examine_list.Insert(blank_idx, line)
	else
		examine_list += line

/mob/living/carbon/human/get_item_by_slot(slot_id)
	if(slot_id == ITEM_SLOT_TAIL)
		return w_tail
	return ..()

/mob/living/carbon/human/get_slot_by_item(obj/item/looking_for)
	if(looking_for == w_tail)
		return ITEM_SLOT_TAIL
	return ..()

/mob/living/carbon/human/get_body_slots()
	. = ..()
	if(w_tail)
		LAZYADD(., list(w_tail))

/mob/living/carbon/human/equip_to_slot(obj/item/equipping, slot, initial = FALSE, redraw_mob = FALSE, indirect_action = FALSE)
	if(slot == ITEM_SLOT_TAIL)
		if(w_tail)
			return
		var/old_slot = get_slot_by_item(equipping)
		if(old_slot)
			temporarilyRemoveItemFromInventory(equipping, force = TRUE)
		w_tail = equipping
		equipping.forceMove(src)
		update_worn_tail()
		has_equipped(equipping, slot, initial)
		return FALSE
	return ..()

/mob/living/carbon/human/doUnEquip(obj/item/item_dropping, force, newloc, no_move, invdrop = TRUE, silent = FALSE)
	. = ..()
	if(!. || !item_dropping)
		return
	if(item_dropping == w_tail)
		w_tail = null
		if(!QDELETED(src))
			update_worn_tail()

/mob/proc/update_worn_tail()
	return

/mob/living/carbon/human/update_worn_tail()
	remove_overlay(TAIL_SLOT_LAYER)
	var/atom/movable/screen/inventory/tail_inv = hud_used?.screen_objects?[HUD_KEY_ITEM_SLOT(ITEM_SLOT_TAIL)]
	if(w_tail && istype(tail_inv))
		w_tail.plane = tail_inv.plane
		w_tail.layer = tail_inv.layer + 0.1
		w_tail.vis_flags |= VIS_INHERIT_PLANE
	hud_used?.update_inventory_slot(ITEM_SLOT_TAIL)
	if(!w_tail || HAS_TRAIT(w_tail, TRAIT_NO_WORN_ICON))
		return
	var/icon_file = w_tail.worn_icon || 'modular_zzveilbreak/icons/mob/clothing/tail_worn.dmi'
	var/mutable_appearance/tail_overlay = w_tail.build_worn_icon(default_layer = TAIL_LAYER, default_icon_file = icon_file, bodyshape = bodyshape)
	if(tail_overlay)
		overlays_standing[TAIL_SLOT_LAYER] = tail_overlay
		apply_overlay(TAIL_SLOT_LAYER)

/mob/living/carbon/human/on_preference_applied()
	. = ..()
	hud_used?.update_locked_slots()

/mob/living/carbon/human/regenerate_icons()
	. = ..()
	if(!.)
		update_worn_tail()
	hud_used?.update_locked_slots()

/mob/update_clothing(slot_flags)
	. = ..()
	if((slot_flags & ITEM_SLOT_TAIL) && (slot_flags & ITEM_SLOT_EXTRA))
		update_worn_tail()

/obj/item/update_slot_icon()
	. = ..()
	if(!ismob(loc))
		return
	var/mob/owner = loc
	if((extra_slot_flags & ITEM_SLOT_TAIL) && (extra_slot_flags & ITEM_SLOT_EXTRA))
		owner.update_worn_tail()

/datum/species/can_equip(obj/item/I, slot, disable_warning = FALSE, mob/living/carbon/human/H, bypass_equip_delay_self = FALSE, ignore_equipped = FALSE)
	if(slot == ITEM_SLOT_TAIL)
		if(!ignore_equipped && H.get_item_by_slot(slot))
			return FALSE
		if(!(I.extra_slot_flags & (slot & ~ITEM_SLOT_EXTRA)))
			return FALSE
		if(!H.has_functional_tail())
			if(!disable_warning)
				to_chat(H, span_warning("You don't have a tail to wear [I] on!"))
			return FALSE
		return equip_delay_self_check(I, H, bypass_equip_delay_self)
	return ..()

/datum/hud/human/update_locked_slots()
	. = ..()
	var/mob/living/carbon/human/human_mob = mymob
	if(!istype(human_mob))
		return
	var/has_tail = human_mob.has_functional_tail()
	for(var/slot_key in screen_objects)
		var/atom/movable/screen/inventory/inv = screen_objects[slot_key]
		if(!istype(inv))
			continue
		if(inv.slot_id == ITEM_SLOT_TAIL)
			inv.alpha = has_tail ? initial(inv.alpha) : 128

/mob/living/carbon/human/get_idcard(hand_first = FALSE)
	. = ..()
	if(!. && istype(w_tail))
		. = w_tail.GetID()

/obj/item/storage/wallet/tailbag
	worn_icon = 'modular_zzveilbreak/icons/mob/clothing/tail_worn.dmi'
	worn_icon_state = "tailbag"
	extra_slot_flags = ITEM_SLOT_TAIL
	slot_equipment_priority = list(ITEM_SLOT_TAIL, ITEM_SLOT_ID, ITEM_SLOT_BELT, ITEM_SLOT_LPOCKET, ITEM_SLOT_RPOCKET)

/obj/item/clothing/head/ribbon
	extra_slot_flags = ITEM_SLOT_TAIL

/obj/item/clothing/head/ribbon/tail_bow
	name = "tail bow"
	desc = "A neat fabric bow designed to tie comfortably around the base or tip of a tail."
	worn_icon = 'modular_zzveilbreak/icons/mob/clothing/tail_worn.dmi'
	worn_icon_state = "ribbon"
	slot_flags = NONE
	extra_slot_flags = ITEM_SLOT_TAIL
	slot_equipment_priority = list(ITEM_SLOT_TAIL, ITEM_SLOT_LPOCKET, ITEM_SLOT_RPOCKET)

/datum/loadout_item/pocket_items/tail_bow
	name = "Tail Bow"
	item_path = /obj/item/clothing/head/ribbon/tail_bow

/datum/loadout_item/pocket_items/insert_path_into_outfit(datum/outfit/outfit, mob/living/carbon/human/equipper, visuals_only = FALSE, loadout_placement_preference)
	if(!visuals_only && istype(equipper) && equipper.has_functional_tail() && !equipper.w_tail && (initial(item_path.extra_slot_flags) & (ITEM_SLOT_TAIL & ~ITEM_SLOT_EXTRA)))
		var/obj/item/spawned = new item_path(equipper)
		if(equipper.equip_to_slot_if_possible(spawned, ITEM_SLOT_TAIL, disable_warning = TRUE, initial = TRUE))
			return
		qdel(spawned)
	return ..()

#undef ITEM_SLOT_TAIL
#undef TAIL_LAYER
#undef ui_tail
