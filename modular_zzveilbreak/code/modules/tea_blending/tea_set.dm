// GAGS Porcelain Teapot, Matching Teacups & Saucers, and Boxed Artisanal Tea Set.

/datum/greyscale_config/porcelain_teapot
	name = "Porcelain Teapot"
	icon_file = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	json_config = 'modular_zzveilbreak/code/modules/GAGS/json_configs/items/teapot.json'

/datum/greyscale_config/porcelain_teacup
	name = "Porcelain Teacup"
	icon_file = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	json_config = 'modular_zzveilbreak/code/modules/GAGS/json_configs/items/teacup.json'

/obj/item/reagent_containers/cup/teapot
	name = "porcelain teapot"
	desc = "A glazed porcelain teapot with a curved pouring spout. Steep loose-leaf tea inside it using a loaded mesh tea infuser, or fill it from a gaiwan to serve guests."
	icon = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	icon_state = "teapot"
	post_init_icon_state = "teapot"
	inhand_icon_state = "teapot"
	lefthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_lefthand.dmi'
	righthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_righthand.dmi'
	greyscale_config = /datum/greyscale_config/porcelain_teapot
	greyscale_colors = "#F7F5EE#7FA892"
	w_class = WEIGHT_CLASS_NORMAL
	volume = 120
	amount_per_transfer_from_this = 20
	possible_transfer_amounts = list(10, 15, 20, 30, 60)

/obj/item/reagent_containers/cup/teapot/celadon
	name = "celadon porcelain teapot"
	greyscale_colors = "#CBE0D4#5E8C73"

/obj/item/reagent_containers/cup/teapot/cobalt
	name = "cobalt-trimmed porcelain teapot"
	greyscale_colors = "#F5F7FA#3E6299"

/obj/item/reagent_containers/cup/teapot/update_icon_state()
	icon_state = (reagents?.has_reagent(/datum/reagent/consumable/drink/custom_blended_tea)) ? "teapot_steaming" : "teapot"
	return ..()

/obj/item/reagent_containers/cup/teacup
	name = "porcelain teacup"
	desc = "A delicate glazed porcelain teacup resting on a matching saucer."
	icon = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	icon_state = "teacup"
	post_init_icon_state = "teacup"
	inhand_icon_state = "teacup"
	lefthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_lefthand.dmi'
	righthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_righthand.dmi'
	greyscale_config = /datum/greyscale_config/porcelain_teacup
	greyscale_colors = "#F7F5EE#7FA892"
	w_class = WEIGHT_CLASS_TINY
	volume = 30
	amount_per_transfer_from_this = 10
	possible_transfer_amounts = list(5, 10, 15, 30)

/obj/item/reagent_containers/cup/teacup/celadon
	name = "celadon porcelain teacup"
	greyscale_colors = "#CBE0D4#5E8C73"

/obj/item/reagent_containers/cup/teacup/cobalt
	name = "cobalt-trimmed porcelain teacup"
	greyscale_colors = "#F5F7FA#3E6299"

/obj/item/reagent_containers/cup/teacup/update_overlays()
	. = ..()
	if(reagents?.total_volume > 0)
		var/mutable_appearance/liquid_overlay = mutable_appearance('modular_zzveilbreak/icons/obj/tea_blending.dmi', "teacup_liquid")
		liquid_overlay.color = mix_color_from_reagents(reagents.reagent_list)
		. += liquid_overlay

// Boxed Porcelain Tea Set (1 Teapot + 4 Matching Teacups + 1 Mesh Tea Infuser)
/obj/item/storage/box/tea_set
	name = "porcelain tea set box"
	desc = "A cushioned presentation box containing a glazed porcelain teapot, four matching teacups with saucers, and a stainless mesh tea infuser."
	illustration = "tea"
	var/teapot_type = /obj/item/reagent_containers/cup/teapot
	var/teacup_type = /obj/item/reagent_containers/cup/teacup

/obj/item/storage/box/tea_set/PopulateContents()
	new teapot_type(src)
	for(var/i in 1 to 4)
		new teacup_type(src)
	new /obj/item/tea_infuser(src)
	new /obj/item/storage/bag/tray/tea_tray(src)

/obj/item/storage/box/tea_set/celadon
	name = "celadon porcelain tea set box"
	teapot_type = /obj/item/reagent_containers/cup/teapot/celadon
	teacup_type = /obj/item/reagent_containers/cup/teacup/celadon

/obj/item/storage/box/tea_set/cobalt
	name = "cobalt porcelain tea set box"
	teapot_type = /obj/item/reagent_containers/cup/teapot/cobalt
	teacup_type = /obj/item/reagent_containers/cup/teacup/cobalt

// Crafting recipes
/datum/crafting_recipe/porcelain_teapot
	name = "Porcelain Teapot"
	result = /obj/item/reagent_containers/cup/teapot
	reqs = list(/obj/item/stack/sheet/glass = 3, /obj/item/stack/sheet/mineral/sandstone = 3)
	time = 4 SECONDS
	category = CAT_MISC

/datum/crafting_recipe/porcelain_teacup
	name = "Porcelain Teacup & Saucer"
	result = /obj/item/reagent_containers/cup/teacup
	reqs = list(/obj/item/stack/sheet/glass = 1, /obj/item/stack/sheet/mineral/sandstone = 1)
	time = 2 SECONDS
	category = CAT_MISC

// Cargo Goodies pack so any crewmember can order a full Porcelain Tea Set with personal credits
/datum/supply_pack/goody/tea_set
	name = "Artisanal Porcelain Tea Set"
	desc = "A cushioned box containing a glazed porcelain teapot, four matching teacups, a mesh tea infuser, and a pre-blended tin of Earl Grey."
	cost = PAYCHECK_CREW * 2
	contains = list(
		/obj/item/storage/box/tea_set/celadon,
		/obj/item/tea_tin/earl_grey,
	)
	crate_type = /obj/structure/closet/crate
	crate_name = "porcelain tea set crate"

/datum/greyscale_config/wooden_tea_tray
	name = "Wooden Tea Serving Tray"
	icon_file = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	json_config = 'modular_zzveilbreak/code/modules/GAGS/json_configs/items/tea_tray.json'

/obj/item/storage/bag/tray/tea_tray
	name = "wooden tea serving tray"
	desc = "A polished wooden tea serving tray with raised handles for carrying teapots, teacups, gaiwans, and tea tins."
	icon = 'modular_zzveilbreak/icons/obj/tea_blending.dmi'
	icon_state = "tea_tray"
	post_init_icon_state = "tea_tray"
	inhand_icon_state = "tea_tray"
	lefthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_lefthand.dmi'
	righthand_file = 'modular_zzveilbreak/icons/mob/inhands/tea_blending_righthand.dmi'
	greyscale_config = /datum/greyscale_config/wooden_tea_tray
	greyscale_colors = "#B68452#7A5230"

/datum/crafting_recipe/wooden_tea_tray
	name = "Wooden Tea Serving Tray"
	result = /obj/item/storage/bag/tray/tea_tray
	reqs = list(/obj/item/stack/sheet/mineral/wood = 2)
	time = 3 SECONDS
	category = CAT_MISC
