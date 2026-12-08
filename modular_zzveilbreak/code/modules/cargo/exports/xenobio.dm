/// Double cargo export payout for cores harvested from SLIME_EFFECT_GOLD slimes + exports for special mutation cores
/datum/export/slime_extract_grey/get_base_cost(obj/item/slime_extract/extract)
	. = ..()
	if(istype(extract) && extract.gold_transformed)
		return . * 2

/datum/export/slime_extract_common/get_base_cost(obj/item/slime_extract/extract)
	. = ..()
	if(istype(extract) && extract.gold_transformed)
		return . * 2

/datum/export/slime_extract_uncommon/get_base_cost(obj/item/slime_extract/extract)
	. = ..()
	if(istype(extract) && extract.gold_transformed)
		return . * 2

/datum/export/slime_extract_rare/get_base_cost(obj/item/slime_extract/extract)
	. = ..()
	if(istype(extract) && extract.gold_transformed)
		return . * 2

/datum/export/slime_extract_epic/get_base_cost(obj/item/slime_extract/extract)
	. = ..()
	if(istype(extract) && extract.gold_transformed)
		return . * 2

/datum/export/slime_extract_rainbow/get_base_cost(obj/item/slime_extract/extract)
	. = ..()
	if(istype(extract) && extract.gold_transformed)
		return . * 2

/datum/export/slime_extract_special
	cost = CARGO_CRATE_VALUE * 0.55
	unit_name = "special mutation slime core"
	export_types = list(
		/obj/item/slime_extract/darkgreen,
		/obj/item/slime_extract/cobalt,
		/obj/item/slime_extract/darkgrey,
		/obj/item/slime_extract/crimson,
	)

/datum/export/slime_extract_special/get_base_cost(obj/item/slime_extract/extract)
	. = ..()
	if(istype(extract) && extract.gold_transformed)
		return . * 2
