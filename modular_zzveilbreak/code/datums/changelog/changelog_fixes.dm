// Hardens multi-branch changelog asset loading, excludes .placeholder from dropdown dates,
// and includes Veilbreak/Splurt/Bubber archives in GLOB.changelog_hash unread detection.

/datum/asset/changelog_item
	var/file_exists = FALSE

/datum/asset/changelog_item/New(date, subfolder = "archive")
	src.subfolder = subfolder
	item_filename = SANITIZE_FILENAME("[date].yml")
	var/full_path = "html/changelogs/[subfolder]/[item_filename]"
	if(!fexists(full_path))
		file_exists = FALSE
		return
	file_exists = TRUE
	var/prefix = replacetext(subfolder, "_archive", "")
	var/asset_name = (prefix ? "[prefix]_[item_filename]" : item_filename)
	SSassets.transport.register_asset(asset_name, file(full_path))

/datum/asset/changelog_item/send(client)
	if(!item_filename || !file_exists)
		return
	var/prefix = replacetext(subfolder, "_archive", "")
	var/asset_name = (prefix ? "[prefix]_[item_filename]" : item_filename)
	return SSassets.transport.send_assets(client, asset_name)

/datum/asset/changelog_item/get_url_mappings()
	if(!item_filename || !file_exists)
		return
	var/prefix = replacetext(subfolder, "_archive", "")
	var/asset_name = (prefix ? "[prefix]_[item_filename]" : item_filename)
	return list("[asset_name]" = SSassets.transport.get_asset_url(asset_name))

/datum/asset/changelog_item/unregister()
	if(!item_filename || !file_exists)
		return
	var/prefix = replacetext(subfolder, "_archive", "")
	var/asset_name = (prefix ? "[prefix]_[item_filename]" : item_filename)
	SSassets.transport.unregister_asset(asset_name)

/datum/changelog/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(action == "get_month")
		var/date = params["date"]
		for(var/subfolder in list("archive", "bubber_archive", "splurt_archive", "veilbreak_archive"))
			var/list/cache_list
			switch(subfolder)
				if("archive")
					cache_list = tg_assets
				if("bubber_archive")
					cache_list = bubber_assets
				if("splurt_archive")
					cache_list = splurt_assets
				if("veilbreak_archive")
					cache_list = veilbreak_assets
			var/datum/asset/changelog_item/item = cache_list[date]
			if(!item)
				item = new /datum/asset/changelog_item(date, subfolder)
				cache_list[date] = item
			if(item.file_exists)
				ui.send_asset(item)
		return TRUE
	return ..()

/datum/changelog/ui_static_data()
	var/list/data = list("dates" = list())
	var/regex/yml_pattern = regex(@"^\d{4}-\d{2}\.yml$")
	var/list/all_files = list()
	all_files |= flist("html/changelogs/archive/")
	all_files |= flist("html/changelogs/bubber_archive/")
	all_files |= flist("html/changelogs/splurt_archive/")
	all_files |= flist("html/changelogs/veilbreak_archive/")

	for(var/archive_file in sort_list(all_files))
		if(!yml_pattern.Find(archive_file))
			continue
		var/archive_date = copytext(archive_file, 1, 8)
		data["dates"] = list(archive_date) + data["dates"]

	return data

/world/New()
	. = ..()
	var/month_str = time2text(world.timeofday, "YYYY-MM", TIMEZONE_UTC)
	var/combined_hash = ""
	for(var/subfolder in list("archive", "bubber_archive", "splurt_archive", "veilbreak_archive"))
		var/path = "[global.config.directory]/../html/changelogs/[subfolder]/[month_str].yml"
		if(fexists(path))
			combined_hash += md5(file(path))
	if(length(combined_hash))
		GLOB.changelog_hash = md5(combined_hash)
