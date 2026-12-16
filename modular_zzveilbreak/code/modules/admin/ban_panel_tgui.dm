// VEILBREAK ADDITION - Modular TGUI Ban & Unban Panel with player-first event grouping

#define VEILBREAK_BAN_MAX_REASON_LENGTH 600
#define VEILBREAK_BAN_EVENTS_PER_PAGE 15

/datum/admins
	var/datum/veilbreak_ban_panel/veilbreak_ban_panel_datum

/datum/admins/ban_panel(player_key, player_ip, player_cid, role, duration = 1440, applies_to_admins, reason, edit_id, page, admin_key, global_ban = TRUE)
	if(!check_rights(R_BAN))
		return
	if(!veilbreak_ban_panel_datum)
		veilbreak_ban_panel_datum = new()
	if(duration == BAN_PANEL_PERMANENT)
		duration = null
	veilbreak_ban_panel_datum.open_create_tab(usr, player_key, player_ip, player_cid, role, duration, applies_to_admins, reason, edit_id, global_ban)

/datum/admins/unban_panel(player_key, admin_key, player_ip, player_cid, page = 0)
	if(!check_rights(R_BAN))
		return
	if(!veilbreak_ban_panel_datum)
		veilbreak_ban_panel_datum = new()
	veilbreak_ban_panel_datum.open_manage_tab(usr, player_key, admin_key, player_ip, player_cid, page)

/datum/veilbreak_ban_panel
	var/active_tab = "manage"
	var/draft_nonce = 0

	// Create tab draft fields
	var/draft_key = ""
	var/draft_ip = ""
	var/draft_cid = ""
	var/draft_role = ""
	var/draft_duration = 1440
	var/draft_applies_to_admins = FALSE
	var/draft_reason = ""
	var/draft_global_ban = TRUE
	var/list/draft_banned_roles = list()

	// Manage tab search & pagination state
	var/search_key = ""
	var/search_admin_key = ""
	var/search_ip = ""
	var/search_cid = ""
	var/search_status = "all"
	var/current_page = 0
	var/total_events = 0
	var/total_pages = 1
	var/has_searched = FALSE
	var/list/grouped_players = list()

	// Modals & status feedback
	var/pending_edit_id = null
	var/list/edit_log_data = null
	var/status_message = null
	var/status_is_error = FALSE

	// Cached static category metadata for role -> department lookups
	var/list/cached_role_categories = null
	var/list/cached_role_meta = null

/datum/veilbreak_ban_panel/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "VeilbreakBanPanel")
		ui.set_autoupdate(FALSE)
		ui.open()

/datum/veilbreak_ban_panel/ui_state(mob/user)
	return ADMIN_STATE(R_BAN)

/datum/veilbreak_ban_panel/ui_static_data(mob/user)
	ensure_role_categories()
	var/list/data = list()
	data["max_reason_length"] = VEILBREAK_BAN_MAX_REASON_LENGTH
	data["intervals"] = list("SECOND", "MINUTE", "HOUR", "DAY", "WEEK", "MONTH", "YEAR")
	data["role_categories"] = cached_role_categories
	return data

/datum/veilbreak_ban_panel/ui_data(mob/user)
	var/list/data = list()
	data["active_tab"] = active_tab
	data["draft_nonce"] = draft_nonce
	data["db_connected"] = SSdbcore.Connect()
	data["status_message"] = status_message
	data["status_is_error"] = status_is_error
	data["pending_edit_id"] = pending_edit_id
	data["edit_log"] = edit_log_data

	data["draft"] = list(
		"key" = draft_key || "",
		"ip" = draft_ip || "",
		"cid" = draft_cid || "",
		"role" = draft_role || "",
		"duration" = draft_duration,
		"applies_to_admins" = !!draft_applies_to_admins,
		"reason" = draft_reason || "",
		"global_ban" = !!draft_global_ban,
		"banned_roles" = draft_banned_roles,
	)

	data["search"] = list(
		"key" = search_key || "",
		"admin_key" = search_admin_key || "",
		"ip" = search_ip || "",
		"cid" = search_cid || "",
		"status" = search_status || "all",
		"page" = current_page,
		"total_events" = total_events,
		"total_pages" = total_pages,
		"per_page" = VEILBREAK_BAN_EVENTS_PER_PAGE,
	)

	data["players"] = grouped_players
	data["online_players"] = collect_online_players()
	return data

/datum/veilbreak_ban_panel/proc/open_create_tab(mob/user, player_key, player_ip, player_cid, role, duration = 1440, applies_to_admins, reason, edit_id, global_ban = TRUE)
	if(!user)
		return
	status_message = null
	status_is_error = FALSE
	edit_log_data = null
	pending_edit_id = null

	if(edit_id)
		active_tab = "manage"
		pending_edit_id = text2num(edit_id)
		search_key = player_key || ""
		search_admin_key = ""
		search_ip = player_key ? "" : (player_ip || "")
		search_cid = player_key ? "" : (player_cid || "")
		search_status = "all"
		current_page = 0
		refresh_search(user)
		if(QDELETED(src) || QDELETED(user))
			return
		ui_interact(user)
		return

	active_tab = "create"
	draft_key = player_key || ""
	draft_ip = player_ip || ""
	draft_cid = player_cid || ""
	draft_role = role || ""
	draft_duration = isnull(duration) ? null : (text2num(duration) || 1440)
	draft_applies_to_admins = !!applies_to_admins
	draft_reason = reason || ""
	draft_global_ban = isnull(global_ban) ? FALSE : !!global_ban
	draft_banned_roles = list()
	draft_nonce++

	if(draft_key)
		fetch_banned_roles_for_key(draft_key)
		if(QDELETED(src) || QDELETED(user))
			return

	ui_interact(user)

/datum/veilbreak_ban_panel/proc/open_manage_tab(mob/user, player_key, admin_key, player_ip, player_cid, page = 0)
	if(!user)
		return
	status_message = null
	status_is_error = FALSE
	edit_log_data = null
	pending_edit_id = null
	active_tab = "manage"

	search_key = player_key || ""
	search_admin_key = admin_key || ""
	search_ip = player_ip || ""
	search_cid = player_cid || ""
	current_page = max(0, text2num(page) || 0)

	refresh_search(user)
	if(QDELETED(src) || QDELETED(user))
		return
	ui_interact(user)

/datum/veilbreak_ban_panel/proc/ensure_role_categories()
	if(cached_role_categories)
		return
	var/list/categories = list()
	var/list/role_meta = list()

	for(var/datum/job_department/department as anything in SSjob.joinable_departments)
		var/list/roles = list()
		for(var/datum/job/job_datum as anything in department.get_jobban_jobs())
			var/job_title = job_datum.title
			roles += job_title
			if(!role_meta[job_title])
				role_meta[job_title] = list("department" = department.department_name, "color" = department.ui_color)
		categories += list(list(
			"name" = department.department_name,
			"color" = department.ui_color,
			"is_department" = TRUE,
			"roles" = roles,
		))

	var/list/extra_groups = list(
		list(
			"name" = "Abstract",
			"color" = "#6c7a89",
			"is_department" = FALSE,
			"roles" = list("Appearance", "Emote", "Deadchat", "OOC", "Urgent Adminhelp"),
		),
		list(
			"name" = "Ghost and Other Roles",
			"color" = "#5c7a8c",
			"is_department" = FALSE,
			"roles" = list(
				ROLE_PAI,
				ROLE_BOT,
				ROLE_BRAINWASHED,
				ROLE_DEATHSQUAD,
				ROLE_DRONE,
				ROLE_LAVALAND,
				ROLE_MIND_TRANSFER,
				ROLE_POSIBRAIN,
				ROLE_SENTIENCE,
				ROLE_RECOVERED_CREW,
			),
		),
		list(
			"name" = "Antagonist Positions",
			"color" = "#b03a2e",
			"is_department" = FALSE,
			"roles" = list(
				ROLE_ABDUCTOR,
				ROLE_ALIEN,
				ROLE_BLOB,
				ROLE_BLOOD_WORM,
				ROLE_BROTHER,
				ROLE_CHANGELING,
				ROLE_CULTIST,
				ROLE_FUGITIVE,
				ROLE_FUGITIVE_HUNTER,
				ROLE_GLITCH,
				ROLE_HERETIC,
				ROLE_HIVE,
				ROLE_MALF,
				ROLE_NINJA,
				ROLE_OPERATIVE,
				ROLE_CLOWN_OPERATIVE,
				ROLE_OVERTHROW,
				ROLE_PARADOX_CLONE,
				ROLE_REV,
				ROLE_REVENANT,
				ROLE_REV_HEAD,
				ROLE_SPACE_DRAGON,
				ROLE_SPIDER,
				ROLE_SPY,
				ROLE_SYNDICATE,
				ROLE_TRAITOR,
				ROLE_VOIDWALKER,
				ROLE_WIZARD,
				ROLE_BORER,
				ROLE_ASSAULT_OPERATIVE,
				ROLE_BLOODSUCKER,
				ROLE_VASSAL,
				ROLE_WIRE_PRIEST,
			),
		),
		list(
			"name" = "Skyrat Ban Options",
			"color" = "#8e44ad",
			"is_department" = FALSE,
			"roles" = list(
				BAN_PACIFICATION,
				BAN_DONOTREVIVE,
				BAN_RESPAWN,
				BAN_MOB_CONTROL,
				BAN_GHOST_ROLE_SPAWNER,
				BAN_GHOST_TAKEOVER,
				BAN_EORG,
				BAN_ANTAGONIST,
				BAN_OPFOR,
				BAN_LOOC,
			),
		),
	)

	for(var/list/group in extra_groups)
		categories += list(group)
		for(var/role_name in group["roles"])
			if(!role_meta[role_name])
				role_meta[role_name] = list("department" = group["name"], "color" = group["color"])

	cached_role_categories = categories
	cached_role_meta = role_meta

/datum/veilbreak_ban_panel/proc/get_role_meta(role_name)
	ensure_role_categories()
	if(role_name == "Server")
		return list("department" = "Server", "color" = "#c0392b")
	return cached_role_meta[role_name] || list("department" = "Other", "color" = "#7f8c8d")

/datum/veilbreak_ban_panel/proc/collect_online_players()
	var/list/online = list()
	for(var/client/player_client as anything in GLOB.clients)
		online += list(list(
			"key" = player_client.key,
			"ckey" = player_client.ckey,
			"ip" = player_client.address || "",
			"cid" = player_client.computer_id || "",
		))
	return online

/datum/veilbreak_ban_panel/proc/fetch_banned_roles_for_key(player_key)
	draft_banned_roles = list()
	var/player_ckey = ckey(player_key)
	if(!player_ckey || !SSdbcore.Connect())
		return
	var/datum/db_query/query_roles = SSdbcore.NewQuery({"
		SELECT DISTINCT role
		FROM [format_table_name("ban")]
		WHERE
			ckey = :player_ckey
			AND role <> 'Server'
			AND unbanned_datetime IS NULL
			AND (expiration_time IS NULL OR expiration_time > NOW())
	"}, list("player_ckey" = player_ckey))
	if(!query_roles.warn_execute())
		qdel(query_roles)
		return
	while(query_roles.NextRow())
		draft_banned_roles += query_roles.item[1]
	qdel(query_roles)

/datum/veilbreak_ban_panel/proc/refresh_search(mob/user)
	has_searched = TRUE
	grouped_players = list()
	total_events = 0
	total_pages = 1

	if(!SSdbcore.Connect())
		status_message = "Failed to establish database connection."
		status_is_error = TRUE
		return

	ensure_role_categories()

	var/clean_key = ckey(trim(search_key || "")) || null
	var/clean_admin_key = ckey(trim(search_admin_key || "")) || null
	var/clean_ip = trim(search_ip || "") || null
	var/clean_cid = trim(search_cid || "") || null

	var/list/where_parts = list()
	var/list/query_params = list()

	if(clean_key)
		where_parts += "ckey = :player_key"
		query_params["player_key"] = clean_key
	if(clean_admin_key)
		where_parts += "a_ckey = :admin_key"
		query_params["admin_key"] = clean_admin_key
	if(clean_ip)
		where_parts += "ip = INET_ATON(:player_ip)"
		query_params["player_ip"] = clean_ip
	if(clean_cid)
		where_parts += "computerid = :player_cid"
		query_params["player_cid"] = clean_cid

	switch(search_status)
		if("active")
			where_parts += "(unbanned_datetime IS NULL AND (expiration_time IS NULL OR expiration_time > NOW()))"
		if("unbanned")
			where_parts += "unbanned_datetime IS NOT NULL"
		if("expired")
			where_parts += "(unbanned_datetime IS NULL AND expiration_time IS NOT NULL AND expiration_time <= NOW())"

	var/where_sql = length(where_parts) ? "WHERE [where_parts.Join(" AND ")]" : ""

	// 1. Count distinct ban events matching the search
	var/datum/db_query/query_count = SSdbcore.NewQuery({"
		SELECT COUNT(*)
		FROM (
			SELECT 1
			FROM [format_table_name("ban")]
			[where_sql]
			GROUP BY ckey, IF(ckey IS NULL, ip, NULL), IF(ckey IS NULL, computerid, NULL), bantime, a_ckey, round_id
		) AS grouped_bans
	"}, query_params)
	if(!query_count.warn_execute())
		qdel(query_count)
		return
	if(query_count.NextRow())
		total_events = text2num(query_count.item[1]) || 0
	qdel(query_count)

	if(QDELETED(src) || QDELETED(user))
		return

	if(total_events <= 0)
		current_page = 0
		total_pages = 1
		return

	total_pages = max(1, CEILING(total_events / VEILBREAK_BAN_EVENTS_PER_PAGE, 1))
	if(current_page >= total_pages)
		current_page = total_pages - 1
	if(current_page < 0)
		current_page = 0

	// 2. Fetch the page of ban event keys ordered by most recent ban ID
	var/list/page_params = query_params.Copy()
	page_params["skip"] = VEILBREAK_BAN_EVENTS_PER_PAGE * current_page
	page_params["take"] = VEILBREAK_BAN_EVENTS_PER_PAGE

	var/datum/db_query/query_events = SSdbcore.NewQuery({"
		SELECT
			ckey,
			IF(ckey IS NULL, ip, NULL),
			IF(ckey IS NULL, computerid, NULL),
			bantime,
			a_ckey,
			round_id,
			MAX(id) AS latest_id
		FROM [format_table_name("ban")]
		[where_sql]
		GROUP BY ckey, IF(ckey IS NULL, ip, NULL), IF(ckey IS NULL, computerid, NULL), bantime, a_ckey, round_id
		ORDER BY latest_id DESC
		LIMIT :skip, :take
	"}, page_params)
	if(!query_events.warn_execute())
		qdel(query_events)
		return

	var/list/tuple_clauses = list()
	var/list/tuple_params = list()
	var/tuple_idx = 0
	while(query_events.NextRow())
		tuple_idx++
		var/ev_ckey = query_events.item[1]
		var/ev_ip = query_events.item[2]
		var/ev_cid = query_events.item[3]
		var/ev_bantime = query_events.item[4]
		var/ev_ackey = query_events.item[5]
		var/ev_round_id = query_events.item[6]

		var/list/parts = list()
		if(!isnull(ev_ckey))
			parts += "ckey = :ck_[tuple_idx]"
			tuple_params["ck_[tuple_idx]"] = ev_ckey
		else
			parts += "ckey IS NULL"
			if(!isnull(ev_ip))
				parts += "ip = :ip_[tuple_idx]"
				tuple_params["ip_[tuple_idx]"] = ev_ip
			else
				parts += "ip IS NULL"
			if(!isnull(ev_cid))
				parts += "computerid = :cid_[tuple_idx]"
				tuple_params["cid_[tuple_idx]"] = ev_cid
			else
				parts += "computerid IS NULL"

		parts += "bantime = :bt_[tuple_idx]"
		tuple_params["bt_[tuple_idx]"] = ev_bantime

		parts += "a_ckey = :ak_[tuple_idx]"
		tuple_params["ak_[tuple_idx]"] = ev_ackey

		if(!isnull(ev_round_id))
			parts += "round_id = :rd_[tuple_idx]"
			tuple_params["rd_[tuple_idx]"] = ev_round_id
		else
			parts += "round_id IS NULL"

		tuple_clauses += "([parts.Join(" AND ")])"
	qdel(query_events)

	if(QDELETED(src) || QDELETED(user))
		return

	if(!length(tuple_clauses))
		return

	// 3. Fetch all rows belonging to this page's events
	var/datum/db_query/query_rows = SSdbcore.NewQuery({"
		SELECT
			id,
			bantime,
			round_id,
			role,
			expiration_time,
			TIMESTAMPDIFF(MINUTE, bantime, expiration_time),
			IF(expiration_time IS NOT NULL AND expiration_time <= NOW(), 1, 0),
			applies_to_admins,
			reason,
			ckey,
			IFNULL((
				SELECT byond_key
				FROM [format_table_name("player")]
				WHERE [format_table_name("player")].ckey = [format_table_name("ban")].ckey
			), ckey),
			INET_NTOA(ip),
			computerid,
			a_ckey,
			IFNULL((
				SELECT byond_key
				FROM [format_table_name("player")]
				WHERE [format_table_name("player")].ckey = [format_table_name("ban")].a_ckey
			), a_ckey),
			IF(edits IS NOT NULL, 1, 0),
			unbanned_datetime,
			IFNULL((
				SELECT byond_key
				FROM [format_table_name("player")]
				WHERE [format_table_name("player")].ckey = [format_table_name("ban")].unbanned_ckey
			), unbanned_ckey),
			unbanned_round_id,
			global_ban,
			server_name
		FROM [format_table_name("ban")]
		WHERE [tuple_clauses.Join(" OR ")]
		ORDER BY id DESC
	"}, tuple_params)
	if(!query_rows.warn_execute())
		qdel(query_rows)
		return

	var/list/players_by_bucket = list()
	var/list/player_order = list()

	while(query_rows.NextRow())
		var/ban_id = text2num(query_rows.item[1])
		var/bantime = query_rows.item[2]
		var/round_id = query_rows.item[3]
		var/role = query_rows.item[4]
		var/expiration_time = query_rows.item[5]
		var/duration_mins = query_rows.item[6]
		var/expired = !!text2num(query_rows.item[7])
		var/applies_to_admins = !!text2num(query_rows.item[8])
		var/reason = query_rows.item[9]
		var/row_ckey = query_rows.item[10]
		var/player_key = query_rows.item[11]
		var/player_ip = query_rows.item[12]
		var/player_cid = query_rows.item[13]
		var/admin_ckey = query_rows.item[14]
		var/admin_key = query_rows.item[15]
		var/has_edits = !!text2num(query_rows.item[16])
		var/unbanned_datetime = query_rows.item[17]
		var/unbanned_by = query_rows.item[18]
		var/unbanned_round_id = query_rows.item[19]
		var/global_ban = !!text2num(query_rows.item[20])
		var/server_name = query_rows.item[21]

		var/player_bucket_key = row_ckey ? "ckey:[row_ckey]" : "anon:[player_ip || "NULL"]|[player_cid || "NULL"]"
		var/list/player_entry = players_by_bucket[player_bucket_key]
		if(!player_entry)
			player_entry = list(
				"bucket_key" = player_bucket_key,
				"ckey" = row_ckey || "",
				"key" = player_key || "",
				"ip" = player_ip || "",
				"cid" = player_cid || "",
				"latest_bantime" = bantime,
				"active_events" = 0,
				"total_events" = 0,
				"active_roles" = 0,
				"total_roles" = 0,
				"has_active_server_ban" = FALSE,
				"active_ban_ids" = list(),
				"events_by_key" = list(),
				"event_order" = list(),
			)
			players_by_bucket[player_bucket_key] = player_entry
			player_order += player_bucket_key

		var/event_key = "[player_bucket_key]|[bantime]|[admin_ckey]|[round_id || "NULL"]"
		var/list/events_by_key = player_entry["events_by_key"]
		var/list/event_entry = events_by_key[event_key]
		if(!event_entry)
			event_entry = list(
				"event_key" = event_key,
				"bantime" = bantime,
				"round_id" = round_id,
				"admin_ckey" = admin_ckey,
				"admin_key" = admin_key || admin_ckey,
				"expiration_time" = expiration_time,
				"duration_minutes" = text2num(duration_mins),
				"duration_text" = expiration_time ? DisplayTimeText(text2num(duration_mins) MINUTES) : "Permanent",
				"expired" = expired,
				"applies_to_admins" = applies_to_admins,
				"global_ban" = global_ban,
				"server_name" = server_name || "",
				"reason" = reason || "",
				"key" = player_key || "",
				"ckey" = row_ckey || "",
				"ip" = player_ip || "",
				"cid" = player_cid || "",
				"is_server_ban" = (role == "Server"),
				"has_edits" = has_edits,
				"ban_ids" = list(),
				"active_ban_ids" = list(),
				"unbanned_ban_ids" = list(),
				"roles" = list(),
			)
			events_by_key[event_key] = event_entry
			player_entry["event_order"] += event_key

		if(has_edits)
			event_entry["has_edits"] = TRUE
		if(role == "Server")
			event_entry["is_server_ban"] = TRUE

		var/list/role_meta = get_role_meta(role)
		var/is_unbanned = !isnull(unbanned_datetime)
		var/is_active = (!is_unbanned && !expired)

		event_entry["ban_ids"] += ban_id
		if(is_unbanned)
			event_entry["unbanned_ban_ids"] += ban_id
		else if(!expired)
			event_entry["active_ban_ids"] += ban_id
			player_entry["active_ban_ids"] += ban_id
			if(role == "Server")
				player_entry["has_active_server_ban"] = TRUE

		event_entry["roles"] += list(list(
			"id" = ban_id,
			"role" = role,
			"department" = role_meta["department"],
			"color" = role_meta["color"],
			"active" = is_active,
			"unbanned" = is_unbanned,
			"unbanned_by" = unbanned_by || "",
			"unbanned_datetime" = unbanned_datetime || "",
			"unbanned_round_id" = unbanned_round_id,
			"expired" = expired,
			"has_edits" = has_edits,
		))
	qdel(query_rows)

	if(QDELETED(src) || QDELETED(user))
		return

	// Finalize rollups, department summaries, and sort roles cleanly
	for(var/bucket_key in player_order)
		var/list/player_entry = players_by_bucket[bucket_key]
		var/list/events_by_key = player_entry["events_by_key"]
		var/list/final_events = list()

		for(var/event_key in player_entry["event_order"])
			var/list/event_entry = events_by_key[event_key]
			var/list/roles_list = event_entry["roles"]
			// Sort roles alphabetically by role name
			if(length(roles_list) > 1)
				for(var/i in 1 to length(roles_list) - 1)
					for(var/j in i + 1 to length(roles_list))
						if(sorttext(roles_list[i]["role"], roles_list[j]["role"]) < 0)
							roles_list.Swap(i, j)

			var/active_count = length(event_entry["active_ban_ids"])
			var/unbanned_count = length(event_entry["unbanned_ban_ids"])
			var/total_count = length(roles_list)
			var/ev_status = "expired"
			if(active_count == total_count)
				ev_status = "active"
			else if(active_count > 0)
				ev_status = "partial"
			else if(unbanned_count > 0)
				ev_status = "unbanned"

			event_entry["status"] = ev_status
			event_entry["active_count"] = active_count
			event_entry["total_count"] = total_count
			event_entry["department_summaries"] = compute_department_summaries(roles_list)

			player_entry["total_events"]++
			player_entry["total_roles"] += total_count
			player_entry["active_roles"] += active_count
			if(active_count > 0)
				player_entry["active_events"]++

			final_events += list(event_entry)

		player_entry.Remove("events_by_key")
		player_entry.Remove("event_order")
		player_entry["events"] = final_events
		grouped_players += list(player_entry)

/datum/veilbreak_ban_panel/proc/compute_department_summaries(list/roles_list)
	ensure_role_categories()
	var/list/role_names = list()
	for(var/list/role_entry in roles_list)
		role_names[role_entry["role"]] = TRUE

	var/list/summaries = list()
	for(var/list/cat in cached_role_categories)
		var/list/cat_roles = cat["roles"]
		var/cat_total = length(cat_roles)
		if(!cat_total)
			continue
		var/matched = 0
		for(var/cat_role in cat_roles)
			if(role_names[cat_role])
				matched++
		if(matched >= 2 || (cat_total == 1 && matched == 1))
			summaries += list(list(
				"name" = cat["name"],
				"color" = cat["color"],
				"count" = matched,
				"total" = cat_total,
				"full" = (matched == cat_total),
			))
	return summaries

/datum/veilbreak_ban_panel/proc/sanitize_id_list(list/raw_ids)
	var/list/clean_ids = list()
	if(!islist(raw_ids))
		var/single = text2num(raw_ids)
		if(single && single > 0)
			clean_ids += round(single)
		return clean_ids
	for(var/raw in raw_ids)
		var/num_id = text2num(raw)
		if(num_id && num_id > 0)
			clean_ids |= round(num_id)
	return clean_ids

/datum/veilbreak_ban_panel/proc/notify_cache_after_unban(target_ckey, target_ip, target_cid, admin_key, roles_text)
	var/client/target_client = target_ckey ? GLOB.directory[target_ckey] : null
	if(target_client)
		build_ban_cache(target_client)
		to_chat(target_client, span_boldannounce("[admin_key] has removed a ban from [roles_text] for your key."), confidential = TRUE)
	for(var/client/other_client in GLOB.clients - target_client)
		if((target_ip && other_client.address == target_ip) || (target_cid && other_client.computer_id == target_cid))
			build_ban_cache(other_client)
			to_chat(other_client, span_boldannounce("[admin_key] has removed a ban from [roles_text] for your IP or CID."), confidential = TRUE)

/datum/veilbreak_ban_panel/proc/unban_ban_ids(mob/user, list/raw_ids)
	var/datum/admins/holder = user?.client?.holder
	if(!holder)
		return
	if(!SSdbcore.Connect())
		status_message = "Failed to establish database connection."
		status_is_error = TRUE
		return
	var/list/ban_ids = sanitize_id_list(raw_ids)
	if(!length(ban_ids))
		status_message = "No valid ban IDs were provided to unban."
		status_is_error = TRUE
		return

	var/list/id_placeholders = list()
	var/list/query_params = list()
	for(var/i in 1 to length(ban_ids))
		id_placeholders += ":id_[i]"
		query_params["id_[i]"] = ban_ids[i]
	var/in_sql = id_placeholders.Join(", ")

	var/datum/db_query/query_fetch = SSdbcore.NewQuery({"
		SELECT
			id,
			role,
			ckey,
			IFNULL((SELECT byond_key FROM [format_table_name("player")] WHERE [format_table_name("player")].ckey = [format_table_name("ban")].ckey), ckey),
			INET_NTOA(ip),
			computerid
		FROM [format_table_name("ban")]
		WHERE id IN ([in_sql]) AND unbanned_datetime IS NULL
	"}, query_params)
	if(!query_fetch.warn_execute())
		qdel(query_fetch)
		return

	var/list/active_ids = list()
	var/list/roles = list()
	var/target_ckey
	var/target_key
	var/target_ip
	var/target_cid
	while(query_fetch.NextRow())
		active_ids += text2num(query_fetch.item[1])
		roles |= query_fetch.item[2]
		if(isnull(target_ckey) && query_fetch.item[3])
			target_ckey = query_fetch.item[3]
		if(isnull(target_key) && query_fetch.item[4])
			target_key = query_fetch.item[4]
		if(isnull(target_ip) && query_fetch.item[5])
			target_ip = query_fetch.item[5]
		if(isnull(target_cid) && query_fetch.item[6])
			target_cid = query_fetch.item[6]
	qdel(query_fetch)

	if(QDELETED(src) || QDELETED(user))
		return

	if(!length(active_ids))
		status_message = "Selected ban(s) are already unbanned."
		status_is_error = TRUE
		refresh_search(user)
		return

	var/target = holder.ban_target_string(target_key, target_ip, target_cid)
	var/roles_text = roles.Join(", ")
	var/confirm_roles = length(roles) > 5 ? "[length(roles)] roles ([roles[1]], [roles[2]], ...)" : roles_text
	if(tgui_alert(user, "Please confirm unban of [target] from [confirm_roles].", "Unban confirmation", list("Yes", "No")) != "Yes")
		return
	if(QDELETED(src) || QDELETED(user))
		return

	var/kn = key_name(user)
	var/kna = key_name_admin(user)
	var/admin_key = user.client.key
	var/change_message = "[admin_key] unbanned [target] from [roles_text] on [ISOtime()] during round #[GLOB.round_id]<hr>"

	var/list/update_placeholders = list()
	var/list/update_params = list(
		"admin_ckey" = user.client.ckey,
		"admin_ip" = user.client.address || "0.0.0.0",
		"admin_cid" = user.client.computer_id,
		"round_id" = GLOB.round_id,
		"change_message" = change_message,
	)
	for(var/i in 1 to length(active_ids))
		update_placeholders += ":uid_[i]"
		update_params["uid_[i]"] = active_ids[i]

	var/datum/db_query/query_unban = SSdbcore.NewQuery({"
		UPDATE [format_table_name("ban")] SET
			unbanned_datetime = NOW(),
			unbanned_ckey = :admin_ckey,
			unbanned_ip = INET_ATON(:admin_ip),
			unbanned_computerid = :admin_cid,
			unbanned_round_id = :round_id,
			edits = CONCAT(IFNULL(edits, ''), :change_message)
		WHERE id IN ([update_placeholders.Join(", ")])
	"}, update_params)
	if(!query_unban.warn_execute())
		qdel(query_unban)
		return
	qdel(query_unban)

	if(QDELETED(src) || QDELETED(user))
		return

	log_admin_private("[kn] has unbanned [target] from [roles_text].")
	message_admins("[kna] has unbanned [target] from [roles_text].")
	notify_cache_after_unban(target_ckey, target_ip, target_cid, admin_key, roles_text)

	if(target_ckey && ckey(draft_key) == target_ckey)
		fetch_banned_roles_for_key(draft_key)
	refresh_search(user)
	if(QDELETED(src) || QDELETED(user))
		return
	status_message = "Unbanned [target] from [length(roles) == 1 ? roles[1] : "[length(roles)] roles"]."
	status_is_error = FALSE

/datum/veilbreak_ban_panel/proc/reban_ban_ids(mob/user, list/raw_ids)
	var/datum/admins/holder = user?.client?.holder
	if(!holder)
		return
	if(!SSdbcore.Connect())
		status_message = "Failed to establish database connection."
		status_is_error = TRUE
		return
	var/list/ban_ids = sanitize_id_list(raw_ids)
	if(!length(ban_ids))
		status_message = "No valid ban IDs were provided to reban."
		status_is_error = TRUE
		return

	var/list/id_placeholders = list()
	var/list/query_params = list()
	for(var/i in 1 to length(ban_ids))
		id_placeholders += ":id_[i]"
		query_params["id_[i]"] = ban_ids[i]

	var/datum/db_query/query_fetch = SSdbcore.NewQuery({"
		SELECT
			id,
			role,
			applies_to_admins,
			ckey,
			IFNULL((SELECT byond_key FROM [format_table_name("player")] WHERE [format_table_name("player")].ckey = [format_table_name("ban")].ckey), ckey),
			INET_NTOA(ip),
			computerid
		FROM [format_table_name("ban")]
		WHERE id IN ([id_placeholders.Join(", ")]) AND unbanned_datetime IS NOT NULL
	"}, query_params)
	if(!query_fetch.warn_execute())
		qdel(query_fetch)
		return

	var/list/reban_ids = list()
	var/list/roles = list()
	var/applies_to_admins = FALSE
	var/target_ckey
	var/target_key
	var/target_ip
	var/target_cid
	while(query_fetch.NextRow())
		reban_ids += text2num(query_fetch.item[1])
		roles |= query_fetch.item[2]
		if(text2num(query_fetch.item[3]))
			applies_to_admins = TRUE
		if(isnull(target_ckey) && query_fetch.item[4])
			target_ckey = query_fetch.item[4]
		if(isnull(target_key) && query_fetch.item[5])
			target_key = query_fetch.item[5]
		if(isnull(target_ip) && query_fetch.item[6])
			target_ip = query_fetch.item[6]
		if(isnull(target_cid) && query_fetch.item[7])
			target_cid = query_fetch.item[7]
	qdel(query_fetch)

	if(QDELETED(src) || QDELETED(user))
		return

	if(!length(reban_ids))
		status_message = "Selected ban(s) are not currently unbanned."
		status_is_error = TRUE
		refresh_search(user)
		return

	var/target = holder.ban_target_string(target_key, target_ip, target_cid)
	var/roles_text = roles.Join(", ")
	var/confirm_roles = length(roles) > 5 ? "[length(roles)] roles ([roles[1]], [roles[2]], ...)" : roles_text
	if(tgui_alert(user, "Please confirm undoing unban of [target] from [confirm_roles].", "Reban confirmation", list("Yes", "No")) != "Yes")
		return
	if(QDELETED(src) || QDELETED(user))
		return

	if(applies_to_admins && !holder.can_place_additional_admin_ban(user.client.ckey))
		return

	var/kn = key_name(user)
	var/kna = key_name_admin(user)
	var/admin_key = user.client.key
	var/change_message = "[admin_key] re-activated ban of [target] from [roles_text] on [ISOtime()] during round #[GLOB.round_id]<hr>"

	var/list/update_placeholders = list()
	var/list/update_params = list("change_message" = change_message)
	for(var/i in 1 to length(reban_ids))
		update_placeholders += ":rid_[i]"
		update_params["rid_[i]"] = reban_ids[i]

	var/datum/db_query/query_reban = SSdbcore.NewQuery({"
		UPDATE [format_table_name("ban")] SET
			unbanned_datetime = NULL,
			unbanned_ckey = NULL,
			unbanned_ip = NULL,
			unbanned_computerid = NULL,
			unbanned_round_id = NULL,
			edits = CONCAT(IFNULL(edits, ''), :change_message)
		WHERE id IN ([update_placeholders.Join(", ")])
	"}, update_params)
	if(!query_reban.warn_execute())
		qdel(query_reban)
		return
	qdel(query_reban)

	if(QDELETED(src) || QDELETED(user))
		return

	log_admin_private("[kn] has rebanned [target] from [roles_text].")
	message_admins("[kna] has rebanned [target] from [roles_text].")

	var/banned_player_message = span_boldannounce("[admin_key] has re-activated a removed ban from [roles_text] for your key.")
	var/banned_other_message = span_boldannounce("[admin_key] has re-activated a removed ban from [roles_text] for your IP or CID.")
	var/kick_banned_players = ("Server" in roles)

	holder.notify_all_banned_players(target_ckey, target_ip, target_cid, banned_player_message, banned_other_message, kick_banned_players, applies_to_admins)

	if(target_ckey && ckey(draft_key) == target_ckey)
		fetch_banned_roles_for_key(draft_key)
	refresh_search(user)
	if(QDELETED(src) || QDELETED(user))
		return
	status_message = "Re-activated ban for [target] from [length(roles) == 1 ? roles[1] : "[length(roles)] roles"]."
	status_is_error = FALSE

/datum/veilbreak_ban_panel/proc/edit_ban_group(mob/user, list/params)
	var/datum/admins/holder = user?.client?.holder
	if(!holder)
		return
	if(!SSdbcore.Connect())
		status_message = "Failed to establish database connection."
		status_is_error = TRUE
		return

	var/list/ban_ids = sanitize_id_list(params["ban_ids"])
	if(!length(ban_ids))
		status_message = "No ban IDs provided for editing."
		status_is_error = TRUE
		return

	var/list/error_state = list()
	var/key_check = !!params["key_check"]
	var/player_key = key_check ? trim(params["player_key"] || "") : null
	if(key_check && !player_key)
		error_state += "Key was ticked but none was provided."

	var/ip_check = !!params["ip_check"]
	var/cid_check = !!params["cid_check"]
	var/use_last_connection = !!params["use_last_connection"]
	var/player_ip = null
	var/player_cid = null

	if(use_last_connection)
		if(!player_key)
			error_state += "Use last connection requires a key."
		else if(!ip_check && !cid_check)
			error_state += "Use last connection was ticked, but neither IP nor CID was."
	else
		if(ip_check)
			player_ip = trim(params["player_ip"] || "") || null
			if(!player_ip)
				error_state += "IP was ticked but none was provided."
		if(cid_check)
			player_cid = trim(params["player_cid"] || "") || null
			if(!player_cid)
				error_state += "CID was ticked but none was provided."

	if(!use_last_connection && !player_ip && !player_cid && !player_key)
		error_state += "At least a key, IP or CID must be provided."

	var/applies_to_admins = !!params["applies_to_admins"]
	var/global_ban = !!params["global_ban"]
	var/duration_changed = !!params["duration_changed"]
	var/permanent = !!params["permanent"]
	var/duration = null
	var/interval = params["interval"]
	if(!(interval in list("SECOND", "MINUTE", "HOUR", "DAY", "WEEK", "MONTH", "YEAR")))
		interval = "MINUTE"

	if(duration_changed && !permanent)
		duration = text2num(params["duration"])
		if(!duration || duration <= 0)
			error_state += "Temporary ban was selected but no valid positive duration was provided."

	var/reason = trim(params["reason"] || "")
	if(!reason)
		error_state += "No reason was provided."
	else if(length(reason) > VEILBREAK_BAN_MAX_REASON_LENGTH)
		error_state += "Reason cannot be more than [VEILBREAK_BAN_MAX_REASON_LENGTH] characters."

	var/roles_changed = !!params["roles_changed"]
	var/list/desired_roles = list()
	if(roles_changed && islist(params["roles"]))
		for(var/r in params["roles"])
			if(r && r != "Server")
				desired_roles |= r

	if(length(error_state))
		status_message = error_state.Join(" ")
		status_is_error = TRUE
		return

	// Fetch all existing rows in this ban event
	var/list/id_placeholders = list()
	var/list/fetch_params = list()
	for(var/i in 1 to length(ban_ids))
		id_placeholders += ":eid_[i]"
		fetch_params["eid_[i]"] = ban_ids[i]

	var/datum/db_query/query_fetch = SSdbcore.NewQuery({"
		SELECT
			id,
			bantime,
			server_name,
			server_ip,
			server_port,
			round_id,
			role,
			global_ban,
			expiration_time,
			TIMESTAMPDIFF(MINUTE, bantime, expiration_time),
			applies_to_admins,
			reason,
			ckey,
			IFNULL((SELECT byond_key FROM [format_table_name("player")] WHERE [format_table_name("player")].ckey = [format_table_name("ban")].ckey), ckey),
			INET_NTOA(ip),
			computerid,
			a_ckey,
			a_ip,
			a_computerid,
			who,
			adminwho,
			unbanned_datetime
		FROM [format_table_name("ban")]
		WHERE id IN ([id_placeholders.Join(", ")])
	"}, fetch_params)
	if(!query_fetch.warn_execute())
		qdel(query_fetch)
		return

	var/list/existing_rows_by_role = list()
	var/list/all_existing_ids = list()
	var/is_server_ban = FALSE
	var/rep_id
	var/orig_bantime
	var/orig_server_name
	var/orig_server_ip
	var/orig_server_port
	var/orig_round_id
	var/orig_global_ban
	var/orig_expiration_time
	var/orig_duration_mins
	var/orig_applies
	var/orig_reason
	var/orig_ckey
	var/orig_key
	var/orig_ip
	var/orig_cid
	var/orig_ackey
	var/orig_aip
	var/orig_acid
	var/orig_who
	var/orig_adminwho

	while(query_fetch.NextRow())
		var/row_id = text2num(query_fetch.item[1])
		all_existing_ids += row_id
		var/row_role = query_fetch.item[7]
		if(row_role == "Server")
			is_server_ban = TRUE
		if(!rep_id)
			rep_id = row_id
			orig_bantime = query_fetch.item[2]
			orig_server_name = query_fetch.item[3]
			orig_server_ip = query_fetch.item[4]
			orig_server_port = query_fetch.item[5]
			orig_round_id = query_fetch.item[6]
			orig_global_ban = !!text2num(query_fetch.item[8])
			orig_expiration_time = query_fetch.item[9]
			orig_duration_mins = query_fetch.item[10]
			orig_applies = !!text2num(query_fetch.item[11])
			orig_reason = query_fetch.item[12] || ""
			orig_ckey = query_fetch.item[13]
			orig_key = query_fetch.item[14] || ""
			orig_ip = query_fetch.item[15] || ""
			orig_cid = query_fetch.item[16] || ""
			orig_ackey = query_fetch.item[17]
			orig_aip = query_fetch.item[18]
			orig_acid = query_fetch.item[19]
			orig_who = query_fetch.item[20]
			orig_adminwho = query_fetch.item[21]

		existing_rows_by_role[row_role] = list(
			"id" = row_id,
			"unbanned" = !isnull(query_fetch.item[22]),
		)
	qdel(query_fetch)

	if(QDELETED(src) || QDELETED(user))
		return
	if(!rep_id)
		status_message = "Could not locate matching ban rows."
		status_is_error = TRUE
		return

	if(!is_server_ban && roles_changed && !length(desired_roles))
		status_message = "Role ban must keep at least one active role (use Unban All instead)."
		status_is_error = TRUE
		return

	var/player_ckey = player_key ? ckey(player_key) : null
	if(player_ckey)
		var/datum/db_query/query_player = SSdbcore.NewQuery({"
			SELECT byond_key, INET_NTOA(ip), computerid
			FROM [format_table_name("player")]
			WHERE ckey = :player_ckey
		"}, list("player_ckey" = player_ckey))
		if(!query_player.warn_execute())
			qdel(query_player)
			return
		if(query_player.NextRow())
			player_key = query_player.item[1]
			if(use_last_connection)
				if(ip_check)
					player_ip = query_player.item[2]
				if(cid_check)
					player_cid = query_player.item[3]
		else
			var/prompt = use_last_connection ? "[player_key]/([player_ckey]) has not been seen before, unable to use IP and CID from last connection. Are you sure you want to edit a ban for them?" : "[player_key]/([player_ckey]) has not been seen before, are you sure you want to edit a ban for them?"
			if(tgui_alert(user, prompt, "Unknown key", list("Yes", "No", "Cancel")) != "Yes")
				qdel(query_player)
				return
		qdel(query_player)

	if(QDELETED(src) || QDELETED(user))
		return

	if(applies_to_admins && !orig_applies && !holder.can_place_additional_admin_ban(user.client.ckey))
		return

	var/list/changes = list()
	if((player_ckey || "") != (orig_ckey || ""))
		changes["Key"] = "[orig_key || "None"] to [player_key || "None"]"
	if((player_ip || "") != (orig_ip || ""))
		changes["IP"] = "[orig_ip || "None"] to [player_ip || "None"]"
	if((player_cid || "") != (orig_cid || ""))
		changes["CID"] = "[orig_cid || "None"] to [player_cid || "None"]"
	if(global_ban != orig_global_ban)
		changes["Ban Location"] = "[orig_global_ban ? "Global" : "Local"] to [global_ban ? "Global" : "Local"]"
	if(applies_to_admins != orig_applies)
		changes["Applies to admins"] = "[orig_applies] to [applies_to_admins]"
	if(duration_changed)
		var/old_dur_desc = orig_expiration_time ? "[orig_duration_mins] MINUTE" : "Permanent"
		var/new_dur_desc = permanent ? "Permanent" : "[duration] [interval]"
		if(old_dur_desc != new_dur_desc)
			changes["Duration"] = "[old_dur_desc] to [new_dur_desc]"
	if(reason != orig_reason)
		changes["Reason"] = "[orig_reason]<br>to<br>[reason]"

	var/list/roles_to_unban_ids = list()
	var/list/roles_to_unban_names = list()
	var/list/roles_to_reban_ids = list()
	var/list/roles_to_reban_names = list()
	var/list/roles_to_insert = list()

	if(!is_server_ban && roles_changed)
		for(var/existing_role in existing_rows_by_role)
			var/list/r_info = existing_rows_by_role[existing_role]
			var/in_desired = (existing_role in desired_roles)
			if(!r_info["unbanned"] && !in_desired)
				roles_to_unban_ids += r_info["id"]
				roles_to_unban_names += existing_role
			else if(r_info["unbanned"] && in_desired)
				roles_to_reban_ids += r_info["id"]
				roles_to_reban_names += existing_role
		for(var/desired_role in desired_roles)
			if(!existing_rows_by_role[desired_role])
				roles_to_insert += desired_role

		if(length(roles_to_reban_names) || length(roles_to_insert))
			var/list/added_all = roles_to_reban_names + roles_to_insert
			changes["Added roles"] = added_all.Join(", ")
		if(length(roles_to_unban_names))
			changes["Removed roles"] = roles_to_unban_names.Join(", ")

	if(!length(changes))
		status_message = "No changes were detected."
		status_is_error = TRUE
		return

	var/list/changes_text = list()
	var/list/changes_keys = list()
	for(var/k in changes)
		changes_text += "[k]: [changes[k]]"
		changes_keys += k
	var/admin_key = user.client.key
	var/change_message = "[admin_key] edited the following [jointext(changes_text, ", ")]<hr>"

	// 1. Update shared metadata across all existing rows in the ban event
	var/list/upd_placeholders = list()
	var/list/upd_params = list(
		"applies_to_admins" = applies_to_admins,
		"reason" = reason,
		"global_ban" = global_ban,
		"ckey" = player_ckey || null,
		"ip" = player_ip || null,
		"cid" = player_cid || null,
		"change_message" = change_message,
	)
	for(var/i in 1 to length(all_existing_ids))
		upd_placeholders += ":uid_[i]"
		upd_params["uid_[i]"] = all_existing_ids[i]

	var/exp_set_sql = ""
	if(duration_changed)
		exp_set_sql = "expiration_time = IF(:duration IS NULL, NULL, bantime + INTERVAL :duration [interval]),"
		upd_params["duration"] = permanent ? null : duration

	var/datum/db_query/query_update = SSdbcore.NewQuery({"
		UPDATE [format_table_name("ban")]
		SET
			[exp_set_sql]
			applies_to_admins = :applies_to_admins,
			reason = :reason,
			global_ban = :global_ban,
			ckey = :ckey,
			ip = INET_ATON(:ip),
			computerid = :cid,
			edits = CONCAT(IFNULL(edits, ''), :change_message)
		WHERE id IN ([upd_placeholders.Join(", ")])
	"}, upd_params)
	if(!query_update.warn_execute())
		qdel(query_update)
		return
	qdel(query_update)

	// 2. Unban removed roles (preserving their history)
	if(length(roles_to_unban_ids))
		var/list/ru_placeholders = list()
		var/list/ru_params = list(
			"admin_ckey" = user.client.ckey,
			"admin_ip" = user.client.address || "0.0.0.0",
			"admin_cid" = user.client.computer_id,
			"round_id" = GLOB.round_id,
			"ru_msg" = "[admin_key] removed role(s) [roles_to_unban_names.Join(", ")] while editing ban on [ISOtime()] during round #[GLOB.round_id]<hr>",
		)
		for(var/i in 1 to length(roles_to_unban_ids))
			ru_placeholders += ":ruid_[i]"
			ru_params["ruid_[i]"] = roles_to_unban_ids[i]
		var/datum/db_query/query_ru = SSdbcore.NewQuery({"
			UPDATE [format_table_name("ban")]
			SET
				unbanned_datetime = NOW(),
				unbanned_ckey = :admin_ckey,
				unbanned_ip = INET_ATON(:admin_ip),
				unbanned_computerid = :admin_cid,
				unbanned_round_id = :round_id,
				edits = CONCAT(IFNULL(edits, ''), :ru_msg)
			WHERE id IN ([ru_placeholders.Join(", ")])
		"}, ru_params)
		if(!query_ru.warn_execute())
			qdel(query_ru)
			return
		qdel(query_ru)

	// 3. Reban previously unbanned roles in this same event
	if(length(roles_to_reban_ids))
		var/list/rr_placeholders = list()
		var/list/rr_params = list(
			"rr_msg" = "[admin_key] re-added role(s) [roles_to_reban_names.Join(", ")] while editing ban on [ISOtime()] during round #[GLOB.round_id]<hr>",
		)
		for(var/i in 1 to length(roles_to_reban_ids))
			rr_placeholders += ":rrid_[i]"
			rr_params["rrid_[i]"] = roles_to_reban_ids[i]
		var/datum/db_query/query_rr = SSdbcore.NewQuery({"
			UPDATE [format_table_name("ban")]
			SET
				unbanned_datetime = NULL,
				unbanned_ckey = NULL,
				unbanned_ip = NULL,
				unbanned_computerid = NULL,
				unbanned_round_id = NULL,
				edits = CONCAT(IFNULL(edits, ''), :rr_msg)
			WHERE id IN ([rr_placeholders.Join(", ")])
		"}, rr_params)
		if(!query_rr.warn_execute())
			qdel(query_rr)
			return
		qdel(query_rr)

	// 4. Insert brand-new roles into this exact ban event (same bantime/a_ckey/round_id)
	if(length(roles_to_insert))
		var/updated_expiration = orig_expiration_time
		if(duration_changed)
			var/datum/db_query/query_exp = SSdbcore.NewQuery({"
				SELECT expiration_time FROM [format_table_name("ban")] WHERE id = :rep_id
			"}, list("rep_id" = rep_id))
			if(query_exp.warn_execute() && query_exp.NextRow())
				updated_expiration = query_exp.item[1]
			qdel(query_exp)

		var/insert_edit_msg = "[admin_key] added role(s) [roles_to_insert.Join(", ")] while editing ban on [ISOtime()] during round #[GLOB.round_id]<hr>"
		var/list/insert_rows = list()
		for(var/new_role in roles_to_insert)
			insert_rows += list(list(
				"bantime" = orig_bantime,
				"server_name" = orig_server_name,
				"server_ip" = text2num(orig_server_ip) || 0,
				"server_port" = text2num(orig_server_port) || world.port,
				"round_id" = isnull(orig_round_id) ? null : text2num(orig_round_id),
				"role" = new_role,
				"global_ban" = global_ban,
				"expiration_time" = updated_expiration || null,
				"applies_to_admins" = applies_to_admins,
				"reason" = reason,
				"ckey" = player_ckey || null,
				"ip" = player_ip || null,
				"computerid" = player_cid || null,
				"a_ckey" = orig_ackey,
				"a_ip" = text2num(orig_aip) || 0,
				"a_computerid" = orig_acid,
				"who" = orig_who || "",
				"adminwho" = orig_adminwho || "",
				"edits" = insert_edit_msg,
			))
		SSdbcore.MassInsert(format_table_name("ban"), insert_rows, warn = TRUE, special_columns = list("ip" = "INET_ATON(?)"))

	if(QDELETED(src) || QDELETED(user))
		return

	var/changes_keys_text = jointext(changes_keys, ", ")
	var/kn = key_name(user)
	var/kna = key_name_admin(user)
	var/target_desc = orig_key ? orig_key : "[orig_ip]-[orig_cid]"
	log_admin_private("[kn] has edited the [changes_keys_text] of a ban for [target_desc].")
	message_admins("[kna] has edited the [changes_keys_text] of a ban for [target_desc].")
	if(changes["Applies to admins"])
		send2adminchat("BAN ALERT", "[kn] has edited a ban for [target_desc] to [applies_to_admins ? "" : "not "]affect admins")

	var/player_edit_message = span_boldannounce("[admin_key] has edited the [changes_keys_text] of a ban for your key.")
	var/other_edit_message = span_boldannounce("[admin_key] has edited the [changes_keys_text] of a ban for your IP or CID.")
	var/kick_banned_players = (is_server_ban && (changes["Key"] || changes["IP"] || changes["CID"]))

	holder.notify_all_banned_players(player_ckey, player_ip, player_cid, player_edit_message, other_edit_message, kick_banned_players, applies_to_admins)

	// If target identifier changed, also rebuild ban cache for the previous player if online
	if(orig_ckey && orig_ckey != player_ckey)
		var/client/old_client = GLOB.directory[orig_ckey]
		if(old_client)
			build_ban_cache(old_client)

	if(player_ckey && ckey(draft_key) == player_ckey)
		fetch_banned_roles_for_key(draft_key)
	pending_edit_id = null
	refresh_search(user)
	if(QDELETED(src) || QDELETED(user))
		return
	status_message = "Updated ban for [player_key || target_desc] ([changes_keys_text])."
	status_is_error = FALSE

/datum/veilbreak_ban_panel/proc/load_edit_log(mob/user, list/raw_ids)
	if(!SSdbcore.Connect())
		status_message = "Failed to establish database connection."
		status_is_error = TRUE
		return
	var/list/ban_ids = sanitize_id_list(raw_ids)
	if(!length(ban_ids))
		return

	var/list/placeholders = list()
	var/list/query_params = list()
	for(var/i in 1 to length(ban_ids))
		placeholders += ":lid_[i]"
		query_params["lid_[i]"] = ban_ids[i]

	var/datum/db_query/query_logs = SSdbcore.NewQuery({"
		SELECT id, role, edits
		FROM [format_table_name("ban")]
		WHERE id IN ([placeholders.Join(", ")]) AND edits IS NOT NULL
		ORDER BY id ASC
	"}, query_params)
	if(!query_logs.warn_execute())
		qdel(query_logs)
		return

	// Deduplicate identical log entries across roles while showing which roles each entry applies to
	var/list/entry_to_roles = list()
	var/list/entry_order = list()
	while(query_logs.NextRow())
		var/role = query_logs.item[2]
		var/raw_edits = query_logs.item[3]
		if(!raw_edits)
			continue
		var/normalized = replacetext(raw_edits, "<hr>", "\n<ENTRY_SPLIT>\n")
		normalized = replacetext(normalized, "<HR>", "\n<ENTRY_SPLIT>\n")
		normalized = replacetext(normalized, "<br>", "\n")
		normalized = replacetext(normalized, "<BR>", "\n")
		for(var/raw_entry in splittext(normalized, "<ENTRY_SPLIT>"))
			var/cleaned = trim(strip_html_tags(raw_entry))
			if(!cleaned)
				continue
			if(!entry_to_roles[cleaned])
				entry_to_roles[cleaned] = list()
				entry_order += cleaned
			entry_to_roles[cleaned] |= role
	qdel(query_logs)

	if(QDELETED(src) || QDELETED(user))
		return

	var/list/entries = list()
	for(var/entry_text in entry_order)
		entries += list(list(
			"text" = entry_text,
			"roles" = entry_to_roles[entry_text],
		))
	edit_log_data = entries

/datum/veilbreak_ban_panel/proc/strip_html_tags(text)
	var/result = text
	var/open_pos = findtext(result, "<")
	while(open_pos)
		var/close_pos = findtext(result, ">", open_pos)
		if(!close_pos)
			break
		result = copytext(result, 1, open_pos) + copytext(result, close_pos + 1)
		open_pos = findtext(result, "<", open_pos)
	return result

/datum/veilbreak_ban_panel/proc/handle_create_ban(mob/user, list/params)
	var/datum/admins/holder = user?.client?.holder
	if(!holder)
		return
	if(!SSdbcore.Connect())
		status_message = "Failed to establish database connection."
		status_is_error = TRUE
		return

	var/list/error_state = list()
	var/key_check = !!params["key_check"]
	var/player_key = key_check ? trim(params["player_key"] || "") : null
	if(key_check && !player_key)
		error_state += "Key was ticked but none was provided."

	var/ip_check = !!params["ip_check"]
	var/cid_check = !!params["cid_check"]
	var/use_last_connection = !!params["use_last_connection"]
	var/player_ip = null
	var/player_cid = null

	if(use_last_connection)
		if(!player_key)
			error_state += "Use last connection was ticked, but no key was provided."
		else if(!ip_check && !cid_check)
			error_state += "Use last connection was ticked, but neither IP nor CID was."
	else
		if(ip_check)
			player_ip = trim(params["player_ip"] || "") || null
			if(!player_ip)
				error_state += "IP was ticked but none was provided."
		if(cid_check)
			player_cid = trim(params["player_cid"] || "") || null
			if(!player_cid)
				error_state += "CID was ticked but none was provided."

	if(!use_last_connection && !player_ip && !player_cid && !player_key)
		error_state += "At least a key, IP or CID must be provided."

	var/applies_to_admins = !!params["applies_to_admins"]
	var/global_ban = !!params["global_ban"]
	var/permanent = !!params["permanent"]
	var/duration = null
	var/interval = params["interval"]
	if(!(interval in list("SECOND", "MINUTE", "HOUR", "DAY", "WEEK", "MONTH", "YEAR")))
		interval = "MINUTE"

	if(!permanent)
		duration = text2num(params["duration"])
		if(!duration || duration <= 0)
			error_state += "Temporary ban was selected but no valid positive duration was provided."

	var/reason = trim(params["reason"] || "")
	if(!reason)
		error_state += "No reason was provided."
	else if(length(reason) > VEILBREAK_BAN_MAX_REASON_LENGTH)
		error_state += "Reason cannot be more than [VEILBREAK_BAN_MAX_REASON_LENGTH] characters."

	var/severity = params["severity"]
	if(!(severity in list("None", "Minor", "Medium", "High", "none", "minor", "medium", "high")))
		error_state += "No severity was selected."

	var/ban_type = params["ban_type"]
	var/list/roles_to_ban = list()
	switch(ban_type)
		if("server")
			roles_to_ban += "Server"
		if("role")
			if(islist(params["roles"]))
				for(var/r in params["roles"])
					if(r && r != "Server")
						roles_to_ban |= r
			if(!length(roles_to_ban))
				error_state += "Role ban was selected but no roles to ban were selected."
		else
			error_state += "No ban type was selected."

	if(length(error_state))
		status_message = error_state.Join(" ")
		status_is_error = TRUE
		return

	holder.create_ban(
		player_key,
		ip_check,
		player_ip,
		cid_check,
		player_cid,
		use_last_connection,
		applies_to_admins,
		permanent ? null : duration,
		interval,
		LOWER_TEXT(severity),
		reason,
		global_ban,
		roles_to_ban
	)
	if(QDELETED(src) || QDELETED(user))
		return

	if(player_key)
		fetch_banned_roles_for_key(player_key)
	if(has_searched)
		refresh_search(user)
	if(QDELETED(src) || QDELETED(user))
		return
	status_message = "Created [ban_type == "server" ? "server ban" : "role ban ([length(roles_to_ban)] role\s)"] for [player_key || player_ip || player_cid]."
	status_is_error = FALSE

/datum/veilbreak_ban_panel/ui_act(action, params, datum/tgui/ui)
	if(..() || !check_rights_for(ui.user?.client, R_BAN))
		return FALSE

	if(action != "dismiss_status")
		status_message = null
		status_is_error = FALSE

	switch(action)
		if("dismiss_status")
			status_message = null
			status_is_error = FALSE
			return TRUE

		if("set_tab")
			var/target_tab = params["tab"]
			if(target_tab == "create" || target_tab == "manage")
				active_tab = target_tab
				if(active_tab == "manage" && !has_searched)
					refresh_search(ui.user)
			return TRUE

		if("lookup_player")
			var/lookup_key = trim(params["key"] || "")
			draft_key = lookup_key
			draft_ip = params["ip"] || ""
			draft_cid = params["cid"] || ""
			draft_banned_roles = list()
			var/lookup_ckey = ckey(lookup_key)
			if(lookup_ckey && SSdbcore.Connect())
				var/datum/db_query/query_player = SSdbcore.NewQuery({"
					SELECT byond_key, INET_NTOA(ip), computerid
					FROM [format_table_name("player")]
					WHERE ckey = :player_ckey
				"}, list("player_ckey" = lookup_ckey))
				if(query_player.warn_execute() && query_player.NextRow())
					draft_key = query_player.item[1] || lookup_key
					draft_ip = query_player.item[2] || draft_ip
					draft_cid = query_player.item[3] || draft_cid
				qdel(query_player)
				if(QDELETED(src) || QDELETED(ui.user))
					return TRUE
				fetch_banned_roles_for_key(draft_key)
			draft_nonce++
			return TRUE

		if("quick_ban_player")
			active_tab = "create"
			draft_key = params["key"] || ""
			draft_ip = params["ip"] || ""
			draft_cid = params["cid"] || ""
			draft_role = ""
			draft_duration = 1440
			draft_applies_to_admins = FALSE
			draft_reason = ""
			draft_global_ban = TRUE
			draft_banned_roles = list()
			if(draft_key)
				fetch_banned_roles_for_key(draft_key)
			draft_nonce++
			return TRUE

		if("search")
			search_key = params["key"] || ""
			search_admin_key = params["admin_key"] || ""
			search_ip = params["ip"] || ""
			search_cid = params["cid"] || ""
			search_status = params["status"] || "all"
			current_page = 0
			pending_edit_id = null
			refresh_search(ui.user)
			return TRUE

		if("reset_search")
			search_key = ""
			search_admin_key = ""
			search_ip = ""
			search_cid = ""
			search_status = "all"
			current_page = 0
			pending_edit_id = null
			refresh_search(ui.user)
			return TRUE

		if("change_page")
			current_page = max(0, text2num(params["page"]) || 0)
			pending_edit_id = null
			refresh_search(ui.user)
			return TRUE

		if("create_ban")
			handle_create_ban(ui.user, params)
			return TRUE

		if("unban_ids")
			unban_ban_ids(ui.user, params["ban_ids"])
			return TRUE

		if("reban_ids")
			reban_ban_ids(ui.user, params["ban_ids"])
			return TRUE

		if("edit_ban_group")
			edit_ban_group(ui.user, params)
			return TRUE

		if("clear_pending_edit")
			pending_edit_id = null
			return TRUE

		if("view_edit_log")
			load_edit_log(ui.user, params["ban_ids"])
			return TRUE

		if("close_edit_log")
			edit_log_data = null
			return TRUE

	return FALSE

#undef VEILBREAK_BAN_MAX_REASON_LENGTH
#undef VEILBREAK_BAN_EVENTS_PER_PAGE
