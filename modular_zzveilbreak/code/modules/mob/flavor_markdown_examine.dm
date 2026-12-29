// Parses RogueTown/CC flavor text markdown into safe BYOND chat HTML for examine previews.
// Supports composable line wrappers (#..#### headers, |centering|, -=RRGGBB...=- colors) in any nesting order,
// even when pressed directly against each other with no spaces.

/proc/parse_flavor_inline_chat(text)
	if(!length(text))
		return ""
	var/t = text

	// Hex color blocks: -=RRGGBBtext=- (closed safely even if truncated in chat previews)
	var/regex/hex_start = regex(@"-=([0-9a-fA-F]{6})")
	while(hex_start.Find(t))
		var/match_pos = hex_start.index
		var/hex_code = hex_start.group[1]
		var/end_pos = findtext(t, "=-", match_pos + 8)
		if(end_pos)
			t = copytext(t, 1, match_pos) + "<font color='#[hex_code]'>" + copytext(t, match_pos + 8, end_pos) + "</font>" + copytext(t, end_pos + 2)
		else
			t = copytext(t, 1, match_pos) + "<font color='#[hex_code]'>" + copytext(t, match_pos + 8) + "</font>"

	// Inline formatting (supports adjacent/pressed-together tokens)
	t = replacetext(t, regex(@"\*\*([^*]+?)\*\*", "g"), "<b>$1</b>")
	t = replacetext(t, regex(@"__([^_]+?)__", "g"), "<u>$1</u>")
	t = replacetext(t, regex(@"\*([^*]+?)\*", "g"), "<i>$1</i>")
	t = replacetext(t, regex(@"_([^_]+?)_", "g"), "<i>$1</i>")
	t = replacetext(t, regex(@"\^([^^]+?)\^", "g"), "<font size='4'>$1</font>")
	t = replacetext(t, regex(@"\(\((.+?)\)\)", "g"), "<font size='1'>$1</font>")
	t = replacetext(t, regex(@"\|([^|]+?)\|", "g"), "<center>$1</center>")
	return t

/proc/parse_flavor_markdown_chat(raw_text)
	if(!length(raw_text))
		return ""

	var/t = html_encode(raw_text)

	// Protect backslash-escaped tokens first
	t = replacetext(t, "\\\\", "\x01")
	t = replacetext(t, "\\**", "\x02")
	t = replacetext(t, "\\*", "\x03")
	t = replacetext(t, "\\__", "\x04")
	t = replacetext(t, "\\_", "\x05")
	t = replacetext(t, "\\^", "\x06")
	t = replacetext(t, "\\((", "\x07")
	t = replacetext(t, "\\))", "\x08")
	t = replacetext(t, "\\|", "\x09")
	t = replacetext(t, "\\#", "\x0a")
	t = replacetext(t, "\\-=", "\x0b")
	t = replacetext(t, "\\=-", "\x0c")
	t = replacetext(t, "\\---", "\x0d")

	// Line-level composable peeling (headers, centered lines, outer colors, bullet items, horizontal rules)
	var/list/lines = splittext(t, "\n")
	for(var/i in 1 to lines.len)
		var/content = lines[i]
		var/centered = FALSE
		var/header_level = 0
		var/is_bullet = FALSE
		var/is_divider = FALSE
		var/outer_color = null

		var/changed = TRUE
		while(changed)
			changed = FALSE
			var/trimmed = trim(content)
			if(!length(trimmed))
				break

			if(findtext(trimmed, regex("^-{3,}$")))
				is_divider = TRUE
				break

			// Peel outer -=RRGGBB...=- wrapper if it wraps the entire remaining line
			var/regex/outer_hex = regex(@"^-=([0-9a-fA-F]{6})(.*)=-$")
			if(outer_hex.Find(trimmed))
				if(!outer_color)
					outer_color = outer_hex.group[1]
				content = outer_hex.group[2]
				changed = TRUE
				continue

			// Peel outer centering pipes |...|
			if(length(trimmed) >= 3 && copytext(trimmed, 1, 2) == "|" && copytext(trimmed, length(trimmed)) == "|")
				centered = TRUE
				content = copytext(trimmed, 2, length(trimmed))
				changed = TRUE
				continue

			// Peel header hashes (# to ####), with or without space
			if(header_level == 0)
				var/regex/hdr = regex(@"^(#{1,4})\s*(.+)$")
				if(hdr.Find(trimmed))
					header_level = length(hdr.group[1])
					content = hdr.group[2]
					changed = TRUE
					continue

			// Peel leading bullet (* item)
			if(!is_bullet && header_level == 0)
				var/regex/bul = regex(@"^\s*\*\s+(.+)$")
				if(bul.Find(content))
					is_bullet = TRUE
					content = bul.group[1]
					changed = TRUE
					continue

		if(is_divider)
			lines[i] = outer_color ? "<font color='#[outer_color]'><hr></font>" : "<hr>"
			continue

		var/rendered = parse_flavor_inline_chat(content)
		if(is_bullet)
			rendered = "&nbsp;&nbsp;&bull; [rendered]"
		if(header_level > 0)
			var/sz = header_level == 1 ? 4 : (header_level == 2 ? 3 : 2)
			rendered = "<font size='[sz]'><b>[rendered]</b></font>"
		if(outer_color)
			rendered = "<font color='#[outer_color]'>[rendered]</font>"
		if(centered)
			rendered = "<center>[rendered]</center>"
		lines[i] = rendered

	t = jointext(lines, "<br>")

	// Restore escaped characters
	t = replacetext(t, "\x01", "\\")
	t = replacetext(t, "\x02", "**")
	t = replacetext(t, "\x03", "*")
	t = replacetext(t, "\x04", "__")
	t = replacetext(t, "\x05", "_")
	t = replacetext(t, "\x06", "^")
	t = replacetext(t, "\x07", "((")
	t = replacetext(t, "\x08", "))")
	t = replacetext(t, "\x09", "|")
	t = replacetext(t, "\x0a", "#")
	t = replacetext(t, "\x0b", "-=")
	t = replacetext(t, "\x0c", "=-")
	t = replacetext(t, "\x0d", "---")

	return t

/mob/living/carbon/get_flavor_text()
	var/raw_preview = copytext_char(dna.features["flavor_text"], 1, FLAVOR_PREVIEW_LIMIT)
	var/preview_text = parse_flavor_markdown_chat(raw_preview)
	var/obscurity_examine_pref = client?.prefs?.read_preference(/datum/preference/toggle/obscurity_examine)
	var/face_obscured = (covered_slots & HIDEFACE) && obscurity_examine_pref

	if(!face_obscured)
		return span_notice("[preview_text]... <a href='byond://?src=[REF(src)];lookup_info=open_examine_panel'>\[Look closer?\]</a>")
	return span_notice("<a href='byond://?src=[REF(src)];lookup_info=open_examine_panel'>\[Examine closely...\]</a>")

/mob/living/silicon/get_silicon_flavortext()
	. = list()
	var/raw_preview = copytext_char(client?.prefs.read_preference(/datum/preference/text/silicon_flavor_text), 1, FLAVOR_PREVIEW_LIMIT)
	var/silicon_preview_text = parse_flavor_markdown_chat(raw_preview)

	var/flavor_text_link = span_notice("[silicon_preview_text]... <a href='byond://?src=[REF(src)];lookup_info=open_examine_panel'>Look closer?</a>")
	if(flavor_text_link)
		. += flavor_text_link

	if(client)
		var/erp_status_pref = client.prefs.read_preference(/datum/preference/choiced/erp_status)
		var/free_use_pref = client.prefs.read_preference(/datum/preference/toggle/erp_free_use)
		if(erp_status_pref && !CONFIG_GET(flag/disable_erp_preferences))
			. += span_info("ERP Status: [span_revenboldnotice(erp_status_pref)][free_use_pref ? "[span_revenboldnotice(" - Free Use")]" : ""]")
		var/line = get_gender_attraction_string(client.prefs.read_preference(/datum/preference/choiced/display_gender), client.prefs.read_preference(/datum/preference/choiced/attraction))
		if(line)
			. += span_info(line)
	if(temporary_flavor_text)
		if(length_char(temporary_flavor_text) <= 40)
			. += span_notice("<b>They look different than usual:</b> [temporary_flavor_text]")
		else
			. += span_notice("<b>They look different than usual:</b> [copytext_char(temporary_flavor_text, 1, 37)]... <a href='byond://?src=[REF(src)];temporary_flavor=1'>More...</a>")
