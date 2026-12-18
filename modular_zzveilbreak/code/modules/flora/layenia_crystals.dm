// Ported Layenia crystal structures from Hyper-Station-13 for mappers and the Rapid Decoration Device (RDD).

/obj/structure/flora/layenia
	name = "layenia crystal"
	desc = "A cluster of translucent, faintly luminescent crystalline spires."
	icon = 'modular_zzveilbreak/icons/obj/flora/layeniasmall.dmi'
	icon_state = "crystals"
	anchored = TRUE
	density = FALSE
	max_integrity = 40
	resistance_flags = FIRE_PROOF
	light_color = "#66e0ff"
	light_range = 2
	light_power = 1.4

/obj/structure/flora/layenia/atom_deconstruct(disassembled = TRUE)
	new /obj/item/shard(loc)
	if(!disassembled)
		new /obj/item/shard(loc)

/obj/structure/flora/layenia/small
	name = "small layenia crystals"
	icon_state = "crystals"

/obj/structure/flora/layenia/small/first
	icon_state = "crystals1"

/obj/structure/flora/layenia/small/second
	icon_state = "crystals2"

/obj/structure/flora/layenia/small/third
	icon_state = "crystals3"

/obj/structure/flora/layenia/small/fourth
	icon_state = "crystals4"

/obj/structure/flora/layenia/small/random/Initialize(mapload)
	. = ..()
	icon_state = pick("crystals", "crystals1", "crystals2", "crystals3", "crystals4")

/obj/structure/flora/layenia/growth
	name = "layenia crystal cluster"
	icon_state = "crystalgrowth"

/obj/structure/flora/layenia/growth/first
	icon_state = "crystalgrowth1"

/obj/structure/flora/layenia/growth/second
	icon_state = "crystalgrowth2"

/obj/structure/flora/layenia/growth/third
	icon_state = "crystalgrowth3"

/obj/structure/flora/layenia/growth/fourth
	icon_state = "crystalgrowth4"

/obj/structure/flora/layenia/growth/random/Initialize(mapload)
	. = ..()
	icon_state = pick("crystalgrowth", "crystalgrowth1", "crystalgrowth2", "crystalgrowth3", "crystalgrowth4")

/obj/structure/flora/layenia/medium
	name = "large layenia crystal formation"
	desc = "A towering formation of humming, translucent crystals radiating a cool azure glow."
	icon = 'modular_zzveilbreak/icons/obj/flora/layeniamedium.dmi'
	icon_state = "crystalgrowth"
	pixel_x = -16
	density = TRUE
	max_integrity = 100
	light_range = 3
	light_power = 1.8

/obj/structure/flora/layenia/medium/first
	icon_state = "crystalgrowth1"

/obj/structure/flora/layenia/medium/second
	icon_state = "crystalgrowth2"

/obj/structure/flora/layenia/medium/third
	icon_state = "crystalgrowth3"

/obj/structure/flora/layenia/medium/random/Initialize(mapload)
	. = ..()
	icon_state = pick("crystalgrowth", "crystalgrowth1", "crystalgrowth2", "crystalgrowth3")

// Plastic RDD crystal decorations for player station decorating
/obj/structure/decoration/crystal
	name = "plastic layenia crystals"
	desc = "A faceted acrylic crystal cluster with a tiny built-in LED."
	icon = 'modular_zzveilbreak/icons/obj/flora/layeniasmall.dmi'
	icon_state = "crystals"
	light_color = "#66e0ff"
	light_range = 2
	light_power = 1.2

/obj/structure/decoration/crystal/first
	icon_state = "crystals1"

/obj/structure/decoration/crystal/second
	icon_state = "crystals2"

/obj/structure/decoration/crystal/third
	icon_state = "crystals3"

/obj/structure/decoration/crystal/fourth
	icon_state = "crystals4"

/obj/structure/decoration/crystal/style_random/Initialize(mapload)
	. = ..()
	icon_state = pick("crystals", "crystals1", "crystals2", "crystals3", "crystals4")

/obj/structure/decoration/crystal/growth
	name = "plastic crystal cluster"
	icon_state = "crystalgrowth"

/obj/structure/decoration/crystal/growth/first
	icon_state = "crystalgrowth1"

/obj/structure/decoration/crystal/growth/second
	icon_state = "crystalgrowth2"

/obj/structure/decoration/crystal/growth/third
	icon_state = "crystalgrowth3"

/obj/structure/decoration/crystal/growth/fourth
	icon_state = "crystalgrowth4"

/obj/structure/decoration/crystal/growth/style_random/Initialize(mapload)
	. = ..()
	icon_state = pick("crystalgrowth", "crystalgrowth1", "crystalgrowth2", "crystalgrowth3", "crystalgrowth4")

/obj/structure/decoration/crystal/medium
	name = "large plastic crystal formation"
	desc = "An oversized decorative acrylic crystal spire with a soft azure glow."
	icon = 'modular_zzveilbreak/icons/obj/flora/layeniamedium.dmi'
	icon_state = "crystalgrowth"
	pixel_x = -16
	light_range = 3
	light_power = 1.5

/obj/structure/decoration/crystal/medium/first
	icon_state = "crystalgrowth1"

/obj/structure/decoration/crystal/medium/second
	icon_state = "crystalgrowth2"

/obj/structure/decoration/crystal/medium/third
	icon_state = "crystalgrowth3"

/obj/structure/decoration/crystal/medium/style_random/Initialize(mapload)
	. = ..()
	icon_state = pick("crystalgrowth", "crystalgrowth1", "crystalgrowth2", "crystalgrowth3")

/proc/veil_register_rdd_crystals()
	var/static/crystals_registered = FALSE
	if(crystals_registered)
		return
	crystals_registered = TRUE
	GLOB.rdd_designs["Crystals"] = list(
		list("name" = "Plastic Layenia Crystals", "path" = /obj/structure/decoration/crystal),
		list("name" = "Plastic Layenia Crystals (Alt)", "path" = /obj/structure/decoration/crystal/first),
		list("name" = "Plastic Layenia Crystals (Alt 2)", "path" = /obj/structure/decoration/crystal/second),
		list("name" = "Plastic Layenia Crystals (Alt 3)", "path" = /obj/structure/decoration/crystal/third),
		list("name" = "Plastic Layenia Crystals (Alt 4)", "path" = /obj/structure/decoration/crystal/fourth),
		list("name" = "Plastic Layenia Crystals (Random)", "path" = /obj/structure/decoration/crystal/style_random),
		list("name" = "Plastic Crystal Cluster", "path" = /obj/structure/decoration/crystal/growth),
		list("name" = "Plastic Crystal Cluster (Alt)", "path" = /obj/structure/decoration/crystal/growth/first),
		list("name" = "Plastic Crystal Cluster (Alt 2)", "path" = /obj/structure/decoration/crystal/growth/second),
		list("name" = "Plastic Crystal Cluster (Alt 3)", "path" = /obj/structure/decoration/crystal/growth/third),
		list("name" = "Plastic Crystal Cluster (Alt 4)", "path" = /obj/structure/decoration/crystal/growth/fourth),
		list("name" = "Plastic Crystal Cluster (Random)", "path" = /obj/structure/decoration/crystal/growth/style_random),
		list("name" = "Large Plastic Crystal Formation", "path" = /obj/structure/decoration/crystal/medium),
		list("name" = "Large Plastic Crystal Formation (Alt)", "path" = /obj/structure/decoration/crystal/medium/first),
		list("name" = "Large Plastic Crystal Formation (Alt 2)", "path" = /obj/structure/decoration/crystal/medium/second),
		list("name" = "Large Plastic Crystal Formation (Alt 3)", "path" = /obj/structure/decoration/crystal/medium/third),
		list("name" = "Large Plastic Crystal Formation (Random)", "path" = /obj/structure/decoration/crystal/medium/style_random),
	)

/datum/asset/spritesheet_batched/rdd/create_spritesheets()
	veil_register_rdd_crystals()
	return ..()

/obj/item/construction/rdd/Initialize(mapload)
	veil_register_rdd_crystals()
	return ..()

/obj/item/construction/rdd/ui_static_data(mob/user)
	veil_register_rdd_crystals()
	return ..()
