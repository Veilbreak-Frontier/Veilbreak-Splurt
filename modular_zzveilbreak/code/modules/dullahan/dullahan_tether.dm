// Implements /datum/component/dullahan_tether and /obj/item/dullahan_relay/tether, integrating
// modular limb attachment/removal with detached head camera, speech, hearing, and emote relay.

#define DULLAHAN_DETACH_TIME (0.8 SECONDS)
#define DULLAHAN_STEAL_TIME (2 SECONDS)
#define DULLAHAN_REATTACH_TIME (0.6 SECONDS)

/obj/item/dullahan_relay/tether
	name = "dullahan neural tether"
	var/datum/component/dullahan_tether/tether_comp

/obj/item/dullahan_relay/tether/Initialize(mapload, mob/living/carbon/human/new_owner, datum/component/dullahan_tether/comp)
	. = ..(mapload, new_owner)
	if(. == INITIALIZE_HINT_QDEL)
		return
	tether_comp = comp

/obj/item/dullahan_relay/tether/Destroy()
	if(tether_comp && tether_comp.relay == src)
		tether_comp.relay = null
	tether_comp = null
	return ..()

/datum/component/dullahan_tether
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/obj/item/bodypart/head/detached_head
	var/obj/item/dullahan_relay/tether/relay
	var/syncing_perspective = FALSE
	var/in_relay_speech = FALSE
	var/obj/item/neck_stash
	var/list/stored_head_gear = list()
	var/list/detached_head_overlays = list()
	var/obj/item/tank/internals/stored_internal_tank
	var/interacting_via_head = FALSE
	var/viewing_body = FALSE
	var/datum/action/cooldown/dullahan_toggle_head/toggle_head_action
	var/datum/action/cooldown/dullahan_tug_head/tug_head_action
	var/datum/action/cooldown/dullahan_switch_focus/switch_focus_action

/datum/component/dullahan_tether/Initialize()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/dullahan_tether/RegisterWithParent()
	var/mob/living/carbon/human/human = parent
	human.add_traits(list(
		TRAIT_EASYDISMEMBER,
		TRAIT_LIMBATTACHMENT,
		TRAIT_MODULAR_LIMBS,
	), REF(src))

	RegisterSignal(human, COMSIG_MOB_SAY, PROC_REF(on_owner_say))
	RegisterSignal(human, COMSIG_MOB_PRE_EMOTED, PROC_REF(on_owner_pre_emote))
	RegisterSignal(human, COMSIG_MOB_SLIPPED, PROC_REF(on_owner_slipped))
	RegisterSignal(human, COMSIG_MOVABLE_IMPACT, PROC_REF(on_owner_impact))
	RegisterSignal(human, COMSIG_CLICK_ALT, PROC_REF(on_owner_alt_click))
	RegisterSignal(human, COMSIG_ATOM_EXAMINE, PROC_REF(on_owner_examine))
	RegisterSignal(human, COMSIG_MOB_LOGIN, PROC_REF(on_owner_login))
	RegisterSignal(human, COMSIG_MOB_RESET_PERSPECTIVE, PROC_REF(on_owner_reset_perspective))
	RegisterSignal(human, COMSIG_MOB_UPDATE_SIGHT, PROC_REF(on_owner_update_sight))
	RegisterSignal(human, COMSIG_MOVABLE_MOVED, PROC_REF(on_body_or_head_moved))
	RegisterSignal(human, COMSIG_LIVING_REVIVE, PROC_REF(on_owner_revive))
	RegisterSignal(human, COMSIG_ATOM_ITEM_INTERACTION, PROC_REF(on_owner_item_interaction))
	RegisterSignal(human, COMSIG_ATOM_REQUESTING_CONTEXT_FROM_ITEM, PROC_REF(on_owner_context))
	RegisterSignal(human, COMSIG_CARBON_DEFIB_BRAIN_CHECK, PROC_REF(on_defib_brain_check))
	RegisterSignal(human, COMSIG_CARBON_REGENERATE_LIMBS, PROC_REF(on_regenerate_limbs))

	toggle_head_action = new(src)
	toggle_head_action.Grant(human)
	tug_head_action = new(src)
	tug_head_action.Grant(human)
	switch_focus_action = new(src)
	switch_focus_action.Grant(human)

/datum/component/dullahan_tether/UnregisterFromParent()
	var/mob/living/carbon/human/human = parent
	if(is_detached() && !QDELETED(human))
		force_reattach_head(silent = TRUE)
	else
		var/obj/item/bodypart/head/orphaned_head = detached_head
		spill_stored_head_gear(get_turf(orphaned_head) || get_turf(human))
		spill_neck_stash(get_turf(human))
		cleanup_detached_refs()
		if(!QDELETED(orphaned_head) && QDELETED(human))
			qdel(orphaned_head)
	if(!QDELETED(human))
		human.remove_traits(list(
			TRAIT_EASYDISMEMBER,
			TRAIT_LIMBATTACHMENT,
			TRAIT_MODULAR_LIMBS,
		), REF(src))
		UnregisterSignal(human, list(
			COMSIG_MOB_SAY,
			COMSIG_MOB_PRE_EMOTED,
			COMSIG_MOB_SLIPPED,
			COMSIG_MOVABLE_IMPACT,
			COMSIG_MOVABLE_MOVED,
			COMSIG_CLICK_ALT,
			COMSIG_ATOM_EXAMINE,
			COMSIG_MOB_LOGIN,
			COMSIG_MOB_RESET_PERSPECTIVE,
			COMSIG_MOB_UPDATE_SIGHT,
			COMSIG_MOVABLE_MOVED,
			COMSIG_LIVING_REVIVE,
			COMSIG_ATOM_ITEM_INTERACTION,
			COMSIG_ATOM_REQUESTING_CONTEXT_FROM_ITEM,
			COMSIG_CARBON_DEFIB_BRAIN_CHECK,
			COMSIG_CARBON_REGENERATE_LIMBS,
		))
		REMOVE_TRAIT(human, TRAIT_NOBREATH, REF(src))
		human.become_hearing_sensitive(REF(src))
		human.cure_blind(REF(src))
		human.reset_perspective(human)
	human.cure_blind(REF(src))
	QDEL_NULL(toggle_head_action)
	QDEL_NULL(tug_head_action)
	QDEL_NULL(switch_focus_action)

/datum/component/dullahan_tether/proc/normalize_detachable_zone(raw_zone)
	var/zone = check_zone(raw_zone)
	if(zone in list(BODY_ZONE_HEAD, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
		return zone
	return null

/datum/component/dullahan_tether/proc/get_zone_label(zone)
	switch(zone)
		if(BODY_ZONE_HEAD)
			return "head"
		if(BODY_ZONE_L_ARM)
			return "left arm"
		if(BODY_ZONE_R_ARM)
			return "right arm"
		if(BODY_ZONE_L_LEG)
			return "left leg"
		if(BODY_ZONE_R_LEG)
			return "right leg"
	return "limb"

/datum/component/dullahan_tether/proc/is_detached()
	return !QDELETED(detached_head) && isnull(detached_head.owner)

/datum/component/dullahan_tether/proc/has_coupled_collar(require_locked = FALSE)
	var/mob/living/carbon/human/human = parent
	var/obj/item/clothing/neck/dullahan_collar/collar = human.get_item_by_slot(ITEM_SLOT_NECK)
	if(!istype(collar))
		return FALSE
	if(require_locked && !collar.locked)
		return FALSE
	return TRUE

/datum/component/dullahan_tether/proc/set_head_organs_frozen(obj/item/bodypart/head/head, frozen)
	if(QDELETED(head))
		return
	for(var/obj/item/organ/organ in head)
		if(frozen)
			organ.organ_flags |= ORGAN_FROZEN
		else
			organ.organ_flags &= ~ORGAN_FROZEN

/datum/component/dullahan_tether/proc/cleanup_detached_refs()
	if(!QDELETED(detached_head))
		set_head_organs_frozen(detached_head, FALSE)
		UnregisterSignal(detached_head, list(
			COMSIG_QDELETING,
			COMSIG_ATOM_ITEM_INTERACTION,
			COMSIG_ATOM_ATTACK_HAND,
			COMSIG_ITEM_ATTACK_SELF,
			COMSIG_ITEM_INTERACTING_WITH_ATOM,
			COMSIG_CLICK_ALT,
			COMSIG_ATOM_EXAMINE,
			COMSIG_ATOM_REQUESTING_CONTEXT_FROM_ITEM,
			COMSIG_MOVABLE_IMPACT,
		))
	var/mob/living/carbon/human/human = parent
	var/datum/component/interactable/interact_comp = human?.GetComponent(/datum/component/interactable)
	if(interact_comp && interact_comp.body_relay == detached_head)
		interact_comp.body_relay = null
	QDEL_NULL(relay)
	detached_head = null

/datum/component/dullahan_tether/proc/spill_stored_head_gear(turf/drop_turf)
	if(!length(stored_head_gear))
		return
	for(var/slot_key in stored_head_gear)
		var/obj/item/gear = stored_head_gear[slot_key]
		if(!QDELETED(gear) && gear.loc == detached_head)
			if(drop_turf)
				gear.forceMove(drop_turf)
			else
				qdel(gear)
	stored_head_gear.Cut()

/datum/component/dullahan_tether/proc/apply_detached_head_gear_effects()
	var/mob/living/carbon/human/human = parent
	if(QDELETED(human) || QDELETED(detached_head))
		return
	detached_head.cut_overlay(detached_head_overlays)
	detached_head_overlays.Cut()
	for(var/slot_key in stored_head_gear)
		var/obj/item/gear = stored_head_gear[slot_key]
		if(QDELETED(gear))
			continue
		var/slot_id = text2num(slot_key)
		if(!HAS_TRAIT(gear, TRAIT_NO_WORN_ICON))
			var/default_icon
			switch(slot_id)
				if(ITEM_SLOT_EYES)
					default_icon = 'icons/mob/clothing/eyes.dmi'
				if(ITEM_SLOT_EARS_LEFT, ITEM_SLOT_EARS_RIGHT)
					default_icon = 'icons/mob/clothing/ears.dmi'
				if(ITEM_SLOT_MASK)
					default_icon = 'icons/mob/clothing/mask.dmi'
				if(ITEM_SLOT_HEAD)
					default_icon = 'icons/mob/clothing/head/default.dmi'
			var/mutable_appearance/worn_ov = gear.build_worn_icon(default_layer = FLOAT_LAYER, default_icon_file = default_icon, bodyshape = human.bodyshape)
			if(worn_ov)
				worn_ov.pixel_y -= 11
				detached_head_overlays += worn_ov
		if(istype(gear, /obj/item/clothing/glasses))
			var/obj/item/clothing/glasses/G = gear
			if(length(G.clothing_traits))
				human.add_traits(G.clothing_traits, REF(G))
		if(istype(gear, /obj/item/radio/headset))
			var/obj/item/radio/headset/H = gear
			H.set_listening(H.should_be_listening)
			RegisterSignal(H, COMSIG_MOVABLE_HEAR, PROC_REF(on_detached_headset_hear), override = TRUE)
	if(length(detached_head_overlays))
		detached_head.add_overlay(detached_head_overlays)
	human.update_sight()

/datum/component/dullahan_tether/proc/clear_detached_head_gear_effects()
	var/mob/living/carbon/human/human = parent
	if(!QDELETED(detached_head) && length(detached_head_overlays))
		detached_head.cut_overlay(detached_head_overlays)
	detached_head_overlays.Cut()
	for(var/slot_key in stored_head_gear)
		var/obj/item/gear = stored_head_gear[slot_key]
		if(QDELETED(gear))
			continue
		if(istype(gear, /obj/item/clothing/glasses) && !QDELETED(human))
			var/obj/item/clothing/glasses/G = gear
			if(length(G.clothing_traits))
				human.remove_traits(G.clothing_traits, REF(G))
		if(istype(gear, /obj/item/radio/headset))
			UnregisterSignal(gear, COMSIG_MOVABLE_HEAR)

/datum/component/dullahan_tether/proc/on_detached_headset_hear(datum/source, list/hearing_args)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/human = parent
	if(QDELETED(human) || !human.client)
		return
	var/atom/movable/speaker = hearing_args[HEARING_SPEAKER]
	var/raw_message = hearing_args[HEARING_RAW_MESSAGE]
	var/datum/language/language = hearing_args[HEARING_LANGUAGE]
	var/list/spans = hearing_args[HEARING_SPANS]
	if(raw_message)
		human.Hear(raw_message, speaker, language, raw_message, spans)

/datum/component/dullahan_tether/proc/restore_stored_head_gear()
	clear_detached_head_gear_effects()
	var/mob/living/carbon/human/human = parent
	var/turf/fallback_turf = human.drop_location()
	for(var/slot_key in stored_head_gear)
		var/obj/item/gear = stored_head_gear[slot_key]
		if(QDELETED(gear))
			continue
		var/slot_id = text2num(slot_key)
		gear.forceMove(human)
		if(!human.equip_to_slot_if_possible(gear, slot_id, disable_warning = TRUE, initial = TRUE))
			if(fallback_turf)
				gear.forceMove(fallback_turf)
	stored_head_gear.Cut()
	if(!QDELETED(stored_internal_tank) && human.wear_mask && (human.wear_mask.flags_cover & MASKINTERNALS) && stored_internal_tank.loc == human)
		human.open_internals(stored_internal_tank)
	stored_internal_tank = null
	human.update_sight()

/datum/component/dullahan_tether/proc/eject_targeted_limb(zone)
	var/mob/living/carbon/human/human = parent
	if(HAS_TRAIT(human, TRAIT_NODISMEMBER))
		human.balloon_alert(human, "cannot detach right now!")
		return FALSE
	if(human.handcuffed)
		human.balloon_alert(human, "hands are bound!")
		return FALSE
	var/obj/item/bodypart/to_remove = human.get_bodypart(zone)
	if(!to_remove)
		human.balloon_alert(human, "no [get_zone_label(zone)] attached!")
		return FALSE
	if(to_remove.bodypart_flags & BODYPART_UNREMOVABLE)
		human.balloon_alert(human, "[get_zone_label(zone)] is unremovable!")
		return FALSE

	var/label = get_zone_label(zone)
	to_remove.drop_limb(special = TRUE, dismembered = FALSE, move_to_floor = TRUE)
	if(!QDELETED(to_remove))
		human.put_in_hands(to_remove)
	playsound(human, 'sound/effects/cartoon_sfx/cartoon_pop.ogg', 65, TRUE)
	human.update_equipment_speed_mods()
	human.visible_message(
		span_notice("[human] pops [human.p_their()] [label] clean off!"),
		span_notice("You eject your [label]!"),
	)
	return TRUE

/datum/component/dullahan_tether/proc/try_reattach_limb_from_reach(mob/living/actor, zone)
	var/mob/living/carbon/human/human = parent
	if(QDELETED(human) || QDELETED(actor) || human.get_bodypart(zone))
		return FALSE
	if(!actor.Adjacent(human))
		actor.balloon_alert(actor, "get closer!")
		return FALSE
	var/obj/item/bodypart/found_limb
	for(var/obj/item/bodypart/candidate in actor.get_all_contents())
		if(normalize_detachable_zone(candidate.body_zone) == zone)
			found_limb = candidate
			break
	if(!found_limb)
		for(var/obj/item/bodypart/candidate in range(1, human))
			if(normalize_detachable_zone(candidate.body_zone) == zone)
				found_limb = candidate
				break
	if(!found_limb)
		actor.balloon_alert(actor, "no [get_zone_label(zone)] in reach!")
		return FALSE
	if(ismob(found_limb.loc))
		var/mob/holder = found_limb.loc
		holder.temporarilyRemoveItemFromInventory(found_limb, force = TRUE)
	else if(isitem(found_limb.loc))
		var/obj/item/container = found_limb.loc
		container.atom_storage?.remove_single(actor, found_limb, human, silent = TRUE)
	found_limb.forceMove(human)
	if(!found_limb.try_attach_limb(human, special = TRUE))
		found_limb.forceMove(human.drop_location())
		actor.balloon_alert(actor, "cannot attach there!")
		return FALSE
	playsound(human, 'sound/effects/cartoon_sfx/cartoon_pop.ogg', 65, TRUE)
	human.update_equipment_speed_mods()
	human.regenerate_icons()
	var/label = get_zone_label(zone)
	human.visible_message(
		span_notice("[actor == human ? "[human]" : "[actor]"] clicks [actor == human ? "[human.p_their()]" : "[human]'s"] [label] back into place!"),
		span_notice("[actor == human ? "You click" : "[actor] clicks"] your [label] back into place!"),
	)
	return TRUE

/datum/component/dullahan_tether/proc/on_defib_brain_check(datum/source)
	SIGNAL_HANDLER
	if(!is_detached())
		return NONE
	var/mob/living/carbon/human/human = parent
	return human.can_defib_brain(locate(/obj/item/organ/brain) in detached_head) || DEFIB_POSSIBLE

/datum/component/dullahan_tether/proc/on_regenerate_limbs(datum/source, list/excluded_zones)
	SIGNAL_HANDLER
	if(is_detached())
		excluded_zones |= BODY_ZONE_HEAD

/datum/component/dullahan_tether/proc/on_owner_context(atom/source, list/context, obj/item/held_item, mob/living/user)
	SIGNAL_HANDLER
	if(!istype(user))
		return NONE
	var/mob/living/carbon/human/human = parent
	var/zone = normalize_detachable_zone(user.zone_selected)
	if(!zone)
		return NONE
	var/label = get_zone_label(zone)
	if(zone == BODY_ZONE_HEAD)
		if(is_detached())
			LAZYSET(context, SCREENTIP_CONTEXT_ALT_LMB, "Reattach head")
			return CONTEXTUAL_SCREENTIP_SET
		if(!has_coupled_collar(require_locked = TRUE))
			LAZYSET(context, SCREENTIP_CONTEXT_ALT_LMB, "Detach head")
			return CONTEXTUAL_SCREENTIP_SET
		return NONE
	if(user == human)
		if(human.get_bodypart(zone))
			LAZYSET(context, SCREENTIP_CONTEXT_ALT_LMB, "Eject [label]")
		else
			LAZYSET(context, SCREENTIP_CONTEXT_ALT_LMB, "Reattach [label]")
		return CONTEXTUAL_SCREENTIP_SET
	return NONE

/datum/component/dullahan_tether/proc/on_head_context(atom/source, list/context, obj/item/held_item, mob/living/user)
	SIGNAL_HANDLER
	if(!istype(user) || !is_detached())
		return NONE
	LAZYSET(context, SCREENTIP_CONTEXT_ALT_LMB, "Reattach head")
	if(detached_head.loc == user)
		LAZYSET(context, SCREENTIP_CONTEXT_LMB, "Interact with head")
	return CONTEXTUAL_SCREENTIP_SET

/datum/component/dullahan_tether/proc/on_head_attack_self(atom/source, mob/living/user)
	SIGNAL_HANDLER
	if(!istype(user) || !is_detached() || user.combat_mode)
		return NONE
	INVOKE_ASYNC(detached_head, TYPE_PROC_REF(/obj/item/bodypart/head, open_detached_head_interaction_menu), user)
	return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/component/dullahan_tether/proc/try_run_lewd_interaction(interaction_name, mob/living/actor, mob/living/recipient)
	if(!interaction_name || !SSinteractions?.interactions)
		return FALSE
	var/datum/interaction/action = SSinteractions.interactions[interaction_name]
	if(!action?.allow_act(actor, recipient))
		return FALSE
	action.act(actor, recipient)
	recipient.do_jitter_animation()
	return TRUE

/datum/component/dullahan_tether/proc/perform_held_head_interaction(mob/living/user, mob/living/carbon/human/target)
	var/mob/living/carbon/human/human = parent
	if(QDELETED(user) || QDELETED(target) || QDELETED(human) || !is_detached())
		return FALSE
	var/zone = user.zone_selected
	if(target == human)
		switch(zone)
			if(BODY_ZONE_PRECISE_GROIN)
				if(try_run_lewd_interaction(/datum/interaction/lewd/oral_self::name, human, human))
					return TRUE
				if(try_run_lewd_interaction(/datum/interaction/lewd/oral_vagina_self::name, human, human))
					return TRUE
			if(BODY_ZONE_CHEST)
				if(try_run_lewd_interaction(/datum/interaction/lewd/self_nipsuck::name, human, human))
					return TRUE
	else
		switch(zone)
			if(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_MOUTH)
				if(try_run_lewd_interaction(/datum/interaction/lewd/kiss::name, target, human))
					return TRUE
			if(BODY_ZONE_PRECISE_GROIN)
				if(try_run_lewd_interaction(/datum/interaction/lewd/facefuck_penis::name, target, human))
					return TRUE
				if(try_run_lewd_interaction(/datum/interaction/lewd/oral_penis::name, human, target))
					return TRUE
				if(try_run_lewd_interaction(/datum/interaction/lewd/oral_vagina::name, human, target))
					return TRUE
				if(try_run_lewd_interaction(/datum/interaction/lewd/rimjob::name, human, target))
					return TRUE
			if(BODY_ZONE_CHEST)
				if(try_run_lewd_interaction(/datum/interaction/lewd/nipsuck::name, human, target))
					return TRUE
			if(BODY_ZONE_R_ARM, BODY_ZONE_L_ARM)
				if(try_run_lewd_interaction(/datum/interaction/lewd/hand_smother::name, target, human))
					return TRUE
			if(BODY_ZONE_R_LEG, BODY_ZONE_L_LEG)
				if(try_run_lewd_interaction(/datum/interaction/lewd/grindmouth::name, target, human))
					return TRUE
				if(try_run_lewd_interaction(/datum/interaction/lewd/lickfeet::name, human, target))
					return TRUE
	var/datum/component/interactable/menu = human.GetComponent(/datum/component/interactable)
	if(menu)
		interacting_via_head = TRUE
		menu.open_interaction_menu(human, target)
		return TRUE
	return FALSE

/datum/component/dullahan_tether/proc/on_head_interact_with_atom(atom/source, atom/interacting_with, mob/living/user, list/modifiers)
	SIGNAL_HANDLER
	if(!istype(user) || !is_detached() || user.combat_mode || !ishuman(interacting_with))
		return NONE
	var/mob/living/carbon/human/human = parent
	if(interacting_with == human && check_zone(user.zone_selected) == BODY_ZONE_HEAD)
		return NONE
	INVOKE_ASYNC(src, PROC_REF(perform_held_head_interaction), user, interacting_with)
	return ITEM_INTERACT_SUCCESS

/datum/component/dullahan_tether/proc/on_owner_examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/human = parent
	if(is_detached())
		examine_list += span_notice("[human.p_Their()] head is currently detached! Use [human.p_their()] head on [human.p_them()] or <b>Alt+Click</b> [human.p_them()] to reattach it.")
	else if(!has_coupled_collar(require_locked = TRUE))
		examine_list += span_notice("Faint seams circle [human.p_their()] neck and limb joints.")

/datum/component/dullahan_tether/proc/on_owner_login(datum/source)
	SIGNAL_HANDLER
	if(is_detached())
		sync_perspective()

/datum/component/dullahan_tether/proc/on_owner_revive(datum/source, full_heal_flags)
	SIGNAL_HANDLER
	if(is_detached())
		force_reattach_head(silent = TRUE)

/datum/component/dullahan_tether/proc/on_owner_reset_perspective(datum/source)
	SIGNAL_HANDLER
	if(syncing_perspective || !is_detached())
		return
	sync_perspective()

/datum/component/dullahan_tether/proc/can_body_see_via_head()
	var/mob/living/carbon/human/human = parent
	if(!is_detached() || QDELETED(human))
		return FALSE
	if(detached_head.loc == human)
		return TRUE
	var/turf/head_turf = get_turf(detached_head)
	var/turf/body_turf = get_turf(human)
	if(!head_turf || !body_turf || head_turf.z != body_turf.z)
		return FALSE
	return (head_turf in view(world.view, human))

/datum/component/dullahan_tether/proc/on_body_or_head_moved(atom/source, atom/old_loc, dir, forced)
	SIGNAL_HANDLER
	if(!is_detached() || !viewing_body || syncing_perspective)
		return
	var/mob/living/carbon/human/human = parent
	if(QDELETED(human))
		return
	if(can_body_see_via_head())
		human.cure_blind(REF(src))
	else
		human.become_blind(REF(src))
	human.update_sight()

/datum/component/dullahan_tether/proc/toggle_focus_mode()
	var/mob/living/carbon/human/human = parent
	if(QDELETED(human) || !is_detached())
		return FALSE
	viewing_body = !viewing_body
	sync_perspective()
	if(viewing_body)
		if(can_body_see_via_head())
			human.balloon_alert(human, "focus: headless body (head in view)")
		else
			human.balloon_alert(human, "focus: headless body (blind/mute)")
	else
		human.balloon_alert(human, "focus: detached head")
	return TRUE

/datum/component/dullahan_tether/proc/on_owner_update_sight(datum/source)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/human = parent
	if(!is_detached() || QDELETED(human) || human.stat == DEAD)
		return
	if(viewing_body && !can_body_see_via_head())
		human.set_sight(0)
		human.set_invis_see(SEE_INVISIBLE_LIVING)
		human.lighting_cutoff = 0
		human.lighting_color_cutoffs = list(0, 0, 0)
		human.overlay_fullscreen("blindness", /atom/movable/screen/fullscreen/blind)

/datum/component/dullahan_tether/proc/sync_perspective()
	var/mob/living/carbon/human/human = parent
	if(QDELETED(human) || syncing_perspective)
		return
	syncing_perspective = TRUE
	if(!is_detached())
		viewing_body = FALSE
		human.cure_blind(REF(src))
		human.reset_perspective(human)
	else if(viewing_body)
		if(can_body_see_via_head())
			human.cure_blind(REF(src))
		else
			human.become_blind(REF(src))
		human.reset_perspective(human)
	else
		human.cure_blind(REF(src))
		human.reset_perspective(detached_head)
	human.update_sight()
	human.update_damage_hud()
	syncing_perspective = FALSE

/datum/component/dullahan_tether/proc/spill_neck_stash(turf/drop_turf)
	if(QDELETED(neck_stash))
		neck_stash = null
		return
	if(drop_turf)
		neck_stash.forceMove(drop_turf)
	else
		qdel(neck_stash)
	neck_stash = null

/datum/component/dullahan_tether/proc/on_owner_pre_emote(datum/source, key, params, type_override, intentional, datum/emote/emote)
	SIGNAL_HANDLER
	if(!is_detached())
		return
	var/mob/living/carbon/human/human = parent
	var/static/list/body_only_emotes = list(
		"wave", "bow", "salute", "nod", "shake", "shrug", "clap", "snap", "point",
		"sit", "stand", "dance", "spin", "jump", "flip", "hug", "highfive",
		"twitch", "tremble", "shiver", "stretch", "collapse", "faint",
	)
	var/static/list/head_only_emotes = list(
		"smile", "grin", "frown", "scowl", "pout", "wink", "blink", "blush",
		"gasp", "scream", "laugh", "giggle", "chuckle", "sigh", "yawn",
		"cough", "sneeze", "cry", "whimper", "groan", "moan", "snore",
		"burp", "hiccup", "snarl", "growl", "hiss", "purr", "lick", "kiss",
	)
	if(viewing_body)
		if(key in head_only_emotes)
			human.balloon_alert(human, "switch focus to head first!")
			return COMPONENT_CANT_EMOTE
		return
	if(key in body_only_emotes)
		human.balloon_alert(human, "switch focus to body first!")
		return COMPONENT_CANT_EMOTE
	var/rendered = params ? params : "[key]s!"
	detached_head.visible_message(span_info("<b>[detached_head]</b> [rendered]"))
	return COMPONENT_CANT_EMOTE

/datum/component/dullahan_tether/proc/on_head_attack_hand(atom/source, mob/living/user, list/modifiers)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/human = parent
	if(!istype(user) || QDELETED(human) || !is_detached() || user.combat_mode)
		return NONE
	if(user == human)
		return NONE

	var/intent_name = resolve_intent_name(user)
	switch(intent_name)
		if("help")
			user.visible_message(
				span_notice("[user] gently pats [detached_head] on the top of the head."),
				span_notice("You gently pat [detached_head]."),
			)
			to_chat(human, span_notice("[user] gently pats your head!"))
			return COMPONENT_CANCEL_ATTACK_CHAIN
		if("disarm")
			detached_head.setDir(turn(detached_head.dir, 90))
			human.set_dizzy_if_lower(5 SECONDS)
			user.visible_message(
				span_warning("[user] spins [detached_head] around like a top!"),
				span_notice("You spin [detached_head] around!"),
			)
			to_chat(human, span_warning("[user] spins your head around, making you dizzy!"))
			return COMPONENT_CANCEL_ATTACK_CHAIN
		if("grab")
			if(human.allows_external_head_detachment(user))
				user.visible_message(
					span_notice("[user] gives [detached_head] a quick kiss on the forehead."),
					span_notice("You kiss [detached_head] on the forehead."),
				)
				to_chat(human, span_notice("[user] kisses your forehead!"))
				return COMPONENT_CANCEL_ATTACK_CHAIN
	return NONE

/datum/component/dullahan_tether/proc/on_owner_say(datum/source, list/speech_args)
	SIGNAL_HANDLER
	if(!is_detached() || in_relay_speech)
		return
	var/mob/living/carbon/human/human = parent
	var/raw_msg = speech_args[SPEECH_MESSAGE]
	if(!raw_msg)
		return

	if(viewing_body)
		human.balloon_alert(human, "headless body cannot speak!")
		speech_args[SPEECH_MESSAGE] = ""
		return

	var/list/message_mods = speech_args[SPEECH_MODS]
	if(message_mods?[MODE_HEADSET] || message_mods?[RADIO_EXTENSION] || speech_args[SPEECH_SAYMODE])
		if(human.radio(raw_msg, message_mods, speech_args[SPEECH_SPANS], speech_args[SPEECH_LANGUAGE]))
			speech_args[SPEECH_MESSAGE] = ""
			return
		to_chat(human, span_warning("You have no active radio headset on your head!"))
		speech_args[SPEECH_MESSAGE] = ""
		return

	if(message_mods?[WHISPER_MODE])
		speech_args[SPEECH_SPANS] |= SPAN_ITALICS

	in_relay_speech = TRUE
	detached_head.say(
		raw_msg,
		spans = speech_args[SPEECH_SPANS],
		sanitize = FALSE,
		language = speech_args[SPEECH_LANGUAGE],
		message_range = speech_args[SPEECH_RANGE],
		message_mods = message_mods,
	)
	in_relay_speech = FALSE
	speech_args[SPEECH_MESSAGE] = ""

/datum/component/dullahan_tether/proc/on_head_item_interaction(atom/source, mob/living/user, obj/item/tool, list/modifiers)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/human = parent
	if(QDELETED(human) || human.stat == DEAD)
		return NONE

	if(istype(tool, /obj/item/surgical_drapes) || tool.tool_behaviour == TOOL_SCALPEL || tool.tool_behaviour == TOOL_SAW || tool.tool_behaviour == TOOL_HEMOSTAT || tool.tool_behaviour == TOOL_RETRACTOR || tool.tool_behaviour == TOOL_CAUTERY || tool.get_sharpness())
		user.balloon_alert(user, "reattach head to body first!")
		to_chat(user, span_warning("You can't perform surgery or butcher [detached_head] while it is still tethered to [human]—reattach it to [human.p_their()] body first!"))
		return ITEM_INTERACT_BLOCKING

	if(user.combat_mode)
		return NONE

	if(istype(tool, /obj/item/reagent_containers/applicator/pill) && tool.reagents?.total_volume > 0 && human.reagents)
		tool.reagents.trans_to(human, tool.reagents.total_volume, transfered_by = user, methods = INGEST)
		user.visible_message(
			span_notice("[user] feeds [tool] to [detached_head]!"),
			span_notice("You feed [tool] to [detached_head]."),
		)
		qdel(tool)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/food) && tool.reagents?.total_volume > 0 && human.reagents)
		var/obj/item/food/food_item = tool
		var/bite_amount = food_item.bite_consumption ? min(food_item.bite_consumption, food_item.reagents.total_volume) : food_item.reagents.total_volume
		food_item.reagents.trans_to(human, bite_amount, transfered_by = user, methods = INGEST)
		playsound(detached_head, 'sound/items/eatfood.ogg', 40, TRUE)
		user.visible_message(
			span_notice("[user] feeds a bite of [food_item] to [detached_head]!"),
			span_notice("You feed a bite of [food_item] to [detached_head]."),
		)
		if(food_item.reagents.total_volume <= 0)
			if(food_item.trash_type)
				var/obj/item/trash = new food_item.trash_type(get_turf(detached_head))
				user.put_in_hands(trash)
			qdel(food_item)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/reagent_containers/cup) && tool.is_open_container() && tool.reagents?.total_volume > 0 && human.reagents)
		var/obj/item/reagent_containers/cup/cup = tool
		var/sip_amount = min(cup.amount_per_transfer_from_this, cup.reagents.total_volume)
		cup.reagents.trans_to(human, sip_amount, transfered_by = user, methods = INGEST)
		playsound(detached_head, 'sound/items/drink.ogg', 40, TRUE)
		user.visible_message(
			span_notice("[user] gives [detached_head] a drink from [cup]!"),
			span_notice("You give [detached_head] a drink from [cup]."),
		)
		return ITEM_INTERACT_SUCCESS

	return NONE

/datum/component/dullahan_tether/proc/on_owner_item_interaction(atom/source, mob/living/user, obj/item/tool, list/modifiers)
	SIGNAL_HANDLER
	if(tool == detached_head && is_detached())
		if(check_zone(user.zone_selected) == BODY_ZONE_HEAD)
			INVOKE_ASYNC(src, PROC_REF(try_reattach_head), user)
			return ITEM_INTERACT_SUCCESS
		return NONE

	if(!is_detached() || user.combat_mode || check_zone(user.zone_selected) != BODY_ZONE_HEAD)
		return NONE

	var/mob/living/carbon/human/human = parent
	var/self_acting = (user == human)

	if(istype(tool, /obj/item/reagent_containers/applicator/pill) && tool.reagents?.total_volume > 0 && human.reagents)
		tool.reagents.trans_to(human, tool.reagents.total_volume, transfered_by = user, methods = INGEST)
		user.visible_message(
			span_notice("[user] drops [tool] straight down [self_acting ? "[human.p_their()]" : "[human]'s"] open throat hole!"),
			span_notice("You drop [tool] straight down [self_acting ? "your" : "[human]'s"] open throat hole."),
		)
		qdel(tool)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/food) && tool.reagents?.total_volume > 0 && human.reagents)
		var/obj/item/food/food_item = tool
		var/bite_amount = food_item.bite_consumption ? min(food_item.bite_consumption, food_item.reagents.total_volume) : food_item.reagents.total_volume
		food_item.reagents.trans_to(human, bite_amount, transfered_by = user, methods = INGEST)
		playsound(human, 'sound/items/eatfood.ogg', 40, TRUE)
		user.visible_message(
			span_notice("[user] tucks a bite of [food_item] down [self_acting ? "[human.p_their()]" : "[human]'s"] open throat hole!"),
			span_notice("You tuck a bite of [food_item] down [self_acting ? "your" : "[human]'s"] open throat hole."),
		)
		if(food_item.reagents.total_volume <= 0)
			if(food_item.trash_type)
				var/obj/item/trash = new food_item.trash_type(get_turf(human))
				user.put_in_hands(trash)
			qdel(food_item)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/reagent_containers/cup) && tool.is_open_container() && tool.reagents?.total_volume > 0 && human.reagents)
		var/obj/item/reagent_containers/cup/cup = tool
		var/sip_amount = min(cup.amount_per_transfer_from_this, cup.reagents.total_volume)
		cup.reagents.trans_to(human, sip_amount, transfered_by = user, methods = INGEST)
		playsound(human, 'sound/items/drink.ogg', 40, TRUE)
		user.visible_message(
			span_notice("[user] pours a sip from [cup] down [self_acting ? "[human.p_their()]" : "[human]'s"] open throat hole!"),
			span_notice("You pour a sip from [cup] down [self_acting ? "your" : "[human]'s"] open throat hole."),
		)
		return ITEM_INTERACT_SUCCESS

	if(self_acting && !(tool.item_flags & (ABSTRACT | DROPDEL | HAND_ITEM)))
		if(!QDELETED(neck_stash))
			user.balloon_alert(user, "neck hollow already full!")
			return ITEM_INTERACT_BLOCKING
		if(tool.w_class > WEIGHT_CLASS_TINY)
			user.balloon_alert(user, "too big for neck hollow!")
			return ITEM_INTERACT_BLOCKING
		if(user.transferItemToLoc(tool, human))
			neck_stash = tool
			user.balloon_alert(user, "tucked [tool.name] in neck")
			return ITEM_INTERACT_SUCCESS
	return NONE

/datum/component/dullahan_tether/proc/on_head_alt_click(atom/source, mob/living/user)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/human = parent
	if(QDELETED(human) || !is_detached())
		return NONE
	if(!user.Adjacent(detached_head) || !user.Adjacent(human))
		return NONE
	INVOKE_ASYNC(src, PROC_REF(try_reattach_head), user)
	return CLICK_ACTION_SUCCESS

/datum/component/dullahan_tether/proc/on_head_examine(atom/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/human = parent
	if(!QDELETED(human) && is_detached())
		examine_list += span_notice("It still seems warmly tethered to [human]. Use it on [human.p_their()] headless body to reattach it.")

/datum/component/dullahan_tether/proc/on_head_deleted(datum/source)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/human = parent
	var/turf/fallback_turf = get_turf(detached_head) || get_turf(human)
	spill_stored_head_gear(fallback_turf)
	cleanup_detached_refs()
	if(QDELETED(human))
		return
	REMOVE_TRAIT(human, TRAIT_NOBREATH, REF(src))
	human.become_hearing_sensitive(REF(src))
	human.cure_blind(TRAIT_GENERIC)
	human.reset_perspective(human)
	human.regenerate_limb(BODY_ZONE_HEAD)
	human.dna?.species?.regenerate_organs(human, human.dna.species, replace_current = FALSE)
	human.hud_used?.update_locked_slots()
	human.apply_damage(40, BRUTE, BODY_ZONE_HEAD)
	human.update_visible_name()
	human.update_body(is_creating = TRUE)
	human.regenerate_icons()
	to_chat(human, span_userdanger("Your detached head was destroyed, snapping a painful replacement back onto your shoulders!"))

/datum/component/dullahan_tether/proc/tug_head_toward_body()
	var/mob/living/carbon/human/human = parent
	if(!is_detached() || !isturf(detached_head.loc) || !isturf(human.loc))
		human.balloon_alert(human, "head isn't loose on the floor!")
		return FALSE
	var/dist = get_dist(detached_head, human)
	if(dist <= 1)
		human.balloon_alert(human, "already within reach!")
		return FALSE
	if(dist > 7 || detached_head.z != human.z)
		human.balloon_alert(human, "head is too far to tug!")
		return FALSE
	var/step_dir = get_dir(detached_head, human)
	var/turf/next_turf = get_step(detached_head, step_dir)
	if(!next_turf || isclosedturf(next_turf))
		human.balloon_alert(human, "path is blocked!")
		return FALSE
	detached_head.Move(next_turf, step_dir)
	playsound(detached_head, 'sound/effects/cartoon_sfx/cartoon_pop.ogg', 35, TRUE)
	human.balloon_alert(human, "tugged head closer")
	return TRUE

/datum/component/dullahan_tether/proc/on_head_impact(datum/source, atom/hit_atom, datum/thrownthing/throwingdatum)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/human = parent
	if(QDELETED(human) || !is_detached())
		return
	human.set_dizzy_if_lower(4 SECONDS)
	to_chat(human, span_warning("Your head bonks against [hit_atom]!"))

/datum/component/dullahan_tether/proc/on_owner_alt_click(datum/source, mob/living/user)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/human = parent
	if(!istype(user) || !user.Adjacent(human) || user.incapacitated)
		return NONE
	var/zone = normalize_detachable_zone(user.zone_selected)
	if(zone == BODY_ZONE_HEAD || (!zone && is_detached()))
		if(is_detached())
			INVOKE_ASYNC(src, PROC_REF(try_reattach_head), user)
		else
			INVOKE_ASYNC(src, PROC_REF(try_detach_head), user)
		return CLICK_ACTION_SUCCESS
	if(user == human && zone)
		if(human.get_bodypart(zone))
			eject_targeted_limb(zone)
		else
			try_reattach_limb_from_reach(human, zone)
		return CLICK_ACTION_SUCCESS
	return NONE

/datum/component/dullahan_tether/proc/on_owner_slipped(datum/source, knockdown_amount, slipped_on, lube_flags, paralyze, daze, force_drop)
	SIGNAL_HANDLER
	if(is_detached() || has_coupled_collar(require_locked = FALSE))
		return
	pop_head_from_impact("slipping")

/datum/component/dullahan_tether/proc/on_owner_impact(datum/source, atom/hit_atom, datum/thrownthing/throwingdatum)
	SIGNAL_HANDLER
	if(is_detached() || has_coupled_collar(require_locked = FALSE))
		return
	pop_head_from_impact("impact")

/datum/component/dullahan_tether/proc/pop_head_from_impact(cause_text)
	var/mob/living/carbon/human/human = parent
	var/obj/item/bodypart/head/head = human.get_bodypart(BODY_ZONE_HEAD)
	if(!head)
		return
	if(!detach_head_now(put_in_actor_hands = null, silent = TRUE))
		return
	playsound(human, 'sound/effects/cartoon_sfx/cartoon_pop.ogg', 65, TRUE)
	human.visible_message(
		span_warning("[human]'s head pops right off [human.p_their()] shoulders on [cause_text] and tumbles onto the floor!"),
		span_userdanger("Your uncollared head pops right off your shoulders on [cause_text]!"),
	)
	var/turf/scatter_turf = get_step(get_turf(human), pick(GLOB.alldirs))
	if(scatter_turf && !isclosedturf(scatter_turf))
		detached_head.throw_at(scatter_turf, range = 2, speed = 2)

/datum/component/dullahan_tether/proc/try_detach_head(mob/living/actor)
	var/mob/living/carbon/human/human = parent
	if(QDELETED(human) || QDELETED(actor) || is_detached())
		return FALSE
	if(!actor.Adjacent(human) || actor.incapacitated)
		return FALSE

	var/obj/item/bodypart/head/head = human.get_bodypart(BODY_ZONE_HEAD)
	if(!head)
		actor.balloon_alert(actor, "no head attached!")
		return FALSE

	if(actor != human)
		if(!human.allows_external_head_detachment(actor))
			to_chat(actor, span_warning("[human]'s character preferences do not allow others to detach [human.p_their()] head."))
			return FALSE
		if(has_coupled_collar(require_locked = TRUE))
			actor.balloon_alert(actor, "collar is locked!")
			to_chat(actor, span_warning("[human]'s coupling collar is locked tight around [human.p_their()] neck!"))
			return FALSE

	if(actor == human && human.handcuffed)
		actor.balloon_alert(actor, "hands are bound!")
		return FALSE

	var/delay = (actor == human) ? DULLAHAN_DETACH_TIME : DULLAHAN_STEAL_TIME
	if(actor == human)
		human.visible_message(
			span_notice("[human] reaches up and twists [human.p_their()] own head loose..."),
			span_notice("You twist your head loose..."),
		)
	else
		human.visible_message(
			span_warning("[actor] grabs hold of [human]'s head and begins lifting it off [human.p_their()] shoulders!"),
			span_userdanger("[actor] grabs hold of your head and tries to lift it off your shoulders!"),
		)

	if(!do_after(actor, delay, target = human))
		return FALSE

	if(QDELETED(human) || QDELETED(actor) || is_detached() || !actor.Adjacent(human))
		return FALSE
	if(actor != human && has_coupled_collar(require_locked = TRUE))
		actor.balloon_alert(actor, "collar is locked!")
		return FALSE

	return detach_head_now(put_in_actor_hands = actor, silent = FALSE)

/datum/component/dullahan_tether/proc/detach_head_now(mob/living/put_in_actor_hands, silent = FALSE)
	var/mob/living/carbon/human/human = parent
	if(is_detached())
		return FALSE
	var/obj/item/bodypart/head/head = human.get_bodypart(BODY_ZONE_HEAD)
	if(!head)
		return FALSE

	stored_head_gear.Cut()
	stored_internal_tank = human.internal
	for(var/slot_id in list(ITEM_SLOT_EYES, ITEM_SLOT_EARS_LEFT, ITEM_SLOT_EARS_RIGHT, ITEM_SLOT_MASK, ITEM_SLOT_HEAD))
		var/obj/item/gear = human.get_item_by_slot(slot_id)
		if(gear && human.temporarilyRemoveItemFromInventory(gear, force = TRUE))
			stored_head_gear["[slot_id]"] = gear

	head.drop_limb(special = TRUE, dismembered = FALSE, move_to_floor = TRUE)
	if(QDELETED(head))
		for(var/slot_key in stored_head_gear)
			var/obj/item/gear = stored_head_gear[slot_key]
			gear?.forceMove(human.drop_location())
		stored_head_gear.Cut()
		return FALSE

	for(var/slot_key in stored_head_gear)
		var/obj/item/gear = stored_head_gear[slot_key]
		gear?.forceMove(head)

	detached_head = head
	set_head_organs_frozen(detached_head, TRUE)
	detached_head.real_name = human.real_name
	detached_head.name = "[human.real_name]'s head"
	detached_head.voice = human.voice
	detached_head.pitch = human.pitch
	detached_head.copy_appearance_from(human, overwrite_eyes = TRUE)
	detached_head.update_icon_dropped()

	relay = new /obj/item/dullahan_relay/tether(detached_head, human, src)
	relay.name = human.real_name

	RegisterSignal(detached_head, COMSIG_QDELETING, PROC_REF(on_head_deleted))
	RegisterSignal(detached_head, COMSIG_ATOM_ITEM_INTERACTION, PROC_REF(on_head_item_interaction))
	RegisterSignal(detached_head, COMSIG_CLICK_ALT, PROC_REF(on_head_alt_click))
	RegisterSignal(detached_head, COMSIG_ATOM_EXAMINE, PROC_REF(on_head_examine))
	RegisterSignal(detached_head, COMSIG_ATOM_REQUESTING_CONTEXT_FROM_ITEM, PROC_REF(on_head_context))
	RegisterSignal(detached_head, COMSIG_MOVABLE_IMPACT, PROC_REF(on_head_impact))
	RegisterSignal(detached_head, COMSIG_MOVABLE_MOVED, PROC_REF(on_body_or_head_moved))
	RegisterSignal(detached_head, COMSIG_ATOM_ATTACK_HAND, PROC_REF(on_head_attack_hand))
	RegisterSignal(detached_head, COMSIG_ITEM_ATTACK_SELF, PROC_REF(on_head_attack_self))
	RegisterSignal(detached_head, COMSIG_ITEM_INTERACTING_WITH_ATOM, PROC_REF(on_head_interact_with_atom))

	var/datum/component/interactable/interact_comp = human.GetComponent(/datum/component/interactable)
	if(interact_comp && !interact_comp.body_relay)
		interact_comp.body_relay = detached_head
	apply_detached_head_gear_effects()
	ADD_TRAIT(human, TRAIT_NOBREATH, REF(src))
	human.lose_hearing_sensitivity(REF(src))
	human.update_visible_name()
	sync_perspective()

	if(!QDELETED(neck_stash))
		var/obj/item/revealed = neck_stash
		neck_stash = null
		if(put_in_actor_hands == human && human.put_in_hands(revealed))
			to_chat(human, span_notice("You retrieve [revealed] from your neck hollow."))
		else
			revealed.forceMove(human.drop_location())

	if(istype(put_in_actor_hands))
		put_in_actor_hands.put_in_hands(detached_head)

	if(!silent)
		playsound(human, 'sound/effects/cartoon_sfx/cartoon_pop.ogg', 65, TRUE)
		if(put_in_actor_hands == human)
			human.visible_message(
				span_notice("[human] pops [human.p_their()] own head clean off [human.p_their()] shoulders!"),
				span_notice("You pop your head off your shoulders!"),
			)
		else if(istype(put_in_actor_hands))
			human.visible_message(
				span_warning("[put_in_actor_hands] lifts [human]'s head right off [human.p_their()] shoulders!"),
				span_userdanger("[put_in_actor_hands] lifts your head off your shoulders!"),
			)

	return TRUE

/datum/component/dullahan_tether/proc/try_reattach_head(mob/living/actor)
	var/mob/living/carbon/human/human = parent
	if(QDELETED(human) || QDELETED(actor) || !is_detached())
		return FALSE
	if(!actor.Adjacent(human))
		actor.balloon_alert(actor, "get closer to body!")
		return FALSE
	if(actor != human && !human.allows_external_head_detachment(actor))
		to_chat(actor, span_warning("[human]'s preferences prevent others from modifying [human.p_their()] head."))
		return FALSE

	var/head_accessible = (detached_head in actor.get_all_contents()) || actor.Adjacent(detached_head) || human.Adjacent(detached_head)
	if(!head_accessible)
		actor.balloon_alert(actor, "head not in reach!")
		return FALSE

	if(actor == human)
		human.visible_message(
			span_notice("[human] lines [human.p_their()] head back up over [human.p_their()] neck..."),
			span_notice("You line your head back up over your neck..."),
		)
	else
		human.visible_message(
			span_notice("[actor] begins setting [human]'s head back onto [human.p_their()] shoulders..."),
			span_notice("[actor] begins setting your head back onto your shoulders..."),
		)

	if(!do_after(actor, DULLAHAN_REATTACH_TIME, target = human))
		return FALSE

	if(QDELETED(human) || !is_detached())
		return FALSE

	return force_reattach_head(silent = FALSE, actor = actor)

/datum/component/dullahan_tether/proc/force_reattach_head(silent = FALSE, mob/living/actor = null)
	var/mob/living/carbon/human/human = parent
	if(QDELETED(human) || !is_detached())
		return FALSE

	var/obj/item/bodypart/head/head = detached_head
	cleanup_detached_refs()

	if(ismob(head.loc))
		var/mob/holder = head.loc
		holder.temporarilyRemoveItemFromInventory(head, force = TRUE)
	else if(isitem(head.loc))
		var/obj/item/container = head.loc
		container.atom_storage?.remove_single(actor || human, head, human, silent = TRUE)

	head.forceMove(human)
	if(!head.try_attach_limb(human, special = TRUE))
		spill_stored_head_gear(human.drop_location())
		head.forceMove(human.drop_location())
		return FALSE

	viewing_body = FALSE
	restore_stored_head_gear()
	human.hud_used?.update_locked_slots()
	REMOVE_TRAIT(human, TRAIT_NOBREATH, REF(src))
	human.cure_blind(REF(src))
	human.become_hearing_sensitive(REF(src))
	human.reset_perspective(human)
	human.update_sight()
	human.update_visible_name()
	human.regenerate_icons()

	if(!silent)
		playsound(human, 'sound/effects/cartoon_sfx/cartoon_pop.ogg', 65, TRUE)
		if(actor && actor != human)
			human.visible_message(
				span_notice("[actor] clicks [human]'s head back onto [human.p_their()] shoulders!"),
				span_notice("[actor] clicks your head back onto your shoulders!"),
			)
		else
			human.visible_message(
				span_notice("[human] clicks [human.p_their()] head back onto [human.p_their()] shoulders!"),
				span_notice("You click your head back onto your shoulders!"),
			)

	return TRUE

/mob/living/carbon/human/updatehealth()
	. = ..()
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return
	var/datum/component/dullahan_tether/tether = GetComponent(/datum/component/dullahan_tether)
	if(!tether?.is_detached())
		return
	var/obj/item/bodypart/head/head = tether.detached_head
	var/head_damage = (head.brute_dam + head.burn_dam) * head.body_damage_coeff
	if(head_damage > 0)
		set_health(round(health - head_damage, DAMAGE_PRECISION))
		update_stat()
		update_stamina()

/datum/hud/human/update_locked_slots()
	. = ..()
	var/mob/living/carbon/human/human_mob = mymob
	if(!istype(human_mob) || !human_mob.GetComponent(/datum/component/dullahan_tether))
		return
	for(var/slot_key in screen_objects)
		var/atom/movable/screen/inventory/inv = screen_objects[slot_key]
		if(!istype(inv))
			continue
		if(inv.slot_id == ITEM_SLOT_WRISTS || inv.slot_id == ITEM_SLOT_BRA)
			inv.alpha = initial(inv.alpha)

/datum/action/innate/regenerate_limbs/IsAvailable(feedback = FALSE)
	var/mob/living/carbon/human/human_owner = owner
	if(istype(human_owner))
		var/datum/component/dullahan_tether/tether = human_owner.GetComponent(/datum/component/dullahan_tether)
		if(tether?.is_detached())
			if(feedback)
				human_owner.balloon_alert(human_owner, "reattach your head first!")
			return FALSE
	return ..()

/datum/action/innate/regenerate_limbs/Activate()
	var/mob/living/carbon/human/human_owner = owner
	if(istype(human_owner))
		var/datum/component/dullahan_tether/tether = human_owner.GetComponent(/datum/component/dullahan_tether)
		if(tether?.is_detached())
			human_owner.balloon_alert(human_owner, "reattach your head first!")
			return FALSE
	return ..()

/mob/living/carbon/human/update_sight()
	. = ..()
	if(!client)
		return
	var/datum/component/dullahan_tether/tether = GetComponent(/datum/component/dullahan_tether)
	if(!tether?.is_detached())
		return
	if(tether.viewing_body && !tether.can_body_see_via_head())
		set_sight(0)
		set_invis_see(SEE_INVISIBLE_LIVING)
		lighting_cutoff = 0
		lighting_color_cutoffs = list(0, 0, 0)
		return
	var/obj/item/clothing/glasses/G = tether.stored_head_gear["[ITEM_SLOT_EYES]"]
	if(!istype(G))
		return
	var/new_sight = sight | G.vision_flags
	if(G.invis_override)
		set_invis_see(G.invis_override)
	else if(G.invis_view)
		set_invis_see(min(see_invisible, G.invis_view))
	if(!isnull(G.lighting_cutoff))
		lighting_cutoff = max(lighting_cutoff, G.lighting_cutoff)
	if(!isnull(G.color_cutoffs))
		lighting_color_cutoffs = blend_cutoff_colors(lighting_color_cutoffs, G.color_cutoffs)
	set_sight(new_sight)

/mob/living/carbon/human/radio(message, list/message_mods = list(), list/spans, language)
	. = ..()
	if(.)
		return
	var/datum/component/dullahan_tether/tether = GetComponent(/datum/component/dullahan_tether)
	if(!tether?.is_detached())
		return FALSE
	var/obj/item/radio/headset/left_ear = tether.stored_head_gear["[ITEM_SLOT_EARS_LEFT]"]
	var/obj/item/radio/headset/right_ear = tether.stored_head_gear["[ITEM_SLOT_EARS_RIGHT]"]
	if(message_mods[MODE_HEADSET])
		if(istype(left_ear) && left_ear.talk_into(src, message, , spans, language, message_mods))
			return ITALICS | REDUCE_RANGE
		if(istype(right_ear) && right_ear.talk_into(src, message, , spans, language, message_mods))
			return ITALICS | REDUCE_RANGE
	else if(message_mods[RADIO_EXTENSION] == MODE_DEPARTMENT || GLOB.default_radio_channels[message_mods[RADIO_EXTENSION]])
		if(istype(left_ear) && left_ear.talk_into(src, message, message_mods[RADIO_EXTENSION], spans, language, message_mods))
			return ITALICS | REDUCE_RANGE
		if(istype(right_ear) && right_ear.talk_into(src, message, message_mods[RADIO_EXTENSION], spans, language, message_mods))
			return ITALICS | REDUCE_RANGE
	return FALSE

#undef DULLAHAN_DETACH_TIME
#undef DULLAHAN_STEAL_TIME
#undef DULLAHAN_REATTACH_TIME
