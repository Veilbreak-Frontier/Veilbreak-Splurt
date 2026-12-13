// Broadcasts the channel name and author to players' PDAs/tablets when a non-automated
// newscaster story is published so crew know it's player news rather than NT/Lorecaster spam.

/datum/feed_network/submit_article(msg, author, channel_name, datum/picture/picture, adminMessage = FALSE, allow_comments = TRUE, update_alert = TRUE, mob/author_mob = null)
	. = ..()
	if(!. || !update_alert)
		return
	var/static/list/ignored_nt_channels = list(
		"Nanotrasen News Network",
		NEWSCASTER_STATION_ANNOUNCEMENTS,
		NEWSCASTER_SPACE_BETTING,
	)
	if(channel_name in ignored_nt_channels)
		return

	var/alert_text = span_infoplain("[icon2html('icons/obj/machines/wallmounts.dmi', GLOB.player_list, "newscaster_off")] <b>Newscaster Alert:</b> Breaking news published on <b>[html_encode(channel_name)]</b> by <b>[html_encode(author)]</b>!")
	for(var/mob/living/player in GLOB.player_list)
		if(!player.client || player.stat == DEAD)
			continue
		var/obj/item/modular_computer/pda = locate() in player.get_all_contents()
		if(!pda || !pda.enabled)
			continue
		to_chat(player, alert_text)
