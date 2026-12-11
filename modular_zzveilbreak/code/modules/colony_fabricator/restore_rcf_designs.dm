//this restores all pre-nerf Rapid Construction Fabricator (COLONY_FABRICATOR) designs and prybar tool speed
/datum/design/colony_door_crowbar
	build_type = COLONY_FABRICATOR

/obj/item/crowbar/large/doorforcer
	toolspeed = 1

/datum/design/rcd_loaded/New()
	. = ..()
	if(type == /datum/design/rcd_loaded)
		build_type |= COLONY_FABRICATOR

/datum/design/board/recycler/New()
	. = ..()
	build_type |= COLONY_FABRICATOR

/datum/design/board/biogenerator/New()
	. = ..()
	build_type |= COLONY_FABRICATOR

/datum/design/board/microwave/New()
	. = ..()
	build_type |= COLONY_FABRICATOR

/datum/design/board/range/New()
	. = ..()
	build_type |= COLONY_FABRICATOR

/datum/design/board/griddle/New()
	. = ..()
	build_type |= COLONY_FABRICATOR

/datum/design/condenser/New()
	. = ..()
	build_type |= COLONY_FABRICATOR

/datum/design/health_sensor/New()
	. = ..()
	build_type |= COLONY_FABRICATOR

/datum/design/igniter/New()
	. = ..()
	build_type |= COLONY_FABRICATOR

/datum/design/voice_analyzer/New()
	. = ..()
	build_type |= COLONY_FABRICATOR
