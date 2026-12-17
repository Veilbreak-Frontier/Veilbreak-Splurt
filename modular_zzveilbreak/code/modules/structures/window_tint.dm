// Restores spraycan window tinting for full-tile windows, half-tile windows, windoors, and glass airlocks.
/obj/structure/window/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_OBJ_PAINTED, PROC_REF(veil_on_painted), override = TRUE)

/obj/structure/window/proc/veil_on_painted(obj/structure/window/source, mob/user, obj/item/toy/crayon/spraycan/spraycan, is_dark_color)
	SIGNAL_HANDLER
	if(!spraycan.actually_paints)
		return
	if(is_color_dark(spraycan.paint_color, threshold = 55))
		set_opacity(255)
	else
		set_opacity(initial(opacity))

/obj/machinery/door/window
	var/veil_tinted = FALSE

/obj/machinery/door/window/Initialize(mapload, set_dir, unres_sides)
	. = ..()
	flags_1 |= ALLOW_DARK_PAINTS_1
	RegisterSignal(src, COMSIG_OBJ_PAINTED, PROC_REF(veil_windoor_painted))

/obj/machinery/door/window/proc/veil_windoor_painted(obj/machinery/door/window/source, mob/user, obj/item/toy/crayon/spraycan/spraycan, is_dark_color)
	SIGNAL_HANDLER
	if(!spraycan.actually_paints)
		return
	veil_tinted = is_color_dark(spraycan.paint_color, threshold = 55)
	if(!density)
		return
	set_opacity(veil_tinted ? 255 : initial(opacity))

/obj/machinery/door/window/close(forced = FALSE)
	. = ..()
	if(. && veil_tinted)
		set_opacity(255)

/obj/machinery/door/window/wash(clean_types)
	. = ..()
	if((clean_types & CLEAN_SCRUB) && veil_tinted)
		veil_tinted = FALSE
		set_opacity(initial(opacity))
		. |= COMPONENT_CLEANED | COMPONENT_CLEANED_GAIN_XP

/obj/machinery/door/airlock
	var/veil_tinted = FALSE

/obj/machinery/door/airlock/Initialize(mapload)
	. = ..()
	if(glass)
		flags_1 |= ALLOW_DARK_PAINTS_1
	RegisterSignal(src, COMSIG_OBJ_PAINTED, PROC_REF(veil_airlock_painted))

/obj/machinery/door/airlock/proc/veil_airlock_painted(obj/machinery/door/airlock/source, mob/user, obj/item/toy/crayon/spraycan/spraycan, is_dark_color)
	SIGNAL_HANDLER
	if(!spraycan.actually_paints || !glass)
		return
	veil_tinted = is_color_dark(spraycan.paint_color, threshold = 55)
	if(!density || !visible)
		return
	set_opacity(veil_tinted)
	if(multi_tile && filler)
		filler.set_opacity(veil_tinted)

/obj/machinery/door/airlock/close(forced = FALSE)
	. = ..()
	if(. && glass && veil_tinted && visible)
		set_opacity(TRUE)
		if(multi_tile && filler)
			filler.set_opacity(TRUE)

/obj/machinery/door/airlock/wash(clean_types)
	. = ..()
	if((clean_types & CLEAN_SCRUB) && veil_tinted)
		veil_tinted = FALSE
		if(glass)
			set_opacity(FALSE)
			if(multi_tile && filler)
				filler.set_opacity(FALSE)
		. |= COMPONENT_CLEANED | COMPONENT_CLEANED_GAIN_XP
