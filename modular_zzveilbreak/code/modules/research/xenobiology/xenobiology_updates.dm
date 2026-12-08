/// Shared xenobiology, potion, item, and crossbreed updates (ported from BeeStation)

/// Renaming potion: support renaming non-sentient NPC pets as well as player-controlled mobs (with AFK & chat filter checks)
/obj/item/slimepotion/renaming
	desc = "A potion that allows a being—or its caretaker, if non-sentient—to change what name it presents to the world."

/obj/item/slimepotion/renaming/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	. = ..()
	if(. & ITEM_INTERACT_ANY_BLOCKER)
		return .
	if(!isliving(interacting_with))
		return NONE
	if(being_used)
		to_chat(user, span_warning("[src] is already being offered to someone!"))
		return ITEM_INTERACT_BLOCKING

	var/mob/living/renaming_mob = interacting_with
	being_used = TRUE
	var/renamed = FALSE
	if(!renaming_mob.ckey && !renaming_mob.mind)
		renamed = rename_other(renaming_mob, user)
	else
		renamed = rename_self(renaming_mob, user)
	being_used = FALSE

	if(renamed)
		qdel(src)
		return ITEM_INTERACT_SUCCESS
	return ITEM_INTERACT_BLOCKING

/obj/item/slimepotion/renaming/proc/rename_other(mob/living/target, mob/living/user)
	var/new_name = sanitize_name(tgui_input_text(user, "What would you like to rename [target.real_name] to?", "Input a name", target.real_name, MAX_NAME_LEN, timeout = 2 MINUTES))
	if(QDELETED(src) || QDELETED(target) || QDELETED(user))
		return FALSE
	if(target.stat == DEAD)
		to_chat(user, span_warning("[span_name("[target]")] died while you were choosing [target.p_their()] new name!"))
		return FALSE
	if(!new_name || new_name == target.real_name)
		to_chat(user, span_notice("You decide against renaming [span_name("[target]")] for now."))
		return FALSE
	if(is_ic_filtered(new_name) || is_soft_ic_filtered(new_name))
		to_chat(user, span_warning("The name '[span_name("[new_name]")]' is forbidden!"))
		return FALSE
	if(!target.Adjacent(user))
		to_chat(user, span_warning("[span_name("[target]")] moved away from you while you were choosing [target.p_their()] new name!"))
		return FALSE
	target.visible_message(span_notice("[span_name("[target]")] has a new name, [span_name("[new_name]")]."))
	message_admins("[ADMIN_LOOKUPFLW(user)] used [src] on [ADMIN_LOOKUPFLW(target)], renaming them to [new_name].")
	user.log_message("used [src] on [target] ([target.type]), renaming them into [new_name].", LOG_GAME)
	target.fully_replace_character_name(null, new_name, log_new_name = TRUE)
	return TRUE

/obj/item/slimepotion/renaming/proc/rename_self(mob/living/target, mob/living/user)
	if(!target.client || target.client.is_afk())
		to_chat(user, span_notice("[span_name("[target]")] stares blankly back at you as you offer the potion. Perhaps try again when they're awake?"))
		return FALSE
	to_chat(user, span_notice("You offer [src] to [span_name("[target]")]..."))
	var/new_name = sanitize_name(tgui_input_text(target, "What would you like your name to be?", "Input a name", target.real_name, MAX_NAME_LEN, timeout = 2 MINUTES))
	if(QDELETED(src) || QDELETED(target) || QDELETED(user))
		return FALSE
	if(target.stat == DEAD)
		to_chat(user, span_warning("[span_name("[target]")] died while choosing [target.p_their()] new name!"))
		to_chat(target, span_warning("You died while choosing your new name!"))
		return FALSE
	if(!new_name || new_name == target.real_name)
		to_chat(target, span_notice("You decide against renaming yourself for now."))
		to_chat(user, span_notice("[span_name("[target]")] considers for a bit, but decides against renaming [target.p_them()]self for now."))
		return FALSE
	if(is_ic_filtered(new_name) || is_soft_ic_filtered(new_name))
		to_chat(target, span_warning("The name '[span_name("[new_name]")]' is forbidden!"))
		to_chat(user, span_notice("[span_name("[target]")] considers for a bit, but decides against renaming [target.p_them()]self for now."))
		return FALSE
	if(!target.Adjacent(user))
		to_chat(target, span_warning("You moved away from [span_name("[user]")] while choosing your name!"))
		to_chat(user, span_warning("[span_name("[target]")] moved away from you while choosing [target.p_their()] new name!"))
		return FALSE
	target.visible_message(
		span_notice("[span_name("[target]")] has a new name, [span_name("[new_name]")]."),
		span_notice("Your old name of [span_name("[target.real_name]")] fades away, and your new name [span_name("[new_name]")] anchors itself in your mind."),
	)
	message_admins("[ADMIN_LOOKUPFLW(user)] used [src] on [ADMIN_LOOKUPFLW(target)], letting them rename themselves into [new_name].")
	user.log_message("used [src] on [key_name(target)], letting them rename themselves into [new_name].", LOG_GAME)
	target.fully_replace_character_name(null, new_name, log_new_name = TRUE)
	return TRUE

/// Timefreeze camera: refilling film does not grant unlimited timestops
/obj/item/camera/timefreeze
	var/used = FALSE

/obj/item/camera/timefreeze/on_flash(atom/target, mob/user)
	if(used)
		return
	used = TRUE
	desc = "This camera has seen better days."
	return ..()

/// Mark dangerous crossbreeds for admin notification on creation
/obj/item/slimecross/burning/darkpurple
	dangerous = TRUE

/obj/item/slimecross/burning/bluespace
	dangerous = TRUE

/obj/item/slimecross/burning/gold
	dangerous = TRUE

/obj/item/slimecross/burning/rainbow
	dangerous = TRUE

/obj/item/slimecross/chilling/bluespace
	dangerous = TRUE

/obj/item/slimecross/industrial/oil
	dangerous = TRUE

/obj/item/slimecross/stabilized/oil
	dangerous = TRUE

/// Chilling Bluespace admin logging on mass recall
/obj/item/slimecross/chilling/bluespace/do_effect(mob/user)
	if(length(slimepals))
		log_game("[key_name(user)] began activating [src] at [AREACOORD(user)].")
		message_admins("[ADMIN_LOOKUPFLW(user)] activated [src] at [ADMIN_VERBOSEJMP(user)].")
	return ..()

/// Burning Oil: actual explosion (2, 4, 4)
/obj/item/slimecross/burning/oil/boom()
	explosion(src, devastation_range = 2, heavy_impact_range = 4, light_impact_range = 4, explosion_cause = src)
	qdel(src)

/// Charged Oil: focused high-devastation explosion (3, 2, 1)
/obj/item/slimecross/charged/oil/boom()
	explosion(src, devastation_range = 3, heavy_impact_range = 2, light_impact_range = 1, explosion_cause = src)
	qdel(src)

/// Charged Adamantine: fix base TG runtime & spawn an Adamantine Servant Golem loyal to user
/obj/item/slimecross/charged/adamantine/do_effect(mob/user)
	user.visible_message(span_notice("[src] produces a fully formed adamantine golem shell!"))
	new /obj/effect/mob_spawn/ghost_role/human/golem/servant(get_turf(src), user, /obj/item/stack/sheet/mineral/adamantine)
	qdel(src)

/// Chilling Metal: 5x5 slimewall barrier around user
/obj/item/slimecross/chilling/metal/do_effect(mob/user)
	user.visible_message(span_danger("[src] melts like quicksilver, and surrounds [user] in a wall!"))
	for(var/turf/target_turf as anything in (RANGE_TURFS(2, user) - get_turf(user)))
		new /obj/effect/forcefield/slimewall(target_turf)
	qdel(src)

/// Chilling Black: transform into a random mineral golem type (using TG golem_stack_food_directory)
/obj/item/slimecross/chilling/black
	effect_desc = "Transforms the user into a random mineral type of golem."

/obj/item/slimecross/chilling/black/do_effect(mob/user)
	if(ishuman(user))
		user.visible_message(span_notice("[src] crystallizes along [user]'s skin, turning into metallic mineral scales!"))
		var/mob/living/carbon/human/human_user = user
		human_user.set_species(/datum/species/golem)
		if(length(GLOB.golem_stack_food_directory))
			var/random_mineral = pick(GLOB.golem_stack_food_directory)
			var/datum/golem_food_buff/buff = GLOB.golem_stack_food_directory[random_mineral]
			buff?.apply_effects(human_user)
	qdel(src)

/// Burning Dark Blue & Luminescent Dark Blue: include cryoxadone alongside Veilbreak's regen_jelly
/obj/item/slimecross/burning/darkblue
	effect_desc = "Expels a burst of chilling smoke while filling you with regenerative jelly and cryoxadone."

/obj/item/slimecross/burning/darkblue/do_effect(mob/user)
	user.reagents?.add_reagent(/datum/reagent/medicine/cryoxadone, 10)
	return ..()

/obj/item/slime_extract/darkblue/activate(mob/living/carbon/human/user, datum/species/jelly/luminescent/species, activation_type)
	if(activation_type == SLIME_ACTIVATE_MINOR)
		user.reagents?.add_reagent(/datum/reagent/medicine/cryoxadone, 5)
	return ..()

/// Slimy Boneblade (Burning Green): force 20 + scream on block
/obj/item/melee/arm_blade/slime
	force = 20
	block_chance = 30

/obj/item/melee/arm_blade/slime/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = MELEE_ATTACK, damage_type = BRUTE)
	. = ..()
	if(. && prob(20))
		owner.emote("scream")
