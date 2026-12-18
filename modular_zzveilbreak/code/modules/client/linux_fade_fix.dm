// Modular fix for Linux black-flickering title/loading screen fades
// Prevents Wine/DXVK/WebView2 compositor black flashes caused by:
// 1. Overlapping MAP + BROWSER HWNDs fighting for swapchain focus on Linux/Wine
// 2. CSS opacity/alpha-blending & hover transform transitions inside title_browser
// 3. Full-screen /atom/movable/screen/splash alpha animations

/atom/movable/screen/splash/fade(out, qdel_after = TRUE)
	if(QDELETED(src))
		return
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	alpha = 0
	if(qdel_after)
		qdel(src)

/mob/dead/new_player
	var/last_rendered_title_screen

/mob/dead/new_player/show_title_screen()
	if(!client || client.interviewee)
		return
	// Hide the underlying MAP control while title_browser is fullscreen so Wine/Linux
	// does not flicker between the black lobby MAP viewport and the BROWSER control.
	winset(src, "map", "is-visible=false")
	return ..()

/mob/dead/new_player/hide_title_screen()
	last_rendered_title_screen = null
	title_screen_is_ready = FALSE
	if(client?.mob)
		winset(client, "map", "is-visible=true")
	return ..()

/mob/dead/new_player/Destroy()
	if(client)
		winset(client, "map", "is-visible=true")
	return ..()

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
	// Force opaque rendering and disable CSS opacity/transform animations & JS fade timers on Linux
	var/linux_safe_style = {"
<style type='text/css'>
	html, body {
		background-color: #000000 !important;
	}
	.container_nav,
	.container_nav.inactive,
	.container_nav.hidden {
		opacity: 1 !important;
		background: rgb(210, 65, 198) !important;
		box-shadow: none !important;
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
	.menu_button,
	.menu_button:hover,
	.menu_button:active {
		transition: none !important;
		animation: none !important;
	}
	.menu_button:hover {
		transform: none !important;
		color: #ffff66 !important;
	}
	.menu_button:active {
		transform: none !important;
	}
	.fade_out {
		animation: none !important;
	}
</style>
<script type='text/javascript'>
	if (typeof updateMenuVisibility === 'function') {
		updateMenuVisibility = function() {};
	}
	if (typeof fadeTimer !== 'undefined') { clearTimeout(fadeTimer); }
	if (typeof hideTimer !== 'undefined') { clearTimeout(hideTimer); }
</script>
</body></html>
"}
	. += linux_safe_style
