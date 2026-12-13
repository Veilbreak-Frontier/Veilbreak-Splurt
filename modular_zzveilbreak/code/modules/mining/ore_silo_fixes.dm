/obj/machinery/ore_silo/away/Initialize(mapload)
	var/obj/machinery/ore_silo/previous_default = GLOB.ore_silo_default
	auto_link_types |= /obj/machinery/rnd/production/colony_lathe
	. = ..()
	if(previous_default && !QDELETED(previous_default) && is_station_level(previous_default.z) && !istype(previous_default, /obj/machinery/ore_silo/away))
		GLOB.ore_silo_default = previous_default
	else if(!is_station_level(z))
		GLOB.ore_silo_default = previous_default

/obj/machinery/rnd/production/colony_lathe/Initialize(mapload)
	. = ..()
	if(!mapload && materials && !materials.silo && GLOB.ore_silo_default && is_valid_z_level(get_turf(GLOB.ore_silo_default), get_turf(src)))
		if(materials.mat_container && !materials.mat_container.total_amount())
			QDEL_NULL(materials.mat_container)
			GLOB.ore_silo_default.connect_receptacle(materials, src)
			update_static_data_for_all_viewers()

/obj/machinery/rnd/production/multitool_act(mob/living/user, obj/item/multitool/M)
	. = ..()
	if(. == ITEM_INTERACT_SUCCESS)
		update_static_data_for_all_viewers()
