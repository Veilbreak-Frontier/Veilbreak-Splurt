// Bridges detached Dullahan heads (both on the ground and held in hand) into the Mob
// Interaction menu, mouth requirement checks, and in-round consent toggle synchronization.

/obj/item/bodypart/head/verb/interact_with_detached_head()
	set name = "Interact With"
	set category = "IC"
	set src in view()

	if(!isliving(usr))
		return
	open_detached_head_interaction_menu(usr)

/obj/item/bodypart/head/proc/open_detached_head_interaction_menu(mob/living/actor)
	var/obj/item/dullahan_relay/tether/relay = locate() in src
	var/mob/living/carbon/human/head_owner = relay?.owner
	if(!istype(head_owner))
		to_chat(actor, span_warning("This head isn't tethered to anyone."))
		return FALSE
	if(actor == head_owner)
		var/list/nearby_partners = list()
		for(var/mob/living/carbon/human/candidate in view(1, src))
			if(candidate != head_owner && candidate.GetComponent(/datum/component/interactable))
				nearby_partners += candidate
		if(!length(nearby_partners))
			actor.balloon_alert(actor, "no partner in reach of head!")
			return FALSE
		var/mob/living/carbon/human/chosen = length(nearby_partners) == 1 ? nearby_partners[1] : tgui_input_list(actor, "Interact with whom using your head?", "Detached Head Interaction", nearby_partners)
		if(!istype(chosen))
			return FALSE
		var/datum/component/interactable/partner_menu = chosen.GetComponent(/datum/component/interactable)
		partner_menu?.open_interaction_menu(chosen, head_owner)
		return TRUE

	var/datum/component/interactable/menu = head_owner.GetComponent(/datum/component/interactable)
	if(!menu)
		to_chat(actor, span_warning("[head_owner] cannot be interacted with right now."))
		return FALSE
	menu.open_interaction_menu(head_owner, actor)
	return TRUE

/datum/component/interactable/can_interact(mob/living/target, datum/interaction/interaction)
	. = ..()
	if(.)
		return TRUE
	if(!body_relay || !istype(target) || !istype(interaction))
		return FALSE
	// BYOND Adjacent() returns FALSE when body_relay is held inside target's hands/inventory
	if(body_relay.loc == target || target.loc == body_relay)
		var/obj/item/bodypart/head/saved_relay = body_relay
		body_relay = null
		var/orig_dist = interaction.distance_allowed
		interaction.distance_allowed = TRUE
		. = ..()
		interaction.distance_allowed = orig_dist
		body_relay = saved_relay

/datum/component/interactable/get_interaction_attributes(mob/living/target)
	. = ..()
	var/mob/living/carbon/human/human_target = target
	if(!istype(human_target) || human_target.get_bodypart(BODY_ZONE_HEAD))
		return
	var/datum/component/dullahan_tether/tether = human_target.GetComponent(/datum/component/dullahan_tether)
	if(tether?.is_detached())
		. += "have a mouth (detached head)"

/datum/interaction/allow_act(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/datum/component/dullahan_tether/user_tether = ishuman(user) ? user.GetComponent(/datum/component/dullahan_tether) : null
	var/datum/component/dullahan_tether/target_tether = ishuman(target) ? target.GetComponent(/datum/component/dullahan_tether) : null
	var/user_head_detached = user_tether?.is_detached()
	var/target_head_detached = target_tether?.is_detached()

	if(!user_head_detached && !target_head_detached)
		return ..()

	var/list/original_requires = interaction_requires
	var/list/filtered_requires = original_requires.Copy()

	if(INTERACTION_REQUIRE_SELF_MOUTH in filtered_requires)
		if(user_head_detached)
			var/obj/item/bodypart/head/u_head = user_tether.detached_head
			var/head_accessible = isturf(u_head.loc) || ismob(u_head.loc)
			var/in_reach = head_accessible && (u_head.Adjacent(target) || (u_head.loc == user && user.Adjacent(target)) || (u_head.loc == target))
			if(!in_reach)
				return FALSE
			filtered_requires -= INTERACTION_REQUIRE_SELF_MOUTH

	if(INTERACTION_REQUIRE_TARGET_MOUTH in filtered_requires)
		if(target_head_detached)
			var/obj/item/bodypart/head/t_head = target_tether.detached_head
			var/head_accessible = isturf(t_head.loc) || ismob(t_head.loc)
			var/in_reach = head_accessible && (t_head.loc == user || user.Adjacent(t_head))
			if(!in_reach)
				return FALSE
			filtered_requires -= INTERACTION_REQUIRE_TARGET_MOUTH

	interaction_requires = filtered_requires
	. = ..()
	interaction_requires = original_requires

/datum/component/interactable/Initialize(...)
	. = ..()
	if(.)
		return
	LAZYSET(preference_paths, "allow_head_detachment", /datum/preference/toggle/allow_head_detachment)
