/// Extra datum flag so secret special-mutation slimes are excluded from random slime rolls
/datum/slime_type
	/// If TRUE, this slime colour can only be obtained via special mutation conditions
	var/special_only = FALSE

/// Track gold-transformed origin on harvested extracts for 2x cargo export price
/obj/item/slime_extract
	/// TRUE if harvested from a slime carrying SLIME_EFFECT_GOLD
	var/gold_transformed = FALSE

/// Modular xenobiology extensions on /mob/living/basic/slime (transformative effects, special mutations, corecross logging)
/mob/living/basic/slime
	/// Whether this slime has fulfilled criteria for a secret BeeStation special mutation on next split
	var/special_mutation = FALSE
	/// Target /datum/slime_type path when special_mutation is TRUE
	var/datum/slime_type/special_mutation_type
	/// Unforced burn damage absorbed during the current Life tick (used for Crimson mutation)
	var/burn_damage_stored = 0
	/// Weakref to the mob who applied a light-pink transformative extract
	var/datum/weakref/transform_master_ref
	/// Whether a light-pink transformative ghost poll is currently active
	var/offering_transform_sentience = FALSE
	/// Innate teleport action from bluespace transformative extract
	var/datum/action/innate/slime/teleport/transform_teleport_action
	/// Innate slimeperson evolution action from green transformative extract
	var/datum/action/innate/slime/jelly_evolve/transform_evolve_action

/mob/living/basic/slime/Destroy()
	QDEL_NULL(transform_teleport_action)
	QDEL_NULL(transform_evolve_action)
	transform_master_ref = null
	return ..()

/mob/living/basic/slime/proc/grant_transform_bluespace_action()
	if(!transform_teleport_action)
		transform_teleport_action = new(src)
		transform_teleport_action.Grant(src)

/mob/living/basic/slime/proc/grant_transform_green_action()
	if(!transform_evolve_action)
		transform_evolve_action = new(src)
		transform_evolve_action.Grant(src)

/mob/living/basic/slime/proc/apply_inherited_transform_effects()
	if(transformeffects & SLIME_EFFECT_METAL)
		maxHealth = round(maxHealth * 1.3)
		health = maxHealth
	if(transformeffects & SLIME_EFFECT_SEPIA)
		add_movespeed_modifier(/datum/movespeed_modifier/slime_transformative_sepia)
	if(transformeffects & SLIME_EFFECT_PINK)
		grant_language(/datum/language/common, ALL, LANGUAGE_ATOM)
		var/datum/language_holder/holder = get_language_holder()
		holder.selected_language = /datum/language/common
	if(transformeffects & SLIME_EFFECT_BLUESPACE)
		grant_transform_bluespace_action()
	if(transformeffects & SLIME_EFFECT_GREEN)
		grant_transform_green_action()
	if(transformeffects & SLIME_EFFECT_LIGHT_PINK)
		var/mob/living/master = transform_master_ref?.resolve()
		if(master)
			befriend(master)
		INVOKE_ASYNC(src, PROC_REF(offer_transform_sentience))
	regenerate_icons()

/// Polls ghosts to possess a light-pink transformed slime loyal to its applier
/mob/living/basic/slime/proc/offer_transform_sentience()
	if(offering_transform_sentience || QDELETED(src) || ckey || stat == DEAD)
		return
	offering_transform_sentience = TRUE
	var/mob/living/master = transform_master_ref?.resolve()
	var/master_text = master ? " under the command of [span_danger(master.real_name)]" : ""
	var/mob/chosen_ghost = SSpolling.poll_ghosts_for_target(
		question = "A supernatural force invites a soul to possess [span_notice(name)][master_text]!",
		check_jobban = ROLE_SENTIENCE,
		poll_time = 20 SECONDS,
		checked_target = src,
		ignore_category = POLL_IGNORE_SENTIENCE_POTION,
		alert_pic = src,
		role_name_text = "possessed slime",
		chat_text_border_icon = src,
	)
	offering_transform_sentience = FALSE
	if(isnull(chosen_ghost) || QDELETED(src) || ckey || stat == DEAD)
		return
	PossessByPlayer(chosen_ghost.key)
	if(master && !QDELETED(master))
		mind?.enslave_mind_to_creator(master)
		copy_languages(master, LANGUAGE_MASTER)
	mind?.add_antag_datum(/datum/antagonist/sentient_creature)

/// Exclude special_only slime types from random rolls, and swap icon sheet automatically
/mob/living/basic/slime/proc/pick_normal_slime_type(exclude_rainbow = FALSE)
	var/list/candidates = list()
	for(var/datum/slime_type/stype as anything in subtypesof(/datum/slime_type))
		if(initial(stype.special_only))
			continue
		if(exclude_rainbow && stype == /datum/slime_type/rainbow)
			continue
		candidates += stype
	return pick(candidates)

/mob/living/basic/slime/set_slime_type(new_type = SLIME_TYPE_RANDOM)
	if(new_type == SLIME_TYPE_RANDOM)
		new_type = pick_normal_slime_type(exclude_rainbow = FALSE)
	return ..(new_type)

/mob/living/basic/slime/regenerate_icons()
	if(slime_type?.special_only)
		icon = 'modular_zzveilbreak/icons/mob/slimes_special.dmi'
	else if(icon == 'modular_zzveilbreak/icons/mob/slimes_special.dmi')
		icon = 'icons/mob/simple/slimes.dmi'
	. = ..()
	if(transformeffects & SLIME_EFFECT_BLACK)
		alpha = 64
	else if(!slime_type?.transparent)
		alpha = 255

/// Adamantine brute resistance & Crimson burn tracking
/mob/living/basic/slime/adjust_brute_loss(amount, updating_health = TRUE, forced = FALSE, required_bodytype)
	if(amount > 0 && !forced && (transformeffects & SLIME_EFFECT_ADAMANTINE))
		amount *= 0.5
	return ..(amount, updating_health, forced, required_bodytype)

/mob/living/basic/slime/adjust_fire_loss(amount, updating_health = TRUE, forced = FALSE, required_bodytype)
	if(!forced && amount != 0)
		burn_damage_stored += abs(amount)
	return ..(amount, updating_health, forced, required_bodytype)

/// Dark blue water resistance
/mob/living/basic/slime/apply_water()
	if(transformeffects & SLIME_EFFECT_DARK_BLUE)
		adjust_brute_loss(rand(7, 10))
		discipline_slime()
		return
	return ..()

/// Silver stops feeding; Redgrub infestation blocks splitting/evolving via amount_grown cap
/mob/living/basic/slime/can_feed_on(mob/living/meal, silent = FALSE, check_adjacent = FALSE, check_friendship = FALSE)
	if(transformeffects & SLIME_EFFECT_SILVER)
		if(!silent)
			balloon_alert(src, "no need to feed!")
		return FALSE
	return ..()

/// Dark Green special mutation trigger: Green slime starts feeding on grass floor
/mob/living/basic/slime/start_feeding(mob/living/target_mob)
	. = ..()
	if(buckled == target_mob && slime_type?.type == /datum/slime_type/green && istype(get_turf(target_mob), /turf/open/floor/grass) && !special_mutation)
		special_mutation = TRUE
		special_mutation_type = /datum/slime_type/darkgreen
		target_mob.visible_message(span_danger("[name] absorbs vitality from the surrounding grass, its green membrane darkening at the touch!"))

/// Cobalt special mutation trigger: Gold slime exposed to high gravity (> STANDARD_GRAVITY)
/mob/living/basic/slime/refresh_gravity()
	. = ..()
	if(!QDELETED(src) && slime_type?.type == /datum/slime_type/gold && !special_mutation && has_gravity() > STANDARD_GRAVITY)
		special_mutation = TRUE
		special_mutation_type = /datum/slime_type/cobalt
		visible_message(span_danger("[src] shudders under the intense gravity, flecks of cobalt blue swirling in its membrane!"))

/// Dark Grey special mutation trigger: Pink slime fed a regenerative monster core
/mob/living/basic/slime/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/organ/monster_core/regenerative_core) && !IS_UNCONSCIOUS_OR_CRIT(src) && slime_type?.type == /datum/slime_type/pink)
		to_chat(user, span_warning("[src] absorbs [tool], its pink cytoplasm darkening to an ominous grey!"))
		special_mutation = TRUE
		special_mutation_type = /datum/slime_type/darkgrey
		qdel(tool)
		return ITEM_INTERACT_SUCCESS
	return ..()

/// Life hooks: Purple regen, Rainbow color shift, Bluespace AI blink, Crimson fire trigger
/mob/living/basic/slime/Life(seconds_per_tick = SSMOBS_DT)
	. = ..()
	if(QDELETED(src) || stat == DEAD)
		return

	if((transformeffects & SLIME_EFFECT_PURPLE) && SPT_PROB(16, seconds_per_tick))
		adjust_brute_loss(-0.75 * seconds_per_tick)

	if((transformeffects & SLIME_EFFECT_RAINBOW) && SPT_PROB(5, seconds_per_tick))
		set_slime_type(pick_normal_slime_type(exclude_rainbow = FALSE))

	if(!client && !buckled && !HAS_TRAIT(src, TRAIT_STASIS) && (transformeffects & SLIME_EFFECT_BLUESPACE) && powerlevel >= SLIME_MEDIUM_POWER)
		var/atom/hunt_target = ai_controller?.blackboard[BB_CURRENT_HUNTING_TARGET] || ai_controller?.blackboard[BB_CURRENT_TARGET]
		if(isliving(hunt_target) && get_dist(src, hunt_target) > 1 && (hunt_target in view(7, src)))
			if(do_teleport(src, get_turf(hunt_target), asoundin = 'sound/effects/phasein.ogg', channel = TELEPORT_CHANNEL_BLUESPACE))
				powerlevel -= SLIME_MEDIUM_POWER

	if(slime_type?.type == /datum/slime_type/red && !special_mutation && burn_damage_stored > 40)
		special_mutation = TRUE
		special_mutation_type = /datum/slime_type/crimson
		visible_message(span_danger("[src] shudders, its red core deepening into an abyssal crimson!"))
	burn_damage_stored = 0

/// Dark purple plasma-to-oxygen conversion & healing
/mob/living/basic/slime/handle_environment(datum/gas_mixture/environment, seconds_per_tick)
	. = ..()
	if(stat != DEAD && environment && (transformeffects & SLIME_EFFECT_DARK_PURPLE))
		environment.assert_gases(/datum/gas/plasma, /datum/gas/oxygen)
		var/max_convert = (life_stage == SLIME_LIFE_STAGE_ADULT ? 30 : 15) * seconds_per_tick
		var/plas_amt = min(max_convert, environment.moles[/datum/gas/plasma])
		if(plas_amt > 0)
			environment.moles[/datum/gas/plasma] -= plas_amt
			environment.moles[/datum/gas/oxygen] += plas_amt
			environment.garbage_collect()
			if(isopenturf(loc))
				var/turf/open/open_loc = loc
				open_loc.air_update_turf(FALSE, FALSE)
			adjust_brute_loss(-2 * seconds_per_tick)

/// Silver stops nutrition decay; Yellow triples electric charge gain
/mob/living/basic/slime/handle_nutrition(seconds_per_tick = SSMOBS_DT)
	var/old_nutrition = nutrition
	var/old_power = powerlevel
	. = ..()
	if((transformeffects & SLIME_EFFECT_SILVER) && nutrition < old_nutrition && amount_grown >= SLIME_EVOLUTION_THRESHOLD)
		set_nutrition(old_nutrition)
	else if((transformeffects & SLIME_EFFECT_SILVER) && nutrition < old_nutrition && SLIME_GROW_NUTRITION > old_nutrition)
		set_nutrition(old_nutrition)
	if((transformeffects & SLIME_EFFECT_YELLOW) && powerlevel > old_power)
		powerlevel = min(SLIME_MAX_POWER, powerlevel + 2 * (powerlevel - old_power))

/// Orange shock ignition & Red +10% melee damage bonus
/mob/living/basic/slime/on_slime_pre_attack(mob/living/basic/slime/our_slime, atom/target, proximity, modifiers)
	var/old_power = our_slime.powerlevel
	. = ..()
	if(. == COMPONENT_HOSTILE_NO_ATTACK)
		return
	if(isliving(target))
		var/mob/living/living_target = target
		if(iscarbon(living_target) && (our_slime.transformeffects & SLIME_EFFECT_ORANGE) && (our_slime.powerlevel < old_power || living_target.IsKnockdown()))
			living_target.adjust_fire_stacks(3)
			living_target.ignite_mob()
		if(our_slime.transformeffects & SLIME_EFFECT_RED)
			var/bonus = max(1, round(((our_slime.melee_damage_lower + our_slime.melee_damage_upper) * 0.5) * 0.1))
			living_target.apply_damage(bonus, BRUTE, spread_damage = TRUE, wound_bonus = CANT_WOUND)

/// Oil welding-fuel dousing & Red +10% leech damage during feeding
/datum/status_effect/slime_leech/tick(seconds_between_ticks)
	if(!QDELETED(our_slime) && owner && owner.stat != DEAD)
		if(our_slime.transformeffects & SLIME_EFFECT_OIL)
			owner.adjust_fire_stacks(2 * seconds_between_ticks)
		if(our_slime.transformeffects & SLIME_EFFECT_RED)
			owner.adjust_brute_loss(0.3 * seconds_between_ticks)
			owner.adjust_tox_loss(0.15 * seconds_between_ticks)
	return ..()

/// Reproduction: handle special mutations, Cerulean adult cloning, Blue original colour retention, Pyrite random non-rainbow, and full transform inheritance
/mob/living/basic/slime/get_random_mutation()
	if(special_mutation && special_mutation_type)
		return special_mutation_type
	if(transformeffects & SLIME_EFFECT_PYRITE)
		if(prob(mutation_chance))
			return pick_normal_slime_type(exclude_rainbow = TRUE)
		return slime_type.type
	return ..()

/mob/living/basic/slime/reproduce()
	if(IS_UNCONSCIOUS_OR_CRIT(src))
		return ..()
	if(!isopenturf(loc) || life_stage != SLIME_LIFE_STAGE_ADULT || amount_grown < SLIME_EVOLUTION_THRESHOLD)
		return ..()

	var/list/friends_list = list()
	for(var/mob/living/basic/slime/friend in loc)
		if(!QDELETED(friend) && friend != src)
			friends_list += friend
	overcrowded = length(friends_list) >= SLIME_OVERCROWD_AMOUNT
	if(overcrowded)
		balloon_alert(src, "overcrowded!")
		return

	var/turf/drop_loc = drop_location()
	var/list/slime_friends = list()
	for(var/faction_member in get_faction())
		var/mob/living/possible_friend = locate(faction_member) in GLOB.mob_living_list
		if(!QDELETED(possible_friend))
			slime_friends += possible_friend

	// Cerulean transformative: split into 2 adults of the original colour at half nutrition/power
	if((transformeffects & SLIME_EFFECT_CERULEAN) && !special_mutation)
		var/half_nutrition = max(1, floor(nutrition * 0.5))
		var/half_power = floor(powerlevel * 0.5)
		var/mob/living/basic/slime/adult_clone = new(drop_loc, slime_type.type, SLIME_LIFE_STAGE_ADULT)
		adult_clone.transformeffects = transformeffects
		adult_clone.transform_master_ref = transform_master_ref
		adult_clone.apply_inherited_transform_effects()
		adult_clone.set_nutrition(half_nutrition)
		adult_clone.powerlevel = half_power
		adult_clone.mutation_chance = mutation_chance ? clamp(mutation_chance + rand(-5, 5), 0, 100) : 0
		for(var/slime_friend in slime_friends)
			adult_clone.befriend(slime_friend)
		step_away(adult_clone, src)

		set_nutrition(half_nutrition)
		powerlevel = half_power
		amount_grown = 0
		mutator_used = FALSE
		return

	var/original_type = slime_type.type
	var/was_special = special_mutation
	var/new_nutrition = floor(nutrition * 0.9)
	var/new_powerlevel = floor(powerlevel * 0.25)
	var/babies_to_make = (transformeffects & SLIME_EFFECT_GREY) ? 4 : 3
	var/list/created_slimes = list(src)

	for(var/i in 1 to babies_to_make)
		var/baby_type = get_random_mutation()
		var/mob/living/basic/slime/baby = new(drop_loc, baby_type)
		baby.transformeffects = transformeffects
		baby.transform_master_ref = transform_master_ref
		baby.apply_inherited_transform_effects()
		created_slimes += baby
		for(var/slime_friend in slime_friends)
			baby.befriend(slime_friend)
		SSblackbox.record_feedback("tally", "slime_babies_born", 1, baby.slime_type.colour)
		step_away(baby, src)

	set_nutrition(SLIME_STARTING_NUTRITION)
	for(var/mob/living/basic/slime/baby as anything in created_slimes)
		if(ckey)
			baby.set_nutrition(new_nutrition)
		baby.powerlevel = new_powerlevel
		baby.mutation_chance = mutation_chance ? clamp(mutation_chance + rand(-5, 5), 0, 100) : 0

	set_life_stage(SLIME_LIFE_STAGE_BABY)
	if((transformeffects & SLIME_EFFECT_BLUE) && !was_special)
		set_slime_type(original_type)
	else
		set_slime_type(get_random_mutation())
	if(transformeffects & SLIME_EFFECT_METAL)
		maxHealth = round(maxHealth * 1.3)
		health = maxHealth
	special_mutation = FALSE
	special_mutation_type = null
	amount_grown = 0
	mutator_used = FALSE

/// Mark harvested cores with gold_transformed when SLIME_EFFECT_GOLD is active
/mob/living/basic/slime/try_extract_cores(count = 1)
	if(stat != DEAD || count <= 0 || cores < count)
		return FALSE
	var/core_count = min(count, cores)
	var/is_gold_transformed = !!(transformeffects & SLIME_EFFECT_GOLD)
	for(var/i in 1 to core_count)
		var/obj/item/slime_extract/core = new slime_type.core_type(loc)
		core.gold_transformed = is_gold_transformed
		cores--
	regenerate_icons()
	return TRUE

/obj/machinery/processor/slime/process_food(datum/food_processor_process/recipe, atom/movable/what)
	var/mob/living/basic/slime/processed_slime = what
	if(!istype(processed_slime))
		return
	if(processed_slime.stat != DEAD)
		processed_slime.forceMove(drop_location())
		processed_slime.balloon_alert_to_viewers("crawls free")
		return
	var/core_count = processed_slime.cores
	var/extra_cores = rating_amount - 1
	var/is_gold_transformed = !!(processed_slime.transformeffects & SLIME_EFFECT_GOLD)
	for(var/i in 1 to (core_count + extra_cores))
		var/obj/item/slime_extract/item = new processed_slime.slime_type.core_type(drop_location())
		item.gold_transformed = is_gold_transformed
		adjust_item_drop_location(item)
		SSblackbox.record_feedback("tally", "slime_core_harvested", 1, processed_slime.slime_type.colour)
	qdel(what)

/// Log crossbreed creation & notify admins on dangerous crossbreeds (BeeStation parity)
/mob/living/basic/slime/spawn_corecross()
	var/static/list/crossbreeds = subtypesof(/obj/item/slimecross)
	visible_message(span_danger("[src] shudders, its mutated core consuming the rest of its body!"))
	playsound(src, 'sound/effects/magic/smoke.ogg', 50, TRUE)
	var/selected_crossbreed_path
	var/crosspath_dangerous = FALSE
	var/crosspath_name = "crossbred slime extract"
	for(var/crossbreed_path in crossbreeds)
		var/obj/item/slimecross/cross_item = crossbreed_path
		if(initial(cross_item.colour) == slime_type.colour && initial(cross_item.effect) == crossbreed_modification)
			selected_crossbreed_path = cross_item
			crosspath_dangerous = initial(cross_item.dangerous)
			crosspath_name = "[initial(cross_item.effect)] [initial(cross_item.colour)] extract"
			break
	if(selected_crossbreed_path)
		log_game("A [crosspath_name] was created at [AREACOORD(src)] (last touched by [fingerprintslast || "unknown"]).")
		if(crosspath_dangerous)
			message_admins("A dangerous [crosspath_name] was created at [ADMIN_VERBOSEJMP(src)].")
		new selected_crossbreed_path(loc)
	else
		visible_message(span_warning("The mutated core shudders, and collapses into a puddle, unable to maintain its form."))
	qdel(src)
