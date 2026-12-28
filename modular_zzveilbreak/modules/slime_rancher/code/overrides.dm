// SLIME_RANCHER modular overrides (consolidated from Monkes-Paw#7 master_files)

// lets pathfinding treat pen barriers as walls for whatever they keep in
/datum/can_pass_info
	var/slime_pen_contained = FALSE

/datum/can_pass_info/New(atom/movable/construct_from, list/access, no_id = FALSE, call_depth = 0, multiz_checks = FALSE)
	. = ..()
	if(construct_from)
		slime_pen_contained = is_slime_pen_contained(construct_from)

// penned monkeys have become jaded to getting glomped, and thus are less likely to retaliate
/datum/ai_controller/monkey/on_attacked(datum/source, mob/attacker)
	var/mob/living/basic/slime/slime = astype(attacker)
	if(!slime?.is_ranched())
		return ..()
	if(prob(PENNED_MONKEY_RETALIATE_PROB))
		retaliate(attacker)

// register slime rancher designs on the xenobiology techweb node
/datum/techweb_node/xenobiology/New()
	unlocked_designs |= list(
		/datum/design/board/biomass_recycler,
		/datum/design/board/extract_compressor,
		/datum/design/slime_pen_post,
		/datum/design/slime_rancher_scanner,
		/datum/design/vacuum_pack,
	)
	return ..()

/// How far away a friend can open a slime's command menu from. Same as how far voice commands carry.
#define SLIME_COMMAND_MENU_RANGE 7

// slimes take alt-click orders from across the room, since ur voice doesn't reach into pens
/datum/component/obeys_commands/display_menu(datum/source, mob/living/clicker)
	var/mob/living/living_parent = parent
	if(!isslime(living_parent))
		return ..()
	if(IS_DEAD_OR_INCAP(living_parent) || !clicker.can_perform_action(living_parent, BYPASS_ADJACENCY))
		return
	if(!can_see(living_parent, clicker, SLIME_COMMAND_MENU_RANGE))
		return
	if(!(clicker in living_parent.ai_controller?.blackboard[BB_FRIENDS_LIST]))
		return
	INVOKE_ASYNC(src, PROC_REF(display_radial_menu), clicker)

#undef SLIME_COMMAND_MENU_RANGE

// penned slimes only respond to voice commands if ur in the same pen as them
/datum/pet_command/respond_to_command(mob/living/speaker, speech_args)
	var/mob/living/basic/slime/slime = astype(weak_parent.resolve())
	if(slime?.pen && !(speaker.loc in slime.pen.turfs))
		return
	return ..()

// science bags carry breeding pellets too
/obj/item/storage/bag/xeno/Initialize(mapload)
	. = ..()
	atom_storage.set_holdable(assoc_to_keys(atom_storage.can_hold) + /obj/item/slime_breeding_pellet)

// slime scanners live in the extract fridge
/obj/machinery/smartfridge/extract/post_machine_initialize()
	. = ..()
	for(var/obj/machinery/extract_compressor/compressor in range(COMPRESSOR_LINK_RANGE, src))
		compressor.link_nearest_recycler()

/obj/machinery/smartfridge/extract/wrench_act(mob/living/user, obj/item/tool)
	. = ..()
	if(!.)
		return
	for(var/obj/machinery/extract_compressor/compressor in range(COMPRESSOR_LINK_RANGE, src))
		compressor.link_nearest_recycler()

/obj/machinery/smartfridge/extract/accept_check(obj/item/weapon)
	return ..() || istype(weapon, /obj/item/slime_rancher_scanner)

/obj/machinery/smartfridge/extract/preloaded
	initial_contents = list(/obj/item/slime_extract/grey = 2, /obj/item/slime_rancher_scanner = 2)

// vacuum packs dump into it, and anything it takes can be thrown in
/obj/machinery/smartfridge/extract/proc/can_take(obj/item/thing)
	return !machine_stat && accept_check(thing) && length(contents - component_parts) < max_n_of_items

/obj/machinery/smartfridge/extract/proc/take(obj/item/thing)
	if(!can_take(thing) || !load(thing))
		return FALSE
	SStgui.update_uis(src)
	if(visible_contents)
		update_appearance()
	return TRUE

/obj/machinery/smartfridge/extract/hitby(atom/movable/hitting_atom, skipcatch, hitpush, blocked, datum/thrownthing/throwingdatum)
	if(isitem(hitting_atom) && take(hitting_atom))
		playsound(src, 'sound/items/vacuum/vacuum_ploop.ogg', vol = 40, vary = TRUE)
		return
	return ..()

// Biomass credited when this creature is recycled. Positive values also allow vacuum capture and printing.
/mob/living/basic
	var/biomass_value = 0

// apply slime type visual effect on crossbred extracts
/obj/item/slimecross/Initialize(mapload)
	. = ..()
	var/datum/slime_type/slime_type = GLOB.slime_colors_to_types[colour]
	if(slime_type && slime_type::visual_effect)
		remove_atom_colour(FIXED_COLOUR_PRIORITY)
		add_visual_effect(slime_type::visual_effect)
