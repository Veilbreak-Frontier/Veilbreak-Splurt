/// Helper to format the text that gets thrown onto the piety hud element.
#define FORMAT_PIETY_TEXT(charges) MAPTEXT("<div align='center' valign='middle' style='position:relative; top:0px; left:6px'><font color='[POWER_COLOR_THEOLOGIST]'>[round(charges)]</font></div>")

/// HUD slot id for the theologist piety meter.
#define HUD_THEOLOGIST_PIETY "veilbreak_theologist_piety"

/datum/component/theologist_piety
	dupe_mode = COMPONENT_DUPE_UNIQUE

	/// The mob we’re attached to is always `parent`.
	var/mob/living/attached_mob

	/// current piety
	var/piety = 0
	/// max piety
	var/max_piety = THEOLOGIST_PIETY_MAX

	/// The UI itself
	var/atom/movable/screen/theologist_piety/theologist_ui

/datum/component/theologist_piety/Initialize()
	. = ..()
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE
	attached_mob = parent

	// Clearly the Chaplain is VERY pious.
	if(is_chaplain_job(attached_mob.mind?.assigned_role))
		max_piety *= 2

/datum/component/theologist_piety/RegisterWithParent()
	. = ..()
	RegisterSignal(attached_mob, COMSIG_MOB_HUD_CREATED, PROC_REF(on_hud_created))
	if(attached_mob.hud_used)
		install_piety_hud(attached_mob)

/datum/component/theologist_piety/UnregisterFromParent()
	. = ..()
	if(!attached_mob) // prevents runtiming when adding/removing duplicate components
		return
	UnregisterSignal(attached_mob, COMSIG_MOB_HUD_CREATED)
	if(attached_mob.hud_used && !QDELETED(theologist_ui))
		attached_mob.hud_used.remove_screen_object(HUD_THEOLOGIST_PIETY)
	theologist_ui = null

/datum/component/theologist_piety/Destroy(force)
	. = ..()
	if(attached_mob)
		if(attached_mob.hud_used && !QDELETED(theologist_ui))
			attached_mob.hud_used.remove_screen_object(HUD_THEOLOGIST_PIETY)
		theologist_ui = null
		attached_mob = null

/// Signal handler when the base hud has finished initializing.
/datum/component/theologist_piety/proc/on_hud_created(datum/source)
	SIGNAL_HANDLER

	var/mob/living/living_holder = attached_mob
	if(!living_holder || !living_holder.hud_used)
		return

	install_piety_hud(living_holder)

/// Applies the piety hud to the mob's UI.
/datum/component/theologist_piety/proc/install_piety_hud(mob/living/living_holder)
	var/datum/hud/hud_used = living_holder?.hud_used
	if(!hud_used)
		return

	if(QDELETED(theologist_ui))
		theologist_ui = null
	else if(theologist_ui && theologist_ui.hud != hud_used)
		qdel(theologist_ui)
		theologist_ui = null

	if(!theologist_ui)
		theologist_ui = hud_used.add_screen_object(/atom/movable/screen/theologist_piety, HUD_THEOLOGIST_PIETY, HUD_GROUP_INFO, update_screen = FALSE)
		// Set initial text so it isn't blank until first adjust.
		theologist_ui.maptext = FORMAT_PIETY_TEXT(piety)

	update_screen_loc()

	hud_used.show_hud(hud_used.hud_version)

/// Refreshes where the piety HUD should sit based on whether cultivator energy is also present.
/datum/component/theologist_piety/proc/update_screen_loc()
	if(QDELETED(theologist_ui) || !attached_mob)
		return

	var/datum/component/cultivator_energy/energy_component = attached_mob.GetComponent(/datum/component/cultivator_energy)
	theologist_ui.screen_loc = !QDELETED(energy_component) ? THEOLOGIST_ALT_UI_SCREEN_LOC : THEOLOGIST_UI_SCREEN_LOC

/// Handler for adjusting piety.
/datum/component/theologist_piety/proc/adjust_piety(amount, override_cap)
	if(!isnum(amount))
		return
	var/cap_to = isnum(override_cap) ? override_cap : max_piety
	piety = clamp(piety + amount, 0, cap_to)

	theologist_ui?.maptext = FORMAT_PIETY_TEXT(piety)

// UI Elements for Piety
/atom/movable/screen/theologist_piety
	name = "piety"
	icon = 'icons/hud/blob.dmi' // TODO: Get sprites/UI for this.
	icon_state = "block"
	screen_loc = THEOLOGIST_UI_SCREEN_LOC

#undef HUD_THEOLOGIST_PIETY
