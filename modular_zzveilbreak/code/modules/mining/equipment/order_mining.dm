#define MINING_VOUCHER_POINT_VALUE 1500

/datum/orderable_item/mining/mining_voucher
	purchase_path = /obj/item/mining_voucher
	desc = "A flexible equipment voucher redeemable at any mining equipment vendor for specialized gear sets—including a Minebot Kit, Conscription Kit, Kinetic Crusher, Resonator, Fulton Extraction Pack, or Punching Mitts. Worth 1500 mining points if cashed directly onto an ID card."
	cost_per_order = MINING_VOUCHER_POINT_VALUE

/obj/item/mining_voucher
	desc = "A token to redeem a piece of equipment at a mining equipment vendor. Swipe it against an ID card to redeem it directly for 1500 mining points instead."
	/// Amount of mining points awarded when cashed directly onto an ID card.
	var/point_value = MINING_VOUCHER_POINT_VALUE

/obj/item/mining_voucher/proc/redeem_for_points(obj/item/card/id/id_card, mob/living/user)
	if(!istype(id_card))
		return FALSE
	if(!id_card.registered_account)
		balloon_alert(user, "no linked account!")
		return TRUE
	id_card.registered_account.mining_points += point_value
	balloon_alert(user, "+[point_value] mining points")
	to_chat(user, span_notice("You swipe [src] against [id_card], crediting [point_value] mining points to the linked account."))
	qdel(src)
	return TRUE

/obj/item/mining_voucher/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(isidcard(interacting_with))
		return redeem_for_points(interacting_with, user) ? ITEM_INTERACT_SUCCESS : NONE
	return ..()

/obj/item/mining_voucher/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(isidcard(tool))
		return redeem_for_points(tool, user) ? ITEM_INTERACT_SUCCESS : NONE
	return ..()

#undef MINING_VOUCHER_POINT_VALUE
