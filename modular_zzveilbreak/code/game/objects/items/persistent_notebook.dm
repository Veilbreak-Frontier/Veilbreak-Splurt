// Cross-round persistent personal notebook loadout item saved per character at:
// data/personal_notebooks/<ckey>/<char>.json

#define MAX_NOTEBOOK_PAGE_LEN 8000

var/global/list/persistent_notebook_cover_colors = list(
	"book" = "#8c6239",
	"book1" = "#a53b3b",
	"book2" = "#3b6ea5",
	"book3" = "#3b7a4b",
	"book4" = "#c9a227",
	"book5" = "#7a4b8c",
)

/datum/loadout_item/pocket_items/persistent_notebook
	name = "Personal Notebook"
	item_path = /obj/item/persistent_notebook
	loadout_flags = LOADOUT_FLAG_ALLOW_NAMING

/datum/loadout_item/pocket_items/persistent_notebook/on_equip_item(obj/item/equipped_item, list/item_details, mob/living/carbon/human/equipper, datum/outfit/outfit, visuals_only = FALSE)
	. = ..()
	if(visuals_only || !istype(equipped_item, /obj/item/persistent_notebook) || !istype(equipper))
		return
	var/obj/item/persistent_notebook/notebook = equipped_item
	notebook.bind_to_owner(equipper, custom_title = item_details?[INFO_NAMED])

/obj/item/persistent_notebook
	name = "personal notebook"
	desc = "A sturdy bound journal whose pages stay with you from shift to shift."
	icon = 'icons/obj/service/library.dmi'
	icon_state = "book"
	worn_icon_state = "book"
	inhand_icon_state = "scrapbook"
	lefthand_file = 'icons/mob/inhands/items/books_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/items/books_righthand.dmi'
	w_class = WEIGHT_CLASS_NORMAL
	resistance_flags = FLAMMABLE
	drop_sound = 'sound/items/handling/book_drop.ogg'
	pickup_sound = 'sound/items/handling/book_pickup.ogg'
	var/owner_ckey
	var/owner_name
	var/save_path
	var/cover_style = "book"
	var/cover_color
	var/allow_guest_notes = FALSE
	var/current_page = 1
	var/list/pages = list()
	var/focus_page = FALSE

/obj/item/persistent_notebook/Initialize(mapload)
	. = ..()
	refresh_cover()
	ensure_default_page()

/obj/item/persistent_notebook/proc/refresh_cover()
	icon_state = cover_style
	if(!(icon_state in icon_states(icon)))
		icon_state = initial(icon_state)
	cut_overlays()
	if(cover_color)
		var/mutable_appearance/MA = mutable_appearance(icon, icon_state)
		MA.color = cover_color
		MA.appearance_flags = RESET_COLOR
		add_overlay(MA)

/obj/item/persistent_notebook/proc/ensure_default_page()
	if(!length(pages))
		pages = list(
			list(
				"title" = "Notes",
				"content" = "",
				"author" = owner_name || "Owner",
				"guest" = FALSE,
			),
		)
	current_page = clamp(current_page, 1, length(pages))

/obj/item/persistent_notebook/proc/sanitize_char_filename(raw_name, fallback_slot)
	var/cleaned = LOWER_TEXT(trim("[raw_name || ""]"))
	cleaned = replacetext(cleaned, regex(@"[^a-z0-9_-]+", "g"), "_")
	cleaned = trim(cleaned, "_")
	if(!length(cleaned))
		cleaned = isnum(fallback_slot) && fallback_slot > 0 ? "slot_[fallback_slot]" : "character"
	return copytext(cleaned, 1, 64)

/obj/item/persistent_notebook/proc/bind_to_owner(mob/living/carbon/human/owner, custom_title)
	var/ckey_val = owner.ckey || owner.last_mind?.key
	if(!ckey_val)
		return
	owner_ckey = ckey(ckey_val)
	owner_name = owner.real_name || "Unknown"
	var/slot_num = owner.client?.prefs?.default_slot
	var/char_key = sanitize_char_filename(owner_name, slot_num)
	save_path = "data/personal_notebooks/[owner_ckey]/[char_key].json"

	name = custom_title ? custom_title : "[owner_name]'s notebook"
	load_from_persistence(custom_title)

/obj/item/persistent_notebook/proc/load_from_persistence(custom_title)
	if(!save_path)
		return
	if(!fexists(save_path))
		ensure_default_page()
		save_to_persistence()
		return

	var/raw_json = file2text(save_path)
	if(!length(raw_json))
		ensure_default_page()
		return

	var/list/saved = json_decode(raw_json)
	if(!islist(saved))
		ensure_default_page()
		return

	if(!custom_title && istext(saved["title"]) && length(saved["title"]))
		name = saved["title"]
	if(istext(saved["cover_style"]) && (saved["cover_style"] in list("book", "book1", "book2", "book3", "book4", "book5")))
		cover_style = saved["cover_style"]
	cover_color = persistent_notebook_cover_colors[cover_style]
	refresh_cover()
	allow_guest_notes = !!saved["allow_guest_notes"]

	var/list/loaded_pages = list()
	if(islist(saved["pages"]))
		for(var/list/entry in saved["pages"])
			if(!islist(entry))
				continue
			loaded_pages += list(list(
				"title" = copytext(html_decode("[entry["title"] || "Untitled"]"), 1, 64),
				"content" = copytext("[entry["content"] || ""]", 1, MAX_NOTEBOOK_PAGE_LEN + 1),
				"author" = copytext("[entry["author"] || owner_name || "Unknown"]", 1, 64),
				"guest" = !!entry["guest"],
			))

	if(length(loaded_pages))
		pages = loaded_pages
	ensure_default_page()

/obj/item/persistent_notebook/proc/save_to_persistence()
	if(!save_path || !owner_ckey)
		return
	var/list/payload = list(
		"owner_ckey" = owner_ckey,
		"owner_name" = owner_name,
		"title" = name,
		"cover_style" = cover_style,
		"cover_color" = cover_color,
		"allow_guest_notes" = allow_guest_notes,
		"pages" = pages,
	)
	var/encoded = json_encode(payload)
	if(fexists(save_path))
		fdel(save_path)
	var/out_file = file(save_path)
	WRITE_FILE(out_file, encoded)

/obj/item/persistent_notebook/attack_self(mob/user)
	. = ..()
	if(!owner_ckey && ishuman(user) && user.ckey)
		bind_to_owner(user)
	ui_interact(user)

/obj/item/persistent_notebook/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	. = ..()
	if(!istype(tool))
		return
	var/list/writing_details = tool.get_writing_implement_details()
	if(!writing_details || (writing_details["interaction_mode"] != MODE_WRITING))
		return
	if(!owner_ckey && ishuman(user) && user.ckey)
		bind_to_owner(user)
	focus_page = TRUE
	ui_interact(user)
	return ITEM_INTERACT_SUCCESS

/obj/item/persistent_notebook/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/persistent_notebook/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Veilbreak/PersonalNotebook", name)
		ui.open()
		focus_page = FALSE

/obj/item/persistent_notebook/ui_data(mob/user)
	ensure_default_page()
	var/is_owner = (!owner_ckey || (user?.ckey && ckey(user.ckey) == owner_ckey))
	return list(
		"title" = name,
		"owner_name" = owner_name || "Unbound",
		"is_owner" = is_owner,
		"cover_style" = cover_style,
		"allow_guest_notes" = allow_guest_notes,
		"current_page" = current_page,
		"max_page_length" = MAX_NOTEBOOK_PAGE_LEN,
		"focus_page" = focus_page,
		"pages" = pages,
	)

/obj/item/persistent_notebook/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	var/mob/user = ui.user
	if(!user)
		return FALSE

	ensure_default_page()
	var/is_owner = (!owner_ckey || (user.ckey && ckey(user.ckey) == owner_ckey))

	switch(action)
		if("select_page")
			var/idx = text2num(params["index"])
			if(isnum(idx) && idx >= 1 && idx <= length(pages))
				current_page = idx
				return TRUE

		if("add_page")
			if(!is_owner && !allow_guest_notes)
				return FALSE
			var/new_title = trim(copytext("[params["title"] || ""]", 1, 64))
			if(!length(new_title))
				new_title = is_owner ? "Page [length(pages) + 1]" : "Note from [user.real_name]"
			pages += list(list(
				"title" = new_title,
				"content" = "",
				"author" = user.real_name || "Unknown",
				"guest" = !is_owner,
			))
			current_page = length(pages)
			if(is_owner)
				save_to_persistence()
			playsound(src, 'sound/items/handling/paper_pickup.ogg', 30, TRUE)
			return TRUE

		if("save_page")
			var/idx = clamp(text2num(params["index"]) || current_page, 1, length(pages))
			var/list/page = pages[idx]
			var/can_edit_page = is_owner || (allow_guest_notes && page["guest"] && page["author"] == user.real_name)
			if(!can_edit_page)
				return FALSE
			var/updated_title = trim(copytext("[params["title"] || ""]", 1, 64))
			if(length(updated_title))
				page["title"] = updated_title
			page["content"] = copytext("[params["content"] || ""]", 1, MAX_NOTEBOOK_PAGE_LEN + 1)
			if(is_owner)
				save_to_persistence()
			playsound(src, 'sound/items/handling/paper_pickup.ogg', 25, TRUE)
			return TRUE

		if("delete_page")
			if(!is_owner)
				return FALSE
			var/idx = clamp(text2num(params["index"]) || current_page, 1, length(pages))
			if(length(pages) <= 1)
				pages[1]["title"] = "Notes"
				pages[1]["content"] = ""
			else
				pages.Cut(idx, idx + 1)
			current_page = clamp(current_page, 1, length(pages))
			save_to_persistence()
			return TRUE

		if("move_page")
			if(!is_owner)
				return FALSE
			var/idx = clamp(text2num(params["index"]) || current_page, 1, length(pages))
			var/dir = text2num(params["dir"])
			var/target_idx = idx + dir
			if(target_idx < 1 || target_idx > length(pages))
				return FALSE
			var/list/temp = pages[idx]
			pages[idx] = pages[target_idx]
			pages[target_idx] = temp
			current_page = target_idx
			save_to_persistence()
			return TRUE

		if("rename_notebook")
			if(!is_owner)
				return FALSE
			var/new_name = trim(copytext("[params["title"] || ""]", 1, MAX_NAME_LEN))
			if(!length(new_name))
				return FALSE
			name = new_name
			save_to_persistence()
			return TRUE

		if("set_cover")
			if(!is_owner)
				return FALSE
			var/style = params["style"]
			if(!(style in list("book", "book1", "book2", "book3", "book4", "book5")))
				return FALSE
			cover_style = style
			cover_color = persistent_notebook_cover_colors[cover_style]
			refresh_cover()
			save_to_persistence()
			return TRUE

		if("toggle_guest_notes")
			if(!is_owner)
				return FALSE
			allow_guest_notes = !allow_guest_notes
			save_to_persistence()
			return TRUE

		if("tear_out_page")
			var/idx = clamp(text2num(params["index"]) || current_page, 1, length(pages))
			var/list/page = pages[idx]
			var/obj/item/paper/copy_sheet = new(user.drop_location())
			copy_sheet.name = page["title"] ? "note - [page["title"]]" : "notebook page"
			var/body_text = replacetext("[page["content"] || ""]", "\n", "<br>")
			copy_sheet.add_raw_text("<b>[html_encode(page["title"] || "Notes")]</b><br><br>[body_text]")
			copy_sheet.update_appearance()
			user.put_in_hands(copy_sheet)
			playsound(src, 'sound/items/handling/paper_pickup.ogg', 40, TRUE)
			balloon_alert(user, "copied page to paper!")
			return TRUE

#undef MAX_NOTEBOOK_PAGE_LEN
