/*
 * Resumable hand-knitting system with GAGS yarn balls, yarn bags, knitting needles, and click-clack audio.
 * Projects take 10 minutes (600s) of stitch work, saving progress on the item so crafters can pause and resume anytime.
 */

#define KNITTING_TOTAL_TIME (10 MINUTES)
#define KNITTING_STITCH_INTERVAL (12 SECONDS)

/datum/skill/knitting
	name = "Knitting"
	title = "Knitter"
	desc = "The patient art of turning yarn into warm, hand-crafted garments and plushies."
	modifiers = list(SKILL_SPEED_MODIFIER = list(1, 0.9, 0.8, 0.7, 0.58, 0.46, 0.35))
	skill_item_path = /obj/item/clothing/neck/cloak/skill_reward/knitting

/obj/item/clothing/neck/cloak/skill_reward/knitting
	name = "legendary knitter's cloak"
	desc = "An heirloom shawl cloak woven from shimmering royal plum and spun-gold thread, clasped with miniature birchwood knitting needles. Only awarded to those who have mastered every stitch of the craft."
	icon = 'modular_zzveilbreak/icons/obj/knitting_cloak.dmi'
	worn_icon = 'modular_zzveilbreak/icons/mob/knitting_cloak_worn.dmi'
	icon_state = "knittercloak"
	associated_skill_path = /datum/skill/knitting
	cold_protection = CHEST|GROIN|ARMS
	min_cold_protection_temperature = 200

/obj/item/clothing/neck/cloak/skill_reward/knitting/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/handknitted, "a Legendary Knitter")

/datum/preferences
	var/knitting_skill_exp = 0
	var/knitting_loaded_slot = 0

/datum/preferences/load_character(slot, mob/living/carbon/human/explicit_target_mob)
	knitting_skill_exp = 0
	knitting_loaded_slot = 0
	. = ..()
	if(.)
		var/effective_slot = sanitize_integer(slot || default_slot, 1, max_save_slots, 1)
		knitting_loaded_slot = effective_slot
		var/saved = savefile?.get_entry("character[effective_slot]/knitting_skill_exp")
		if(isnum(saved) && saved > 0)
			knitting_skill_exp = clamp(saved, 0, SKILL_EXP_LEGENDARY * 4)

/datum/preferences/apply_prefs_to(mob/living/carbon/human/character, preview = FALSE, visuals_only = FALSE)
	. = ..()
	if(!preview && !visuals_only && istype(character) && character.mind && knitting_skill_exp > 0)
		character.mind.set_experience(/datum/skill/knitting, knitting_skill_exp, silent = TRUE)

/mob/living/carbon/human/mind_initialize()
	. = ..()
	var/datum/preferences/prefs = client?.prefs
	if(mind && prefs && prefs.knitting_skill_exp > 0)
		mind.set_experience(/datum/skill/knitting, prefs.knitting_skill_exp, silent = TRUE)

/proc/grant_knitting_xp(mob/living/user, amount)
	if(!istype(user) || !user.mind || amount <= 0)
		return
	user.mind.adjust_experience(/datum/skill/knitting, amount)
	var/datum/preferences/prefs = user.client?.prefs
	if(prefs && prefs.knitting_loaded_slot > 0)
		var/new_exp = user.mind.get_skill_exp(/datum/skill/knitting)
		prefs.knitting_skill_exp = new_exp
		prefs.savefile?.set_entry("character[prefs.knitting_loaded_slot]/knitting_skill_exp", new_exp)
		prefs.savefile?.save()

/datum/greyscale_config/yarn_ball
	name = "Ball of Yarn"
	icon_file = 'modular_zzveilbreak/icons/obj/knitting.dmi'
	json_config = 'modular_zzveilbreak/code/modules/GAGS/json_configs/items/yarn_ball.json'

/datum/greyscale_config/yarn_bag
	name = "Yarn Bag"
	icon_file = 'modular_zzveilbreak/icons/obj/knitting.dmi'
	json_config = 'modular_zzveilbreak/code/modules/GAGS/json_configs/items/yarn_bag.json'

/datum/greyscale_config/knitting_work
	name = "In-Progress Knitting"
	icon_file = 'modular_zzveilbreak/icons/obj/knitting.dmi'
	json_config = 'modular_zzveilbreak/code/modules/GAGS/json_configs/items/knitting_work.json'

/datum/knitting_pattern
	var/id
	var/name
	var/obj/item/result_path
	var/color_slots = 1
	var/yarn_cost = 1
	var/icon_preview_file
	var/icon_preview_state

/datum/knitting_pattern/New()
	. = ..()
	if(!icon_preview_file && result_path)
		icon_preview_file = initial(result_path.icon)
	if(!icon_preview_state && result_path)
		icon_preview_state = initial(result_path.icon_state)

/datum/knitting_pattern/scarf
	id = "scarf"
	name = "Knitted Scarf"
	result_path = /obj/item/clothing/neck/scarf
	color_slots = 2
	yarn_cost = 1

/datum/knitting_pattern/large_scarf
	id = "large_scarf"
	name = "Large Knitted Scarf"
	result_path = /obj/item/clothing/neck/large_scarf
	color_slots = 2
	yarn_cost = 2

/datum/knitting_pattern/infinity_scarf
	id = "infinity_scarf"
	name = "Knitted Infinity Scarf"
	result_path = /obj/item/clothing/neck/infinity_scarf
	color_slots = 1
	yarn_cost = 1

/datum/knitting_pattern/beanie
	id = "beanie"
	name = "Knitted Beanie"
	result_path = /obj/item/clothing/head/beanie
	color_slots = 2
	yarn_cost = 1

/datum/knitting_pattern/beret
	id = "beret"
	name = "Knitted Beret"
	result_path = /obj/item/clothing/head/beret
	color_slots = 1
	yarn_cost = 1

/datum/knitting_pattern/cat_mittens
	id = "cat_mittens"
	name = "Knitted Cat Paw Mittens"
	result_path = /obj/item/clothing/gloves/cat
	color_slots = 2
	yarn_cost = 1

/datum/knitting_pattern/sweater_vest
	id = "sweater_vest"
	name = "Knitted Sweater Vest"
	result_path = /obj/item/clothing/accessory/sweatervest
	color_slots = 1
	yarn_cost = 2

/datum/knitting_pattern/sweater
	id = "sweater"
	name = "Knitted Sweater Jacket"
	result_path = /obj/item/clothing/suit/toggle/jacket/sweater
	color_slots = 1
	yarn_cost = 2

/datum/knitting_pattern/big_sweater
	id = "big_sweater"
	name = "Oversized Knit Sweater"
	result_path = /obj/item/clothing/suit/greyscale/sweater
	color_slots = 1
	yarn_cost = 3

/datum/knitting_pattern/big_sweater_bow
	id = "big_sweater_bow"
	name = "Oversized Knit Sweater with Bow"
	result_path = /obj/item/clothing/suit/greyscale/sweater/bow
	color_slots = 2
	yarn_cost = 3

/datum/knitting_pattern/carp_plushie
	id = "carp_plushie"
	name = "Knitted Carp Plushie"
	result_path = /obj/item/toy/plush/carpplushie
	color_slots = 2
	yarn_cost = 1

/datum/knitting_pattern/lizard_plushie
	id = "lizard_plushie"
	name = "Knitted Lizard Plushie"
	result_path = /obj/item/toy/plush/lizard_plushie
	color_slots = 1
	yarn_cost = 1
	icon_preview_file = 'icons/map_icons/items/_item.dmi'
	icon_preview_state = "/obj/item/toy/plush/lizard_plushie"

/datum/knitting_pattern/snake_plushie
	id = "snake_plushie"
	name = "Knitted Snake Plushie"
	result_path = /obj/item/toy/plush/snakeplushie
	color_slots = 2
	yarn_cost = 1

/datum/knitting_pattern/slime_plushie
	id = "slime_plushie"
	name = "Knitted Slime Plushie"
	result_path = /obj/item/toy/plush/slimeplushie
	color_slots = 2
	yarn_cost = 1

GLOBAL_LIST_INIT(knitting_patterns, init_knitting_patterns())

/proc/init_knitting_patterns()
	var/list/patterns = list()
	for(var/pattern_type as anything in subtypesof(/datum/knitting_pattern))
		var/datum/knitting_pattern/pattern = new pattern_type()
		patterns[pattern.id] = pattern
	return patterns

/proc/play_knitting_click_clack(atom/source)
	var/sound_file = pick(
		'sound/items/handling/materials/wood_pick_up.ogg',
		'sound/items/weapons/tap.ogg',
		'sound/items/click.ogg',
	)
	playsound(source, sound_file, 35, vary = TRUE, extrarange = -3)

/obj/item/yarn_ball
	name = "ball of yarn"
	desc = "A tightly wound ball of soft spun yarn. Use knitting needles on it to start a project, or use a crayon or spraycan on it to dye the yarn."
	icon = 'modular_zzveilbreak/icons/obj/knitting.dmi'
	icon_state = "yarn_ball"
	post_init_icon_state = "yarn_ball"
	w_class = WEIGHT_CLASS_TINY
	greyscale_config = /datum/greyscale_config/yarn_ball
	greyscale_colors = "#ECE6DA"
	flags_1 = IS_PLAYER_COLORABLE_1
	var/yarn_color = "#ECE6DA"
	var/yarn_color_name = "cream"
	var/remaining_length = 3
	var/max_length = 3

/obj/item/yarn_ball/Initialize(mapload, new_color, new_color_name)
	if(new_color)
		yarn_color = new_color
		greyscale_colors = new_color
	if(new_color_name)
		yarn_color_name = new_color_name
		name = "[yarn_color_name] ball of yarn"
	return ..()

/obj/item/yarn_ball/examine(mob/user)
	. = ..()
	. += span_notice("It has [remaining_length]/[max_length] lengths of yarn remaining.")

/obj/item/yarn_ball/proc/set_yarn_color(new_color, new_name)
	yarn_color = new_color
	set_greyscale(colors = list(new_color))
	if(new_name)
		yarn_color_name = new_name
		name = "[yarn_color_name] ball of yarn"

/obj/item/yarn_ball/proc/consume_yarn(amount = 1)
	remaining_length -= amount
	if(remaining_length <= 0)
		qdel(src)

/obj/item/yarn_ball/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/toy/crayon))
		var/obj/item/toy/crayon/crayon = tool
		var/new_hex = crayon.paint_color || "#ECE6DA"
		var/color_label = (crayon.crayon_color && crayon.crayon_color != "custom") ? crayon.crayon_color : "dyed"
		set_yarn_color(new_hex, color_label)
		if(istype(crayon, /obj/item/toy/crayon/spraycan))
			playsound(src, 'sound/effects/spray.ogg', 35, TRUE)
		balloon_alert(user, "dyed yarn [color_label]")
		return ITEM_INTERACT_SUCCESS
	if(istype(tool, /obj/item/reagent_containers) && tool.reagents?.total_volume > 0)
		var/dip_color = mix_color_from_reagents(tool.reagents.reagent_list)
		if(dip_color)
			set_yarn_color(dip_color, "dip-dyed")
			playsound(src, 'sound/effects/slosh.ogg', 30, TRUE)
			balloon_alert(user, "dip-dyed yarn!")
			return ITEM_INTERACT_SUCCESS
	return ..()

/obj/item/yarn_ball/crimson
	name = "crimson ball of yarn"
	greyscale_colors = "#B83232"
	yarn_color = "#B83232"
	yarn_color_name = "crimson"

/obj/item/yarn_ball/navy
	name = "navy ball of yarn"
	greyscale_colors = "#2E4A7D"
	yarn_color = "#2E4A7D"
	yarn_color_name = "navy"

/obj/item/yarn_ball/forest
	name = "forest green ball of yarn"
	greyscale_colors = "#356B45"
	yarn_color = "#356B45"
	yarn_color_name = "forest green"

/obj/item/yarn_ball/gold
	name = "mustard gold ball of yarn"
	greyscale_colors = "#D49B2A"
	yarn_color = "#D49B2A"
	yarn_color_name = "mustard gold"

/obj/item/yarn_ball/lavender
	name = "lavender ball of yarn"
	greyscale_colors = "#8E73B8"
	yarn_color = "#8E73B8"
	yarn_color_name = "lavender"

/obj/item/yarn_ball/charcoal
	name = "charcoal ball of yarn"
	greyscale_colors = "#3B3E42"
	yarn_color = "#3B3E42"
	yarn_color_name = "charcoal"

/obj/item/storage/bag/yarn
	name = "yarn bag"
	desc = "A woven drawstring pouch designed to hold balls of yarn, knitting needles, and works-in-progress."
	icon = 'modular_zzveilbreak/icons/obj/knitting.dmi'
	icon_state = "yarn_bag"
	post_init_icon_state = "yarn_bag"
	w_class = WEIGHT_CLASS_SMALL
	greyscale_config = /datum/greyscale_config/yarn_bag
	greyscale_colors = "#B83232#2E4A7D"

/obj/item/storage/bag/yarn/Initialize(mapload)
	. = ..()
	atom_storage.max_slots = 14
	atom_storage.max_total_storage = 28
	atom_storage.max_specific_storage = WEIGHT_CLASS_NORMAL
	atom_storage.allow_quick_gather = TRUE
	atom_storage.set_holdable(list(
		/obj/item/yarn_ball,
		/obj/item/knitting_needles,
		/obj/item/knitting_project,
		/obj/item/stack/sheet/cloth,
		/obj/item/toy/crayon,
	))

/obj/item/storage/bag/yarn/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	refresh_bag_colors()

/obj/item/storage/bag/yarn/Exited(atom/movable/gone, direction)
	. = ..()
	refresh_bag_colors()

/obj/item/storage/bag/yarn/proc/refresh_bag_colors()
	var/list/found_colors = list()
	for(var/obj/item/yarn_ball/ball in contents)
		found_colors += ball.yarn_color
		if(length(found_colors) >= 2)
			break
	var/c1 = length(found_colors) >= 1 ? found_colors[1] : "#ECE6DA"
	var/c2 = length(found_colors) >= 2 ? found_colors[2] : c1
	set_greyscale(colors = list(c1, c2))

/obj/item/storage/bag/yarn/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/knitting_needles))
		var/obj/item/yarn_ball/chosen_ball = locate(/obj/item/yarn_ball) in contents
		if(!chosen_ball)
			balloon_alert(user, "no yarn in bag!")
			return ITEM_INTERACT_SUCCESS
		var/obj/item/knitting_needles/needles = tool
		needles.begin_new_project(chosen_ball, user)
		refresh_bag_colors()
		return ITEM_INTERACT_SUCCESS
	return ..()

/obj/item/storage/bag/yarn/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(istype(interacting_with, /obj/item/knitting_project))
		var/obj/item/knitting_project/project = interacting_with
		var/obj/item/yarn_ball/accent = null
		for(var/obj/item/yarn_ball/ball in contents)
			if(ball.yarn_color != project.primary_color)
				accent = ball
				break
		if(!accent)
			accent = locate(/obj/item/yarn_ball) in contents
		if(!accent)
			balloon_alert(user, "no yarn in bag!")
			return ITEM_INTERACT_SUCCESS
		project.item_interaction(user, accent, modifiers)
		refresh_bag_colors()
		return ITEM_INTERACT_SUCCESS
	return ..()

/obj/item/storage/bag/yarn/starter
	name = "knitting starter kit"
	desc = "A woven yarn bag pre-stocked with wooden knitting needles and six colorful balls of yarn."
	icon_state = "yarn_bag"

/obj/item/storage/bag/yarn/starter/PopulateContents()
	new /obj/item/knitting_needles(src)
	new /obj/item/yarn_ball(src)
	new /obj/item/yarn_ball/crimson(src)
	new /obj/item/yarn_ball/navy(src)
	new /obj/item/yarn_ball/forest(src)
	new /obj/item/yarn_ball/gold(src)
	new /obj/item/yarn_ball/lavender(src)
	refresh_bag_colors()

/obj/item/knitting_needles
	name = "knitting needles"
	desc = "A pair of smooth wooden knitting needles. Use them on a ball of yarn to begin knitting, or on an in-progress project to continue stitching."
	icon = 'modular_zzveilbreak/icons/obj/knitting.dmi'
	icon_state = "knitting_needles"
	inhand_icon_state = "rods"
	w_class = WEIGHT_CLASS_TINY
	force = 4
	throwforce = 4
	sharpness = SHARP_POINTY

/obj/item/knitting_needles/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(istype(interacting_with, /obj/item/yarn_ball))
		begin_new_project(interacting_with, user)
		return ITEM_INTERACT_SUCCESS
	if(istype(interacting_with, /obj/item/knitting_project))
		var/obj/item/knitting_project/project = interacting_with
		project.work_on_project(user, src)
		return ITEM_INTERACT_SUCCESS
	return ..()

/obj/item/knitting_needles/proc/begin_new_project(obj/item/yarn_ball/yarn, mob/living/user)
	if(QDELETED(yarn) || !istype(user))
		return

	var/list/radial_options = list()
	for(var/pattern_id in GLOB.knitting_patterns)
		var/datum/knitting_pattern/pattern = GLOB.knitting_patterns[pattern_id]
		if(yarn.remaining_length < pattern.yarn_cost)
			continue
		var/datum/radial_menu_choice/choice = new()
		choice.image = image(icon = pattern.icon_preview_file, icon_state = pattern.icon_preview_state)
		choice.info = span_boldnotice("[pattern.name] ([pattern.yarn_cost] yarn)")
		radial_options[pattern_id] = choice

	if(!length(radial_options))
		balloon_alert(user, "not enough yarn left!")
		return

	var/picked_id = show_radial_menu(user, yarn, radial_options, radius = 44, require_near = TRUE)
	if(!picked_id || QDELETED(yarn))
		return

	var/datum/knitting_pattern/chosen = GLOB.knitting_patterns[picked_id]
	if(!chosen || yarn.remaining_length < chosen.yarn_cost)
		return

	var/primary_col = yarn.yarn_color
	var/primary_name = yarn.yarn_color_name
	yarn.consume_yarn(chosen.yarn_cost)

	var/obj/item/knitting_project/project = new(user.drop_location(), chosen, primary_col, primary_name)
	user.put_in_hands(project)
	play_knitting_click_clack(user)
	to_chat(user, span_notice("You cast on [chosen.yarn_cost] length(s) of [primary_name] yarn and begin knitting \a [lowertext(chosen.name)]. Hold your knitting needles and use the swatch in-hand (or click it with the needles) to continue."))
	if(chosen.color_slots > 1)
		to_chat(user, span_notice("Tip: Use another ball of yarn on [project] before finishing to add a contrasting stripe or accent color!"))

/obj/item/knitting_project
	name = "in-progress knitting"
	desc = "A work-in-progress knitted swatch. Hold knitting needles in your other hand and use this in-hand, or click it with knitting needles, to stitch. Use wirecutters to unravel it back into yarn."
	icon = 'modular_zzveilbreak/icons/obj/knitting.dmi'
	icon_state = "knitting_work"
	post_init_icon_state = "knitting_work"
	w_class = WEIGHT_CLASS_SMALL
	greyscale_config = /datum/greyscale_config/knitting_work
	greyscale_colors = "#ECE6DA#ECE6DA"
	var/datum/knitting_pattern/pattern
	var/primary_color = "#ECE6DA"
	var/primary_color_name = "cream"
	var/secondary_color = "#ECE6DA"
	var/has_secondary_color = FALSE
	var/progress_seconds = 0
	var/total_seconds = KNITTING_TOTAL_TIME
	var/currently_knitting = FALSE

/obj/item/knitting_project/Initialize(mapload, datum/knitting_pattern/chosen_pattern, p_color = "#ECE6DA", p_name = "cream")
	. = ..()
	if(chosen_pattern)
		pattern = chosen_pattern
		name = "in-progress [lowertext(chosen_pattern.name)]"
	primary_color = p_color
	primary_color_name = p_name
	secondary_color = p_color
	set_greyscale(colors = list(primary_color, secondary_color))

/obj/item/knitting_project/examine(mob/user)
	. = ..()
	var/pct = clamp(round((progress_seconds / total_seconds) * 100), 0, 100)
	var/remaining = max(0, total_seconds - progress_seconds)
	. += span_notice("Progress: [pct]% complete ([DisplayTimeText(remaining)] of stitching remaining).")
	if(pattern?.color_slots > 1 && !has_secondary_color)
		. += span_notice("You can use another ball of yarn on this to add a secondary stripe/accent color.")

/obj/item/knitting_project/attack_self(mob/user)
	. = ..()
	work_on_project(user)

/obj/item/knitting_project/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/knitting_needles))
		work_on_project(user, tool)
		return ITEM_INTERACT_SUCCESS
	if(istype(tool, /obj/item/yarn_ball))
		if(!pattern || pattern.color_slots <= 1)
			balloon_alert(user, "single-color pattern!")
			return ITEM_INTERACT_SUCCESS
		var/obj/item/yarn_ball/accent_yarn = tool
		secondary_color = accent_yarn.yarn_color
		has_secondary_color = TRUE
		set_greyscale(colors = list(primary_color, secondary_color))
		accent_yarn.consume_yarn(1)
		play_knitting_click_clack(user)
		balloon_alert(user, "added [accent_yarn.yarn_color_name] accent yarn")
		return ITEM_INTERACT_SUCCESS
	if(tool.tool_behaviour == TOOL_WIRECUTTER)
		if(currently_knitting)
			return ITEM_INTERACT_SUCCESS
		balloon_alert(user, "unraveling yarn...")
		if(!tool.use_tool(src, user, 2 SECONDS, volume = 40))
			return ITEM_INTERACT_SUCCESS
		var/obj/item/yarn_ball/recovered = new(user.drop_location(), primary_color, primary_color_name)
		recovered.remaining_length = pattern ? clamp(pattern.yarn_cost, 1, recovered.max_length) : 1
		to_chat(user, span_notice("You snip the cast-off knot and unravel [src] back into \a [recovered]."))
		qdel(src)
		user.put_in_hands(recovered)
		return ITEM_INTERACT_SUCCESS
	return ..()

/obj/item/knitting_project/proc/work_on_project(mob/living/user, obj/item/knitting_needles/needles)
	if(!istype(user) || !pattern)
		return
	if(currently_knitting)
		balloon_alert(user, "already knitting!")
		return

	if(!needles)
		needles = locate(/obj/item/knitting_needles) in user.held_items
	if(!needles)
		balloon_alert(user, "hold knitting needles!")
		return

	currently_knitting = TRUE
	user.visible_message(
		span_notice("[user] begins knitting [src] with a steady click-clack of needles."),
		span_notice("You begin stitching [src]..."),
	)

	while(!QDELETED(src) && !QDELETED(user) && progress_seconds < total_seconds)
		if(user.stat != CONSCIOUS || !(src in user.held_items) || !(needles in user.held_items))
			break

		var/speed_mod = user.mind ? user.mind.get_skill_modifier(/datum/skill/knitting, SKILL_SPEED_MODIFIER) : 1
		var/row_work = min(KNITTING_STITCH_INTERVAL, total_seconds - progress_seconds)
		var/actual_delay = max(1.5 SECONDS, row_work * speed_mod)
		var/sound_timer = addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(play_knitting_click_clack), user), 2.5 SECONDS, TIMER_LOOP | TIMER_STOPPABLE)
		play_knitting_click_clack(user)

		var/completed_row = do_after(user, actual_delay, target = src)
		deltimer(sound_timer)

		if(!completed_row || QDELETED(src) || QDELETED(user))
			var/pct_paused = clamp(round((progress_seconds / total_seconds) * 100), 0, 100)
			balloon_alert(user, "paused at [pct_paused]%")
			break

		progress_seconds = min(total_seconds, progress_seconds + row_work)
		grant_knitting_xp(user, 2.5 * (row_work / KNITTING_STITCH_INTERVAL))
		var/pct_now = clamp(round((progress_seconds / total_seconds) * 100), 0, 100)
		balloon_alert(user, "knitted [pct_now]%")

	currently_knitting = FALSE

	if(!QDELETED(src) && progress_seconds >= total_seconds)
		finish_project(user)

/datum/mood_event/handknitted_cozy
	description = "Wearing cozy hand-knitted clothing feels warm and comforting."
	mood_change = 2

/datum/component/handknitted
	var/crafter_name
	var/gift_note

/datum/component/handknitted/Initialize(new_crafter_name)
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE
	crafter_name = new_crafter_name
	RegisterSignal(parent, COMSIG_ITEM_EQUIPPED, PROC_REF(on_equipped))
	RegisterSignal(parent, COMSIG_ITEM_DROPPED, PROC_REF(on_dropped))
	RegisterSignal(parent, COMSIG_ATOM_ITEM_INTERACTION, PROC_REF(on_item_interaction))
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))

/datum/component/handknitted/proc/on_examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(gift_note)
		examine_list += span_notice("A stitched gift tag reads: \"[gift_note]\"")

/datum/component/handknitted/proc/on_item_interaction(datum/source, mob/living/user, obj/item/tool, list/modifiers)
	SIGNAL_HANDLER
	var/obj/item/garment = parent
	if(istype(tool, /obj/item/pen))
		var/note = tgui_input_text(user, "Write a gift tag message for [garment]:", "Knitted Gift Tag", gift_note, max_length = 80)
		if(!isnull(note) && !QDELETED(garment) && user.is_holding(tool) && user.Adjacent(garment))
			gift_note = trim(note)
			garment.balloon_alert(user, gift_note ? "updated gift tag" : "removed gift tag")
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/yarn_ball))
		if(garment.atom_integrity >= garment.max_integrity)
			garment.balloon_alert(user, "already in mint condition!")
			return ITEM_INTERACT_SUCCESS
		var/obj/item/yarn_ball/yarn = tool
		garment.balloon_alert(user, "darning tears...")
		play_knitting_click_clack(user)
		if(!do_after(user, 3 SECONDS, target = garment))
			return ITEM_INTERACT_SUCCESS
		garment.repair_damage(garment.max_integrity)
		yarn.consume_yarn(1)
		grant_knitting_xp(user, 15)
		garment.balloon_alert(user, "repaired!")
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/toy/crayon/spraycan))
		var/obj/item/toy/crayon/spraycan/spray = tool
		var/new_hex = spray.paint_color || "#ECE6DA"
		if(garment.greyscale_config)
			var/list/cols = garment.greyscale_colors ? splittext(garment.greyscale_colors, "#") : null
			var/count = max(1, (cols ? length(cols) - 1 : 1))
			var/list/new_cols = list()
			for(var/i in 1 to count)
				new_cols += new_hex
			garment.set_greyscale(colors = new_cols)
		else
			garment.add_atom_colour(new_hex, FIXED_COLOUR_PRIORITY)
		playsound(garment, 'sound/effects/spray.ogg', 35, TRUE)
		garment.balloon_alert(user, "re-dyed!")
		return ITEM_INTERACT_SUCCESS

	return NONE

/datum/component/handknitted/proc/on_equipped(datum/source, mob/living/user, slot)
	SIGNAL_HANDLER
	if(!istype(user) || (slot & ITEM_SLOT_HANDS))
		return
	user.add_mood_event("handknitted_cozy", /datum/mood_event/handknitted_cozy)

/datum/component/handknitted/proc/on_dropped(datum/source, mob/living/user)
	SIGNAL_HANDLER
	if(!istype(user))
		return
	for(var/obj/item/worn in user.get_equipped_items())
		if(worn != parent && worn.GetComponent(/datum/component/handknitted))
			return
	user.clear_mood_event("handknitted_cozy")

/obj/item/knitting_project/proc/finish_project(mob/living/user)
	if(!pattern || !istype(user))
		return

	var/turf/spawn_turf = user.drop_location()
	var/obj/item/finished = new pattern.result_path(spawn_turf)
	var/default_name = "hand-knitted [lowertext(initial(finished.name))]"
	var/custom_name = tgui_input_text(user, "Name your finished creation (leave blank for default):", "Finish Knitting", default_name, max_length = MAX_NAME_LEN)
	finished.name = trim(custom_name) || default_name
	finished.desc = "[initial(finished.desc)] Hand-knitted with care by [user.real_name]."
	finished.AddComponent(/datum/component/handknitted, user.real_name)

	if(istype(finished, /obj/item/clothing))
		var/obj/item/clothing/garment = finished
		garment.cold_protection = garment.body_parts_covered
		garment.min_cold_protection_temperature = min(garment.min_cold_protection_temperature || T0C, 240)

	if(finished.greyscale_config)
		var/list/existing_cols = finished.greyscale_colors ? splittext(finished.greyscale_colors, "#") : null
		var/num_channels = max(1, (existing_cols ? length(existing_cols) - 1 : pattern.color_slots))
		if(num_channels >= 3)
			finished.set_greyscale(colors = list(primary_color, secondary_color, secondary_color))
		else if(num_channels == 2)
			if(istype(finished, /obj/item/clothing/neck/scarf) || istype(finished, /obj/item/clothing/head/beanie))
				finished.set_greyscale(colors = list(secondary_color, primary_color))
			else
				finished.set_greyscale(colors = list(primary_color, secondary_color))
		else
			finished.set_greyscale(colors = list(primary_color))
	else
		finished.add_atom_colour(primary_color, FIXED_COLOUR_PRIORITY)

	grant_knitting_xp(user, 25)
	play_knitting_click_clack(user)
	user.visible_message(
		span_notice("[user] ties off the final stitch and finishes knitting \a [finished]!"),
		span_boldnotice("You tie off the final stitch and finish knitting \a [finished]!"),
	)
	qdel(src)
	user.put_in_hands(finished)

// Crafting recipes
/datum/crafting_recipe/knitting_needles_wood
	name = "Knitting Needles (Wood)"
	result = /obj/item/knitting_needles
	reqs = list(
		/obj/item/stack/sheet/mineral/wood = 1,
	)
	time = 3 SECONDS
	category = CAT_MISC

/datum/crafting_recipe/knitting_needles_rods
	name = "Knitting Needles (Metal)"
	result = /obj/item/knitting_needles
	reqs = list(
		/obj/item/stack/rods = 1,
	)
	time = 3 SECONDS
	category = CAT_MISC

/datum/crafting_recipe/yarn_ball_cloth
	name = "Ball of Yarn"
	result = /obj/item/yarn_ball
	reqs = list(
		/obj/item/stack/sheet/cloth = 2,
	)
	time = 4 SECONDS
	category = CAT_MISC

/datum/crafting_recipe/yarn_ball_cotton
	name = "Ball of Yarn (Cotton)"
	result = /obj/item/yarn_ball
	reqs = list(
		/obj/item/stack/sheet/cotton = 2,
	)
	time = 4 SECONDS
	category = CAT_MISC

/datum/crafting_recipe/yarn_ball_wool
	name = "Ball of Yarn (Sheep Wool)"
	result = /obj/item/yarn_ball
	reqs = list(
		/obj/item/stack/sheet/cotton/wool = 1,
	)
	time = 3 SECONDS
	category = CAT_MISC

/datum/crafting_recipe/yarn_ball_durathread
	name = "Ball of Yarn (Durathread)"
	result = /obj/item/yarn_ball/navy
	reqs = list(
		/obj/item/stack/sheet/cotton/durathread = 1,
	)
	time = 4 SECONDS
	category = CAT_MISC

/datum/crafting_recipe/yarn_bag_cloth
	name = "Yarn Bag"
	result = /obj/item/storage/bag/yarn
	reqs = list(
		/obj/item/stack/sheet/cloth = 3,
	)
	time = 5 SECONDS
	category = CAT_MISC

// ClothesMate vending machine additions
/obj/machinery/vending/clothing/Initialize(mapload)
	. = ..()
	if(LAZYLEN(products))
		products[/obj/item/storage/bag/yarn/starter] = 3
		products[/obj/item/storage/bag/yarn] = 3
		products[/obj/item/knitting_needles] = 5
		products[/obj/item/yarn_ball] = 6
		products[/obj/item/yarn_ball/crimson] = 4
		products[/obj/item/yarn_ball/navy] = 4
		products[/obj/item/yarn_ball/forest] = 4
		products[/obj/item/yarn_ball/gold] = 4
		products[/obj/item/yarn_ball/lavender] = 4
		products[/obj/item/yarn_ball/charcoal] = 4


/datum/supply_pack/misc/knitting_supplies
	name = "Knitting & Yarn Supply Crate"
	desc = "Contains two complete knitting starter kits, extra wooden knitting needles, and an assortment of colorful yarn balls."
	cost = 1200
	contains = list(
		/obj/item/storage/bag/yarn/starter = 2,
		/obj/item/knitting_needles = 2,
		/obj/item/yarn_ball = 2,
		/obj/item/yarn_ball/crimson = 2,
		/obj/item/yarn_ball/navy = 2,
		/obj/item/yarn_ball/forest = 2,
		/obj/item/yarn_ball/gold = 2,
		/obj/item/yarn_ball/lavender = 2,
		/obj/item/yarn_ball/charcoal = 2,
	)
	crate_name = "knitting supply crate"
	crate_type = /obj/structure/closet/crate

#undef KNITTING_TOTAL_TIME
#undef KNITTING_STITCH_INTERVAL
