// Displays the MediHUD '!' warning badge (DNR_HUD / "hud_dnr") on characters with the Extreme Medicine Allergy quirk
// and appends "Allergies: <list>" to their examine output when viewed with a Medical HUD.

/mob/living/update_dnr_hud()
	var/image/dnr_holder = hud_list?[DNR_HUD]
	if(isnull(dnr_holder))
		return

	var/icon/temporary_icon = icon(icon, icon_state, dir)
	dnr_holder.pixel_y = temporary_icon.Height() - world.icon_size

	if(HAS_TRAIT(src, TRAIT_DNR) || has_quirk(/datum/quirk/item_quirk/allergic))
		set_hud_image_active(DNR_HUD)
		dnr_holder.icon_state = "hud_dnr"
	else
		set_hud_image_inactive(DNR_HUD)

/datum/quirk/item_quirk/allergic/add(client/client_source)
	. = ..()
	quirk_holder?.update_dnr_hud()

/datum/quirk/item_quirk/allergic/remove()
	var/mob/living/old_holder = quirk_holder
	. = ..()
	old_holder?.update_dnr_hud()

/mob/living/carbon/human/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ATOM_EXAMINE, PROC_REF(veilbreak_examine_allergies))

/mob/living/carbon/human/proc/veilbreak_examine_allergies(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(!HAS_TRAIT(user, TRAIT_MEDICAL_HUD))
		return
	var/datum/quirk/item_quirk/allergic/allergy_quirk = get_quirk(/datum/quirk/item_quirk/allergic)
	if(allergy_quirk?.allergy_string)
		examine_list += span_boldwarning("Allergies: [allergy_quirk.allergy_string]")
