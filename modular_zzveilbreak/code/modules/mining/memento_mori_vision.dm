// Replaces blinding crit whiteouts/blackouts with a steady peripheral vignette for Memento Mori
// wearers without altering client.view_size or displacing HUD elements.

#define TRAIT_MEMENTO_MORI "memento_mori_active"

/obj/item/clothing/neck/necklace/memento_mori/memento(mob/living/carbon/human/user)
	. = ..()
	if(active_owner == user)
		ADD_TRAIT(user, TRAIT_MEMENTO_MORI, CLOTHING_TRAIT)
		ADD_TRAIT(user, TRAIT_NOCRITOVERLAY, CLOTHING_TRAIT)
		user.update_damage_hud()

/obj/item/clothing/neck/necklace/memento_mori/mori()
	var/mob/living/carbon/human/stored_owner = active_owner
	. = ..()
	if(stored_owner && !QDELETED(stored_owner))
		REMOVE_TRAIT(stored_owner, TRAIT_MEMENTO_MORI, CLOTHING_TRAIT)
		REMOVE_TRAIT(stored_owner, TRAIT_NOCRITOVERLAY, CLOTHING_TRAIT)
		stored_owner.clear_fullscreen("critvision")
		stored_owner.update_damage_hud()

/mob/living/carbon/update_damage_hud()
	. = ..()
	if(!client || !HAS_TRAIT(src, TRAIT_MEMENTO_MORI))
		return

	clear_fullscreen("crit")
	clear_fullscreen("oxy")
	if(health <= -24)
		overlay_fullscreen("critvision", /atom/movable/screen/fullscreen/crit/vision, 2)
		return

	if(health <= crit_threshold)
		overlay_fullscreen("critvision", /atom/movable/screen/fullscreen/crit/vision, 1)
	else
		clear_fullscreen("critvision")

#undef TRAIT_MEMENTO_MORI
