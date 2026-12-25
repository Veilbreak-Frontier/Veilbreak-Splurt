// Defines the Dullahan quirk, external detachment consent preference, cervical tether
// reconstruction surgery, and player actions for detaching/reattaching targeted parts.

/datum/preference/toggle/allow_head_detachment
	category = PREFERENCE_CATEGORY_MANUALLY_RENDERED
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "allow_head_detachment"
	default_value = FALSE
	can_randomize = FALSE
	should_update_preview = FALSE

/datum/preference/toggle/allow_head_detachment/is_accessible(datum/preferences/preferences)
	if(!..(preferences))
		return FALSE
	return /datum/quirk/dullahan::name in preferences.all_quirks

/datum/preference/toggle/allow_head_detachment/apply_to_client(client/client, value)
	return TRUE

/datum/preference/toggle/allow_head_detachment/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return FALSE

/mob/living/carbon/human/proc/allows_external_head_detachment(mob/living/actor)
	if(actor == src)
		return TRUE
	if(!client?.prefs)
		return TRUE
	if(client.prefs.read_preference(/datum/preference/toggle/allow_head_detachment))
		return TRUE
	if(client.prefs.read_preference(/datum/preference/toggle/erp_free_use))
		return TRUE
	return FALSE

/datum/quirk/dullahan
	name = "Dullahan"
	desc = "Your head and limbs are held together by a supernatural tether rather than muscle and bone. Target your head, an arm, or a leg to eject or reattach it at will—though without a coupling collar, a hard slip or impact might pop your head right off!"
	gain_text = span_notice("Your neck and joints feel curiously weightless, bound together by an unseen tether.")
	lose_text = span_warning("Your neck and joints solidify back into ordinary flesh and bone.")
	medical_record_text = "Subject exhibits an anomalous neural tether allowing safe detachment and reattachment of the head and limbs."
	value = 0
	icon = FA_ICON_SKULL
	quirk_flags = QUIRK_HUMAN_ONLY

/datum/quirk/dullahan/is_species_appropriate(datum/species/mob_species)
	if(ispath(mob_species, /datum/species/dullahan))
		return FALSE
	return ..()

/datum/quirk/dullahan/add(client/client_source)
	quirk_holder.AddComponent(/datum/component/dullahan_tether)

/datum/quirk/dullahan/remove()
	qdel(quirk_holder.GetComponent(/datum/component/dullahan_tether))

/datum/quirk_constant_data/dullahan
	associated_typepath = /datum/quirk/dullahan
	customization_options = list(/datum/preference/toggle/allow_head_detachment)

/datum/surgery_operation/chest/dullahan_tether
	name = "cervical tether reconstruction"
	rnd_name = "Cervical Tether Reconstruction (Dullahan)"
	desc = "Reconstruct a patient's neural pathways with bio-magnetic relays, allowing their head and limbs to safely detach and reattach."
	operation_flags = OPERATION_NOTABLE
	implements = list(
		TOOL_SCALPEL = 1,
		/obj/item/melee/energy/sword = 0.75,
		/obj/item/knife = 0.5,
	)
	time = 5 SECONDS
	all_surgery_states_required = SURGERY_SKIN_OPEN

/datum/surgery_operation/chest/dullahan_tether/get_recommended_tool()
	return "scalpel"

/datum/surgery_operation/chest/dullahan_tether/get_default_radial_image()
	return image(/obj/item/clothing/neck/dullahan_collar)

/datum/surgery_operation/chest/dullahan_tether/state_check(obj/item/bodypart/chest/chest)
	if(!ishuman(chest.owner))
		return FALSE
	var/mob/living/carbon/human/patient = chest.owner
	if(patient.GetComponent(/datum/component/dullahan_tether) || isdullahan(patient))
		return FALSE
	if(!patient.get_bodypart(BODY_ZONE_HEAD))
		return FALSE
	return TRUE

/datum/surgery_operation/chest/dullahan_tether/on_preop(obj/item/bodypart/chest/chest, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		chest.owner,
		span_notice("You begin severing and tethering [chest.owner]'s cervical and joint relays with [tool]..."),
		span_notice("[surgeon] begins carefully working around [chest.owner]'s upper neck with [tool]."),
		span_notice("[surgeon] begins working around [chest.owner]'s neck."),
	)

/datum/surgery_operation/chest/dullahan_tether/on_success(obj/item/bodypart/chest/chest, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/mob/living/carbon/human/patient = chest.owner
	if(!istype(patient))
		return
	patient.AddComponent(/datum/component/dullahan_tether)
	playsound(patient, 'sound/effects/cartoon_sfx/cartoon_pop.ogg', 50, TRUE)
	display_results(
		surgeon,
		patient,
		span_notice("You complete the neural tether on [patient]! Their head and limbs can now be safely detached and reattached."),
		span_notice("[surgeon] completes the neural tether on [patient]'s neck!"),
		span_notice("[surgeon] finishes the procedure on [patient]'s neck."),
	)
	to_chat(patient, span_boldnotice("Your joints click softly—your head and limbs can now safely detach and reattach at will!"))

/datum/action/cooldown/dullahan_toggle_head
	name = "Detach / Reattach Part"
	desc = "Target your head, arm, or leg on the targeting doll to detach it into your hands or reattach it effortlessly."
	button_icon = 'icons/mob/actions/actions_spells.dmi'
	button_icon_state = "autotomy"
	cooldown_time = 0.5 SECONDS

/datum/action/cooldown/dullahan_toggle_head/Activate(atom/target)
	. = ..()
	var/mob/living/carbon/human/human_owner = owner
	if(!istype(human_owner))
		return FALSE
	var/datum/component/dullahan_tether/tether = human_owner.GetComponent(/datum/component/dullahan_tether)
	if(!tether)
		return FALSE
	var/zone = tether.normalize_detachable_zone(human_owner.zone_selected)
	if(!zone)
		human_owner.balloon_alert(human_owner, "target head, arm, or leg!")
		return FALSE
	if(zone == BODY_ZONE_HEAD)
		if(tether.is_detached())
			INVOKE_ASYNC(tether, TYPE_PROC_REF(/datum/component/dullahan_tether, try_reattach_head), human_owner)
		else
			INVOKE_ASYNC(tether, TYPE_PROC_REF(/datum/component/dullahan_tether, try_detach_head), human_owner)
		return TRUE
	if(!human_owner.get_bodypart(zone))
		return tether.try_reattach_limb_from_reach(human_owner, zone)
	return tether.eject_targeted_limb(zone)

/datum/action/cooldown/dullahan_toggle_view
	name = "Toggle Head / Body Perspective"
	desc = "Switch your vision between your detached head and your headless body."
	button_icon = 'icons/obj/clothing/head/helmet.dmi'
	button_icon_state = "skull"
	cooldown_time = 0.5 SECONDS

/datum/action/cooldown/dullahan_toggle_view/Activate(atom/target)
	. = ..()
	var/mob/living/carbon/human/human_owner = owner
	if(!istype(human_owner))
		return FALSE
	var/datum/component/dullahan_tether/tether = human_owner.GetComponent(/datum/component/dullahan_tether)
	if(!tether || !tether.is_detached())
		human_owner.balloon_alert(human_owner, "head is attached!")
		return FALSE
	tether.viewing_from_body = !tether.viewing_from_body
	tether.sync_perspective()
	human_owner.balloon_alert(human_owner, tether.viewing_from_body ? "viewing from body" : "viewing from head")
	return TRUE

/datum/action/cooldown/dullahan_tug_head
	name = "Tug Head Tether"
	desc = "Give your unseen tether a gentle tug to nudge a nearby dropped head one step closer to your body."
	button_icon = 'modular_skyrat/modules/modular_items/lewd_items/icons/obj/lewd_clothing/lewd_belts.dmi'
	button_icon_state = "neckleash_pink"
	cooldown_time = 4 SECONDS

/datum/action/cooldown/dullahan_tug_head/Activate(atom/target)
	. = ..()
	var/mob/living/carbon/human/human_owner = owner
	if(!istype(human_owner))
		return FALSE
	var/datum/component/dullahan_tether/tether = human_owner.GetComponent(/datum/component/dullahan_tether)
	if(!tether || !tether.is_detached())
		human_owner.balloon_alert(human_owner, "head is attached!")
		return FALSE
	return tether.tug_head_toward_body()
