// Bridges detached Dullahan heads into the interaction menu, mouth requirement checks,
// consent-gated external limb alteration, and in-round consent toggle synchronization.

/obj/item/bodypart/head/verb/interact_with_detached_head()
	set name = "Interact With"
	set category = "IC"
	set src in view()

	if(!isliving(usr))
		return
	var/obj/item/dullahan_relay/tether/relay = locate() in src
	var/mob/living/carbon/human/head_owner = relay?.owner
	if(!istype(head_owner))
		to_chat(usr, span_warning("This head isn't tethered to anyone."))
		return
	var/datum/component/interactable/menu = head_owner.GetComponent(/datum/component/interactable)
	if(!menu)
		to_chat(usr, span_warning("[head_owner] cannot be interacted with right now."))
		return
	menu.open_interaction_menu(head_owner, usr)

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
