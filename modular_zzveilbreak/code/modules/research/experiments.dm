/datum/experiment/scanning/voidshard_analysis
	name = "Voidshard Analysis"
	description = "Our understanding of the void will increase, allowing us to build better stock parts."
	exp_tag = "Destructive"
	traits = EXPERIMENT_TRAIT_DESTRUCTIVE
	required_atoms = list(/obj/item/voidshard = 1)
	allowed_experimentors = list(/obj/machinery/destructive_scanner)

/datum/experiment/scanning/points/slime/crossbreed
	name = "Anomalous Crossbreed & Mutation Survey"
	description = "Scan crossbred slime extracts or rare special-mutation extracts to advance xenobiological containment research."
	required_points = 4
	points_reward = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_1_POINTS)
	required_atoms = list(
		/obj/item/slimecross = 1,
		/obj/item/slime_extract/darkgreen = 2,
		/obj/item/slime_extract/cobalt = 2,
		/obj/item/slime_extract/darkgrey = 2,
		/obj/item/slime_extract/crimson = 2,
	)
