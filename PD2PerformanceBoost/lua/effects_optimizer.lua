-- PD2PerformanceBoost v2.0: Weapon Effects, Shell Ejection, Blood Decals & Impact Throttler
-- Hooked to: lib/managers/gameplaycentralmanager, lib/units/weapons/newraycastweaponbase
-- Strict Lua 5.1 / LuaJIT compatible (64-bit Diesel 3.0 / SuperBLT safe)
-- Fair-play: purely visual/audio impact and shell casing optimizations

if (not _G.PD2PerfBoost or not _G.PD2PerfBoost._config_loaded) and ModPath then
	pcall(dofile, ModPath .. "lua/config.lua")
end

local DEFAULT_CFG = {
	enabled = true,
	potato_mode = false,
	corpse_limit = 4,
	corpse_cleanup_interval = 0.5,
	stealth_safe_corpses = true,
	shield_limit = 2,
	disable_shells = true,
	throttle_impacts = true,
	impact_throttle_sec = 0.08,
	disable_blood_decals = false
}

local function get_cfg()
	if _G.PD2PerfBoost and type(_G.PD2PerfBoost.get) == "function" then
		local ok, cfg = pcall(_G.PD2PerfBoost.get, _G.PD2PerfBoost)
		if ok and type(cfg) == "table" then
			return cfg
		end
	end
	return DEFAULT_CFG
end

local function is_hooked(flag)
	if _G.PD2PerfBoost then
		return _G.PD2PerfBoost[flag] == true
	end
	return _G["_PD2PerfBoost_" .. flag] == true
end

local function mark_hooked(flag)
	if _G.PD2PerfBoost then
		_G.PD2PerfBoost[flag] = true
	else
		_G["_PD2PerfBoost_" .. flag] = true
	end
end

local function get_bool(val, fallback)
	if val == nil then
		return fallback
	end
	return val == true
end

local function get_num(val, fallback, min_val, max_val)
	local n = nil
	if type(val) == "number" then
		n = val
	elseif val ~= nil then
		n = tonumber(val)
	end
	if type(n) ~= "number" then
		n = fallback
	end
	if min_val ~= nil then
		n = math.max(min_val, n)
	end
	if max_val ~= nil then
		n = math.min(max_val, n)
	end
	return n
end

-- Wrapped in pcall for 64-bit Diesel 3.0 C++ userdata safety
local function get_game_time()
	local ok, t = pcall(function()
		if TimerManager and TimerManager.game then
			local game_timer = TimerManager:game()
			if game_timer and game_timer.time then
				return game_timer:time()
			end
		end
		return nil
	end)
	if ok and type(t) == "number" then
		return t
	end
	return nil
end

local function sync_weapon_shell_flag(weapon)
	if not weapon then
		return
	end
	if weapon._orig_shell_ejection_effect == nil then
		weapon._orig_shell_ejection_effect = weapon._use_shell_ejection_effect
	end

	local cfg = get_cfg()
	local enabled = get_bool(cfg.enabled, DEFAULT_CFG.enabled)
	local disable_shells = get_bool(cfg.disable_shells, DEFAULT_CFG.disable_shells)

	if enabled and disable_shells then
		weapon._use_shell_ejection_effect = false
	elseif weapon._orig_shell_ejection_effect ~= nil then
		weapon._use_shell_ejection_effect = weapon._orig_shell_ejection_effect
	end
end

-- Pass 1: GamePlayCentralManager impact particle/decal & blood splatter throttling
if GamePlayCentralManager and not is_hooked("_gpc_hooked") then
	mark_hooked("_gpc_hooked")

	if type(GamePlayCentralManager.play_impact_sound_and_effects) == "function" then
		local orig_play_impact = GamePlayCentralManager.play_impact_sound_and_effects
		local last_impact_t = nil

		function GamePlayCentralManager:play_impact_sound_and_effects(...)
			local cfg = get_cfg()
			if get_bool(cfg.enabled, DEFAULT_CFG.enabled) and get_bool(cfg.throttle_impacts, DEFAULT_CFG.throttle_impacts) then
				local throttle_sec = get_num(cfg.impact_throttle_sec, DEFAULT_CFG.impact_throttle_sec, 0.0, 0.5)
				if throttle_sec > 0 then
					local now = get_game_time()
					if type(now) == "number" then
						if last_impact_t and now >= last_impact_t and (now - last_impact_t) < throttle_sec then
							return
						end
						last_impact_t = now
					end
				end
			end
			return orig_play_impact(self, ...)
		end
	end

	if type(GamePlayCentralManager.play_impact_flesh) == "function" then
		local orig_play_impact_flesh = GamePlayCentralManager.play_impact_flesh
		local last_flesh_t = nil

		function GamePlayCentralManager:play_impact_flesh(params, ...)
			local cfg = get_cfg()
			if get_bool(cfg.enabled, DEFAULT_CFG.enabled) then
				local potato = get_bool(cfg.potato_mode, DEFAULT_CFG.potato_mode)
				local disable_blood = get_bool(cfg.disable_blood_decals, DEFAULT_CFG.disable_blood_decals)
				local throttle_impacts = get_bool(cfg.throttle_impacts, DEFAULT_CFG.throttle_impacts)

				-- Skip pure-visual blood splatter decals when blood decals are disabled or in potato mode
				if disable_blood or potato then
					if type(params) ~= "table" or params.no_sound == true then
						return
					end
				end

				local throttle_sec = 0
				if throttle_impacts then
					throttle_sec = get_num(cfg.impact_throttle_sec, DEFAULT_CFG.impact_throttle_sec, 0.0, 0.5)
				end
				if disable_blood or potato then
					local blood_floor = potato and 0.45 or 0.30
					throttle_sec = math.max(throttle_sec, blood_floor)
				end

				if throttle_sec > 0 then
					local now = get_game_time()
					if type(now) == "number" then
						if last_flesh_t and now >= last_flesh_t and (now - last_flesh_t) < throttle_sec then
							return
						end
						last_flesh_t = now
					end
				end
			end
			return orig_play_impact_flesh(self, params, ...)
		end
	end
end

-- Pass 2: NewRaycastWeaponBase shell casing ejection suppression (live-toggleable mid-heist)
if NewRaycastWeaponBase and not is_hooked("_weapon_hooked") then
	mark_hooked("_weapon_hooked")

	if type(NewRaycastWeaponBase._eject_shell) == "function" then
		local orig_eject_shell = NewRaycastWeaponBase._eject_shell

		function NewRaycastWeaponBase:_eject_shell(...)
			local cfg = get_cfg()
			if get_bool(cfg.enabled, DEFAULT_CFG.enabled) and get_bool(cfg.disable_shells, DEFAULT_CFG.disable_shells) then
				return
			end
			return orig_eject_shell(self, ...)
		end
	end

	if Hooks and Hooks.PostHook then
		Hooks:PostHook(NewRaycastWeaponBase, "init", "PD2PerfBoost_NewRaycastWeaponBase_init", function(self)
			sync_weapon_shell_flag(self)
		end)
	end

	-- Sync shell flag before firing so toggling Mod Options mid-heist works on already-equipped weapons
	if Hooks and Hooks.PreHook and type(NewRaycastWeaponBase.fire) == "function" then
		Hooks:PreHook(NewRaycastWeaponBase, "fire", "PD2PerfBoost_NewRaycastWeaponBase_fire_shells", function(self)
			sync_weapon_shell_flag(self)
		end)
	end
end
