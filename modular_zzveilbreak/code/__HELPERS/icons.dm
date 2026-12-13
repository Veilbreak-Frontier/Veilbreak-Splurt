// Modular fix for cameras taking solid black photos.
// Lit turfs have T.lighting_object.icon_state = null (relying on the blank "" state in
// LIGHTING_ICON with a 4x5 color matrix). Passing defstate = "" lets getFlatIcon()
// flatten the lit gradient state instead of falling back to a transparent blank icon
// that turns solid black under BLEND_MULTIPLY.

/proc/getFlatIcon(image/appearance, defdir, deficon, defstate, defblend, start = TRUE, no_anim = FALSE, parentcolor)
	if(start && istype(appearance, /obj/effect/appearance_clone) && appearance.icon == LIGHTING_ICON && isnull(appearance.icon_state))
		defstate = ""
	return ..()
