/obj/machinery/power/am_control_unit
	name = "antimatter control unit"
	desc = "This device injects antimatter into connected shielding units, the more antimatter injected the more power produced.  Wrench the device to set it up."
	icon = 'modular_zzveilbreak/icons/obj/machines/antimatter.dmi'
	icon_state = "control"
	anchored = FALSE
	density = TRUE
	use_power = IDLE_POWER_USE
	idle_power_usage = 100
	active_power_usage = 1000
	circuit = /obj/item/circuitboard/machine/am_control_unit

	interaction_flags_atom = INTERACT_ATOM_ATTACK_HAND | INTERACT_ATOM_UI_INTERACT | INTERACT_ATOM_REQUIRES_ANCHORED

	var/list/obj/machinery/am_shielding/linked_shielding
	var/list/obj/machinery/am_shielding/linked_cores
	var/obj/item/am_containment/fueljar
	var/update_shield_icons = 0
	var/stability = 100
	var/exploding = 0

	var/active = 0//On or not
	var/fuel_injection = 2//How much fuel to inject
	var/shield_icon_delay = 0//delays resetting for a short time
	var/reported_core_efficiency = 0

	var/power_cycle = 0
	var/power_cycle_delay = 4//How many ticks till produce_power is called
	var/stored_core_stability = 0
	var/stored_core_stability_delay = 0

	var/stored_power = 0//Power to deploy per tick

	var/obj/item/radio/radio
	var/radio_key = /obj/item/encryptionkey/headset_eng
	COOLDOWN_DECLARE(radio_warning_cd)

/obj/machinery/power/am_control_unit/Initialize(mapload)
	. = ..()
	linked_shielding = list()
	linked_cores = list()
	radio = new(src)
	radio.keyslot = new radio_key
	radio.set_listening(FALSE)
	radio.recalculateChannels()


/obj/machinery/power/am_control_unit/Destroy()
	for(var/obj/machinery/am_shielding/AMS in linked_shielding)
		AMS.control_unit = null
		qdel(AMS)
	QDEL_NULL(fueljar)
	QDEL_NULL(radio)
	return ..()

/obj/machinery/power/am_control_unit/process()
	if(exploding)
		explosion(get_turf(src),8,12,18,12)
		if(src)
			qdel(src)

	if(update_shield_icons && !shield_icon_delay)
		check_shield_icons()
		update_shield_icons = 0

	if(machine_stat & (NOPOWER|BROKEN) || !active)
		return

	if(!fueljar || fueljar.fuel <= 0)
		toggle_power()
		playsound(src.loc, 'sound/machines/buzz/buzz-two.ogg', 50, 0)
		radio?.talk_into(src, "Antimatter fuel depleted; shutting down reactor.", RADIO_CHANNEL_ENGINEERING)
		return

	add_avail(stored_power)

	power_cycle++
	if(power_cycle >= power_cycle_delay)
		produce_power()
		power_cycle = 0

	return

/obj/machinery/power/am_control_unit/proc/produce_power()
	playsound(src.loc, 'sound/effects/bang.ogg', 25, 1)
	var/core_power = reported_core_efficiency
	if(core_power <= 0)
		return 0
	var/core_damage = 0
	var/fuel = fueljar.usefuel(fuel_injection)

	stored_power = (fuel/core_power)*fuel*200000
	if(fuel > (2*core_power))
		if(prob(50))
			core_damage = 1
		if((fuel-core_power) > 5)
			core_damage = 5
		if((fuel-core_power) > 10)
			core_damage = 20
		if(core_damage == 0)
			return
		var/min_core_stability = 100
		for(var/obj/machinery/am_shielding/AMS in linked_cores)
			AMS.stability -= core_damage
			min_core_stability = min(min_core_stability, max(0, AMS.stability))
			AMS.check_stability(1)
		playsound(src.loc, 'sound/effects/bang.ogg', 50, 1)
		alert_condition("core", min_core_stability)
	return

/obj/machinery/power/am_control_unit/proc/alert_condition(component_name, integrity_percent)
	if(!radio || integrity_percent > 95 || !COOLDOWN_FINISHED(src, radio_warning_cd))
		return
	var/is_emergency = integrity_percent <= 25
	COOLDOWN_START(src, radio_warning_cd, is_emergency ? 7.5 SECONDS : 15 SECONDS)
	playsound(src, is_emergency ? 'sound/machines/engine_alert/engine_alert1.ogg' : 'sound/machines/terminal/terminal_alert.ogg', 75)
	if(is_emergency)
		radio.talk_into(src, "ANTIMATTER CONTAINMENT BREACH IMMINENT! [capitalize(component_name)] Integrity: [round(integrity_percent, 0.01)]%", null)
	else
		radio.talk_into(src, "Danger! Antimatter [component_name] stability faltering! Integrity: [round(integrity_percent, 0.01)]%", RADIO_CHANNEL_ENGINEERING)


/obj/machinery/power/am_control_unit/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_SELF)
		return
	if(active)
		toggle_power()
	stability -= rand(round(severity/5),round(severity/3))
	check_stability()

/obj/machinery/power/am_control_unit/blob_act()
	stability -= 20
	if(prob(100-stability))
		for(var/obj/machinery/am_shielding/AMS in linked_shielding)
			AMS.blob_act()
		qdel(src)
		return
	check_stability()
	return

/obj/machinery/power/am_control_unit/ex_act(severity, target, origin)
	stability -= (80 - (severity * 20))
	check_stability()
	return

/obj/machinery/power/am_control_unit/bullet_act(obj/projectile/Proj)
	. = ..()
	if(Proj.damage_type != BRUTE)
		stability -= Proj.damage
		check_stability()

/obj/machinery/power/am_control_unit/power_change()
	..()
	if(machine_stat & NOPOWER)
		if(active)
			toggle_power(1)
		else
			use_power = NO_POWER_USE

	else if(!machine_stat && anchored)
		use_power = IDLE_POWER_USE

	return

/obj/machinery/power/am_control_unit/update_icon_state()
	if(active)
		icon_state = "control_on"
	else
		icon_state = "control"

/obj/machinery/power/am_control_unit/screwdriver_act(mob/living/user, obj/item/tool)
	if(active)
		to_chat(user, span_warning("Turn off the [src] first!"))
		return TRUE
	if(fueljar)
		to_chat(user, span_warning("Eject the fuel jar first!"))
		return TRUE
	return default_deconstruction_screwdriver(user, icon_state, icon_state, tool)

/obj/machinery/power/am_control_unit/crowbar_act(mob/living/user, obj/item/tool)
	if(default_deconstruction_crowbar(tool))
		return TRUE
	return ..()

/obj/machinery/power/am_control_unit/attackby(obj/item/W, mob/user, params)
	if(W.tool_behaviour == TOOL_WRENCH)
		if(!anchored)
			W.play_tool_sound(src, 75)
			user.visible_message("[user.name] secures the [src.name] to the floor.", \
				"<span class='notice'>You secure the anchor bolts to the floor.</span>", \
				"<span class='italics'>You hear a ratchet.</span>")
			src.anchored = TRUE
			connect_to_network()
		else if(!linked_shielding.len > 0)
			W.play_tool_sound(src, 75)
			user.visible_message("[user.name] unsecures the [src.name].", \
				"<span class='notice'>You remove the anchor bolts.</span>", \
				"<span class='italics'>You hear a ratchet.</span>")
			src.anchored = FALSE
			disconnect_from_network()
		else
			to_chat(user, "<span class='warning'>Once bolted and linked to a shielding unit it the [src.name] is unable to be moved!</span>")

	else if(istype(W, /obj/item/am_containment))
		if(fueljar)
			to_chat(user, "<span class='warning'>There is already a [fueljar] inside!</span>")
			return

		if(!user.transferItemToLoc(W, src))
			return
		fueljar = W
		user.visible_message("[user.name] loads an [W.name] into the [src.name].", \
				"<span class='notice'>You load an [W.name].</span>", \
				"<span class='italics'>You hear a thunk.</span>")
	else
		return ..()

/obj/machinery/power/am_control_unit/take_damage(damage, damage_type = BRUTE, sound_effect = 1)
	switch(damage_type)
		if(BRUTE)
			if(sound_effect)
				if(damage)
					playsound(loc, 'sound/items/weapons/smash.ogg', 50, 1)
				else
					playsound(loc, 'sound/items/weapons/tap.ogg', 50, 1)
		if(BURN)
			if(sound_effect)
				playsound(src.loc, 'sound/items/tools/welder.ogg', 100, 1)
		else
			return
	if(damage >= 20)
		stability -= damage/2
		check_stability()

/obj/machinery/power/am_control_unit/proc/add_shielding(obj/machinery/am_shielding/AMS, AMS_linking = 0)
	if(!istype(AMS))
		return FALSE
	if(!anchored)
		return FALSE
	if(!AMS_linking && !AMS.link_control(src))
		return FALSE
	linked_shielding.Add(AMS)
	update_shield_icons = 1
	return TRUE

/obj/machinery/power/am_control_unit/proc/remove_shielding(obj/machinery/am_shielding/AMS)
	if(!istype(AMS))
		return FALSE
	linked_shielding.Remove(AMS)
	update_shield_icons = 2
	if(active)
		toggle_power()
	return TRUE

/obj/machinery/power/am_control_unit/proc/check_stability()
	if(stability <= 0)
		qdel(src)
		return
	alert_condition("control unit", stability)
	return

/obj/machinery/power/am_control_unit/proc/toggle_power(powerfail = 0)
	active = !active
	if(active)
		use_power = ACTIVE_POWER_USE
		visible_message("The [src.name] starts up.")
	else
		use_power = !powerfail
		visible_message("The [src.name] shuts down.")
	update_icon()
	return

/obj/machinery/power/am_control_unit/proc/check_shield_icons()
	if(shield_icon_delay)
		return
	shield_icon_delay = 1
	if(update_shield_icons == 2)
		for(var/obj/machinery/am_shielding/AMS in linked_shielding)
			if(AMS.processing)
				AMS.shutdown_core()
			AMS.control_unit = null
			addtimer(CALLBACK(AMS, TYPE_PROC_REF(/obj/machinery/am_shielding, controllerscan)), 10)
		linked_shielding = list()
	else
		for(var/obj/machinery/am_shielding/AMS in linked_shielding)
			AMS.update_icon()
	addtimer(CALLBACK(src, PROC_REF(reset_shield_icon_delay)), 20)

/obj/machinery/power/am_control_unit/proc/reset_shield_icon_delay()
	shield_icon_delay = 0

/obj/machinery/power/am_control_unit/proc/check_core_stability()
	if(stored_core_stability_delay || linked_cores.len <= 0)
		return
	stored_core_stability_delay = 1
	stored_core_stability = 0
	for(var/obj/machinery/am_shielding/AMS in linked_cores)
		stored_core_stability += AMS.stability
	stored_core_stability/=linked_cores.len
	addtimer(CALLBACK(src, PROC_REF(reset_stored_core_stability_delay)), 40)

/obj/machinery/power/am_control_unit/proc/reset_stored_core_stability_delay()
	stored_core_stability_delay = 0

/obj/machinery/power/am_control_unit/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AmControl", name)
		ui.open()

/obj/machinery/power/am_control_unit/ui_data(mob/user)
	var/list/data = list()
	data["active"] = active
	data["stability"] = stability
	data["linked_shielding"] = linked_shielding.len
	data["linked_cores"] = linked_cores.len
	data["reported_core_efficiency"] = reported_core_efficiency
	data["stored_core_stability"] = stored_core_stability
	data["stored_power"] = display_power(stored_power)
	data["fuel_injection"] = fuel_injection

	if(fueljar)
		data["fueljar"] = list(
			"fuel" = fueljar.fuel,
			"fuel_max" = fueljar.fuel_max,
		)
	else
		data["fueljar"] = null

	return data

/obj/machinery/power/am_control_unit/ui_act(action, params)
	. = ..()
	if(.)
		return

	switch(action)
		if("togglestatus")
			toggle_power()
			. = TRUE
		if("refreshstability")
			check_core_stability()
			. = TRUE
		if("ejectjar")
			if(fueljar)
				fueljar.forceMove(drop_location())
				fueljar = null
				. = TRUE
		if("strength")
			if(params["value"] != null)
				fuel_injection = clamp(text2num(params["value"]), 0, 100)
				. = TRUE
