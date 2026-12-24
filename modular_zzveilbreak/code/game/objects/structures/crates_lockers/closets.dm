//Say bye bye to the packing penuts, can set stuff to true if you want them back or just purge the file I guess?
#define LOCKER_FULL -1

/obj/structure/closet
	packable = FALSE
	start_packed = FALSE

/obj/structure/closet/crate
	packable = FALSE

/obj/structure/closet/crate/cardboard
	packable = FALSE

/obj/structure/closet/crate/mail
	packable = FALSE

/obj/structure/closet/get_packed()
	return FALSE

/obj/structure/closet/insert(atom/movable/inserted, mapload = FALSE)
	if(!istype(inserted, /obj/structure/item_pile))
		return ..()
	var/obj/structure/item_pile/pile = inserted
	var/any_inserted = FALSE
	for(var/i = pile.contents.len to 1 step -1)
		var/obj/item/item = pile.contents[i]
		var/res = ..(item, mapload)
		if(res == LOCKER_FULL)
			return LOCKER_FULL
		if(!res)
			break
		any_inserted = TRUE
	return any_inserted

#undef LOCKER_FULL
