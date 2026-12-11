//this makes security gas masks translate any spoken language into Galactic Common using an internal power cell
#define SECHAILER_TRANSLATE_BASE_COST (0.004 * STANDARD_CELL_CHARGE)
#define SECHAILER_TRANSLATE_CHAR_COST (0.0002 * STANDARD_CELL_CHARGE)

/obj/item/clothing/mask/gas/sechailer
	var/translator_enabled = TRUE
	var/obj/item/stock_parts/power_store/cell = /obj/item/stock_parts/power_store/cell/crap

/obj/item/clothing/mask/gas/sechailer/Initialize(mapload)
	. = ..()
	if(ispath(cell))
		cell = new cell(src)
	register_context()

/obj/item/clothing/mask/gas/sechailer/Destroy()
	QDEL_NULL(cell)
	return ..()

/obj/item/clothing/mask/gas/sechailer/get_cell()
	return cell

/obj/item/clothing/mask/gas/sechailer/examine(mob/user)
	. = ..()
	. += span_notice("Its universal vocal translator is currently [translator_enabled ? "enabled" : "disabled"]. <b>Alt-click</b> to toggle it.")
	if(cell)
		. += span_notice("The translator's [cell.name] is at <b>[round(cell.percent())]%</b> charge. Use a <b>crowbar</b> to remove it.")
	else
		. += span_warning("The translator's power cell slot is empty.")

/obj/item/clothing/mask/gas/sechailer/click_alt(mob/user)
	if(!user.can_perform_action(src))
		return CLICK_ACTION_BLOCKING
	translator_enabled = !translator_enabled
	balloon_alert(user, "translator [translator_enabled ? "enabled" : "disabled"]")
	return CLICK_ACTION_SUCCESS

/obj/item/clothing/mask/gas/sechailer/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	context[SCREENTIP_CONTEXT_ALT_LMB] = "[translator_enabled ? "Disable" : "Enable"] vocal translator"
	return CONTEXTUAL_SCREENTIP_SET

/obj/item/clothing/mask/gas/sechailer/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(!istype(tool, /obj/item/stock_parts/power_store/cell))
		return ..()
	if(cell)
		balloon_alert(user, "cell slot full!")
		return ITEM_INTERACT_BLOCKING
	if(!user.transferItemToLoc(tool, src))
		return ITEM_INTERACT_BLOCKING
	cell = tool
	playsound(src, 'sound/machines/click.ogg', 40, TRUE)
	balloon_alert(user, "installed [cell.name]")
	return ITEM_INTERACT_SUCCESS

/obj/item/clothing/mask/gas/sechailer/crowbar_act(mob/living/user, obj/item/tool)
	if(!cell)
		return ..()
	tool.play_tool_sound(src, 40)
	balloon_alert(user, "removed [cell.name]")
	user.put_in_hands(cell)
	cell = null
	return TRUE

/obj/item/clothing/mask/gas/sechailer/emp_act(severity)
	. = ..()
	if(!(. & EMP_PROTECT_CONTENTS) && cell)
		cell.emp_act(severity)

/obj/item/clothing/mask/gas/sechailer/equipped(mob/user, slot)
	. = ..()
	if(slot & ITEM_SLOT_MASK)
		RegisterSignal(user, COMSIG_MOB_SAY, PROC_REF(translate_speech), override = TRUE)
	else
		UnregisterSignal(user, COMSIG_MOB_SAY)

/obj/item/clothing/mask/gas/sechailer/dropped(mob/user)
	. = ..()
	UnregisterSignal(user, COMSIG_MOB_SAY)

/obj/item/clothing/mask/gas/sechailer/doStrip(mob/stripper, mob/user)
	. = ..()
	UnregisterSignal(user, COMSIG_MOB_SAY)

/obj/item/clothing/mask/gas/sechailer/proc/translate_speech(datum/source, list/speech_args)
	SIGNAL_HANDLER
	if(!translator_enabled || up || speech_args[SPEECH_FORCED] || HAS_TRAIT(source, TRAIT_SIGN_LANG))
		return
	if(speech_args[SPEECH_LANGUAGE] == /datum/language/common)
		return
	if(!cell)
		return
	var/energy_cost = SECHAILER_TRANSLATE_BASE_COST + (length_char(speech_args[SPEECH_MESSAGE]) * SECHAILER_TRANSLATE_CHAR_COST)
	if(!cell.use(energy_cost))
		if(ismob(source))
			balloon_alert(source, "translator out of power!")
		return
	speech_args[SPEECH_LANGUAGE] = /datum/language/common

#undef SECHAILER_TRANSLATE_BASE_COST
#undef SECHAILER_TRANSLATE_CHAR_COST
