//this fixes node drones detaching from their ore vent to wander toward nearby vents
/mob/living/basic/node_drone/arrive(obj/structure/ore_vent/parent_vent)
	. = ..()
	if(isnull(parent_vent))
		return
	ai_controller?.set_blackboard_key(BB_CURRENT_HUNTING_TARGET, parent_vent)
	if(!buckled)
		parent_vent.buckle_mob(src, force = TRUE)

/datum/targeting_strategy/ore_vent_unclaimed/is_valid_target(mob/living/living_mob, atom/target, vision_range, datum/ai_controller/controller = null)
	. = ..()
	if(!.)
		return FALSE
	var/obj/structure/ore_vent/vent = target
	if(!istype(vent) || vent.tapped || !isnull(vent.node))
		return FALSE
	var/mob/living/basic/node_drone/drone = living_mob
	if(istype(drone) && !isnull(drone.attached_vent) && vent != drone.attached_vent)
		return FALSE
	return TRUE
