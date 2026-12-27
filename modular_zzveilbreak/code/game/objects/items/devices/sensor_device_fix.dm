// Ensure sensor_device's alarm_timer uses TIMER_STOPPABLE so SSwardrobe preloading doesn't runtime on qdel()
/obj/item/sensor_device/Initialize(mapload)
	. = ..()
	alarm_timer = addtimer(CALLBACK(src, PROC_REF(alarm)), 5 SECONDS, TIMER_STOPPABLE)

/obj/item/sensor_device/alarm()
	. = ..()
	alarm_timer = addtimer(CALLBACK(src, PROC_REF(alarm)), 5 SECONDS, TIMER_STOPPABLE)
