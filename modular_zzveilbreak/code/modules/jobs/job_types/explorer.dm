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

	belt = /obj/item/modular_computer/pda/crew/shaftminer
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
		/obj/item/choice_beacon/explorer_weapon_kit = 1,
		/obj/item/choice_beacon/explorer_longarm_kit = 1,
		/obj/item/gun/energy/recharge/kinetic_accelerator = 1,
		/obj/item/extraction_pack = 1,
		/obj/item/knife/combat/survival = 1,
		/obj/item/flashlight/seclite = 1,
		/obj/item/stack/marker_beacon/ten = 1,
	)

	box = /obj/item/storage/box/survival/mining
	chameleon_extras = /obj/item/gun/energy/recharge/kinetic_accelerator
	wintercoat = /obj/item/clothing/suit/hooded/wintercoat/miner

/obj/item/choice_beacon/explorer_weapon_kit
	name = "expeditionary handgun delivery beacon"
	desc = "A single-use Nanotrasen expeditionary requisition beacon. Activate in hand to call down an off-station handgun fitted with an outback firing pin."
	company_source = "Nanotrasen Expeditionary Logistics"
	company_message = span_bold("Supply pod incoming, please stand back from the landing site.")

/obj/item/choice_beacon/explorer_weapon_kit/generate_display_names()
	return list(
		"Murphy Service Pistol (9mm)" = /obj/item/gun/ballistic/automatic/pistol/sec_glock,
		"Eland Revolver (.35 Sol)" = /obj/item/gun/ballistic/revolver/sol,
		"Plasma Projector" = /obj/item/gun/ballistic/automatic/pistol/plasma_thrower,
		"12 Gauge Revolver" = /obj/item/gun/ballistic/revolver/shotgun_revolver,
	)

/obj/item/choice_beacon/explorer_weapon_kit/spawn_option(choice_path, mob/living/user)
	var/turf/target_turf = get_turf(user)
	var/obj/item/gun/spawned_gun = new choice_path()
	if(spawned_gun.pin)
		qdel(spawned_gun.pin)
	var/obj/item/firing_pin/explorer/outback_pin = new()
	outback_pin.gun_insert(new_gun = spawned_gun, starting = TRUE)

	var/list/pod_contents = list(spawned_gun)
	if(istype(spawned_gun, /obj/item/gun/ballistic/automatic/pistol/sec_glock))
		pod_contents += new /obj/item/ammo_box/magazine/security()
	else if(istype(spawned_gun, /obj/item/gun/ballistic/revolver/sol))
		pod_contents += new /obj/item/ammo_box/c35sol()
	else if(istype(spawned_gun, /obj/item/gun/ballistic/automatic/pistol/plasma_thrower))
		pod_contents += new /obj/item/ammo_box/magazine/recharge/plasma_battery()
	else if(istype(spawned_gun, /obj/item/gun/ballistic/revolver/shotgun_revolver))
		pod_contents += new /obj/item/ammo_box/advanced/s12gauge/bean()

	podspawn(list(
		"target" = target_turf,
		"style" = /datum/pod_style/centcom,
		"spawn" = pod_contents,
	))

/obj/item/choice_beacon/explorer_longarm_kit
	name = "expeditionary longarm delivery beacon"
	desc = "A single-use Nanotrasen expeditionary requisition beacon. Activate in hand to call down an off-station longarm fitted with an outback firing pin."
	company_source = "Nanotrasen Expeditionary Logistics"
	company_message = span_bold("Supply pod incoming, please stand back from the landing site.")

/obj/item/choice_beacon/explorer_longarm_kit/generate_display_names()
	return list(
		"Woodstock Shotgun (12g)" = /obj/item/gun/ballistic/shotgun/riot,
		"Double-Barreled Shotgun (12g)" = /obj/item/gun/ballistic/shotgun/doublebarrel,
		"MP-S5 VIG (9x17mm)" = /obj/item/gun/ballistic/automatic/mps5,
		"Miecz SMG" = /obj/item/gun/ballistic/automatic/miecz,
		"NTS-24 \"Bulwark\" (6.8mm)" = /obj/item/gun/ballistic/automatic/bulwark,
		"Carwo-Cawil Battle Rifle (.40 Sol)" = /obj/item/gun/ballistic/automatic/sol_rifle,
		"Rengo Precision Rifle (.310)" = /obj/item/gun/ballistic/rifle/boltaction/sporterized,
		"Sakhno Precision Rifle (.310)" = /obj/item/gun/ballistic/rifle/boltaction,
		"Allstar SC-1 Laser Carbine" = /obj/item/gun/energy/laser,
		"Heroic Laser Musket" = /obj/item/gun/energy/laser/musket/prime,
	)

/obj/item/choice_beacon/explorer_longarm_kit/spawn_option(choice_path, mob/living/user)
	var/turf/target_turf = get_turf(user)
	var/obj/item/gun/spawned_gun = new choice_path()
	if(spawned_gun.pin)
		qdel(spawned_gun.pin)
	var/obj/item/firing_pin/explorer/outback_pin = new()
	outback_pin.gun_insert(new_gun = spawned_gun, starting = TRUE)

	var/list/pod_contents = list(spawned_gun)
	if(istype(spawned_gun, /obj/item/gun/ballistic/shotgun/riot) || istype(spawned_gun, /obj/item/gun/ballistic/shotgun/doublebarrel))
		pod_contents += new /obj/item/ammo_box/advanced/s12gauge/bean()
	else if(istype(spawned_gun, /obj/item/gun/ballistic/automatic/mps5))
		pod_contents += new /obj/item/ammo_box/magazine/mps5()
	else if(istype(spawned_gun, /obj/item/gun/ballistic/automatic/miecz))
		pod_contents += new /obj/item/ammo_box/magazine/miecz()
	else if(istype(spawned_gun, /obj/item/gun/ballistic/automatic/bulwark))
		pod_contents += new /obj/item/ammo_box/magazine/c68()
	else if(istype(spawned_gun, /obj/item/gun/ballistic/automatic/sol_rifle))
		pod_contents += new /obj/item/ammo_box/magazine/c40sol_rifle/standard()
	else if(istype(spawned_gun, /obj/item/gun/ballistic/rifle/boltaction/sporterized) || istype(spawned_gun, /obj/item/gun/ballistic/rifle/boltaction))
		pod_contents += new /obj/item/ammo_box/speedloader/strilka310()
		pod_contents += new /obj/item/ammo_box/speedloader/strilka310()

	podspawn(list(
		"target" = target_turf,
		"style" = /datum/pod_style/centcom,
		"spawn" = pod_contents,
	))

/obj/effect/landmark/start/explorer
	name = JOB_EXPLORER
	icon_state = "Shaft Miner"

#undef JOB_EXPLORER
