// Adds a neutral Lisp quirk that converts 's', soft 'c', and 'z' speech sounds into 'th'.
// Also adds a visible examine line noting prominent front teeth when the mouth is uncovered.
/datum/quirk/lisp
	name = "Lisp"
	desc = "You have prominent front teeth and a pronounced frontal lisp, causing your 's', soft 'c', and 'z' sounds to come out as 'th'."
	gain_text = span_notice("Your front teeth rest noticeably against your lower lip.")
	lose_text = span_notice("Your speech clears up, and your lisp is gone.")
	medical_record_text = "Patient has prominent maxillary incisors and speaks with a pronounced interdental lisp."
	value = 0
	icon = FA_ICON_COMMENT_DOTS

/datum/quirk/lisp/add(client/client_source)
	RegisterSignal(quirk_holder, COMSIG_MOB_SAY, PROC_REF(on_say))
	RegisterSignal(quirk_holder, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))

/datum/quirk/lisp/remove()
	UnregisterSignal(quirk_holder, list(COMSIG_MOB_SAY, COMSIG_ATOM_EXAMINE))

/datum/quirk/lisp/proc/on_examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(!ishuman(quirk_holder))
		return
	var/mob/living/carbon/human/human_holder = quirk_holder
	if(human_holder.is_mouth_covered())
		return
	examine_list += span_info("[human_holder.p_They()] [human_holder.p_have()] noticeably prominent front teeth.")

/datum/quirk/lisp/proc/on_say(datum/source, list/speech_args)
	SIGNAL_HANDLER
	if(HAS_TRAIT(quirk_holder, TRAIT_SIGN_LANG))
		return
	var/message = speech_args[SPEECH_MESSAGE]
	if(!message)
		return
	speech_args[SPEECH_MESSAGE] = apply_lisp(message)

/datum/quirk/lisp/proc/apply_lisp(text)
	var/static/regex/lower_s = regex("(?<!t)s+(?!h)", "g")
	var/static/regex/lower_soft_c = regex("(?<!c)c(?=\[eiy\])", "g")
	var/static/regex/lower_z = regex("z+", "g")

	var/static/regex/upper_s_word = regex("(?<!T)S+(?=\[A-Z\])", "g")
	var/static/regex/upper_soft_c_word = regex("(?<!C)C(?=\[EIY\]\[A-Z\])", "g")
	var/static/regex/upper_z_word = regex("Z+(?=\[A-Z\])", "g")

	var/static/regex/upper_s_cap = regex("(?<!T)S+(?!H)", "g")
	var/static/regex/upper_soft_c_cap = regex("(?<!C)C(?=\[eiyEIY\])", "g")
	var/static/regex/upper_z_cap = regex("Z+", "g")

	var/list/parts = splittext(text, "<")
	for(var/i in 1 to length(parts))
		var/segment = parts[i]
		var/tag_prefix = ""
		if(i > 1)
			var/close_idx = findtext(segment, ">")
			if(close_idx)
				tag_prefix = "<" + copytext(segment, 1, close_idx + 1)
				segment = copytext(segment, close_idx + 1)
			else
				tag_prefix = "<"

		segment = lower_s.Replace(segment, "th")
		segment = lower_soft_c.Replace(segment, "th")
		segment = lower_z.Replace(segment, "th")

		segment = upper_s_word.Replace(segment, "TH")
		segment = upper_soft_c_word.Replace(segment, "TH")
		segment = upper_z_word.Replace(segment, "TH")

		segment = upper_s_cap.Replace(segment, "Th")
		segment = upper_soft_c_cap.Replace(segment, "Th")
		segment = upper_z_cap.Replace(segment, "Th")

		parts[i] = tag_prefix + segment

	return jointext(parts, "")
