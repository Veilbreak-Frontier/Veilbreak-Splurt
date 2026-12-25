/obj/effect/abstract/liquid_turf
	var/custom_fluid_color = null

/obj/effect/abstract/liquid_turf/set_reagent_color_for_liquid()
	if(custom_fluid_color)
		color = custom_fluid_color
		return
	return ..()

/mob/living/carbon/human/proc/get_custom_fluid_color()
	var/feat_color = dna?.features?["custom_fluid_color"]
	if(feat_color)
		return feat_color
	if(client?.prefs?.read_preference(/datum/preference/toggle/custom_fluid_color))
		return client.prefs.read_preference(/datum/preference/color/fluid_color)
	return null

// Bridges detached Dullahan heads (both on the ground and held in hand) into the Mob
// Interaction menu, mouth requirement checks, and in-round consent toggle synchronization.

/obj/item/bodypart/head/verb/interact_with_detached_head()
	set name = "Interact With"
	set category = "IC"
	set src in view()

	if(!isliving(usr))
		return
	open_detached_head_interaction_menu(usr)

/proc/is_dullahan_ear_interaction(datum/interaction/I)
	if(!istype(I))
		return FALSE
	if(istype(I, /datum/interaction/lewd/ears_rub) || istype(I, /datum/interaction/lewd/ears_lick))
		return TRUE
	if(istype(I, /datum/interaction/lewd/extreme/earfuck) || istype(I, /datum/interaction/lewd/extreme/earsocketfuck))
		return TRUE
	var/datum/interaction/lewd/L = I
	if(istype(L) && L.custom_slot == ORGAN_SLOT_EARS)
		return TRUE
	return FALSE

/proc/is_dullahan_eye_interaction(datum/interaction/I)
	if(!istype(I))
		return FALSE
	if(istype(I, /datum/interaction/lewd/extreme/eyefuck) || istype(I, /datum/interaction/lewd/extreme/eyesocketfuck))
		return TRUE
	var/datum/interaction/lewd/L = I
	if(istype(L) && L.custom_slot == ORGAN_SLOT_EYES)
		return TRUE
	return FALSE

/proc/is_dullahan_head_interaction(datum/interaction/I, as_target = TRUE)
	if(!istype(I))
		return FALSE
	if(as_target)
		if(INTERACTION_REQUIRE_TARGET_MOUTH in I.interaction_requires)
			return TRUE
		if(is_dullahan_ear_interaction(I) || is_dullahan_eye_interaction(I))
			return TRUE
		if(istype(I, /datum/interaction/lewd/kiss))
			return TRUE
		var/lower_name = LOWER_TEXT(I.name)
		if(findtext(lower_name, "headpat") || findtext(lower_name, "pat head") || findtext(lower_name, "cheek") || findtext(lower_name, "forehead"))
			return TRUE
	else
		if(INTERACTION_REQUIRE_SELF_MOUTH in I.interaction_requires)
			return TRUE
	return FALSE

/datum/component/interactable/open_interaction_menu(mob/living/target, mob/living/user)
	var/datum/component/dullahan_tether/t_tether = ishuman(target) ? target.GetComponent(/datum/component/dullahan_tether) : null
	var/datum/component/dullahan_tether/u_tether = ishuman(user) ? user.GetComponent(/datum/component/dullahan_tether) : null
	// Direct body menu opens clear head-only mode unless explicitly routed from the detached head
	if(t_tether && t_tether.interacting_via_head != "pending")
		t_tether.interacting_via_head = FALSE
	else if(t_tether)
		t_tether.interacting_via_head = TRUE
	if(u_tether && u_tether.interacting_via_head != "pending")
		u_tether.interacting_via_head = FALSE
	else if(u_tether)
		u_tether.interacting_via_head = TRUE
	return ..()

/obj/item/bodypart/head/proc/open_detached_head_interaction_menu(mob/living/actor)
	var/obj/item/dullahan_relay/tether/relay = locate() in src
	var/mob/living/carbon/human/head_owner = relay?.owner
	if(!istype(head_owner))
		to_chat(actor, span_warning("This head isn't tethered to anyone."))
		return FALSE
	var/datum/component/dullahan_tether/owner_tether = head_owner.GetComponent(/datum/component/dullahan_tether)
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
		if(owner_tether)
			owner_tether.interacting_via_head = "pending"
		partner_menu?.open_interaction_menu(chosen, head_owner)
		return TRUE

	var/datum/component/interactable/menu = head_owner.GetComponent(/datum/component/interactable)
	if(!menu)
		to_chat(actor, span_warning("[head_owner] cannot be interacted with right now."))
		return FALSE
	if(owner_tether)
		owner_tether.interacting_via_head = "pending"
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

	// Enforce strict separation between detached head interactions and headless body interactions
	if(user_head_detached)
		var/user_head_act = is_dullahan_head_interaction(src, as_target = FALSE)
		if(user_tether.interacting_via_head && !user_head_act)
			return FALSE
		if(!user_tether.interacting_via_head && user_head_act)
			return FALSE

	if(target_head_detached)
		var/target_head_act = is_dullahan_head_interaction(src, as_target = TRUE)
		if(target_tether.interacting_via_head && !target_head_act)
			return FALSE
		if(!target_tether.interacting_via_head && target_head_act)
			return FALSE
		if(target_head_act)
			if(is_dullahan_ear_interaction(src) && !target.get_organ_slot(ORGAN_SLOT_EARS))
				return FALSE
			if(is_dullahan_eye_interaction(src) && !target.get_organ_slot(ORGAN_SLOT_EYES))
				return FALSE
			var/obj/item/bodypart/head/t_head = target_tether.detached_head
			var/head_accessible = isturf(t_head.loc) || ismob(t_head.loc)
			var/in_reach = head_accessible && (t_head.loc == user || user.Adjacent(t_head))
			if(!in_reach)
				return FALSE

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
			filtered_requires -= INTERACTION_REQUIRE_TARGET_MOUTH

	interaction_requires = filtered_requires
	. = ..()
	interaction_requires = original_requires

/datum/component/interactable/Initialize(...)
	. = ..()
	if(.)
		return
	LAZYSET(preference_paths, "allow_head_detachment", /datum/preference/toggle/allow_head_detachment)

/datum/interaction/lewd/post_climax(mob/living/carbon/human/cumming, mob/living/carbon/human/came_in, position)
	. = ..()
	if(!ishuman(cumming) || !ishuman(came_in) || cum_target?[position] != CLIMAX_TARGET_MOUTH)
		return
	var/datum/component/dullahan_tether/tether = came_in.GetComponent(/datum/component/dullahan_tether)
	if(!tether?.is_detached())
		return
	var/turf/head_turf = get_turf(tether.detached_head)
	if(!head_turf)
		return

	if(!veilbreak_allows_cum_dripping(came_in))
		return

	var/obj/item/organ/genital/donor_organ = cumming.get_organ_slot(ORGAN_SLOT_TESTICLES)
	if(!donor_organ)
		for(var/obj/item/organ/genital/candidate in cumming.organs)
			if(candidate.internal_fluid_datum && candidate.slot != ORGAN_SLOT_BREASTS)
				donor_organ = candidate
				break
	var/obj/item/organ/genital/testicles/donor_testes = donor_organ
	var/amount = istype(donor_testes) ? (donor_testes.cumshot_size || 0) : (donor_organ?.reagents?.total_volume || 0)
	var/is_messy = HAS_TRAIT(cumming, TRAIT_MESSY)
	if(!is_messy && amount <= 10)
		return

	var/overflow = amount > 10 ? max(amount - 10, min(amount * 0.5, 35)) : 15
	if(is_messy)
		overflow = max(overflow, 15)
	if(overflow <= 0)
		return

	var/reagent_type = donor_organ?.internal_fluid_datum || initial(donor_organ?.internal_fluid_datum)
	var/reagent_color = cumming.get_custom_fluid_color() || ((donor_organ?.color && donor_organ.color != initial(donor_organ.color)) ? donor_organ.color : null)

	came_in.add_cum_splatter_floor(head_turf, cum_reagent = reagent_type)
	var/obj/effect/decal/cleanable/cum/stain = locate(/obj/effect/decal/cleanable/cum) in head_turf
	if(stain && reagent_color)
		stain.color = reagent_color

	if(reagent_type)
		head_turf.add_liquid(reagent_type, overflow)
		if(head_turf.liquids && reagent_color)
			head_turf.liquids.custom_fluid_color = reagent_color
			head_turf.liquids.set_reagent_color_for_liquid()

	tether.detached_head.visible_message(span_userlove("Excess fluid spills from [tether.detached_head]'s throat onto [head_turf]!"))
