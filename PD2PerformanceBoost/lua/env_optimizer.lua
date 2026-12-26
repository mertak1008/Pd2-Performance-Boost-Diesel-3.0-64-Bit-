-- PD2 Performance Boost v2.0 - GPU / Post-Processing Optimizer
-- Hooked to: core/lib/managers/coreenvironmentcontrollermanager
-- Strict Lua 5.1 / LuaJIT compatible, 64-bit Payday 2 (Diesel 3.0 / DX11) userdata-safe.
-- Fair-play only: NEVER modifies flashbangs, concussion, smoke, or gameplay visibility.

if not _G.PD2PerfBoost or not _G.PD2PerfBoost._config_loaded then
	if ModPath then
		pcall(dofile, ModPath .. "lua/config.lua")
	else
		pcall(dofile, "mods/PD2PerformanceBoost/lua/config.lua")
	end
end

_G.PD2PerfBoost = _G.PD2PerfBoost or {}
local PD2PerfBoost = _G.PD2PerfBoost

if PD2PerfBoost._env_hooked then
	return
end
PD2PerfBoost._env_hooked = true

local FALLBACK_CFG = {
	enabled = true,
	potato_mode = false,
	disable_dof = true,
	disable_chromatic = true,
	disable_ao = true,
	disable_parallax = true,
	disable_aa = true,
	disable_color_grading = false,
	disable_bloom_flare = true
}

local function get_cfg()
	if type(PD2PerfBoost.get) == "function" then
		local ok, cfg = pcall(PD2PerfBoost.get, PD2PerfBoost)
		if ok and type(cfg) == "table" then
			return cfg
		end
	end
	return FALLBACK_CFG
end

-- 64-bit Diesel 3.0 C++ userdata-safe method lookup + invocation
local function safe_call(obj, method_name, ...)
	if obj == nil then
		return false
	end
	local ok_idx, fn = pcall(function()
		return obj[method_name]
	end)
	if not ok_idx or type(fn) ~= "function" then
		return false
	end
	local ok_call = pcall(fn, obj, ...)
	return ok_call
end

-- Safely toggles optional bloom/flare post-processor modifiers on the controller's viewport.
-- Never touches flashbangs, deferred lighting, or gameplay visibility passes.
local function set_optional_bloom_flare_visible(env_ctrl, visible)
	if type(Idstring) ~= "function" then
		return
	end
	pcall(function()
		local vp = nil
		if type(env_ctrl) == "table" then
			vp = env_ctrl._vp
		end
		if vp == nil then
			return
		end
		local ok_pp, hdr_pp = pcall(function()
			return vp:get_post_processor_effect("World", Idstring("hdr_post_processor"))
		end)
		if not ok_pp or not hdr_pp then
			return
		end
		local optional_modifiers = {
			"lens_flare",
			"bloom_combine",
			"vignette"
		}
		for i = 1, #optional_modifiers do
			local mod_name = optional_modifiers[i]
			pcall(function()
				local modifier = hdr_pp:modifier(Idstring(mod_name))
				if modifier then
					modifier:set_visibility(visible)
				end
			end)
		end
	end)
end

-- Safely applies active preset's post-processing overrides to the environment controller.
-- Recursion-guarded (_applying_env) and pcall-wrapped so _applying_env is ALWAYS reset to false.
PD2PerfBoost.apply_env_settings = function(self_mod, env_ctrl)
	if self_mod._applying_env then
		return
	end

	local target = env_ctrl
	if target == nil and managers then
		local ok_mgr, mgr_env = pcall(function()
			return managers.environment_controller
		end)
		if ok_mgr then
			target = mgr_env
		end
	end

	if target == nil then
		return
	end

	local cfg = get_cfg()
	if not cfg then
		return
	end

	-- Respect master enable toggle: do not force-disable effects when disabled,
	-- and cleanly restore vanilla render settings once if overrides were previously active.
	if cfg.enabled == false then
		if self_mod._env_overrides_active then
			self_mod._env_overrides_active = false
			self_mod._applying_env = true
			pcall(function()
				set_optional_bloom_flare_visible(target, true)
				safe_call(target, "refresh_render_settings")
			end)
			self_mod._applying_env = false
		end
		return
	end

	self_mod._applying_env = true
	self_mod._env_overrides_active = true

	local ok, err = pcall(function()
		if cfg.disable_dof then
			safe_call(target, "set_dof_setting", "none")
		end
		if cfg.disable_chromatic then
			safe_call(target, "set_chromatic_enabled", false)
		end
		if cfg.disable_ao then
			safe_call(target, "set_ao_setting", "off")
		end
		if cfg.disable_parallax then
			safe_call(target, "set_parallax_setting", false)
		end
		if cfg.disable_aa then
			safe_call(target, "set_aa_setting", "off")
		end
		if cfg.disable_color_grading then
			safe_call(target, "set_default_color_grading", "color_off")
		end
		if cfg.disable_bloom_flare or cfg.potato_mode then
			safe_call(target, "set_bloom_enabled", false)
			safe_call(target, "set_lens_flare_enabled", false)
			safe_call(target, "set_vignette_enabled", false)
			safe_call(target, "set_bloom_intensity", 0)
			set_optional_bloom_flare_visible(target, false)
		else
			set_optional_bloom_flare_visible(target, true)
		end
	end)

	self_mod._applying_env = false

	if not ok and type(log) == "function" then
		pcall(log, "[PD2PerfBoost] apply_env_settings error: " .. tostring(err))
	end
end

if Hooks and CoreEnvironmentControllerManager then
	Hooks:PostHook(
		CoreEnvironmentControllerManager,
		"init",
		"PD2PerfBoost_EnvInit",
		function(self)
			PD2PerfBoost:apply_env_settings(self)
		end
	)

	Hooks:PostHook(
		CoreEnvironmentControllerManager,
		"refresh_render_settings",
		"PD2PerfBoost_EnvRefresh",
		function(self)
			PD2PerfBoost:apply_env_settings(self)
		end
	)
end
