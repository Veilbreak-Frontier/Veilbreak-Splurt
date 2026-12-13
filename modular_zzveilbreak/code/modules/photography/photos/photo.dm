// Uses a unique browse_rsc filename per picture so WebView2 does not serve a stale cached tmp_photo.png when viewing multiple photos.
// Renders frame 1 of picture_image cleanly on modern BYOND clients.

/obj/item/photo/show(mob/user)
	if(!istype(picture) || !picture.picture_image)
		to_chat(user, span_warning("[src] seems to be blank..."))
		return
	var/width_height = "width"
	if(picture.psize_y > picture.psize_x)
		width_height = "height"
	var/photo_filename = "tmp_photo_[REF(picture)].png"
	user << browse_rsc(icon(picture.picture_image, dir = SOUTH, frame = 1), photo_filename)
	user << browse("<html><head><meta http-equiv='Content-Type' content='text/html; charset=UTF-8'><title>[name]</title></head>" \
		+ "<body style='overflow:hidden;margin:0;text-align:center'>" \
		+ "<img src='[photo_filename]' [width_height]='480' style='image-rendering:pixelated' />" \
		+ "[scribble ? "<br>Written on the back:<br><i>[scribble]</i>" : ""]"\
		+ "</body></html>", "window=photo_showing;size=[scribble ? "480x580" : "480x480"]")
	onclose(user, "[name]")
