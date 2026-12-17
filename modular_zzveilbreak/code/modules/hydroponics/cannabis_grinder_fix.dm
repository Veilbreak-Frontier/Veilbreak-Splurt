// Keeps all grown produce within grinder weight limits and sets cannabis leaves to TINY so 4 fit in a stock grinder.
/obj/item/food/grown/Initialize(mapload, obj/item/seeds/new_seed)
	. = ..()
	if(w_class > WEIGHT_CLASS_BULKY)
		w_class = WEIGHT_CLASS_BULKY

/obj/item/food/grown/cannabis
	w_class = WEIGHT_CLASS_TINY
