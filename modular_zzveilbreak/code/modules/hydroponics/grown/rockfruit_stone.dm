//this makes peeling rockfruits spawn rough stone chunks usable for stone blocks, floors, and masonry
/obj/item/grown/rockfruit/attack_self(mob/user, modifiers)
	user.show_message(span_notice("You begin peeling the rocky exterior..."))
	if(!do_after(user, 2 SECONDS))
		return
	user.show_message(span_notice("You peel off the rocky shell of the rockfruit, revealing the fruity goodness inside!"))
	balloon_alert(user, "peeled")

	var/obj/item/food/grown/peel_prod = new product(user.loc, new_seed = seed)
	new /obj/item/stack/stone(user.loc)

	qdel(src)
	user.put_in_hands(peel_prod)

/obj/item/food/golem_food/rocks/attack_self(mob/user, modifiers)
	. = ..()
	var/obj/item/stack/stone/stone_chunk = new(get_turf(src))
	balloon_alert(user, "separated into rough stone")
	qdel(src)
	user.put_in_hands(stone_chunk)
