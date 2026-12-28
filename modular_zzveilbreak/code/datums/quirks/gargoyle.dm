/*
 * Gargoyle / Living Statue neutral quirk:
 * - Lets the user channel (3s) to solidify into a wrenchable, draggable stone statue that slowly heals.
 * - Balanced against combat/megafauna cheese: blocked on mining z-levels, blocked for 15s after taking or dealing
 *   damage, interruptible channel, and statue damage transfers back to the user on un-petrifying.
 */

/datum/quirk/gargoyle
	name = "Gargoyle"
	desc = "You can solidify your body into a heavy stone statue at will, slowly mending your wounds while petrified. Others can unanchor and move your statue around."
	value = 0
	quirk_flags = QUIRK_HUMAN_ONLY | QUIRK_PROCESSES
	gain_text = span_notice("You feel a strange longing to perch atop buildings and turn to stone.")
	lose_text = span_notice("The stone curse leaves your body.")
	medical_record_text = "Patient has a tendency to solidify into stone."
	mob_trait = TRAIT_GARGOYLE
	icon = FA_ICON_MONUMENT
	mail_goodies = list(
		/obj/item/chisel = 1,
	)
	var/obj/structure/statue/gargoyle/statue_form
	var/is_channeling = FALSE
	var/next_transform_time = 0
	var/last_combat_time = 0
	var/was_healing = FALSE

/datum/quirk/gargoyle/add(client/client_source)
	var/mob/living/carbon/human/human_holder = quirk_holder
	if(!istype(human_holder))
		return
	var/datum/action/gargoyle_transform/transform_action = new(src)
	transform_action.Grant(human_holder)
	RegisterSignal(human_holder, COMSIG_ATOM_WAS_ATTACKED, PROC_REF(on_combat_activity))
	RegisterSignal(human_holder, COMSIG_MOB_APPLY_DAMAGE, PROC_REF(on_combat_activity))
	RegisterSignal(human_holder, COMSIG_LIVING_UNARMED_ATTACK, PROC_REF(on_combat_activity))

/datum/quirk/gargoyle/remove()
	var/mob/living/carbon/human/human_holder = quirk_holder
	if(statue_form)
		QDEL_NULL(statue_form)
	if(istype(human_holder))
		UnregisterSignal(human_holder, list(
			COMSIG_ATOM_WAS_ATTACKED,
			COMSIG_MOB_APPLY_DAMAGE,
			COMSIG_LIVING_UNARMED_ATTACK,
		))
		var/datum/action/gargoyle_transform/transform_action = locate() in human_holder.actions
		transform_action?.Remove(human_holder)
	return ..()

/datum/quirk/gargoyle/proc/on_combat_activity()
	SIGNAL_HANDLER
	last_combat_time = world.time

/datum/quirk/gargoyle/process(seconds_per_tick)
	. = ..()
	var/mob/living/carbon/human/human_holder = quirk_holder
	if(!istype(human_holder) || !statue_form)
		was_healing = FALSE
		return

	var/needs_heal = FALSE
	if(human_holder.get_brute_loss() > 0 || human_holder.get_fire_loss() > 0)
		human_holder.heal_overall_damage(
			brute = 1.5 * seconds_per_tick,
			burn = 1.5 * seconds_per_tick,
			required_bodytype = ALL,
			forced = TRUE,
		)
		needs_heal = TRUE

	if(human_holder.get_tox_loss() > 0)
		human_holder.adjust_tox_loss(-1.0 * seconds_per_tick, forced = TRUE)
		needs_heal = TRUE

	if(human_holder.get_oxy_loss() > 0)
		human_holder.adjust_oxy_loss(-1.5 * seconds_per_tick, forced = TRUE)
		needs_heal = TRUE

	if(human_holder.blood_volume < BLOOD_VOLUME_NORMAL)
		human_holder.blood_volume = min(human_holder.blood_volume + (3 * seconds_per_tick), BLOOD_VOLUME_NORMAL)
		needs_heal = TRUE

	if(needs_heal)
		was_healing = TRUE
	else
		if(was_healing)
			was_healing = FALSE
			to_chat(human_holder, span_notice("Your stone form finishes knitting your wounds."))
		if(statue_form.atom_integrity < statue_form.max_integrity)
			statue_form.repair_damage(2 * seconds_per_tick)

/datum/action/gargoyle_transform
	name = "Petrify / Unpetrify"
	desc = "Channel to solidify into a stone statue, slowly healing your wounds, or soften back into flesh."
	button_icon = 'icons/mob/actions/actions_spells.dmi'
	button_icon_state = "statue"

/datum/action/gargoyle_transform/Trigger(mob/clicker, trigger_flags)
	. = ..()
	if(!.)
		return

	var/mob/living/carbon/human/human_owner = owner
	if(!istype(human_owner))
		return
	var/datum/quirk/gargoyle/quirk = human_owner.get_quirk(/datum/quirk/gargoyle)
	if(!quirk || quirk.is_channeling)
		return

	if(world.time < quirk.next_transform_time)
		var/remaining = DisplayTimeText(quirk.next_transform_time - world.time)
		human_owner.balloon_alert(human_owner, "wait [remaining]")
		return

	if(quirk.statue_form)
		quirk.is_channeling = TRUE
		human_owner.balloon_alert(human_owner, "softening stone...")
		if(!do_after(human_owner, 2 SECONDS, target = quirk.statue_form, timed_action_flags = IGNORE_USER_LOC_CHANGE))
			quirk.is_channeling = FALSE
			return
		quirk.is_channeling = FALSE
		if(quirk.statue_form)
			QDEL_NULL(quirk.statue_form)
			quirk.next_transform_time = world.time + 15 SECONDS
			human_owner.visible_message(
				span_warning("[human_owner]'s stone shell softens, returning them to flesh!"),
				span_notice("Your stone shell softens, freeing your movement once more."),
			)
		return

	if(!isturf(human_owner.loc))
		human_owner.balloon_alert(human_owner, "need open space!")
		return
	if(human_owner.stat != CONSCIOUS)
		human_owner.balloon_alert(human_owner, "must be conscious!")
		return
	if(is_mining_level(human_owner.z))
		human_owner.balloon_alert(human_owner, "blocked on lavaland!")
		return
	if(world.time - quirk.last_combat_time < 15 SECONDS)
		human_owner.balloon_alert(human_owner, "in combat!")
		return

	quirk.is_channeling = TRUE
	human_owner.visible_message(
		span_warning("[human_owner] begins stiffening into stone..."),
		span_notice("You concentrate on hardening your skin into stone..."),
	)
	if(!do_after(human_owner, 3 SECONDS, target = human_owner))
		quirk.is_channeling = FALSE
		return
	quirk.is_channeling = FALSE

	if(!isturf(human_owner.loc) || human_owner.stat != CONSCIOUS || world.time - quirk.last_combat_time < 15 SECONDS)
		human_owner.balloon_alert(human_owner, "interrupted!")
		return

	var/obj/structure/statue/gargoyle/new_statue = new(human_owner.loc, human_owner)
	quirk.statue_form = new_statue
	quirk.next_transform_time = world.time + 10 SECONDS
	button_icon = 'icons/mob/actions/actions_changeling.dmi'
	button_icon_state = "fleshmend"
	build_all_button_icons()

/obj/structure/statue/gargoyle
	name = "statue"
	desc = "An intricately carved stone statue that looks uncannily lifelike."
	icon = 'icons/obj/art/statue.dmi'
	icon_state = "human_male"
	density = TRUE
	anchored = TRUE
	flags_1 = PREVENT_CONTENTS_EXPLOSION_1
	max_integrity = 200
	var/mob/living/carbon/human/petrified_mob
	var/starting_integrity = 200
	var/shattered = FALSE

/obj/structure/statue/gargoyle/Initialize(mapload, mob/living/carbon/human/target)
	. = ..()
	if(!istype(target))
		return

	petrified_mob = target
	name = "statue of [target.name]"
	if(target.buckled)
		target.buckled.unbuckle_mob(target, force = TRUE)

	dir = target.dir
	pixel_x = target.pixel_x
	pixel_y = target.pixel_y
	layer = target.layer

	icon = null
	icon_state = null
	copy_overlays(target)
	var/list/stone_matrix = list(rgb(77, 77, 77), rgb(150, 150, 150), rgb(28, 28, 28), rgb(0, 0, 0))
	add_atom_colour(stone_matrix, FIXED_COLOUR_PRIORITY)

	target.visible_message(
		span_warning("[target]'s body solidifies completely into stone!"),
		span_notice("Your body solidifies into stone!"),
	)
	target.forceMove(src)
	target.add_traits(list(
		TRAIT_MUTE,
		TRAIT_IMMOBILIZED,
		TRAIT_HANDS_BLOCKED,
		TRAIT_NOBREATH,
		TRAIT_NOHUNGER,
		TRAIT_NOFIRE,
		TRAIT_NOBLOOD,
		TRAIT_GODMODE,
	), STATUE_MUTE)
	target.faction |= FACTION_MIMIC


	starting_integrity = clamp(round(target.health + 100), 50, round(target.maxHealth + 100))
	max_integrity = round(target.maxHealth + 100)
	atom_integrity = starting_integrity

/mob/living/carbon/human/handle_blood(seconds_per_tick)
	if(istype(loc, /obj/structure/statue/gargoyle))
		return
	return ..()

/obj/structure/statue/gargoyle/examine_more(mob/user)
	. = ..()
	if(petrified_mob)
		SEND_SIGNAL(petrified_mob, COMSIG_ATOM_EXAMINE, user, .)

/obj/structure/statue/gargoyle/Exited(atom/movable/gone, direction)
	if(gone == petrified_mob)
		petrified_mob = null
	return ..()

/obj/structure/statue/gargoyle/Destroy()
	if(petrified_mob)
		var/mob/living/carbon/human/restored = petrified_mob
		petrified_mob = null
		if(loc)
			restored.forceMove(loc)
		restored.remove_traits(list(
			TRAIT_MUTE,
			TRAIT_IMMOBILIZED,
			TRAIT_HANDS_BLOCKED,
			TRAIT_NOBREATH,
			TRAIT_NOHUNGER,
			TRAIT_NOFIRE,
			TRAIT_NOBLOOD,
			TRAIT_GODMODE,
		), STATUE_MUTE)
		restored.faction -= FACTION_MIMIC
		restored.dir = dir

		var/taken_damage = max(0, starting_integrity - atom_integrity)
		if(shattered)
			taken_damage = max(taken_damage, 60)
		if(taken_damage > 0)
			restored.take_overall_damage(brute = taken_damage)

		if(pulledby && pulledby.pulling == src)
			INVOKE_ASYNC(pulledby, TYPE_PROC_REF(/atom/movable, start_pulling), restored, supress_message = TRUE)

		var/datum/quirk/gargoyle/quirk = restored.get_quirk(/datum/quirk/gargoyle)
		if(quirk)
			quirk.statue_form = null
			quirk.is_channeling = FALSE
		var/datum/action/gargoyle_transform/transform_action = locate() in restored.actions
		if(transform_action)
			transform_action.button_icon = 'icons/mob/actions/actions_spells.dmi'
			transform_action.button_icon_state = "statue"
			transform_action.build_all_button_icons()
	return ..()

/obj/structure/statue/gargoyle/atom_deconstruct(disassembled)
	shattered = TRUE
	visible_message(span_danger("[src] shatters apart!"))
	qdel(src)

/obj/structure/statue/gargoyle/attackby(obj/item/weapon, mob/living/user, list/modifiers, list/attack_modifiers)
	add_fingerprint(user)
	if(default_unfasten_wrench(user, weapon))
		return TRUE
	if(weapon.tool_behaviour == TOOL_WELDER)
		if(!weapon.tool_start_check(user, amount = 0))
			return FALSE
		user.visible_message(
			span_warning("[user] begins carving into [src] with [weapon]!"),
			span_notice("You begin slicing apart [src]..."),
		)
		if(petrified_mob)
			to_chat(petrified_mob, span_userdanger("You feel scorching heat as [user] slices into your stone shell!"))
		if(weapon.use_tool(src, user, 4 SECONDS, volume = 50))
			user.visible_message(
				span_danger("[user] slices [src] apart!"),
				span_notice("You slice [src] apart!"),
			)
			deconstruct(TRUE)
		return TRUE
	return ..()
