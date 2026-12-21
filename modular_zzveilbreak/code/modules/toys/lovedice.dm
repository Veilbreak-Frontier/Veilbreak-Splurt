// Ports the four Lover's Dice and dice bag from Hyper-Station PR #1594 into modular_zzveilbreak.
// Uses update_icon_blocker and resolves initial special_faces text so examine works before first roll.
/obj/item/storage/pill_bottle/lovedice
	name = "bag of love dice"
	desc = "Contains all the intimate ideas you'll ever need. A game that everyone wins!"
	icon = 'modular_zzveilbreak/icons/obj/lovedice.dmi'
	icon_state = "lovedicebag"
	storage_type = /datum/storage/dice

/obj/item/storage/pill_bottle/lovedice/PopulateContents()
	new /obj/item/dice/lover/d6_gesture(src)
	new /obj/item/dice/lover/d6_location(src)
	new /obj/item/dice/lover/d6_action(src)
	new /obj/item/dice/lover/d6_bodypart(src)

/obj/item/dice/lover
	desc = "A die with six sides to inspire some bedroom action."
	icon = 'modular_zzveilbreak/icons/obj/lovedice.dmi'
	sides = 6
	abstract_type = /obj/item/dice/lover

/obj/item/dice/lover/Initialize(mapload)
	AddElement(/datum/element/update_icon_blocker)
	. = ..()
	if(isnum(result) && length(special_faces) == sides)
		result = special_faces[result]

/obj/item/dice/lover/examine(mob/user)
	. = ..()
	. += span_notice("The top reads [result].")

/obj/item/dice/lover/d6_gesture
	name = "lover's d6 (v1)"
	desc = "A die with six sides to inspire some bedroom action. This one has intimate gestures."
	icon_state = "loved6_1"
	special_faces = list(
		"Let's hug",
		"Let's kiss",
		"Let's play",
		"Let's fuck",
		"Let's wrestle",
		"Let's ?",
	)

/obj/item/dice/lover/d6_location
	name = "lover's d6 (v2)"
	desc = "A die with six sides to inspire some bedroom action. This one has different locations."
	icon_state = "loved6_2"
	special_faces = list(
		"On a chair",
		"On the bed",
		"On the floor",
		"In the closet",
		"In the bathtub",
		"In the ?",
	)

/obj/item/dice/lover/d6_action
	name = "lover's d6 (v3)"
	desc = "A die with six sides to inspire some bedroom action. This one has different actions."
	icon_state = "loved6_3"
	special_faces = list(
		"Caress my",
		"Kiss my",
		"Grab my",
		"Rub my",
		"Tickle my",
		"Surprise!",
	)

/obj/item/dice/lover/d6_bodypart
	name = "lover's d6 (v4)"
	desc = "A die with six sides to inspire some bedroom action. This one has body parts."
	icon_state = "loved6_4"
	special_faces = list(
		"Back",
		"Chest",
		"Face",
		"Ass",
		"Genitals",
		"Surprise!",
	)
