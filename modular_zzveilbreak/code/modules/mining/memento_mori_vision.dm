#define TRAIT_MEMENTO_MORI "memento_mori_active"
#define TRAIT_MEMENTO_TUNNEL_VISION "memento_mori_tunnel_vision"

/obj/item/clothing/neck/necklace/memento_mori/memento(mob/living/carbon/human/user)
	. = ..()
	if(active_owner == user)
		ADD_TRAIT(user, TRAIT_MEMENTO_MORI, CLOTHING_TRAIT)
		user.update_damage_hud()

/obj/item/clothing/neck/necklace/memento_mori/mori()
	var/mob/living/carbon/human/stored_owner = active_owner
	. = ..()
	if(stored_owner && !QDELETED(stored_owner))
		REMOVE_TRAIT(stored_owner, TRAIT_MEMENTO_MORI, CLOTHING_TRAIT)
		if(HAS_TRAIT(stored_owner, TRAIT_MEMENTO_TUNNEL_VISION))
			REMOVE_TRAIT(stored_owner, TRAIT_MEMENTO_TUNNEL_VISION, CLOTHING_TRAIT)
			stored_owner.client?.view_size?.resetToDefault()

// At extreme damage (health <= -24), Memento Mori wearers lose peripheral vision down to
// a 3-tile radius around themselves (7x7 view) instead of pulsing crit overlays, and
// recover full vision automatically once healed.
/mob/living/carbon/update_damage_hud()
	. = ..()
	if(!client)
		return

	if(HAS_TRAIT(src, TRAIT_MEMENTO_MORI) && health <= -24)
		clear_fullscreen("critvision")
		clear_fullscreen("crit")
		if(!HAS_TRAIT(src, TRAIT_MEMENTO_TUNNEL_VISION))
			ADD_TRAIT(src, TRAIT_MEMENTO_TUNNEL_VISION, CLOTHING_TRAIT)
			if(client.view_size)
				var/list/base_view = getviewsize(client.view_size.default)
				client.view_size.setBoth(7 - base_view[1], 7 - base_view[2])
		return

	if(HAS_TRAIT(src, TRAIT_MEMENTO_TUNNEL_VISION))
		REMOVE_TRAIT(src, TRAIT_MEMENTO_TUNNEL_VISION, CLOTHING_TRAIT)
		client.view_size?.resetToDefault()

	if(HAS_TRAIT(src, TRAIT_MEMENTO_MORI) && health <= crit_threshold)
		clear_fullscreen("critvision")
		clear_fullscreen("crit")
