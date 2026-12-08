/// Innate teleport action granted to slimes with SLIME_EFFECT_BLUESPACE
/datum/action/innate/slime/teleport
	name = "Slime Blink"
	desc = "Spend stored electric charge to teleport randomly nearby."
	button_icon = 'icons/mob/actions/actions_spells.dmi'
	button_icon_state = "blink"

/datum/action/innate/slime/teleport/Activate()
	var/mob/living/basic/slime/slime_owner = owner
	if(!istype(slime_owner) || IS_UNCONSCIOUS_OR_CRIT(slime_owner))
		return
	if(slime_owner.powerlevel <= SLIME_MIN_POWER)
		to_chat(slime_owner, span_warning("Not enough electrical charge to teleport!"))
		return
	var/spent_power = rand(1, slime_owner.powerlevel)
	if(do_teleport(slime_owner, get_turf(slime_owner), spent_power, asoundin = 'sound/effects/phasein.ogg', channel = TELEPORT_CHANNEL_BLUESPACE))
		slime_owner.powerlevel = max(SLIME_MIN_POWER, slime_owner.powerlevel - spent_power)

/// One-way evolution action granted to sentient slimes with SLIME_EFFECT_GREEN
/datum/action/innate/slime/jelly_evolve
	name = "Slimeperson Evolution"
	desc = "Evolve from your slime form into a humanoid slimeperson. A one-way trip."
	button_icon = 'icons/mob/actions/actions_spells.dmi'
	button_icon_state = "transformslime"

/datum/action/innate/slime/jelly_evolve/Activate()
	var/mob/living/basic/slime/evolver = owner
	if(!istype(evolver) || IS_UNCONSCIOUS_OR_CRIT(evolver))
		return
	if(!evolver.mind)
		return
	var/ooze_colour = evolver.slime_type?.rgb_code || "#FFFFFF"
	var/mob/living/carbon/human/species/jelly/slime/new_slimeperson = new(evolver.drop_location())
	new_slimeperson.dna.features[FEATURE_MUTANT_COLOR] = ooze_colour
	new_slimeperson.fully_replace_character_name(null, evolver.real_name)
	new_slimeperson.underwear = "Nude"
	new_slimeperson.undershirt = "Nude"
	new_slimeperson.socks = "Nude"
	new_slimeperson.updateappearance(mutcolor_update = TRUE)
	evolver.visible_message(
		span_warning("[evolver] reshapes its cytoplasm into a humanoid form!"),
		span_notice("You reshape your cytoplasm into a humanoid slimeperson!"),
	)
	evolver.mind.transfer_to(new_slimeperson)
	qdel(evolver)

/// Transformative extracts: replace previous effect cleanly and support all 21 slime colours
/obj/item/slimecross/transformative/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!user.Adjacent(interacting_with) || !isslime(interacting_with))
		return NONE
	var/mob/living/basic/slime/slime_target = interacting_with
	if(slime_target.stat == DEAD)
		to_chat(user, span_warning("The slime is dead!"))
		return ITEM_INTERACT_BLOCKING
	if(slime_target.transformeffects & effect_applied)
		to_chat(user, span_warning("This slime already has the [colour] transformative effect applied!"))
		return ITEM_INTERACT_BLOCKING
	to_chat(user, span_notice("You apply [src] to [slime_target]."))
	do_effect(slime_target, user)
	slime_target.transformeffects = effect_applied
	slime_target.regenerate_icons()
	qdel(src)
	return ITEM_INTERACT_SUCCESS

/obj/item/slimecross/transformative/do_effect(mob/living/basic/slime/slime_mob, mob/user)
	if(slime_mob.transformeffects & SLIME_EFFECT_LIGHT_PINK)
		slime_mob.transform_master_ref = null
	if(slime_mob.transformeffects & SLIME_EFFECT_METAL)
		var/old_max = slime_mob.maxHealth
		slime_mob.maxHealth = max(1, round(old_max / 1.3))
		slime_mob.health = clamp(slime_mob.health, 1, slime_mob.maxHealth)
	if(slime_mob.transformeffects & SLIME_EFFECT_BLUESPACE)
		QDEL_NULL(slime_mob.transform_teleport_action)
	if(slime_mob.transformeffects & SLIME_EFFECT_GREEN)
		QDEL_NULL(slime_mob.transform_evolve_action)
	if(slime_mob.transformeffects & SLIME_EFFECT_SEPIA)
		slime_mob.remove_movespeed_modifier(/datum/movespeed_modifier/slime_transformative_sepia)
	return ..()

/obj/item/slimecross/transformative/grey
	effect_desc = "Slimes split into one additional slime."

/obj/item/slimecross/transformative/orange
	effect_desc = "Slimes will light people on fire when they shock them."

/obj/item/slimecross/transformative/purple
	effect_desc = "Slimes will regenerate slowly."

/obj/item/slimecross/transformative/blue
	effect_desc = "Slimes will always retain a slime of their original colour when splitting."

/obj/item/slimecross/transformative/yellow
	effect_desc = "Slimes will gain electric charge faster."

/obj/item/slimecross/transformative/darkpurple
	effect_desc = "Slime rapidly converts atmospheric plasma to oxygen, healing in the process."

/obj/item/slimecross/transformative/darkblue
	effect_desc = "Slimes take reduced damage from water."

/obj/item/slimecross/transformative/silver
	effect_desc = "Slimes will no longer lose nutrition over time or feed."

/obj/item/slimecross/transformative/bluespace
	effect_desc = "Slimes can teleport to targets when charged, and sentient slimes gain a blink ability."

/obj/item/slimecross/transformative/bluespace/do_effect(mob/living/basic/slime/slime_mob, mob/user)
	. = ..()
	slime_mob.grant_transform_bluespace_action()

/obj/item/slimecross/transformative/cerulean
	effect_desc = "Slime makes another adult of the same colour rather than splitting into babies, with half the nutrition."

/obj/item/slimecross/transformative/pyrite
	effect_desc = "Slime always splits into totally random colors, except rainbow. Can never yield a rainbow slime."

/obj/item/slimecross/transformative/red
	effect_desc = "Slimes deal 10% more damage when feeding and attacking."

/obj/item/slimecross/transformative/green
	effect_desc = "Grants sentient slimes the ability to evolve into a slimeperson at will, once."

/obj/item/slimecross/transformative/green/do_effect(mob/living/basic/slime/slime_mob, mob/user)
	. = ..()
	slime_mob.grant_transform_green_action()

/obj/item/slimecross/transformative/gold
	effect_desc = "Slime extracts harvested from these slimes will sell for double the price."

/obj/item/slimecross/transformative/oil
	effect_desc = "Slime douses anything it feeds on in welding fuel."

/obj/item/slimecross/transformative/black
	effect_desc = "Slime becomes nearly transparent."

/obj/item/slimecross/transformative/lightpink
	effect_desc = "Slimes may become possessed by supernatural forces loyal to the applier."

/obj/item/slimecross/transformative/lightpink/do_effect(mob/living/basic/slime/slime_mob, mob/user)
	. = ..()
	if(isliving(user))
		slime_mob.transform_master_ref = WEAKREF(user)
		slime_mob.befriend(user)
	INVOKE_ASYNC(slime_mob, TYPE_PROC_REF(/mob/living/basic/slime, offer_transform_sentience))

/obj/item/slimecross/transformative/adamantine
	effect_desc = "Slimes take 50% reduced damage from brute attacks."

/obj/item/slimecross/transformative/rainbow
	effect_desc = "Slime randomly changes color periodically."
