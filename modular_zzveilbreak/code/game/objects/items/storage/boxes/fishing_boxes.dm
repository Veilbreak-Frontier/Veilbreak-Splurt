// Replaces the abstract /obj/item/reagent_containers/cup inside fish revival kits with a concrete drinking glass.
// Prevents the fish revival kit box from spawning an abstract cup item.
/obj/item/storage/box/fish_revival_kit/PopulateContents()
	new /obj/item/lazarus_injector(src)
	new /obj/item/reagent_containers/cup/bottle/fishy_reagent(src)
	new /obj/item/reagent_containers/cup/glass/drinkingglass(src)
	new /obj/item/storage/fish_case(src)
	new /obj/item/storage/fish_case(src)
