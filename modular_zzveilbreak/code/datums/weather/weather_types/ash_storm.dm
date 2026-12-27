// Lightning and thunder storm culling + Linux/Wine particle draw-call optimization
/datum/weather/particle/ash_storm/New(list/z_levels, list/weather_data)
	if(isnull(weather_data?[WEATHER_FORCED_FLAGS]))
		weather_flags &= ~WEATHER_THUNDER

	return ..()

// Upstream spawns up to 16,000 particles with a 30s lifespan across an 800x800 box,
// leaving >85% off-screen while Wine/OpenGL still alpha-blends and rotates every quad.
// Reducing lifespan to 6s (particles cross the viewport in ~3.5s) and tightening pool/spawn
// limits preserves full visual density on screen while cutting render load by ~90%.
/particles/weather/ash_storm
	count = 900
	lifespan = 6 SECONDS
	min_spawn = 15
	max_spawn = 85
	spin = 0

/particles/weather/ash_storm/embers
	count = 200
	lifespan = 5 SECONDS
	min_spawn = 5
	max_spawn = 18
	spin = 0

/particles/weather/ash_storm/emberfall
	count = 450
	lifespan = 8 SECONDS
	min_spawn = 10
	max_spawn = 45
	spin = 0

/particles/weather/ash_storm/embers/emberfall
	count = 150
	lifespan = 8 SECONDS
	min_spawn = 5
	max_spawn = 20
	spin = 0
