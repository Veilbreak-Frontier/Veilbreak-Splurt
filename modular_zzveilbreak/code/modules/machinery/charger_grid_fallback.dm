// Allow cell chargers and borg recharging stations to fall back to the APC cell when grid surplus is zero.
/obj/machinery/cell_charger/process(seconds_per_tick)
	if(!charging || charging.percent() >= 100 || !anchored || !is_operational)
		return

	var/main_draw = charge_rate * seconds_per_tick
	if(!main_draw)
		return

	var/charge_given = charge_cell(main_draw, charging, grid_only = FALSE)
	if(charge_given)
		use_energy((charge_given + active_power_usage) * 0.01)

	update_appearance()

/obj/machinery/recharge_station/charge_target_cell(obj/item/stock_parts/power_store/cell/target, seconds_per_tick, charge_limit)
	PRIVATE_PROC(TRUE)

	var/charge_amount = recharge_speed * seconds_per_tick
	if(charge_limit)
		charge_amount = max(min(charge_amount, charge_limit - target.charge), 0)

	var/charge_given = charge_cell(charge_amount, target, grid_only = FALSE)
	if(charge_given)
		use_energy((charge_given + active_power_usage) * 0.01)

	return charge_given
