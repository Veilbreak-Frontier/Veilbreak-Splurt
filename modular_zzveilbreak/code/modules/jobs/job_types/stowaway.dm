// Re-enables the Stowaway non-crew role in Veilbreak (overriding modular_zzplurt's disable)
// with maintenance tunnel spawn, an Unknown maintenance ID, toolbelt, flashlight, and radio.

/datum/outfit/job/stowaway
	name = "Stowaway"
	jobtype = /datum/job/assistant/stowaway
	uniform = /obj/item/clothing/under/color/grey
	shoes = /obj/item/clothing/shoes/sneakers/black
	belt = /obj/item/storage/belt/utility
	ears = /obj/item/radio/headset
	l_pocket = /obj/item/flashlight/seclite
	id = null

/datum/job/assistant/stowaway
	title = "Stowaway"
	description = "Sneak aboard the station via the maintenance tunnels with no official records, \
		an Unknown ID with maintenance access, and whatever you can scavenge."
	faction = FACTION_NONE
	supervisors = "nobody"
	total_positions = 0
	spawn_positions = 3
	minimal_player_age = 0
	exp_requirements = 0
	outfit = /datum/outfit/job/stowaway
	allow_bureaucratic_error = FALSE
	job_flags = JOB_NEW_PLAYER_JOINABLE | JOB_REOPEN_ON_ROUNDSTART_LOSS | JOB_ASSIGN_QUIRKS | JOB_EQUIP_RANK

/datum/job/assistant/stowaway/map_check()
	return TRUE

/datum/job/assistant/stowaway/after_spawn(mob/living/spawned, client/player_client)
	. = ..()
	// Replace the cardboard ID from zubbers's parent proc with an Unknown ID that has maintenance access
	for(var/obj/item/card/old_id in spawned.get_all_contents())
		spawned.dropItemToGround(old_id, force = TRUE)
		qdel(old_id)

	var/obj/item/card/id/advanced/stowaway_id = new(spawned)
	stowaway_id.registered_name = "Unknown"
	stowaway_id.assignment = "Unknown"
	stowaway_id.access = list(ACCESS_MAINT_TUNNELS)
	stowaway_id.update_label()
	spawned.equip_to_slot_or_del(stowaway_id, ITEM_SLOT_ID)

	flash_color(spawned, flash_color = "#AA0000", flash_time = 20)
	to_chat(spawned, span_userdanger("<font size='4'>YOU ARE A STOWAWAY!</font>"))
	to_chat(spawned, span_boldannounce("You are NOT part of the crew, have no station records, and were NOT announced on arrival."))
	to_chat(spawned, span_userdanger("• AVOID DETECTION: Stay hidden in maintenance or blend in carefully without drawing attention to yourself."))
	to_chat(spawned, span_userdanger("• YOU ARE NOT AN ANTAGONIST: Do not self-antag, grief, or instigate unprovoked violence unless rolled as an antagonist."))
	to_chat(spawned, span_userdanger("• NO METAGAMING OR LOOT-GOBLINING: Do not use metaknowledge to break into high-security areas or steal every high-value item on the station."))
