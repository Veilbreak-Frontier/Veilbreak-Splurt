// Prevents mail packages from ever instantiating an abstract item type from job or quirk mail_goodies.
// Resolves any abstract item path to a valid concrete subtype before spawning so no ERROR items appear.
/obj/item/mail/Initialize(mapload)
	. = ..()
	for(var/obj/item/contained in contents)
		if(contained.abstract_type != contained.type)
			continue
		var/list/concrete_types = valid_subtypesof(contained.type)
		if(length(concrete_types))
			var/replacement_type = pick(concrete_types)
			new replacement_type(src)
		qdel(contained)
