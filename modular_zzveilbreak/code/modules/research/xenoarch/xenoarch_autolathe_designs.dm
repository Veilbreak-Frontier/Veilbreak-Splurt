// Adds Tier 1 xenoarchaeology tools, the xenoarchaeology bag, and the xenoarchaeology belt to the autolathe under Tools.
// Keeps Tier 2 advanced tools and the advanced xenoarchaeology bag restricted to Science and Cargo protolathes once unlocked.
/datum/design/xenoarch/tool
	build_type = AUTOLATHE | PROTOLATHE | AWAY_LATHE
	category = list(
		RND_CATEGORY_INITIAL,
		RND_CATEGORY_TOOLS,
		RND_CATEGORY_TOOLS + "/Xenoarchaeology Tools",
	)

/datum/design/xenoarch/tool/advanced
	build_type = PROTOLATHE | AWAY_LATHE
	category = list(
		RND_CATEGORY_TOOLS + "/Xenoarchaeology Tools (Advanced)",
	)

/datum/design/xenoarch/equipment
	build_type = AUTOLATHE | PROTOLATHE | AWAY_LATHE
	category = list(
		RND_CATEGORY_INITIAL,
		RND_CATEGORY_TOOLS,
		RND_CATEGORY_EQUIPMENT + "/Xenoarchaeology Equipment",
	)

/datum/design/xenoarch/equipment/bag_adv
	build_type = PROTOLATHE | AWAY_LATHE
	category = list(
		RND_CATEGORY_EQUIPMENT + "/Xenoarchaeology Equipment",
	)
