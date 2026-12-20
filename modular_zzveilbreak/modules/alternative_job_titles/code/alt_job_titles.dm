// Appends Veilbreak alternative job titles onto upstream Bubber and Splurt alt_titles lists.
// Calls ..() first so upstream alt_titles updates propagate automatically without refactoring.

/datum/job/ai/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/assistant/New()
	. = ..()
	var/list/extra_titles = list(
		"Chewtoy",
	)
	LAZYOR(alt_titles, extra_titles)

/datum/job/atmospheric_technician/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/barber/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/bartender/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/bitrunner/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/blacksmith/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/blueshield/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/botanist/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/bouncer/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/bridge_assistant/New()
	. = ..()
	var/list/extra_titles = list(
		"Ensign",
	)
	LAZYOR(alt_titles, extra_titles)

/datum/job/captain/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/cargo_technician/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/chaplain/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/chemist/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/chief_engineer/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/chief_medical_officer/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/clown/New()
	. = ..()
	var/list/extra_titles = list(
		"Clussy",
	)
	LAZYOR(alt_titles, extra_titles)

/datum/job/cook/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/coroner/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/corrections_officer/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/curator/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/customs_agent/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/cyborg/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/cyborg/security/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/detective/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/doctor/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/engineering_guard/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/geneticist/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/head_of_personnel/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/head_of_security/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/janitor/New()
	. = ..()
	var/list/extra_titles = list(
		"Rat Catcher",
	)
	LAZYOR(alt_titles, extra_titles)

/datum/job/lawyer/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/mime/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/nanotrasen_consultant/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/nanotrasen_crew_trainer/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/orderly/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/paramedic/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/prisoner/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/psychologist/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/quartermaster/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/research_director/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/roboticist/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/science_guard/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/scientist/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/security_medic/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/security_officer/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/shaft_miner/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/station_engineer/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/telecomms_specialist/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/veteran_advisor/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/virologist/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)

/datum/job/warden/New()
	. = ..()
	var/list/extra_titles = list()
	LAZYOR(alt_titles, extra_titles)
