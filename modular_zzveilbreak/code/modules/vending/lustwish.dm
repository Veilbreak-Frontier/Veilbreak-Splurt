// Adds the Chastity Portal Fleshlight & Panties set to the Lustwish Dorms vending machine Toys category.

/obj/machinery/vending/dorms/Initialize(mapload)
	for(var/list/category as anything in zzplurt_product_categories)
		if(category["name"] == "Toys")
			var/list/products = category["products"]
			products[/obj/item/storage/box/portal_fleshlight/locked] = 4
			break
	return ..()
