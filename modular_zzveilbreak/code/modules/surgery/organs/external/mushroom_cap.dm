// Adjusts the mushroom cap bodypart overlay layer so caps render above hair instead of underneath it.
// Allows mushroom caps to sit cleanly on top of hairstyles (e.g., for jellyfish-like character designs).
/datum/bodypart_overlay/mutant/mushroom_cap
	layers = list(EXTERNAL_ADJACENT = ABOVE_BODY_FRONT_HEAD_LAYER)
