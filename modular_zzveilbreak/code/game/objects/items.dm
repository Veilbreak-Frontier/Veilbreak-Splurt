// Veilbreak modular proc overrides for triggering item pile consolidation.
/obj/item/Initialize(mapload)
	. = ..()
	if(isturf(loc))
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(try_consolidate_pile), loc, src), 0)

/obj/item/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change = TRUE)
	. = ..()
	if(isturf(loc))
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(try_consolidate_pile), loc, src), 0)
