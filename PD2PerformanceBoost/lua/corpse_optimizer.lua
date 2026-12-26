-- PD2PerformanceBoost v2.0: Corpse & Shield Limit Optimizer
-- Hooked to: lib/managers/enemymanager
-- Strict Lua 5.1 / LuaJIT compatible (64-bit Diesel 3.0 / SuperBLT safe)
-- Fair-play & stealth-safe: protects pagers, bodybags, and converted/interacting units

if (not _G.PD2PerfBoost or not _G.PD2PerfBoost._config_loaded) and ModPath then
	pcall(dofile, ModPath .. "lua/config.lua")
end

if not EnemyManager then
	return
end

if _G.PD2PerfBoost then
	if _G.PD2PerfBoost._corpse_hooked then
		return
	end
	_G.PD2PerfBoost._corpse_hooked = true
else
	if _G._PD2PerfBoost_corpse_hooked then
		return
	end
	_G._PD2PerfBoost_corpse_hooked = true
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

local ORIG_MAX_NR_CORPSES = EnemyManager._MAX_NR_CORPSES
local ORIG_MAX_NR_SHIELDS = EnemyManager._MAX_NR_SHIELDS
local STEALTH_SAFE_MIN_CORPSES = 8

local function get_cfg()
	if _G.PD2PerfBoost and type(_G.PD2PerfBoost.get) == "function" then
		local ok, cfg = pcall(_G.PD2PerfBoost.get, _G.PD2PerfBoost)
		if ok and type(cfg) == "table" then
			return cfg
		end
	end
	return DEFAULT_CFG
end

local function get_bool(val, fallback)
	if val == nil then
		return fallback
	end
	return val == true
end

-- Explicitly handles numeric 0 (e.g. potato mode corpse_limit = 0 / shield_limit = 0)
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

-- Stealth check wrapped in pcall for 64-bit Diesel 3.0 safety
local function is_whisper_stealth()
	local ok, result = pcall(function()
		if managers and managers.groupai and type(managers.groupai.state) == "function" then
			local state = managers.groupai:state()
			if state and type(state.whisper_mode) == "function" then
				return state:whisper_mode() == true
			end
		end
		return false
	end)
	return ok and result == true
end

local function get_effective_corpse_cap(cfg)
	local cap = get_num(cfg.corpse_limit, DEFAULT_CFG.corpse_limit, 0, 16)
	local stealth_safe = get_bool(cfg.stealth_safe_corpses, DEFAULT_CFG.stealth_safe_corpses)
	if stealth_safe and is_whisper_stealth() then
		cap = math.max(STEALTH_SAFE_MIN_CORPSES, cap)
	end
	return cap
end

local function apply_interval_to_enemy_manager(em, cfg)
	if not em then
		return
	end
	if em._orig_corpse_disposal_upd_interval == nil then
		em._orig_corpse_disposal_upd_interval = em._corpse_disposal_upd_interval
	end

	if get_bool(cfg.enabled, DEFAULT_CFG.enabled) then
		local interval = get_num(cfg.corpse_cleanup_interval, DEFAULT_CFG.corpse_cleanup_interval, 0.1, 5.0)
		em._corpse_disposal_upd_interval = interval
	elseif em._orig_corpse_disposal_upd_interval ~= nil then
		em._corpse_disposal_upd_interval = em._orig_corpse_disposal_upd_interval
	end
end

local function apply_corpse_settings_impl()
	local cfg = get_cfg()
	local enabled = get_bool(cfg.enabled, DEFAULT_CFG.enabled)

	if enabled then
		local corpse_cap = get_effective_corpse_cap(cfg)
		local shield_cap = get_num(cfg.shield_limit, DEFAULT_CFG.shield_limit, 0, 8)
		local in_stealth = is_whisper_stealth()

		EnemyManager._MAX_NR_CORPSES = corpse_cap
		EnemyManager._MAX_NR_SHIELDS = shield_cap

		pcall(function()
			if managers and managers.enemy then
				local em = managers.enemy
				apply_interval_to_enemy_manager(em, cfg)
				-- Only force-enable disposal during loud; never disturb stealth pager/bodybag pipeline
				if not in_stealth and type(em.set_corpse_disposal_enabled) == "function" then
					em:set_corpse_disposal_enabled(true)
				end
			end
		end)
	else
		if ORIG_MAX_NR_CORPSES ~= nil then
			EnemyManager._MAX_NR_CORPSES = ORIG_MAX_NR_CORPSES
		end
		if ORIG_MAX_NR_SHIELDS ~= nil then
			EnemyManager._MAX_NR_SHIELDS = ORIG_MAX_NR_SHIELDS
		end
		pcall(function()
			if managers and managers.enemy then
				apply_interval_to_enemy_manager(managers.enemy, cfg)
			end
		end)
	end
end

-- Register live apply callback for Mod Options & preset switching
if _G.PD2PerfBoost then
	_G.PD2PerfBoost.apply_corpse_settings = function(self_mod)
		pcall(apply_corpse_settings_impl)
	end
end

-- Cap active dead ragdolls (stealth-safe: never clamps below 8 during whisper mode when protected)
local orig_corpse_limit = EnemyManager.corpse_limit
function EnemyManager:corpse_limit(...)
	local cfg = get_cfg()
	if not get_bool(cfg.enabled, DEFAULT_CFG.enabled) then
		if type(orig_corpse_limit) == "function" then
			return orig_corpse_limit(self, ...)
		end
		return ORIG_MAX_NR_CORPSES or DEFAULT_CFG.corpse_limit
	end

	local cap = get_effective_corpse_cap(cfg)
	if type(orig_corpse_limit) == "function" then
		local orig = orig_corpse_limit(self, ...)
		if type(orig) == "number" then
			return math.min(orig, cap)
		end
	end
	return cap
end

-- Cap lingering dropped shields when supported by the game version
if type(EnemyManager.shield_limit) == "function" then
	local orig_shield_limit = EnemyManager.shield_limit
	function EnemyManager:shield_limit(...)
		local cfg = get_cfg()
		if not get_bool(cfg.enabled, DEFAULT_CFG.enabled) then
			return orig_shield_limit(self, ...)
		end

		local cap = get_num(cfg.shield_limit, DEFAULT_CFG.shield_limit, 0, 8)
		local orig = orig_shield_limit(self, ...)
		if type(orig) == "number" then
			return math.min(orig, cap)
		end
		return cap
	end
end

-- Sync disposal interval and fallback limits on EnemyManager init and disposal ticks
if Hooks and Hooks.PostHook then
	Hooks:PostHook(EnemyManager, "init", "PD2PerfBoost_EnemyManager_init", function(self)
		local cfg = get_cfg()
		apply_interval_to_enemy_manager(self, cfg)
		if get_bool(cfg.enabled, DEFAULT_CFG.enabled) then
			EnemyManager._MAX_NR_CORPSES = get_effective_corpse_cap(cfg)
			EnemyManager._MAX_NR_SHIELDS = get_num(cfg.shield_limit, DEFAULT_CFG.shield_limit, 0, 8)
		end
	end)

	if type(EnemyManager._upd_corpse_disposal) == "function" then
		Hooks:PostHook(EnemyManager, "_upd_corpse_disposal", "PD2PerfBoost_EnemyManager_upd_corpse_disposal", function(self)
			local cfg = get_cfg()
			apply_interval_to_enemy_manager(self, cfg)
		end)
	end
end
