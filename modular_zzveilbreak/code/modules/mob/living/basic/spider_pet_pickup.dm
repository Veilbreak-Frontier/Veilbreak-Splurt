// Restores CANPUSH and held/head icon states on duct spiders (and head-wearable small pets
// whose sprites already exist in icons/mob/clothing/head/pets_head.dmi).

/mob/living/basic/spider/maintenance
	status_flags = CANPUSH
	held_state = "maint_spider"
	held_lh = 'icons/mob/inhands/animal_item_lefthand.dmi'
	held_rh = 'icons/mob/inhands/animal_item_righthand.dmi'

/mob/living/basic/axolotl
	held_state = "axolotl"

/mob/living/basic/frog
	held_state = "frog"

/mob/living/basic/lizard
	held_state = "lizard"
