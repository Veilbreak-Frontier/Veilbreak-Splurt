// Displays the MediHUD '!' warning badge (DNR_HUD / "hud_dnr") on characters with the Extreme Medicine Allergy quirk
// and appends "Allergies: <list>" inside the Medical Analysis HUD examine box.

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

/mob/living/carbon/get_medhud_examine_info(mob/living/user, datum/record/crew/target_record)
	. = ..()
	var/datum/quirk/item_quirk/allergic/allergy_quirk = get_quirk(/datum/quirk/item_quirk/allergic)
	if(allergy_quirk?.allergy_string)
		. += span_boldwarning("Allergies: [allergy_quirk.allergy_string]")
