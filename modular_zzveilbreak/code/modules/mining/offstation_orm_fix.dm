// 1. Ensures any Ore Redemption Machine constructed or spawned off-station supports standalone local point redemption
//    before an off-station silo is built.
// 2. Automatically links the Persistence Landcrawler's Ore Silo and mineral/production machines together
//    regardless of the order they are constructed.

GLOBAL_DATUM(persistence_ore_silo, /obj/machinery/ore_silo)

/datum/remote_materials/proc/link_to_silo(obj/machinery/ore_silo/new_silo)
	if(QDELETED(new_silo) || silo == new_silo || !check_z_level(new_silo))
		return FALSE

	var/datum/material_container/new_container = new_silo.materials
	if(silo)
		silo.disconnect_receptacle(src, parent)
	else if(mat_container)
		if(mat_container.total_amount())
			for(var/datum/material/mat as anything in mat_container.materials)
				var/mat_amount = mat_container.materials[mat]
				if(!mat_amount || !new_container.has_space(mat_amount) || !new_container.can_hold_material(mat))
					continue
				new_container.materials[mat] += mat_amount
				mat_container.materials[mat] = 0
		QDEL_NULL(mat_container)

	new_silo.connect_receptacle(src, parent)
	if(!(mat_container_flags & MATCONTAINER_NO_INSERT))
		RegisterSignal(parent, COMSIG_ATOM_ITEM_INTERACTION, PROC_REF(on_item_insert), override = TRUE)
		RegisterSignal(parent, COMSIG_ATOM_ITEM_INTERACTION_SECONDARY, PROC_REF(on_secondary_insert), override = TRUE)
	return TRUE

/obj/machinery/ore_silo/Initialize(mapload)
	. = ..()
	if(istype(get_area(src), /area/ruin/space/has_grav/bubbers/persistance))
		GLOB.persistence_ore_silo = src
		for(var/area/ruin/space/has_grav/bubbers/persistance/persist_area as anything in GLOB.areas)
			for(var/obj/machinery/machine in persist_area)
				if(machine.z != z)
					continue
				var/datum/remote_materials/remote_mats = machine.vars["materials"]
				if(istype(remote_mats) && !remote_mats.silo)
					remote_mats.link_to_silo(src)

/obj/machinery/ore_silo/Destroy()
	if(GLOB.persistence_ore_silo == src)
		GLOB.persistence_ore_silo = null
	return ..()

/obj/machinery/mineral/ore_redemption/Initialize(mapload)
	if(!is_station_level(z))
		requires_silo = FALSE
	. = ..()
	if(!QDELETED(GLOB.persistence_ore_silo) && GLOB.persistence_ore_silo.z == z && istype(get_area(src), /area/ruin/space/has_grav/bubbers/persistance))
		materials?.link_to_silo(GLOB.persistence_ore_silo)

/obj/machinery/rnd/production/Initialize(mapload)
	. = ..()
	if(!force_disconnect && !QDELETED(GLOB.persistence_ore_silo) && GLOB.persistence_ore_silo.z == z && istype(get_area(src), /area/ruin/space/has_grav/bubbers/persistance))
		materials?.link_to_silo(GLOB.persistence_ore_silo)
