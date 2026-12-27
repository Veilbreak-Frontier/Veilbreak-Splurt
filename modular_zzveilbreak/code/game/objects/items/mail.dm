// Resolves abstract items inside mail packages to valid concrete subtypes using a per-type static cache.
/obj/item/mail/Initialize(mapload)
	. = ..()
	var/static/list/concrete_cache = list()
	for(var/obj/item/contained in contents)
		if(contained.abstract_type != contained.type)
			continue
		var/list/concrete_types = concrete_cache[contained.type]
		if(!concrete_types)
			concrete_types = valid_subtypesof(contained.type)
			concrete_cache[contained.type] = concrete_types
		if(length(concrete_types))
			var/replacement_type = pick(concrete_types)
			new replacement_type(src)
		qdel(contained)
