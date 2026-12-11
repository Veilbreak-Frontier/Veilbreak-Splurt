//this fixes failed ore vent wave defenses not spawning mobs on retry
/datum/component/spawner/stop_spawning(force)
	. = ..()
	if(!QDELETED(src))
		qdel(src)
