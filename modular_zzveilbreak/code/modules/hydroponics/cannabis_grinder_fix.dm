// Keeps all grown produce within grinder weight limits and sets cannabis leaves to TINY so 4 fit in a stock grinder.
/obj/item/food/grown/Initialize(mapload, obj/item/seeds/new_seed)
	. = ..()
	if(w_class > WEIGHT_CLASS_BULKY)
		w_class = WEIGHT_CLASS_BULKY

/obj/item/food/grown/cannabis
	w_class = WEIGHT_CLASS_TINY

// Prevent dried high-potency cannabis from clearing non-THC reagents or reacting inside the leaf during on_grind().
/obj/item/food/grown/cannabis/on_grind()
	. = SEND_SIGNAL(src, COMSIG_ITEM_ON_GRIND)
	if(!HAS_TRAIT(src, TRAIT_DRIED) || !reagents)
		return
	var/hash_amount = reagents.get_reagent_amount(/datum/reagent/drug/thc)
	if(hash_amount <= 0)
		hash_amount = 0.15 * (seed ? seed.potency : 50)
	reagents.remove_reagent(/datum/reagent/drug/thc, hash_amount)
	var/was_no_react = (reagents.flags & NO_REACT)
	reagents.flags |= NO_REACT
	reagents.add_reagent(/datum/reagent/drug/thc/hash, hash_amount)
	if(!was_no_react)
		reagents.flags &= ~NO_REACT
	return TRUE
