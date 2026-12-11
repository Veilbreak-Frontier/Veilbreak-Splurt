//this adds toggleable directional area mining patterns to the diamond mining drill
#define DRILL_PATTERN_1X1 "1x1"
#define DRILL_PATTERN_1X3 "1x3"
#define DRILL_PATTERN_1X6 "1x6"
#define DRILL_PATTERN_3X2 "3x2"
#define DRILL_PATTERN_4X2 "4x2"

/obj/item/pickaxe/drill/diamonddrill
	var/drill_pattern = DRILL_PATTERN_1X1
	var/static/list/drill_patterns = list(
		DRILL_PATTERN_1X1 = list("speed" = 0.2, "depth" = 1, "width" = 1),
		DRILL_PATTERN_1X3 = list("speed" = 0.45, "depth" = 3, "width" = 1),
		DRILL_PATTERN_1X6 = list("speed" = 0.85, "depth" = 6, "width" = 1),
		DRILL_PATTERN_3X2 = list("speed" = 0.85, "depth" = 2, "width" = 3),
		DRILL_PATTERN_4X2 = list("speed" = 1.1, "depth" = 2, "width" = 4),
	)

/obj/item/pickaxe/drill/diamonddrill/examine(mob/user)
	. = ..()
	. += span_notice("Current bore pattern: <b>[drill_pattern]</b>. Use in-hand or Alt-click to cycle patterns.")

/obj/item/pickaxe/drill/diamonddrill/attack_self(mob/user)
	cycle_drill_pattern(user)
	return TRUE

/obj/item/pickaxe/drill/diamonddrill/click_alt(mob/user)
	if(!user.can_perform_action(src))
		return CLICK_ACTION_BLOCKING
	cycle_drill_pattern(user)
	return CLICK_ACTION_SUCCESS

/obj/item/pickaxe/drill/diamonddrill/proc/cycle_drill_pattern(mob/user)
	var/idx = drill_patterns.Find(drill_pattern)
	idx = (idx % length(drill_patterns)) + 1
	drill_pattern = drill_patterns[idx]
	toolspeed = drill_patterns[drill_pattern]["speed"]
	playsound(src, 'sound/machines/click.ogg', 40, TRUE)
	if(user)
		balloon_alert(user, "pattern: [drill_pattern]")

/obj/item/pickaxe/drill/diamonddrill/proc/get_pattern_turfs(turf/origin, mob/living/user)
	var/list/turfs = list()
	var/list/cfg = drill_patterns[drill_pattern]
	var/depth = cfg["depth"]
	var/width = cfg["width"]
	if(depth <= 1 && width <= 1)
		return turfs

	var/forward_dir = get_dir(user, origin)
	if(!forward_dir)
		forward_dir = user.dir
	var/fx = 0
	var/fy = 0
	if(forward_dir & NORTH)
		fy = 1
	else if(forward_dir & SOUTH)
		fy = -1
	if(forward_dir & EAST)
		fx = 1
	else if(forward_dir & WEST)
		fx = -1

	var/sx = fy
	var/sy = -fx
	var/start_lat = -FLOOR(width / 2, 1)

	for(var/d in 0 to depth - 1)
		for(var/w in 0 to width - 1)
			if(d == 0 && (start_lat + w) == 0)
				continue
			var/lat = start_lat + w
			var/tx = origin.x + (fx * d) + (sx * lat)
			var/ty = origin.y + (fy * d) + (sy * lat)
			var/turf/T = locate(tx, ty, origin.z)
			if(ismineralturf(T))
				turfs += T
	return turfs

/turf/closed/mineral/manual_mine(mob/living/user, obj/item/tool, exp_multiplier = 1)
	var/list/extra_turfs
	var/obj/item/pickaxe/drill/diamonddrill/dd = tool
	if(istype(dd) && dd.drill_pattern != DRILL_PATTERN_1X1)
		extra_turfs = dd.get_pattern_turfs(src, user)

	. = ..()
	if(. != ITEM_INTERACT_SUCCESS || !length(extra_turfs))
		return

	for(var/turf/closed/mineral/M as anything in extra_turfs)
		if(!ismineralturf(M))
			continue
		if(istype(M, /turf/closed/mineral/strong) && !(ishuman(user) && user.mind?.get_skill_level(/datum/skill/mining) >= SKILL_LEVEL_MASTER))
			continue
		M.gets_drilled(user, exp_multiplier)
		SSblackbox.record_feedback("tally", "pick_used_mining", 1, tool.type)

#undef DRILL_PATTERN_1X1
#undef DRILL_PATTERN_1X3
#undef DRILL_PATTERN_1X6
#undef DRILL_PATTERN_3X2
#undef DRILL_PATTERN_4X2
