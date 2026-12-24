// Veilbreak BYOND 516.1690+ Genesis initialization fix for Master/New().
/datum/controller/master/New()
	usr = null

	if(!config)
		config = new

	if(!random_seed)
		#ifdef UNIT_TESTS
		random_seed = 29051994
		#else
		random_seed = rand(1, 1e9)
		#endif
		rand_seed(random_seed)

	var/list/_subsystems = list()
	subsystems = _subsystems
	if(Master != src)
		if(istype(Master))
			Recover()
			qdel(Master)
			Master = src
		else
			Master = src
			var/list/subsystem_types = subtypesof(/datum/controller/subsystem)
			sortTim(subsystem_types, GLOBAL_PROC_REF(cmp_subsystem_init_stage))

			var/list/existing_subsystems = list()
			for(var/global_var in global.vars)
				var/val
				try
					val = global.vars[global_var]
				catch
					continue
				if(istype(val, /datum/controller/subsystem))
					existing_subsystems += val

			for(var/I in subsystem_types)
				var/ss_idx = existing_subsystems.Find(I)
				if(ss_idx)
					_subsystems += existing_subsystems[ss_idx]
				else
					_subsystems += new I

	if(!GLOB)
		new /datum/controller/global_vars
