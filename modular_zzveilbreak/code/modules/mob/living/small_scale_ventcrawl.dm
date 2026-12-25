// Grants TRAIT_VENTCRAWLER_ALWAYS to any living mob at or below 0.6 scale so they can
// ventcrawl without stripping, and removes it (safely ejecting from vents) if they grow larger.

#define SMALL_SCALE_VENTCRAWL_MAX 0.6001
#define SMALL_SCALE_VENTCRAWL_SOURCE "small_scale_ventcrawl"

/mob/living/Initialize(mapload)
	. = ..()
	sync_small_scale_ventcrawl(get_size(src))

/mob/living/update_size(new_size, cur_size)
	. = ..()
	if(.)
		sync_small_scale_ventcrawl(new_size)

/mob/living/proc/sync_small_scale_ventcrawl(current_scale)
	if(current_scale <= SMALL_SCALE_VENTCRAWL_MAX)
		ADD_TRAIT(src, TRAIT_VENTCRAWLER_ALWAYS, SMALL_SCALE_VENTCRAWL_SOURCE)
		return

	if(!HAS_TRAIT_FROM(src, TRAIT_VENTCRAWLER_ALWAYS, SMALL_SCALE_VENTCRAWL_SOURCE))
		return

	REMOVE_TRAIT(src, TRAIT_VENTCRAWLER_ALWAYS, SMALL_SCALE_VENTCRAWL_SOURCE)
	if((movement_type & VENTCRAWLING) && !HAS_TRAIT(src, TRAIT_VENTCRAWLER_ALWAYS) && !HAS_TRAIT(src, TRAIT_VENTCRAWLER_NUDE))
		var/turf/exit_turf = get_turf(src)
		if(exit_turf)
			forceMove(exit_turf)
		REMOVE_TRAIT(src, TRAIT_MOVE_VENTCRAWLING, VENTCRAWLING_TRAIT)
		update_pipe_vision()
		to_chat(src, span_warning("You grow too large for the ventilation shafts and tumble out!"))

#undef SMALL_SCALE_VENTCRAWL_MAX
#undef SMALL_SCALE_VENTCRAWL_SOURCE
