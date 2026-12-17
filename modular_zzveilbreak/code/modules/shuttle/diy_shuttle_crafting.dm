// Enables off-station and non-NT shuttle construction via:
// 1. Ancient Protolathe (AWAY_LATHE) support for Shuttle Blueprints and Shuttle Frame Rods.
// 2. Hand-crafting recipe for Shuttle Frame Rods (iron rods + titanium + welder).
// 3. Hand-crafting recipes for Crude Shuttle Blueprints (paper + crayon/spraycan or pen).

/datum/design/shuttle_blueprints
	build_type = PROTOLATHE | AWAY_LATHE
	category = list(
		RND_CATEGORY_INITIAL,
		RND_CATEGORY_TOOLS + RND_SUBCATEGORY_TOOLS_ENGINEERING,
	)

/datum/design/shuttlerods
	build_type = PROTOLATHE | AWAY_LATHE
	category = list(
		RND_CATEGORY_INITIAL,
		RND_CATEGORY_CONSTRUCTION + RND_SUBCATEGORY_CONSTRUCTION_MATERIALS,
	)

/datum/crafting_recipe/diy_shuttle_rods
	name = "Shuttle Frame Rods"
	result = /obj/item/stack/rods/shuttle/five
	reqs = list(
		/obj/item/stack/rods = 5,
		/obj/item/stack/sheet/mineral/titanium = 1,
	)
	tool_behaviors = list(TOOL_WELDER)
	time = 4 SECONDS
	category = CAT_MISC

/datum/crafting_recipe/crude_shuttle_blueprints
	name = "Crude Shuttle Blueprints (Crayon / Spraycan)"
	result = /obj/item/shuttle_blueprints/crude
	reqs = list(
		/obj/item/paper = 1,
		/obj/item/toy/crayon = 1,
	)
	time = 3 SECONDS
	category = CAT_MISC

/datum/crafting_recipe/crude_shuttle_blueprints/pen
	name = "Crude Shuttle Blueprints (Pen)"
	reqs = list(
		/obj/item/paper = 1,
		/obj/item/pen = 1,
	)
