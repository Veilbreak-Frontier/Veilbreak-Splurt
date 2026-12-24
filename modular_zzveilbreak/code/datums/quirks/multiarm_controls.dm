// Veilbreak adaptation of upstream /tg/station PRs #98078, #98238, and #97789
// for multi-arm hand cycling, vertical pair swapping, safe hand shrinking, and active-pair blocking.

#define COMSIG_KB_MOB_SWAPHANDSVERTICAL_DOWN "keybinding_mob_swaphandsvertical_down"
#define COMSIG_KB_MOB_CYCLEHANDS_DOWN "keybinding_mob_cyclehands_down"

// Override X ("Swap hands") to swap horizontally within the active pair (1<->2, 3<->4, etc.)
/datum/keybinding/mob/swap_hands
	full_name = "Swap hands (Horizontal)"
	description = "Swaps between the left and right hand of your current pair."

/datum/keybinding/mob/swap_hands/down(client/user, turf/target, mousepos_x, mousepos_y)
	var/mob/M = user.mob
	var/other_hand = M.get_inactive_hand_index()
	if(other_hand)
		M.swap_hand(other_hand)
	else
		M.swap_hand()
	return TRUE

// Ensure clicking the HUD Swap Hands button (swap_hand(null)) also swaps horizontally within the active pair
/mob/swap_hand(hand_index, silent = FALSE)
	if(isnull(hand_index) && held_items.len > 2)
		hand_index = get_inactive_hand_index()
	return ..(hand_index, silent)

// Shift+X: Swap vertically between pairs of hands (1/2 <-> 3/4 <-> 5/6 <-> 7/8)
/datum/keybinding/mob/swap_hands_vertical
	hotkey_keys = list("Shift+X")
	name = "swap_hands_vertical"
	full_name = "Swap hands (Vertical)"
	description = "Swaps between your pairs of hands."
	keybind_signal = COMSIG_KB_MOB_SWAPHANDSVERTICAL_DOWN

/datum/keybinding/mob/swap_hands_vertical/down(client/user, turf/target, mousepos_x, mousepos_y)
	. = ..()
	if(.)
		return
	var/mob/M = user.mob
	M.cycle_hand(cycle_dir = 2)
	return TRUE

// Unbound keybind to cycle through every usable hand one by one, skipping wielded offhands
/datum/keybinding/mob/cycle_hands
	hotkey_keys = list(UNBOUND_KEY)
	name = "cycle_hands"
	full_name = "Cycle hands"
	description = "Cycles through all usable hands."
	keybind_signal = COMSIG_KB_MOB_CYCLEHANDS_DOWN

/datum/keybinding/mob/cycle_hands/down(client/user, turf/target, mousepos_x, mousepos_y)
	. = ..()
	if(.)
		return
	var/mob/M = user.mob
	M.cycle_hand(cycle_dir = 1)
	return TRUE

// Cycles hands by `cycle_dir` (1 = sequential, 2 = vertical pair jump), skipping locked/wielded offhand slots
/mob/proc/cycle_hand(cycle_dir = 1, silent = FALSE)
	if(!HAS_TRAIT(src, TRAIT_CAN_HOLD_ITEMS) || held_items.len <= 1)
		return FALSE

	var/start_index = active_hand_index
	var/count = held_items.len
	var/candidate = start_index

	for(var/step in 1 to count)
		candidate = (((candidate - 1 + cycle_dir) % count) + count) % count + 1
		if(candidate == start_index)
			return FALSE
		// Skip the paired offhand if its partner is holding a wielded two-handed item
		var/partner_index = IS_RIGHT_INDEX(candidate) ? (candidate - 1) : (candidate + 1)
		if(partner_index >= 1 && partner_index <= count && partner_index != start_index)
			var/obj/item/partner_item = held_items[partner_index]
			if(partner_item && HAS_TRAIT(partner_item, TRAIT_WIELDED))
				continue
		return swap_hand(candidate, silent = silent)

	return FALSE

// PR #98238: Fix shrinking held_items dropping 1 hand too many (amt instead of amt + 1) and clamp active_hand_index
/mob/change_number_of_hands(amt)
	if(amt < held_items.len)
		for(var/i in held_items.len to (amt + 1) step -1)
			dropItemToGround(held_items[i])
	held_items.len = amt
	if(active_hand_index > amt)
		var/side_offset = IS_RIGHT_INDEX(active_hand_index) ? 0 : 1
		active_hand_index = max(1, amt - side_offset)

	if(!hud_used)
		return

	hud_used.build_hand_slots(update_hud = TRUE)
	var/atom/movable/screen/healthdoll/doll = hud_used.screen_objects[HUD_MOB_HEALTHDOLL]
	if(doll)
		doll.update_body_zones()

// PR #97789: Held shields/weapons only block when held in your active pair of hands
/mob/living/carbon/human/check_block(atom/hit_by, damage, attack_text = "the attack", attack_type = MELEE_ATTACK, armour_penetration = 0, damage_type = BRUTE)
	if(held_items.len <= 2)
		return ..()

	var/active_left = IS_RIGHT_INDEX(active_hand_index) ? (active_hand_index - 1) : active_hand_index
	var/active_right = active_left + 1
	var/list/inactive_held = list()
	for(var/i in 1 to held_items.len)
		if(i == active_left || i == active_right)
			continue
		if(held_items[i])
			inactive_held += held_items[i]

	if(!length(inactive_held))
		return ..()

	// Temporarily hide inactive pairs from held_items during block evaluation so only the active pair blocks
	var/list/saved_held = held_items.Copy()
	for(var/i in 1 to held_items.len)
		if(i != active_left && i != active_right)
			held_items[i] = null
	. = ..()
	held_items = saved_held

// PR #97789 & #98078: Allow catching thrown items in any open hand across all arm pairs
/mob/living/can_catch_item(skip_throw_mode_check = FALSE, try_offhand = FALSE)
	if(HAS_TRAIT(src, TRAIT_HANDS_BLOCKED))
		return FALSE
	if(get_active_held_item())
		if(!try_offhand)
			return FALSE
		var/list/empty_hands = get_empty_held_indexes()
		if(!length(empty_hands) || !swap_hand(empty_hands[1], silent = TRUE))
			return FALSE
	return TRUE

// PR #97789: Cap multi-gun akimbo spread so 4+ guns match the 2-gun spread cap instead of spraying 180 degrees
/obj/item/gun/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0)
	if(bonus_spread > 0 && istype(user) && user.held_items.len > 2)
		var/max_akimbo_spread = max(dual_wield_spread, 84)
		bonus_spread = min(bonus_spread, max_akimbo_spread)
	return ..()
