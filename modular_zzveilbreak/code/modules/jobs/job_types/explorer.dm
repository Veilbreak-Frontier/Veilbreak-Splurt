#define JOB_EXPLORER "Explorer"

/datum/id_trim/job/explorer
	assignment = JOB_EXPLORER
	trim_state = "trim_shaftminer"
	department_color = COLOR_CARGO_BROWN
	subdepartment_color = COLOR_SCIENCE_PINK
	sechud_icon_state = SECHUD_SHAFT_MINER
	minimal_access = list(
		ACCESS_AUX_BASE,
		ACCESS_CARGO,
		ACCESS_EVA,
		ACCESS_EXTERNAL_AIRLOCKS,
		ACCESS_GATEWAY,
		ACCESS_MECH_MINING,
		ACCESS_MINERAL_STOREROOM,
		ACCESS_MINING,
		ACCESS_MINING_STATION,
		ACCESS_XENOBIOLOGY,
	)
	extra_access = list(
		ACCESS_BIT_DEN,
		ACCESS_MAINT_TUNNELS,
		ACCESS_RESEARCH,
	)
	template_access = list(
		ACCESS_CHANGE_IDS,
		ACCESS_HOP,
		ACCESS_QM,
	)

/datum/job/explorer
	title = JOB_EXPLORER
	description = "Venture beyond the station into deep space ruins and uncharted \
		sectors to recover artifacts, salvage, and anomalous specimens."
	faction = FACTION_STATION
	total_positions = 3
	spawn_positions = 3
	supervisors = SUPERVISOR_QM
	exp_granted_type = EXP_TYPE_CREW
	config_tag = "EXPLORER"

	outfit = /datum/outfit/job/explorer
	plasmaman_outfit = /datum/outfit/plasmaman/mining
	akula_outfit = /datum/outfit/akula/cargo_technician

	paycheck = PAYCHECK_CREW
	paycheck_department = ACCOUNT_CAR

	mind_traits = list(TRAIT_DETECT_STORM)

	display_order = JOB_DISPLAY_ORDER_BITRUNNER
	bounty_types = CIV_JOB_MINE
	departments_list = list(
		/datum/job_department/cargo,
	)

	alt_titles = list(
		"Explorer",
		"Expeditionary Specialist",
		"Field Researcher",
		"Salvage Diver",
		"Pathfinder",
	)

	family_heirlooms = list(/obj/item/gps/spaceruin, /obj/item/knife/combat/survival)
	rpg_title = "Wayfarer"
	job_flags = STATION_JOB_FLAGS

/datum/outfit/job/explorer
	name = "Explorer"
	jobtype = /datum/job/explorer

	id_trim = /datum/id_trim/job/explorer
	uniform = /obj/item/clothing/under/rank/cargo/miner/lavaland
	suit = /obj/item/clothing/suit/hooded/explorer
	suit_store = /obj/item/tank/internals/oxygen
	mask = /obj/item/clothing/mask/gas/explorer
	internals_slot = ITEM_SLOT_SUITSTORE

	belt = /obj/item/modular_computer/pda/shaftminer
	ears = /obj/item/radio/headset/headset_cargo/mining
	gloves = /obj/item/clothing/gloves/color/black
	shoes = /obj/item/clothing/shoes/workboots/mining
	l_pocket = /obj/item/reagent_containers/hypospray/medipen/survival
	r_pocket = /obj/item/gps/spaceruin

	backpack = /obj/item/storage/backpack/explorer
	satchel = /obj/item/storage/backpack/satchel/explorer
	duffelbag = /obj/item/storage/backpack/duffelbag/explorer
	messenger = /obj/item/storage/backpack/messenger/explorer

	backpack_contents = list(
		/obj/item/gun/energy/recharge/kinetic_accelerator = 1,
		/obj/item/extraction_pack = 1,
		/obj/item/knife/combat/survival = 1,
		/obj/item/flashlight/seclite = 1,
		/obj/item/stack/marker_beacon/ten = 1,
	)

	box = /obj/item/storage/box/survival/mining
	chameleon_extras = /obj/item/gun/energy/recharge/kinetic_accelerator
	wintercoat = /obj/item/clothing/suit/hooded/wintercoat/miner

/obj/effect/landmark/start/explorer
	name = JOB_EXPLORER
	icon_state = "Shaft Miner"

#undef JOB_EXPLORER
