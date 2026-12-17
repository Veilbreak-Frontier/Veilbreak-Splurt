// Adds the Chastity Portal Fleshlight & Panties set and Love Dice bag to the Lustwish Dorms vending machine Toys category.

/obj/machinery/vending/dorms/Initialize(mapload)
	for(var/list/category as anything in zzplurt_product_categories)
		if(category["name"] == "Toys")
			var/list/products = category["products"]
			products[/obj/item/storage/box/portal_fleshlight/locked] = 4
			products[/obj/item/storage/pill_bottle/lovedice] = 4
			break
	return ..()
