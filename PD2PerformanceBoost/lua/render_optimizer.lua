-- PD2 Performance Boost v2.0 - Viewport & Shadow/Light Render Optimizer
-- Hooked to: core/lib/managers/viewport/coreviewportmanager
-- Strict Lua 5.1 / LuaJIT compatible, 64-bit Payday 2 (Diesel 3.0 / DX11) userdata-safe.
-- NEVER modifies screen resolution, NEVER breaks map lighting, NEVER touches flashbangs.

if not _G.PD2PerfBoost or not _G.PD2PerfBoost._config_loaded then
	if ModPath then
		pcall(dofile, ModPath .. "lua/config.lua")
	else
		pcall(dofile, "mods/PD2PerformanceBoost/lua/config.lua")
	end
end

_G.PD2PerfBoost = _G.PD2PerfBoost or {}
local PD2PerfBoost = _G.PD2PerfBoost

if PD2PerfBoost._render_hooked then
	return
end
PD2PerfBoost._render_hooked = true

local FALLBACK_CFG = {
	enabled = true,
	potato_mode = false,
	disable_bloom_flare = true,
	optimize_shadows_lights = true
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

-- Safely toggles optional heavy post-processor modifiers on a C++ Viewport userdata.
-- All userdata indexing and calls are strictly wrapped in pcall for 64-bit DX11 safety.
local function apply_viewport_modifiers(vp, optimize_lights, potato_mode, hide_bloom_flare)
	if vp == nil or type(Idstring) ~= "function" then
		return
	end

	-- Optional light-scatter / light-adaption modifiers under hdr_post_processor
	pcall(function()
		local hdr_pp = vp:get_post_processor_effect("World", Idstring("hdr_post_processor"))
		if not hdr_pp then
			return
		end

		local light_modifiers = {
			"volumetric_light_scatter",
			"light_streaks",
			"light_adaption"
		}
		for i = 1, #light_modifiers do
			local mod_name = light_modifiers[i]
			pcall(function()
				local modifier = hdr_pp:modifier(Idstring(mod_name))
				if modifier then
					modifier:set_visibility(not optimize_lights)
				end
			end)
		end

		-- Bloom / lens flare / vignette modifiers: respect disable_bloom_flare OR potato_mode
		-- so we never clobber env_optimizer.lua when disable_bloom_flare=true and potato_mode=false
		local bloom_flare_modifiers = {
			"lens_flare",
			"bloom_combine",
			"vignette"
		}
		for i = 1, #bloom_flare_modifiers do
			local mod_name = bloom_flare_modifiers[i]
			pcall(function()
				local modifier = hdr_pp:modifier(Idstring(mod_name))
				if modifier then
					modifier:set_visibility(not hide_bloom_flare)
				end
			end)
		end
	end)

	-- Optional extra reflection/SSAO post-processor visibility in Potato Mode (never breaks map lighting)
	pcall(function()
		local optional_processors = {
			"reflection_post_processor",
			"water_reflection_post_processor"
		}
		for i = 1, #optional_processors do
			local pp_name = optional_processors[i]
			pcall(function()
				local pp = vp:get_post_processor_effect("World", Idstring(pp_name))
				if pp then
					local modifier = pp:modifier(Idstring("reflection"))
					if modifier then
						modifier:set_visibility(not potato_mode)
					end
				end
			end)
		end
	end)

	-- Optional engine LOD scale hint (only if exposed by the runtime; harmless no-op otherwise)
	if potato_mode then
		safe_call(vp, "set_lod_scale", 0.65)
	elseif optimize_lights then
		safe_call(vp, "set_lod_scale", 0.85)
	else
		safe_call(vp, "set_lod_scale", 1.0)
	end
end

-- Collects active viewports from CoreViewportManager safely
local function get_active_viewports(vp_mgr)
	if vp_mgr == nil then
		return nil
	end
	local ok, list = pcall(function()
		if type(vp_mgr.all_really_active_viewports) == "function" then
			return vp_mgr:all_really_active_viewports()
		elseif type(vp_mgr.active_viewports) == "function" then
			return vp_mgr:active_viewports()
		end
		return nil
	end)
	if ok and type(list) == "table" then
		return list
	end
	return nil
end

-- Applies GPU viewport/render optimizations safely (live-toggleable from Mod Options)
PD2PerfBoost.apply_render_settings = function(self_mod, vp_mgr)
	if self_mod._applying_render then
		return
	end

	local target_mgr = vp_mgr
	if target_mgr == nil and managers then
		local ok_mgr, mgr_vp = pcall(function()
			return managers.viewport
		end)
		if ok_mgr then
			target_mgr = mgr_vp
		end
	end

	local cfg = get_cfg()
	if not cfg then
		return
	end

	local is_enabled = (cfg.enabled ~= false)
	local optimize_lights = is_enabled and (cfg.optimize_shadows_lights == true or cfg.potato_mode == true)
	local potato_mode = is_enabled and (cfg.potato_mode == true)
	local hide_bloom_flare = is_enabled and (cfg.disable_bloom_flare == true or cfg.potato_mode == true)

	-- If disabled and we never applied overrides, do nothing
	if not is_enabled and not self_mod._render_overrides_active then
		return
	end

	self_mod._applying_render = true
	self_mod._render_overrides_active = optimize_lights or potato_mode or hide_bloom_flare

	local ok, err = pcall(function()
		local viewports = get_active_viewports(target_mgr)
		if viewports then
			for i = 1, #viewports do
				local vp_obj = viewports[i]
				if vp_obj ~= nil then
					local ok_vp, raw_vp = pcall(function()
						if type(vp_obj.vp) == "function" then
							return vp_obj:vp()
						end
						return vp_obj
					end)
					if ok_vp and raw_vp ~= nil then
						apply_viewport_modifiers(raw_vp, optimize_lights, potato_mode, hide_bloom_flare)
					end
				end
			end
		end

		-- Safe, optional Application-level LOD hint (never calls apply_render_settings or changes resolution)
		if Application ~= nil then
			if potato_mode then
				safe_call(Application, "set_lod_scale", 0.65)
			elseif optimize_lights then
				safe_call(Application, "set_lod_scale", 0.85)
			else
				safe_call(Application, "set_lod_scale", 1.0)
			end
		end
	end)

	self_mod._applying_render = false

	if not ok and type(log) == "function" then
		pcall(log, "[PD2PerfBoost] apply_render_settings error: " .. tostring(err))
	end
end

if Hooks and CoreViewportManager then
	Hooks:PostHook(
		CoreViewportManager,
		"init",
		"PD2PerfBoost_ViewportInit",
		function(self)
			PD2PerfBoost:apply_render_settings(self)
		end
	)

	Hooks:PostHook(
		CoreViewportManager,
		"new_vp",
		"PD2PerfBoost_ViewportNew",
		function(self)
			PD2PerfBoost:apply_render_settings(self)
		end
	)
end
