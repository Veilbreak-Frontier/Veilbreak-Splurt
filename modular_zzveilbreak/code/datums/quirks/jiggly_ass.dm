// Replaces the abstract /obj/item/food/cake entry in Buns of Thunder's mail_goodies with /obj/item/food/cake/plain.
// Prevents mail from spawning an abstract error-sprite food item when the quirk is selected.
/datum/quirk/jiggly_ass
	mail_goodies = list(
		/obj/item/food/cake/plain = 1,
	)
