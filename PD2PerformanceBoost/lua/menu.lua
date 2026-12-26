-- PD2 Performance Boost v2.0 - SuperBLT Mod Options Menu & Localization Loader
-- Hooked to: lib/managers/menumanager
-- Compatible with 64-bit Payday 2 & 64-bit SuperBLT (Lua 5.1 / LuaJIT).

if not _G.PD2PerfBoost or not _G.PD2PerfBoost._config_loaded then
	if type(ModPath) == "string" then
		pcall(dofile, ModPath .. "lua/config.lua")
	else
		pcall(dofile, "mods/PD2PerformanceBoost/lua/config.lua")
	end
end

local PD2PerfBoost = _G.PD2PerfBoost
if not PD2PerfBoost then
	return
end

if type(ModPath) == "string" and not PD2PerfBoost.mod_path then
	PD2PerfBoost.mod_path = ModPath
end

if PD2PerfBoost._menu_hooked then
	return
end
PD2PerfBoost._menu_hooked = true

local MENU_ID = "pd2_perf_boost_menu"

local MENU_ITEM_SPECS = {
	{ id = "pd2_perf_item_enabled", key = "enabled", kind = "toggle" },
	{ id = "pd2_perf_item_preset_index", key = "preset_index", kind = "number" },
	{ id = "pd2_perf_item_potato_mode", key = "potato_mode", kind = "toggle" },
	{ id = "pd2_perf_item_language_choice", key = "language_choice", kind = "number" },
	{ id = "pd2_perf_item_corpse_limit", key = "corpse_limit", kind = "number" },
	{ id = "pd2_perf_item_corpse_cleanup_interval", key = "corpse_cleanup_interval", kind = "number" },
	{ id = "pd2_perf_item_stealth_safe_corpses", key = "stealth_safe_corpses", kind = "toggle" },
	{ id = "pd2_perf_item_shield_limit", key = "shield_limit", kind = "number" },
	{ id = "pd2_perf_item_disable_dof", key = "disable_dof", kind = "toggle" },
	{ id = "pd2_perf_item_disable_chromatic", key = "disable_chromatic", kind = "toggle" },
	{ id = "pd2_perf_item_disable_ao", key = "disable_ao", kind = "toggle" },
	{ id = "pd2_perf_item_disable_parallax", key = "disable_parallax", kind = "toggle" },
	{ id = "pd2_perf_item_disable_aa", key = "disable_aa", kind = "toggle" },
	{ id = "pd2_perf_item_disable_color_grading", key = "disable_color_grading", kind = "toggle" },
	{ id = "pd2_perf_item_disable_bloom_flare", key = "disable_bloom_flare", kind = "toggle" },
	{ id = "pd2_perf_item_optimize_shadows_lights", key = "optimize_shadows_lights", kind = "toggle" },
	{ id = "pd2_perf_item_disable_shells", key = "disable_shells", kind = "toggle" },
	{ id = "pd2_perf_item_throttle_impacts", key = "throttle_impacts", kind = "toggle" },
	{ id = "pd2_perf_item_impact_throttle_sec", key = "impact_throttle_sec", kind = "number" },
	{ id = "pd2_perf_item_disable_blood_decals", key = "disable_blood_decals", kind = "toggle" },
	{ id = "pd2_perf_item_reduce_particles", key = "reduce_particles", kind = "toggle" },
	{ id = "pd2_perf_item_particle_throttle_sec", key = "particle_throttle_sec", kind = "number" },
	{ id = "pd2_perf_item_incremental_gc", key = "incremental_gc", kind = "toggle" },
	{ id = "pd2_perf_item_gc_step_interval", key = "gc_step_interval", kind = "number" }
}

local function get_mod_path()
	if type(PD2PerfBoost.mod_path) == "string" and PD2PerfBoost.mod_path ~= "" then
		return PD2PerfBoost.mod_path
	end
	if type(ModPath) == "string" and ModPath ~= "" then
		return ModPath
	end
	return "mods/PD2PerformanceBoost/"
end

local function detect_turkish_locale()
	local detected = false

	pcall(function()
		if BLT and BLT.Localization and type(BLT.Localization.get_language) == "function" then
			local lang = tostring(BLT.Localization:get_language() or ""):lower()
			if lang == "tr" or string.find(lang, "turk", 1, true) then
				detected = true
			end
		end
	end)
	if detected then
		return true
	end

	pcall(function()
		if SystemInfo and Idstring and type(SystemInfo.language) == "function" then
			local sys_lang = SystemInfo:language()
			if sys_lang and sys_lang.key and sys_lang:key() == Idstring("turkish"):key() then
				detected = true
			end
		end
	end)
	if detected then
		return true
	end

	pcall(function()
		if os and type(os.setlocale) == "function" then
			local loc = tostring(os.setlocale(nil) or ""):lower()
			if string.find(loc, "turk", 1, true) or string.find(loc, "tr_tr", 1, true) or string.find(loc, "tr-tr", 1, true) then
				detected = true
			end
		end
	end)
	if detected then
		return true
	end

	pcall(function()
		if os and type(os.getenv) == "function" then
			local env_lang = tostring(os.getenv("LANG") or os.getenv("LC_ALL") or ""):lower()
			if string.find(env_lang, "tr_", 1, true) or string.find(env_lang, "turk", 1, true) then
				detected = true
			end
		end
	end)

	return detected
end

-- Always loads English strings first as complete baseline, then overlays Turkish when selected or auto-detected
function PD2PerfBoost:apply_localization(loc_mgr)
	loc_mgr = loc_mgr or (managers and managers.localization)
	if not loc_mgr or type(loc_mgr.load_localization_file) ~= "function" then
		return
	end

	local base_path = get_mod_path()
	local en_path = base_path .. "loc/en.json"
	local tr_path = base_path .. "loc/tr.json"

	pcall(loc_mgr.load_localization_file, loc_mgr, en_path)

	local cfg = self:get()
	local lang_choice = tonumber(cfg and cfg.language_choice) or 1
	local use_turkish = (lang_choice == 2) or (lang_choice == 1 and detect_turkish_locale())

	if use_turkish then
		pcall(loc_mgr.load_localization_file, loc_mgr, tr_path)
	end
end

-- Synchronizes open Mod Options UI controls with live PD2PerfBoost._data
function PD2PerfBoost:refresh_menu_ui()
	pcall(function()
		local node = self._menu_node
		if not node and self._menu_nodes then
			node = self._menu_nodes[MENU_ID]
		end
		if not node and managers and managers.menu and type(managers.menu.active_menu) == "function" then
			local active_menu = managers.menu:active_menu()
			if active_menu and active_menu.logic and type(active_menu.logic.get_node) == "function" then
				local ok_node, fetched = pcall(active_menu.logic.get_node, active_menu.logic, MENU_ID)
				if ok_node and fetched then
					node = fetched
				end
			end
		end

		if not node or type(node.item) ~= "function" then
			return
		end

		local data = self:get()
		for i = 1, #MENU_ITEM_SPECS do
			local spec = MENU_ITEM_SPECS[i]
			local ui_item = node:item(spec.id)
			if ui_item and type(ui_item.set_value) == "function" then
				local val = data[spec.key]
				if spec.kind == "toggle" then
					ui_item:set_value(val and "on" or "off")
				elseif type(val) == "number" then
					ui_item:set_value(val)
				end
				if type(ui_item.dirty) == "function" then
					ui_item:dirty()
				end
			end
		end

		if managers and managers.menu and type(managers.menu.active_menu) == "function" then
			local active_menu = managers.menu:active_menu()
			if active_menu and active_menu.logic and type(active_menu.logic.refresh_node) == "function" then
				local selected = nil
				if type(active_menu.logic.selected_node) == "function" then
					selected = active_menu.logic:selected_node()
				end
				if not selected or selected == node then
					active_menu.logic:refresh_node()
				end
			end
		end
	end)
end

local function parse_toggle(item)
	if not item or type(item.value) ~= "function" then
		return false
	end
	local val = (item:value() == "on" or item:value() == true)
	return val
end

local function parse_number(item, fallback)
	if not item or type(item.value) ~= "function" then
		return fallback
	end
	local n = tonumber(item:value())
	if type(n) ~= "number" then
		return fallback
	end
	return n
end

local function apply_custom_toggle(key, item)
	local val = parse_toggle(item)
	PD2PerfBoost:set_custom_value(key, val)
	PD2PerfBoost:refresh_menu_ui()
end

local function apply_custom_number(key, item, fallback)
	local val = parse_number(item, fallback)
	PD2PerfBoost:set_custom_value(key, val)
	PD2PerfBoost:refresh_menu_ui()
end

local function register_menu_callbacks()
	if not MenuCallbackHandler then
		return
	end

	function MenuCallbackHandler:cb_pd2_perf_back(item)
		PD2PerfBoost:save()
	end

	function MenuCallbackHandler:cb_pd2_perf_enabled(item)
		local val = parse_toggle(item)
		PD2PerfBoost:set_custom_value("enabled", val)
	end

	function MenuCallbackHandler:cb_pd2_perf_preset_index(item)
		local idx = parse_number(item, 2)
		PD2PerfBoost:apply_preset(idx)
		PD2PerfBoost:refresh_menu_ui()
	end

	function MenuCallbackHandler:cb_pd2_perf_potato_mode(item)
		local val = parse_toggle(item)
		PD2PerfBoost:set_potato_mode(val)
		PD2PerfBoost:refresh_menu_ui()
	end

	function MenuCallbackHandler:cb_pd2_perf_language_choice(item)
		local choice = parse_number(item, 1)
		PD2PerfBoost:set_custom_value("language_choice", choice)
		PD2PerfBoost:apply_localization()
		PD2PerfBoost:refresh_menu_ui()
	end

	function MenuCallbackHandler:cb_pd2_perf_corpse_limit(item)
		apply_custom_number("corpse_limit", item, 4)
	end

	function MenuCallbackHandler:cb_pd2_perf_corpse_cleanup_interval(item)
		apply_custom_number("corpse_cleanup_interval", item, 0.5)
	end

	function MenuCallbackHandler:cb_pd2_perf_stealth_safe_corpses(item)
		apply_custom_toggle("stealth_safe_corpses", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_shield_limit(item)
		apply_custom_number("shield_limit", item, 2)
	end

	function MenuCallbackHandler:cb_pd2_perf_disable_dof(item)
		apply_custom_toggle("disable_dof", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_disable_chromatic(item)
		apply_custom_toggle("disable_chromatic", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_disable_ao(item)
		apply_custom_toggle("disable_ao", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_disable_parallax(item)
		apply_custom_toggle("disable_parallax", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_disable_aa(item)
		apply_custom_toggle("disable_aa", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_disable_color_grading(item)
		apply_custom_toggle("disable_color_grading", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_disable_bloom_flare(item)
		apply_custom_toggle("disable_bloom_flare", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_optimize_shadows_lights(item)
		apply_custom_toggle("optimize_shadows_lights", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_disable_shells(item)
		apply_custom_toggle("disable_shells", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_throttle_impacts(item)
		apply_custom_toggle("throttle_impacts", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_impact_throttle_sec(item)
		apply_custom_number("impact_throttle_sec", item, 0.08)
	end

	function MenuCallbackHandler:cb_pd2_perf_disable_blood_decals(item)
		apply_custom_toggle("disable_blood_decals", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_reduce_particles(item)
		apply_custom_toggle("reduce_particles", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_particle_throttle_sec(item)
		apply_custom_number("particle_throttle_sec", item, 0.03)
	end

	function MenuCallbackHandler:cb_pd2_perf_incremental_gc(item)
		apply_custom_toggle("incremental_gc", item)
	end

	function MenuCallbackHandler:cb_pd2_perf_gc_step_interval(item)
		apply_custom_number("gc_step_interval", item, 5.0)
	end

	function MenuCallbackHandler:cb_pd2_perf_reset_defaults(item)
		PD2PerfBoost:reset_defaults()
		PD2PerfBoost:apply_localization()
		PD2PerfBoost:refresh_menu_ui()
		if managers and managers.hud and type(managers.hud.show_hint) == "function" then
			local msg = "PD2 Performance Boost: Reset to defaults"
			if managers.localization and type(managers.localization.text) == "function" then
				local ok_t, loc_msg = pcall(managers.localization.text, managers.localization, "pd2_perf_hint_reset")
				if ok_t and type(loc_msg) == "string" and loc_msg ~= "" and loc_msg ~= "pd2_perf_hint_reset" then
					msg = loc_msg
				end
			end
			pcall(managers.hud.show_hint, managers.hud, { text = msg })
		end
	end
end

register_menu_callbacks()

if Hooks and type(Hooks.Add) == "function" then
	Hooks:Add("LocalizationManagerPostInit", "PD2PerfBoost_LocalizationManagerPostInit", function(loc)
		PD2PerfBoost:apply_localization(loc)
	end)

	Hooks:Add("MenuManagerInitialize", "PD2PerfBoost_MenuManagerInitialize", function(menu_manager)
		register_menu_callbacks()
		PD2PerfBoost:load()
		if MenuHelper and type(MenuHelper.LoadFromJsonFile) == "function" then
			pcall(
				MenuHelper.LoadFromJsonFile,
				MenuHelper,
				get_mod_path() .. "menu/options.json",
				PD2PerfBoost,
				PD2PerfBoost._data
			)
		end
	end)

	Hooks:Add("MenuManagerBuildCustomMenus", "PD2PerfBoost_MenuManagerBuildCustomMenus", function(menu_manager, nodes)
		if type(nodes) == "table" then
			PD2PerfBoost._menu_nodes = nodes
			PD2PerfBoost._menu_node = nodes[MENU_ID]
		end
	end)
end
