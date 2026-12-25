// Expands /obj/item/storage/belt/medbandolier into a multipurpose medic and paramedic bandolier
// supporting Jaws of Recovery, trauma stacks, diagnostics, field surgery tools, and rescue gear.

/datum/storage/belt/medbandolier
	max_slots = 16
	max_specific_storage = WEIGHT_CLASS_NORMAL
	max_total_storage = 40
	exception_max = 1
	silent = TRUE

/datum/storage/belt/medbandolier/New(atom/parent, max_slots, max_specific_storage, max_total_storage, rustle_sound, remove_rustle_sound)
	. = ..()
	set_holdable(
		can_hold_list = list(
			/obj/item/bonesetter,
			/obj/item/cautery,
			/obj/item/dnainjector,
			/obj/item/extinguisher/mini,
			/obj/item/flashlight,
			/obj/item/healthanalyzer,
			/obj/item/hemostat,
			/obj/item/hypospray,
			/obj/item/implanter,
			/obj/item/pinpointer/crew,
			/obj/item/radio,
			/obj/item/reagent_containers/applicator/pill,
			/obj/item/reagent_containers/blood,
			/obj/item/reagent_containers/cup/beaker,
			/obj/item/reagent_containers/cup/bottle,
			/obj/item/reagent_containers/cup/tube,
			/obj/item/reagent_containers/cup/vial,
			/obj/item/reagent_containers/dropper,
			/obj/item/reagent_containers/hypospray,
			/obj/item/reagent_containers/medigel,
			/obj/item/reagent_containers/spray/cleaner,
			/obj/item/reagent_containers/syringe,
			/obj/item/retractor,
			/obj/item/scalpel,
			/obj/item/sensor_device,
			/obj/item/stack/medical,
			/obj/item/storage/pill_bottle,
			/obj/item/surgical_drapes,
			/obj/item/surgicaldrill,
			/obj/item/tourniquet,
			/obj/item/weaponcell/medical,
			/obj/item/bodybag,
			/obj/item/circular_saw,
		),
		exception_hold_list = list(
			/obj/item/crowbar/power/paramedic,
		),
	)

/obj/item/storage/belt/medbandolier
	desc = "A rugged, pine-green medical bandolier slung like a sash over the shoulder. Features reinforced loops and pockets for Jaws of Recovery, trauma supplies, diagnostics, field surgery tools, and chems."
	storage_type = /datum/storage/belt/medbandolier

/obj/item/storage/belt/medbandolier/Initialize(mapload)
	. = ..()
	atom_storage.max_slots = 16
	atom_storage.max_specific_storage = WEIGHT_CLASS_NORMAL
	atom_storage.max_total_storage = 40
	atom_storage.exception_max = 1
	atom_storage.set_holdable(
		can_hold_list = list(
			/obj/item/bonesetter,
			/obj/item/cautery,
			/obj/item/dnainjector,
			/obj/item/extinguisher/mini,
			/obj/item/flashlight,
			/obj/item/healthanalyzer,
			/obj/item/hemostat,
			/obj/item/hypospray,
			/obj/item/implanter,
			/obj/item/pinpointer/crew,
			/obj/item/radio,
			/obj/item/reagent_containers/applicator/pill,
			/obj/item/reagent_containers/blood,
			/obj/item/reagent_containers/cup/beaker,
			/obj/item/reagent_containers/cup/bottle,
			/obj/item/reagent_containers/cup/tube,
			/obj/item/reagent_containers/cup/vial,
			/obj/item/reagent_containers/dropper,
			/obj/item/reagent_containers/hypospray,
			/obj/item/reagent_containers/medigel,
			/obj/item/reagent_containers/spray/cleaner,
			/obj/item/reagent_containers/syringe,
			/obj/item/retractor,
			/obj/item/scalpel,
			/obj/item/sensor_device,
			/obj/item/stack/medical,
			/obj/item/storage/pill_bottle,
			/obj/item/surgical_drapes,
			/obj/item/surgicaldrill,
			/obj/item/tourniquet,
			/obj/item/weaponcell/medical,
			/obj/item/bodybag,
			/obj/item/circular_saw,
		),
		exception_hold_list = list(
			/obj/item/crowbar/power/paramedic,
		),
	)
