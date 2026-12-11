//this fixes umbrella item and inhand textures breaking when opened or closed
/obj/item/umbrella/on_transform(obj/item/source, mob/user, active)
	. = ..()
	if(!isnull(post_init_icon_state))
		icon_state = active ? "[post_init_icon_state]_on" : post_init_icon_state
	inhand_icon_state = active ? on_inhand_icon_state : initial(inhand_icon_state)
	update_appearance(UPDATE_ICON_STATE)
	update_inhand_icon()
