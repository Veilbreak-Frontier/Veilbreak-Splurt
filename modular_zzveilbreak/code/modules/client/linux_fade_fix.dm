// Modular fix for Linux black-flickering title/loading screen fades
// Prevents Wine/DXVK/WebView2 compositor black flashes caused by CSS opacity transitions
// and full-screen /atom/movable/screen/splash alpha animations.

/atom/movable/screen/splash/fade(out, qdel_after = TRUE)
	if(QDELETED(src))
		return
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	alpha = 0
	if(qdel_after)
		qdel(src)

/mob/dead/new_player
	var/last_rendered_title_screen

/mob/dead/new_player/update_title_screen()
	if(!client)
		return
	var/hide_splashscreen = (client && client.prefs.read_preference(/datum/preference/toggle/hide_splashscreen)) || (!client?.maturity_prompt_whitelist && CONFIG_GET(flag/age_prompt_system))
	var/splashscreen_to_load = SStitle.current_title_screen
	if(splashscreen_to_load && splashscreen_to_load != DEFAULT_TITLE_LOADING_SCREEN && hide_splashscreen)
		splashscreen_to_load = DEFAULT_TITLE_SCREEN_IMAGE

	// Avoid re-browsing the entire HTML document during startup if already mounted with the same image
	if(title_screen_is_ready && SSticker.current_state == GAME_STATE_STARTUP && last_rendered_title_screen == splashscreen_to_load)
		return

	last_rendered_title_screen = splashscreen_to_load
	title_screen_is_ready = FALSE
	var/dat = get_title_html()
	src << browse(splashscreen_to_load, "file=loading_screen.gif;display=0")
	src << browse(dat, "window=title_browser")

/mob/dead/new_player/get_title_html()
	. = ..()
	// Strip any premature closing tags from external config title files so appended elements stay inside <body>
	. = replacetext(., "</body>", "")
	. = replacetext(., "</html>", "")
	// Override CSS opacity fades on .container_nav / .container_logo / .fade_out to prevent Linux black flicker
	var/linux_safe_style = {"
<style type='text/css'>
	.container_nav,
	.container_nav.inactive,
	.container_nav.hidden {
		opacity: 0.95 !important;
		transition: none !important;
		animation: none !important;
	}
	.container_logo,
	.container_logo.inactive,
	.container_logo.hidden {
		opacity: 1 !important;
		transition: none !important;
		animation: none !important;
	}
	.fade_out {
		animation: none !important;
	}
</style>
</body></html>
"}
	. += linux_safe_style
