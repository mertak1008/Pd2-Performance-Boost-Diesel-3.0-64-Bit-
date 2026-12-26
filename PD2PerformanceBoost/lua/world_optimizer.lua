-- PD2 Performance Boost - World Particle Throttler & Incremental Memory/GC Optimizer
-- Hooked to: lib/setups/gamesetup
-- Strict Lua 5.1 / LuaJIT compatible, 64-bit Diesel 3.0 / DX11 userdata-safe, fair-play.

if not _G.PD2PerfBoost or not _G.PD2PerfBoost._config_loaded then
	if ModPath then
		pcall(dofile, ModPath .. "lua/config.lua")
	else
		pcall(dofile, "mods/PD2PerformanceBoost/lua/config.lua")
	end
end

local DEFAULT_CFG = {
	enabled = true,
	reduce_particles = true,
	particle_throttle_sec = 0.03,
	potato_mode = false,
	incremental_gc = true,
	gc_step_interval = 5.0
}

local PD2PerfBoost = _G.PD2PerfBoost
if PD2PerfBoost then
	if PD2PerfBoost._world_hooked then
		return
	end
	PD2PerfBoost._world_hooked = true
else
	if _G._PD2PerfBoost_world_hooked then
		return
	end
	_G._PD2PerfBoost_world_hooked = true
end

local GC_UNLOAD_STEP_KB = 256
local MIN_GC_INTERVAL_SEC = 0.5

local effect_mgr_hooked = false
local last_spawn_by_effect = {}
local tracked_effect_count = 0
local MAX_TRACKED_EFFECTS = 256
local last_gc_step_t = nil
local gc_accum_dt = 0

local function reset_particle_tracker()
	last_spawn_by_effect = {}
	tracked_effect_count = 0
end

local function get_cfg()
	local mod = _G.PD2PerfBoost
	if mod and type(mod.get) == "function" then
		local ok, cfg = pcall(mod.get, mod)
		if ok and type(cfg) == "table" then
			return cfg
		end
	end
	return DEFAULT_CFG
end

local function get_bool(cfg, key)
	local val = cfg and cfg[key]
	if type(val) == "boolean" then
		return val
	end
	return DEFAULT_CFG[key]
end

local function get_num(cfg, key)
	local val = cfg and cfg[key]
	if type(val) == "number" then
		return val
	end
	local n = tonumber(val)
	if type(n) == "number" then
		return n
	end
	return DEFAULT_CFG[key]
end

local function get_time_sec()
	if TimerManager then
		local ok, t = pcall(function()
			local game_timer = TimerManager:game()
			if game_timer then
				return game_timer:time()
			end
			return nil
		end)
		if ok and type(t) == "number" then
			return t
		end
	end
	if Application then
		local ok, t = pcall(function()
			return Application:time()
		end)
		if ok and type(t) == "number" then
			return t
		end
	end
	if os and type(os.clock) == "function" then
		local ok, t = pcall(os.clock)
		if ok and type(t) == "number" then
			return t
		end
	end
	return nil
end

-- Critical gameplay keywords that must ALWAYS spawn untouched (case-insensitive)
local GAMEPLAY_WHITELIST_KEYWORDS = {
	"laser",
	"trip",
	"flare",
	"waypoint",
	"interact",
	"tear",
	"gas",
	"poison",
	"molotov",
	"thermite",
	"flashlight",
	"gadget",
	"objective",
	"signal",
	"c4",
	"drill",
	"lance",
	"shaped_charge",
	"sniper",
	"ecm",
	"sentry",
	"viper",
	"incendiary",
	"smoke_grenade",
	"grenade_smoke",
	"beacon"
}

-- Known vanilla gameplay particle paths pre-hashed for release builds where tostring(Idstring) is hashed
local GAMEPLAY_WHITELIST_PATHS = {
	"effects/payday2/particles/weapons/parts/laser",
	"effects/payday2/particles/weapons/parts/laser_beam",
	"effects/particles/weapons/laser_beam",
	"effects/payday2/particles/weapons/tripmine_laser",
	"effects/payday2/particles/explosions/flare_ignition",
	"effects/payday2/particles/explosions/orange_flare",
	"effects/particles/explosions/orange_flare",
	"effects/payday2/particles/explosions/smoke_grenade_smoke",
	"effects/payday2/particles/explosions/quick_smoke_grenade",
	"effects/payday2/particles/weapons/grenade_smoke",
	"effects/payday2/particles/explosions/tear_gas",
	"effects/payday2/particles/weapons/tear_gas_smoke",
	"effects/particles/explosions/poison_gas",
	"effects/payday2/particles/explosions/poison_gas",
	"effects/payday2/particles/weapons/poison_gas_cloud",
	"effects/payday2/particles/explosions/viper_gas",
	"effects/payday2/particles/explosions/molotov_grenade",
	"effects/payday2/particles/explosions/molotov_grenade_enemy_on_fire",
	"effects/payday2/particles/explosions/molotov_grenade_enemy_on_fire_cheap",
	"effects/payday2/particles/explosions/molotov_grenade_enemy_on_fire_endless",
	"effects/payday2/particles/explosions/molotov_grenade_enemy_on_fire_endless_no_light",
	"effects/payday2/particles/explosions/molotov_grenade_enemy_on_fire_endless_cheap",
	"effects/payday2/particles/explosions/thermite",
	"effects/particles/fire/thermite_fire",
	"effects/payday2/particles/skills/drill_jammed",
	"effects/payday2/particles/impacts/drill_sparks",
	"effects/payday2/particles/impacts/thermal_lance_sparks",
	"effects/payday2/particles/explosions/shaped_charge_explosion",
	"effects/payday2/particles/weapons/c4_light",
	"effects/payday2/particles/character/taser_hittarget",
	"effects/payday2/particles/character/taser_thread",
	"effects/payday2/particles/character/taser_stop"
}

-- Known heavy decorative/ambient smoke, dust, debris, spark, and weather substrings culled in Potato Mode
local HEAVY_DECORATIVE_KEYWORDS = {
	"smoke",
	"dust",
	"debris",
	"weather",
	"rain",
	"snow",
	"fog",
	"mist",
	"steam",
	"exhaust",
	"chimney",
	"vent",
	"leaves",
	"leaf",
	"paper",
	"confetti",
	"ash",
	"ember",
	"spark",
	"rubble",
	"splinter",
	"shatter",
	"ambient",
	"wind",
	"sand",
	"dirt",
	"mud",
	"water_splash",
	"ripple"
}

local HEAVY_DECORATIVE_PATHS = {
	"effects/payday2/particles/impacts/dust_impact_pd2",
	"effects/payday2/particles/impacts/smoke_impact_pd2",
	"effects/payday2/particles/impacts/sparks/sparks_part_pd2",
	"effects/payday2/particles/impacts/heavy_metal_impact_pd2",
	"effects/payday2/particles/impacts/concrete_impact_pd2",
	"effects/payday2/particles/impacts/wood_impact_pd2",
	"effects/payday2/particles/impacts/glass_impact_pd2",
	"effects/payday2/particles/impacts/dirt_impact_pd2",
	"effects/payday2/particles/impacts/cloth_impact_pd2",
	"effects/payday2/particles/impacts/plastic_impact_pd2",
	"effects/particles/weather/rain_drop",
	"effects/particles/weather/snow_flakes"
}

local WHITELIST_HASHES = {}
local HEAVY_DECORATIVE_HASHES = {}

local function register_idstring_hashes(path_list, target_map)
	if type(Idstring) ~= "function" then
		return
	end
	for i = 1, #path_list do
		local path = path_list[i]
		local ok, id_obj = pcall(Idstring, path)
		if ok and id_obj ~= nil then
			target_map[tostring(id_obj)] = true
			local ok_key, key_str = pcall(function()
				return id_obj:key()
			end)
			if ok_key and type(key_str) == "string" then
				target_map[key_str] = true
			end
		end
	end
end

register_idstring_hashes(GAMEPLAY_WHITELIST_PATHS, WHITELIST_HASHES)
register_idstring_hashes(HEAVY_DECORATIVE_PATHS, HEAVY_DECORATIVE_HASHES)

local function get_effect_key_safely(eff_obj)
	if eff_obj == nil or type(eff_obj) == "string" then
		return nil
	end
	local ok, key_str = pcall(function()
		return eff_obj:key()
	end)
	if ok and type(key_str) == "string" then
		return key_str
	end
	return nil
end

local function is_whitelisted_effect(data)
	if data ~= nil and type(data) ~= "table" then
		return true
	end
	if type(data) == "table" and data.force_synch == true then
		return true
	end

	local eff_str = tostring(data and data.effect or "")
	if eff_str == "" then
		return false
	end

	if WHITELIST_HASHES[eff_str] then
		return true
	end

	local eff_obj = data and data.effect
	local eff_key = get_effect_key_safely(eff_obj)
	if eff_key and WHITELIST_HASHES[eff_key] then
		return true
	end

	local eff_lower = string.lower(eff_str)
	for i = 1, #GAMEPLAY_WHITELIST_KEYWORDS do
		if string.find(eff_lower, GAMEPLAY_WHITELIST_KEYWORDS[i], 1, true) then
			return true
		end
	end

	return false
end

local function is_heavy_decorative_effect(data, eff_str)
	if HEAVY_DECORATIVE_HASHES[eff_str] then
		return true
	end

	local eff_obj = type(data) == "table" and data.effect or nil
	local eff_key = get_effect_key_safely(eff_obj)
	if eff_key and HEAVY_DECORATIVE_HASHES[eff_key] then
		return true
	end

	local eff_lower = string.lower(eff_str)
	for i = 1, #HEAVY_DECORATIVE_KEYWORDS do
		if string.find(eff_lower, HEAVY_DECORATIVE_KEYWORDS[i], 1, true) then
			return true
		end
	end

	return false
end

local function should_skip_particle_spawn(data)
	local cfg = get_cfg()
	if not get_bool(cfg, "enabled") then
		return false
	end

	-- Whitelisted gameplay effects ALWAYS spawn untouched
	if is_whitelisted_effect(data) then
		return false
	end

	local potato = get_bool(cfg, "potato_mode")
	local reduce = get_bool(cfg, "reduce_particles")
	if not reduce and not potato then
		return false
	end

	local eff_str = tostring(type(data) == "table" and (data.effect or "") or "")

	-- In Potato Mode, aggressively cull known heavy ambient/decorative smoke, dust, debris, and weather
	if potato and eff_str ~= "" and is_heavy_decorative_effect(data, eff_str) then
		return true
	end

	if reduce or potato then
		local throttle_sec = get_num(cfg, "particle_throttle_sec")
		if potato and throttle_sec <= 0 then
			throttle_sec = DEFAULT_CFG.particle_throttle_sec
		end
		if throttle_sec > 0 then
			local now = get_time_sec()
			if type(now) == "number" then
				local eff_obj = type(data) == "table" and data.effect or nil
				local track_key = get_effect_key_safely(eff_obj) or eff_str
				if track_key == "" then
					track_key = "_default"
				end
				local prev_t = last_spawn_by_effect[track_key]
				if prev_t ~= nil and now >= prev_t and (now - prev_t) < throttle_sec then
					return true
				end
				if prev_t == nil then
					if tracked_effect_count >= MAX_TRACKED_EFFECTS then
						last_spawn_by_effect = {}
						tracked_effect_count = 0
					end
					tracked_effect_count = tracked_effect_count + 1
				end
				last_spawn_by_effect[track_key] = now
			end
		end
	end

	return false
end

-- EffectManager methods taking an effect handle ID as argument #1 (after self)
local EFFECT_HANDLE_METHODS = {
	"kill",
	"fade_kill",
	"move",
	"rotate",
	"move_rotate",
	"set_hidden",
	"set_frozen",
	"set_simulator_var",
	"set_remaining_lifetime"
}

local function probe_method(obj, method_name)
	local ok, fn = pcall(function()
		return obj[method_name]
	end)
	if ok and type(fn) == "function" then
		return fn
	end
	return nil
end

local function make_spawn_wrapper(orig_spawn)
	return function(self_em, data, ...)
		local ok_skip, skip = pcall(should_skip_particle_spawn, data)
		if ok_skip and skip then
			return -1
		end
		return orig_spawn(self_em, data, ...)
	end
end

local function make_safe_handle_wrapper(orig_fn)
	return function(self_em, id, ...)
		if id == nil or id == -1 then
			return
		end
		return orig_fn(self_em, id, ...)
	end
end

local function make_safe_alive_wrapper(orig_fn)
	return function(self_em, id, ...)
		if id == nil or id == -1 then
			return false
		end
		return orig_fn(self_em, id, ...)
	end
end

local function wrap_method_table(target, probe_source)
	local src = probe_source or target
	local already_ok, already = pcall(function()
		return target._pd2_perf_boost_wrapped
	end)
	if already_ok and already == true then
		return true
	end

	local orig_spawn = probe_method(src, "spawn")
	if not orig_spawn then
		return false
	end

	local ok_write = pcall(function()
		target._pd2_perf_boost_wrapped = true
		target.spawn = make_spawn_wrapper(orig_spawn)

		for i = 1, #EFFECT_HANDLE_METHODS do
			local m_name = EFFECT_HANDLE_METHODS[i]
			local orig_fn = probe_method(src, m_name)
			if orig_fn then
				target[m_name] = make_safe_handle_wrapper(orig_fn)
			end
		end

		local orig_alive = probe_method(src, "alive")
		if orig_alive then
			target.alive = make_safe_alive_wrapper(orig_alive)
		end
	end)

	return ok_write
end

local function ensure_effect_manager_hooked()
	if effect_mgr_hooked then
		return true
	end
	if not World then
		return false
	end

	local ok_em, em = pcall(function()
		return World:effect_manager()
	end)
	if not ok_em or em == nil then
		return false
	end

	-- Case 1: EffectManager is a Lua table
	if type(em) == "table" then
		if wrap_method_table(em, em) then
			effect_mgr_hooked = true
			return true
		end
	end

	-- Case 2: EffectManager is C++ userdata in 64-bit Diesel 3.0
	local ok_mt, mt = pcall(getmetatable, em)
	if ok_mt and type(mt) == "table" then
		local ok_idx, idx = pcall(function()
			return mt.__index
		end)

		if ok_idx and type(idx) == "table" then
			if wrap_method_table(idx, em) then
				effect_mgr_hooked = true
				return true
			end
		elseif ok_idx and type(idx) == "function" then
			local ok_flag, already = pcall(function()
				return em._pd2_perf_boost_wrapped
			end)
			if ok_flag and already == true then
				effect_mgr_hooked = true
				return true
			end

			local orig_spawn = probe_method(em, "spawn")
			if orig_spawn then
				local overrides = {
					_pd2_perf_boost_wrapped = true,
					spawn = make_spawn_wrapper(orig_spawn)
				}
				for i = 1, #EFFECT_HANDLE_METHODS do
					local m_name = EFFECT_HANDLE_METHODS[i]
					local orig_fn = probe_method(em, m_name)
					if orig_fn then
						overrides[m_name] = make_safe_handle_wrapper(orig_fn)
					end
				end
				local orig_alive = probe_method(em, "alive")
				if orig_alive then
					overrides.alive = make_safe_alive_wrapper(orig_alive)
				end

				local orig_index = idx
				local ok_set = pcall(function()
					mt.__index = function(ud, key)
						local ov = overrides[key]
						if ov ~= nil then
							return ov
						end
						return orig_index(ud, key)
					end
				end)
				if ok_set then
					effect_mgr_hooked = true
					return true
				end
			end
		end
	end

	-- Case 3: Fallback proxy wrapper on World:effect_manager() if userdata metatable is locked
	local world_target = nil
	if type(World) == "table" then
		world_target = World
	else
		local ok_wmt, wmt = pcall(getmetatable, World)
		if ok_wmt and type(wmt) == "table" and type(wmt.__index) == "table" then
			world_target = wmt.__index
		end
	end

	local orig_get_em = world_target and probe_method(world_target, "effect_manager")
	local orig_spawn = probe_method(em, "spawn")
	if world_target and orig_get_em and orig_spawn then
		local cached_raw_em = nil
		local cached_proxy = nil

		local function build_proxy(raw_em)
			local proxy = {
				_pd2_perf_boost_wrapped = true
			}
			local raw_spawn = probe_method(raw_em, "spawn")
			if raw_spawn then
				local wrapped_spawn = make_spawn_wrapper(raw_spawn)
				proxy.spawn = function(_, data, ...)
					return wrapped_spawn(raw_em, data, ...)
				end
			end
			for i = 1, #EFFECT_HANDLE_METHODS do
				local m_name = EFFECT_HANDLE_METHODS[i]
				local raw_fn = probe_method(raw_em, m_name)
				if raw_fn then
					local wrapped_fn = make_safe_handle_wrapper(raw_fn)
					proxy[m_name] = function(_, id, ...)
						return wrapped_fn(raw_em, id, ...)
					end
				end
			end
			local raw_alive = probe_method(raw_em, "alive")
			if raw_alive then
				local wrapped_alive = make_safe_alive_wrapper(raw_alive)
				proxy.alive = function(_, id, ...)
					return wrapped_alive(raw_em, id, ...)
				end
			end

			local bound_cache = {}
			setmetatable(proxy, {
				__index = function(_, key)
					local cached = bound_cache[key]
					if cached ~= nil then
						return cached
					end
					local fn = probe_method(raw_em, key)
					if fn then
						local bound = function(_, ...)
							return fn(raw_em, ...)
						end
						bound_cache[key] = bound
						return bound
					end
					return nil
				end
			})
			return proxy
		end

		local ok_wrap_world = pcall(function()
			world_target.effect_manager = function(self_world, ...)
				local cur_em = orig_get_em(self_world, ...)
				if cur_em == nil then
					return nil
				end
				if cur_em ~= cached_raw_em or cached_proxy == nil then
					cached_raw_em = cur_em
					cached_proxy = build_proxy(cur_em)
				end
				return cached_proxy
			end
		end)
		if ok_wrap_world then
			effect_mgr_hooked = true
			return true
		end
	end

	return false
end

local function apply_gc_tuning(cfg)
	if get_bool(cfg, "enabled") and get_bool(cfg, "incremental_gc") then
		pcall(collectgarbage, "setpause", 110)
		pcall(collectgarbage, "setstepmul", 200)
	else
		pcall(collectgarbage, "setpause", 200)
		pcall(collectgarbage, "setstepmul", 200)
	end
end

local function apply_world_settings_impl()
	reset_particle_tracker()
	ensure_effect_manager_hooked()

	local cfg = get_cfg()
	apply_gc_tuning(cfg)

	if get_bool(cfg, "enabled") and get_bool(cfg, "incremental_gc") then
		pcall(collectgarbage, "step", 32)
	end
end

if _G.PD2PerfBoost then
	function _G.PD2PerfBoost:apply_world_settings()
		pcall(apply_world_settings_impl)
	end
end

-- Attempt initial EffectManager hook if World is already initialized
ensure_effect_manager_hooked()
apply_gc_tuning(get_cfg())

local function safe_post_hook(obj, method_name, hook_id, callback)
	if not (Hooks and type(Hooks.PostHook) == "function" and obj) then
		return false
	end
	local fn = probe_method(obj, method_name)
	if not fn then
		return false
	end
	local ok = pcall(function()
		Hooks:PostHook(obj, method_name, hook_id, callback)
	end)
	return ok
end

if GameSetup then
	safe_post_hook(GameSetup, "init_managers", "PD2PerfBoost_GameSetup_init_managers", function()
		if _G.PD2PerfBoost and type(_G.PD2PerfBoost.apply_world_settings) ~= "function" then
			function _G.PD2PerfBoost:apply_world_settings()
				pcall(apply_world_settings_impl)
			end
		end
		ensure_effect_manager_hooked()
		apply_gc_tuning(get_cfg())
	end)

	safe_post_hook(GameSetup, "init_finalize", "PD2PerfBoost_GameSetup_init_finalize", function()
		reset_particle_tracker()
		last_gc_step_t = nil
		gc_accum_dt = 0
		ensure_effect_manager_hooked()
	end)

	safe_post_hook(GameSetup, "update", "PD2PerfBoost_GameSetup_update", function(_, t, dt)
		if not effect_mgr_hooked then
			ensure_effect_manager_hooked()
		end

		local cfg = get_cfg()
		if not (get_bool(cfg, "enabled") and get_bool(cfg, "incremental_gc")) then
			return
		end

		local interval = get_num(cfg, "gc_step_interval")
		if interval < MIN_GC_INTERVAL_SEC then
			interval = MIN_GC_INTERVAL_SEC
		end

		if type(t) == "number" then
			if last_gc_step_t == nil or t < last_gc_step_t then
				last_gc_step_t = t
				return
			end
			if (t - last_gc_step_t) >= interval then
				last_gc_step_t = t
				pcall(collectgarbage, "step", 64)
			end
		else
			local step_dt = (type(dt) == "number" and dt > 0) and math.min(dt, 1.0) or 0
			gc_accum_dt = gc_accum_dt + step_dt
			if gc_accum_dt >= interval then
				gc_accum_dt = 0
				pcall(collectgarbage, "step", 64)
			end
		end
	end)

	local function on_mission_unload()
		reset_particle_tracker()
		last_gc_step_t = nil
		gc_accum_dt = 0

		local cfg = get_cfg()
		if get_bool(cfg, "enabled") and get_bool(cfg, "incremental_gc") then
			pcall(collectgarbage, "step", GC_UNLOAD_STEP_KB)
		end
	end

	safe_post_hook(GameSetup, "destroy", "PD2PerfBoost_GameSetup_destroy", on_mission_unload)
	safe_post_hook(GameSetup, "unload_packages", "PD2PerfBoost_GameSetup_unload_packages", on_mission_unload)
end
