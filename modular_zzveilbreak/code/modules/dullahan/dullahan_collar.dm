// Defines the Dullahan Coupling Collar, its auto-latching neck slot behavior, loadout entry,
// and Medical Techfab / Autolathe fabrication design.

/obj/item/clothing/neck/dullahan_collar
	name = "dullahan coupling collar"
	desc = "A sleek bio-magnetic cervical collar engineered to stabilize a Dullahan's head against slips and impacts. Use in-hand or Alt-Click to lock or unlock its magnetic latch."
	icon = 'icons/obj/clothing/neck.dmi'
	icon_state = "petcollar_cyber"
	worn_icon_state = "petcollar_cyber"
	w_class = WEIGHT_CLASS_SMALL
	slot_flags = ITEM_SLOT_NECK
	var/locked = FALSE

/obj/item/clothing/neck/dullahan_collar/Initialize(mapload)
	. = ..()
	update_lock_state(silent = TRUE)

/obj/item/clothing/neck/dullahan_collar/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if(!(slot & ITEM_SLOT_NECK) || !ishuman(user))
		return
	var/mob/living/carbon/human/wearer = user
	var/datum/component/dullahan_tether/tether = wearer.GetComponent(/datum/component/dullahan_tether)
	if(tether?.is_detached())
		var/head_nearby = (tether.detached_head in wearer.get_all_contents()) || wearer.Adjacent(tether.detached_head)
		if(head_nearby)
			tether.force_reattach_head(silent = FALSE, actor = wearer)
	if(!locked)
		locked = TRUE
		update_lock_state(silent = TRUE)
		wearer.balloon_alert(wearer, "coupling collar latched")

/obj/item/clothing/neck/dullahan_collar/proc/update_lock_state(silent = FALSE)
	if(locked)
		ADD_TRAIT(src, TRAIT_NO_STRIP, REF(src))
		name = "dullahan coupling collar (locked)"
	else
		REMOVE_TRAIT(src, TRAIT_NO_STRIP, REF(src))
		name = "dullahan coupling collar (unlocked)"

/obj/item/clothing/neck/dullahan_collar/attack_self(mob/user)
	. = ..()
	toggle_coupling_lock(user)

/obj/item/clothing/neck/dullahan_collar/click_alt(mob/user)
	if(!isliving(user) || !user.Adjacent(src))
		return NONE
	if(ishuman(loc) && loc != user)
		var/mob/living/carbon/human/wearer = loc
		if(!wearer.allows_external_head_detachment(user))
			to_chat(user, span_warning("[wearer]'s preferences prevent you from unlatching [wearer.p_their()] coupling collar."))
			return CLICK_ACTION_BLOCKING
	toggle_coupling_lock(user)
	return CLICK_ACTION_SUCCESS

/obj/item/clothing/neck/dullahan_collar/proc/toggle_coupling_lock(mob/user)
	locked = !locked
	update_lock_state()
	playsound(src, 'sound/machines/click.ogg', 35, TRUE)
	user.balloon_alert(user, locked ? "magnetic latch locked" : "magnetic latch unlocked")

/obj/item/clothing/neck/dullahan_collar/examine(mob/user)
	. = ..()
	. += span_notice("Its magnetic coupling latch is currently <b>[locked ? "LOCKED" : "UNLOCKED"]</b> (Alt-Click or use in-hand to toggle).")
	. += span_notice("While worn, it prevents accidental head detachment from slips and impacts.")

/datum/loadout_item/neck/dullahan_collar
	name = "Dullahan Coupling Collar"
	item_path = /obj/item/clothing/neck/dullahan_collar

/datum/design/item/dullahan_collar
	name = "Dullahan Coupling Collar"
	build_type = PROTOLATHE | AUTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = SHEET_MATERIAL_AMOUNT * 2,
		/datum/material/glass = HALF_SHEET_MATERIAL_AMOUNT,
	)
	build_path = /obj/item/clothing/neck/dullahan_collar
	category = list(
		RND_CATEGORY_INITIAL,
		RND_CATEGORY_EQUIPMENT + RND_SUBCATEGORY_EQUIPMENT_MEDICAL,
	)
	departmental_flags = DEPARTMENT_BITFLAG_MEDICAL
