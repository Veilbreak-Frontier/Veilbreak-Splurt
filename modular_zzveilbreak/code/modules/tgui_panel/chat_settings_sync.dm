// Server-side backup & restore for TGUI chat tabs, filters, and theme settings.
// Survives BYOND cache purges, Byond.storageCdn timeouts, and reconnects.

#define CHAT_SETTINGS_MAX_BYTES 65536

/datum/tgui_panel/proc/get_chat_settings_path()
	if(!client?.ckey)
		return null
	return "data/chat_settings/[client.ckey].json"

/datum/tgui_panel/proc/send_saved_chat_settings()
	var/path = get_chat_settings_path()
	if(!path || !fexists(path))
		return
	var/raw = file2text(path)
	if(!raw)
		return
	var/list/decoded = json_decode(raw)
	if(!islist(decoded))
		return
	window.send_message("settings/restore", decoded)

/datum/tgui_panel/proc/save_chat_settings(list/payload)
	if(!islist(payload))
		return
	var/path = get_chat_settings_path()
	if(!path)
		return
	var/encoded = json_encode(payload)
	if(!encoded || length(encoded) > CHAT_SETTINGS_MAX_BYTES)
		return
	if(fexists(path))
		fdel(path)
	text2file(encoded, path)

/datum/tgui_panel/on_message(type, payload)
	. = ..()
	if(type == "ready")
		send_saved_chat_settings()
		return TRUE
	if(type == "settings/backup")
		save_chat_settings(payload)
		return TRUE

#undef CHAT_SETTINGS_MAX_BYTES
