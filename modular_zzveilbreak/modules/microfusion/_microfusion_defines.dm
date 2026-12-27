/// Returned when the phase emtiter process is successful.
#define SHOT_SUCCESS "success"
/// Returned when a gun is fired but there is no phase emitter.
#define SHOT_FAILURE_NO_EMITTER "no phase emitter!"

// Slot defines for the gun.
/// The gun barrel slot.
#define GUN_SLOT_BARREL "barrel"
/// The gun underbarrel slot.
#define GUN_SLOT_UNDERBARREL "underbarrel"
/// The gun rail slot.
#define GUN_SLOT_RAIL "rail"
/// Unique slots, can hold as many as you want.
#define GUN_SLOT_UNIQUE "unique"
/// Camo slot. Because why would you put four overlapping camos on your gun?
#define GUN_SLOT_CAMO "camo"

// Restored techweb node defines & modular recharger/holster registration for MCR Microstar Microfusion

/obj/machinery/recharger/Initialize(mapload)
	. = ..()
	if(!allowed_devices[/obj/item/gun/microfusion])
		allowed_devices += typecacheof(list(
			/obj/item/stock_parts/power_store/cell/microfusion,
			/obj/item/gun/microfusion,
		))
		GLOB.detective_vest_allowed |= /obj/item/gun/microfusion
		GLOB.security_vest_allowed |= /obj/item/gun/microfusion
		GLOB.security_wintercoat_allowed |= /obj/item/gun/microfusion

/obj/machinery/recharger/item_interaction(mob/living/user, obj/item/attacking_item, list/modifiers)
	if(istype(attacking_item, /obj/item/gun/microfusion))
		var/obj/item/gun/microfusion/microfusion_gun = attacking_item
		if(microfusion_gun.cell?.chargerate <= 0)
			to_chat(user, span_notice("[microfusion_gun] cannot be recharged!"))
			return ITEM_INTERACT_BLOCKING
	return ..()
