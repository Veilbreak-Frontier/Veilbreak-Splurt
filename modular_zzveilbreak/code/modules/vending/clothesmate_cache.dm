// Caches the ClothesMate underwear product list statically so every vending machine doesn't rescan typesof().
/obj/machinery/vending/clothing/Initialize(mapload)
	var/static/list/cached_underwears
	if(!cached_underwears)
		cached_underwears = list()
		for(var/obj/item/clothing/underwear/briefs/briefs in typesof(/obj/item/clothing/underwear/briefs))
			cached_underwears[briefs] = 5

	product_categories += list(
		list(
			"name" = "Underwear",
			"icon" = "socks",
			"products" = cached_underwears,
		),
	)
	return ..()
