//this allows carrying or seeing a stuffed plushie to passively soothe monophobia, and patting it to actively reduce terror buildup
#define PLUSH_MONOPHOBIA_COMFORT_CD (4 SECONDS)
#define PLUSH_MONOPHOBIA_PAT_RELIEF 15

/mob/living/proc/is_vored()
	return istype(loc, /obj/vore_belly)

/mob/living/proc/has_belly_occupants()
	for(var/obj/vore_belly/belly in contents)
		if(LAZYLEN(belly.contents))
			return TRUE
	return FALSE

/datum/terror_handler/simple_source/monophobia/check_condition(seconds_per_tick, terror_buildup)
	. = ..()
	if(!.)
		return 0

	if(owner.is_vored() || owner.has_belly_occupants())
		return 0

	// Anything carried or worn on the owner's person works regardless of darkness or blindness
	for(var/atom/movable/carried as anything in owner.get_all_contents())
		if(istype(carried, /obj/item/toy/plush))
			var/obj/item/toy/plush/plush = carried
			if(plush.stuffed && !istype(plush, /obj/item/toy/plush/plushling) && !istype(plush, /obj/item/toy/plush/cat_annoying))
				return 0
		else if(istype(carried, /obj/item/toy/nyamagotchi))
			var/obj/item/toy/nyamagotchi/cat = carried
			if(cat.alive == 1)
				return 0
		else if(isliving(carried) && carried != owner)
			var/mob/living/M = carried
			if(owner.has_ally(M) || istype(M, /mob/living/basic/pet) || M.ckey)
				return 0

	// Single-pass visual range check (7 tiles normally, 1 tile if blind)
	var/check_radius = owner.is_blind() ? 1 : 7
	var/can_see_dark = (owner.sight & SEE_OBJS)
	for(var/atom/movable/seen in oview(check_radius, owner))
		if(isliving(seen))
			var/mob/living/M = seen
			if(owner.has_ally(M) || istype(M, /mob/living/basic/pet) || M.ckey)
				return 0
		else if(istype(seen, /obj/item/toy/plush))
			var/obj/item/toy/plush/plush = seen
			if(!plush.stuffed || istype(plush, /obj/item/toy/plush/plushling) || istype(plush, /obj/item/toy/plush/cat_annoying))
				continue
			if(can_see_dark || get_dist(owner, plush) <= 1)
				return 0
			var/turf/open/plush_turf = get_turf(plush)
			if(istype(plush_turf) && plush_turf.check_lumcount_above(LIGHTING_TILE_IS_DARK))
				return 0
		else if(istype(seen, /obj/item/toy/nyamagotchi))
			var/obj/item/toy/nyamagotchi/cat = seen
			if(cat.alive == 1)
				return 0

	return .

/obj/item/toy/plush
	COOLDOWN_DECLARE(monophobia_pat_cd)

/obj/item/toy/plush/attack_self(mob/user)
	. = ..()
	if(!stuffed || istype(src, /obj/item/toy/plush/plushling) || istype(src, /obj/item/toy/plush/cat_annoying))
		return
	if(!HAS_TRAIT(user, TRAIT_MONOPHOBIA) || !COOLDOWN_FINISHED(src, monophobia_pat_cd))
		return
	var/datum/component/fearful/fear = user.GetComponent(/datum/component/fearful)
	if(!fear || fear.terror_buildup <= 0)
		return
	COOLDOWN_START(src, monophobia_pat_cd, PLUSH_MONOPHOBIA_COMFORT_CD)
	fear.terror_buildup = max(0, fear.terror_buildup - PLUSH_MONOPHOBIA_PAT_RELIEF)

#undef PLUSH_MONOPHOBIA_COMFORT_CD
#undef PLUSH_MONOPHOBIA_PAT_RELIEF
