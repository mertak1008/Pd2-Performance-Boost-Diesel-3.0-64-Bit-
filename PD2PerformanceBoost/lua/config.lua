-- PD2 Performance Boost v2.0 - Persistent Configuration & Preset Management
-- Compatible with 64-bit Payday 2 (Diesel 3.0 / DX11) & 64-bit SuperBLT (Lua 5.1 / LuaJIT).

_G.PD2PerfBoost = _G.PD2PerfBoost or {}
local M = _G.PD2PerfBoost

if type(ModPath) == "string" and not M.mod_path then
	M.mod_path = ModPath
end

if M._config_loaded then
	return M
end
M._config_loaded = true

-- Preset index <-> name mapping (1..5)
M.PRESET_ORDER = {
	"balanced",
	"high",
	"ultra",
	"potato",
	"custom"
}

M.CYCLE_NAMES = {
	"balanced",
	"high",
	"ultra",
	"potato"
}

M.PRESET_NAME_TO_INDEX = {
	balanced = 1,
	high = 2,
	ultra = 3,
	potato = 4,
	custom = 5
}

M.PRESET_LABELS = {
	balanced = "Balanced",
	high = "High Performance",
	ultra = "Ultra FPS",
	potato = "Potato Mode",
	custom = "Custom"
}

M.PRESET_LOC_KEYS = {
	balanced = "pd2_perf_preset_balanced",
	high = "pd2_perf_preset_high",
	ultra = "pd2_perf_preset_ultra",
	potato = "pd2_perf_preset_potato",
	custom = "pd2_perf_preset_custom"
}

M.active_preset = M.active_preset or "high"

-- Built-in optimization presets (fair-play visual & CPU/GPU housekeeping only)
M.PRESETS = {
	balanced = {
		label = "Balanced",
		preset_index = 1,
		potato_mode = false,
		corpse_limit = 8,
		corpse_cleanup_interval = 1.5,
		stealth_safe_corpses = true,
		shield_limit = 4,
		disable_shells = false,
		throttle_impacts = true,
		impact_throttle_sec = 0.04,
		disable_blood_decals = false,
		reduce_particles = false,
		particle_throttle_sec = 0.0,
		disable_dof = true,
		disable_chromatic = true,
		disable_ao = false,
		disable_parallax = false,
		disable_aa = false,
		disable_color_grading = false,
		disable_bloom_flare = false,
		optimize_shadows_lights = false,
		incremental_gc = true,
		gc_step_interval = 8.0
	},
	high = {
		label = "High Performance",
		preset_index = 2,
		potato_mode = false,
		corpse_limit = 4,
		corpse_cleanup_interval = 0.5,
		stealth_safe_corpses = true,
		shield_limit = 2,
		disable_shells = true,
		throttle_impacts = true,
		impact_throttle_sec = 0.08,
		disable_blood_decals = false,
		reduce_particles = true,
		particle_throttle_sec = 0.03,
		disable_dof = true,
		disable_chromatic = true,
		disable_ao = true,
		disable_parallax = true,
		disable_aa = true,
		disable_color_grading = false,
		disable_bloom_flare = true,
		optimize_shadows_lights = true,
		incremental_gc = true,
		gc_step_interval = 5.0
	},
	ultra = {
		label = "Ultra FPS",
		preset_index = 3,
		potato_mode = false,
		corpse_limit = 1,
		corpse_cleanup_interval = 0.2,
		stealth_safe_corpses = true,
		shield_limit = 1,
		disable_shells = true,
		throttle_impacts = true,
		impact_throttle_sec = 0.14,
		disable_blood_decals = true,
		reduce_particles = true,
		particle_throttle_sec = 0.08,
		disable_dof = true,
		disable_chromatic = true,
		disable_ao = true,
		disable_parallax = true,
		disable_aa = true,
		disable_color_grading = true,
		disable_bloom_flare = true,
		optimize_shadows_lights = true,
		incremental_gc = true,
		gc_step_interval = 4.0
	},
	potato = {
		label = "Potato Mode",
		preset_index = 4,
		potato_mode = true,
		corpse_limit = 0,
		corpse_cleanup_interval = 0.1,
		stealth_safe_corpses = true,
		shield_limit = 0,
		disable_shells = true,
		throttle_impacts = true,
		impact_throttle_sec = 0.22,
		disable_blood_decals = true,
		reduce_particles = true,
		particle_throttle_sec = 0.15,
		disable_dof = true,
		disable_chromatic = true,
		disable_ao = true,
		disable_parallax = true,
		disable_aa = true,
		disable_color_grading = true,
		disable_bloom_flare = true,
		optimize_shadows_lights = true,
		incremental_gc = true,
		gc_step_interval = 3.0
	}
}

-- Validation & clamping rules for every persisted setting key
M.SCHEMA = {
	enabled = { kind = "boolean", default = true },
	preset_index = { kind = "integer", min = 1, max = 5, default = 2 },
	potato_mode = { kind = "boolean", default = false },
	language_choice = { kind = "integer", min = 1, max = 3, default = 1 },
	corpse_limit = { kind = "integer", min = 0, max = 16, default = 4 },
	corpse_cleanup_interval = { kind = "number", min = 0.1, max = 5.0, default = 0.5 },
	stealth_safe_corpses = { kind = "boolean", default = true },
	shield_limit = { kind = "integer", min = 0, max = 8, default = 2 },
	disable_shells = { kind = "boolean", default = true },
	throttle_impacts = { kind = "boolean", default = true },
	impact_throttle_sec = { kind = "number", min = 0.0, max = 0.30, default = 0.08 },
	disable_blood_decals = { kind = "boolean", default = false },
	reduce_particles = { kind = "boolean", default = true },
	particle_throttle_sec = { kind = "number", min = 0.0, max = 0.25, default = 0.03 },
	disable_dof = { kind = "boolean", default = true },
	disable_chromatic = { kind = "boolean", default = true },
	disable_ao = { kind = "boolean", default = true },
	disable_parallax = { kind = "boolean", default = true },
	disable_aa = { kind = "boolean", default = true },
	disable_color_grading = { kind = "boolean", default = false },
	disable_bloom_flare = { kind = "boolean", default = true },
	optimize_shadows_lights = { kind = "boolean", default = true },
	incremental_gc = { kind = "boolean", default = true },
	gc_step_interval = { kind = "number", min = 1.0, max = 15.0, default = 5.0 }
}

-- Keys overwritten when switching between presets 1..4
local PRESET_DATA_KEYS = {
	"potato_mode",
	"corpse_limit",
	"corpse_cleanup_interval",
	"stealth_safe_corpses",
	"shield_limit",
	"disable_shells",
	"throttle_impacts",
	"impact_throttle_sec",
	"disable_blood_decals",
	"reduce_particles",
	"particle_throttle_sec",
	"disable_dof",
	"disable_chromatic",
	"disable_ao",
	"disable_parallax",
	"disable_aa",
	"disable_color_grading",
	"disable_bloom_flare",
	"optimize_shadows_lights",
	"incremental_gc",
	"gc_step_interval"
}

local function sanitize_value(key, val)
	local rule = M.SCHEMA[key]
	if not rule then
		return nil
	end

	if rule.kind == "boolean" then
		if type(val) == "boolean" then
			return val
		elseif val == "on" then
			return true
		elseif val == "off" then
			return false
		end
		return rule.default
	end

	local num = tonumber(val)
	if type(num) ~= "number" or num ~= num then
		return rule.default
	end

	if num < rule.min then
		num = rule.min
	elseif num > rule.max then
		num = rule.max
	end

	if rule.kind == "integer" then
		return math.floor(num + 0.5)
	end

	return math.floor(num * 100 + 0.5) / 100
end

local function build_default_data()
	local d = {}
	for k, rule in pairs(M.SCHEMA) do
		d[k] = rule.default
	end
	return d
end

M._data = M._data or build_default_data()
M._prev_non_potato_preset = M._prev_non_potato_preset or 2

function M:get_save_path()
	local base = (type(SavePath) == "string") and SavePath or ""
	return base .. "pd2_perf_boost.json"
end

-- Returns the live configuration table
function M:get()
	if type(self._data) ~= "table" then
		self._data = build_default_data()
	end
	return self._data
end

-- Safely applies current settings across all active runtime hooks
function M:apply_live()
	local env_ctrl = managers and managers.environment_controller
	if env_ctrl and type(env_ctrl.refresh_render_settings) == "function" then
		pcall(env_ctrl.refresh_render_settings, env_ctrl)
	end

	if type(self.apply_env_settings) == "function" then
		pcall(self.apply_env_settings, self, env_ctrl)
	end

	if type(self.apply_render_settings) == "function" then
		local vp_mgr = managers and managers.viewport
		pcall(self.apply_render_settings, self, vp_mgr)
	end

	if type(self.apply_corpse_settings) == "function" then
		pcall(self.apply_corpse_settings, self)
	end

	if type(self.apply_world_settings) == "function" then
		pcall(self.apply_world_settings, self)
	end
end

-- Loads and validates persistent JSON config without crashing on missing or corrupted files
function M:load()
	local defaults = build_default_data()
	if type(self._data) ~= "table" then
		self._data = {}
	end
	for k, v in pairs(defaults) do
		if self._data[k] == nil then
			self._data[k] = v
		end
	end

	local path = self:get_save_path()
	local ok_io, raw = pcall(function()
		local f = io.open(path, "r")
		if not f then
			return nil
		end
		local content = f:read("*all")
		f:close()
		return content
	end)

	if not ok_io or type(raw) ~= "string" or raw == "" then
		self.active_preset = self.PRESET_ORDER[self._data.preset_index] or "high"
		return false
	end

	if type(json) ~= "table" or type(json.decode) ~= "function" then
		self.active_preset = self.PRESET_ORDER[self._data.preset_index] or "high"
		return false
	end

	local ok_dec, decoded = pcall(json.decode, raw)
	if not ok_dec or type(decoded) ~= "table" then
		if type(log) == "function" then
			log("[PD2PerfBoost] Warning: corrupted pd2_perf_boost.json ignored; using safe defaults.")
		end
		self.active_preset = self.PRESET_ORDER[self._data.preset_index] or "high"
		return false
	end

	for k, _ in pairs(self.SCHEMA) do
		if decoded[k] ~= nil then
			self._data[k] = sanitize_value(k, decoded[k])
		else
			self._data[k] = defaults[k]
		end
	end

	if self._data.preset_index == 4 then
		self._data.potato_mode = true
	elseif self._data.preset_index >= 1 and self._data.preset_index <= 3 then
		self._prev_non_potato_preset = self._data.preset_index
	end

	self.active_preset = self.PRESET_ORDER[self._data.preset_index] or "high"
	return true
end

-- Safely encodes and writes _data to SavePath .. "pd2_perf_boost.json"
function M:save()
	if type(self._data) ~= "table" then
		return false
	end
	if type(json) ~= "table" or type(json.encode) ~= "function" then
		return false
	end

	local ok_enc, encoded = pcall(json.encode, self._data)
	if not ok_enc or type(encoded) ~= "string" then
		return false
	end

	local path = self:get_save_path()
	local ok_write, wrote = pcall(function()
		local f = io.open(path, "w")
		if not f then
			return false
		end
		f:write(encoded)
		f:close()
		return true
	end)

	return (ok_write and wrote == true) or false
end

-- Applies preset 1..5 (or "balanced" / "high" / "ultra" / "potato" / "custom")
function M:apply_preset(index_or_name, skip_save)
	local idx = nil
	if type(index_or_name) == "number" then
		idx = sanitize_value("preset_index", index_or_name)
	elseif type(index_or_name) == "string" then
		idx = self.PRESET_NAME_TO_INDEX[index_or_name]
	end

	if not idx then
		return false
	end

	local data = self:get()
	local name = self.PRESET_ORDER[idx] or "high"

	if idx == 5 then
		data.preset_index = 5
		data.potato_mode = false
		self.active_preset = "custom"
	else
		local preset = self.PRESETS[name]
		if not preset then
			return false
		end
		for i = 1, #PRESET_DATA_KEYS do
			local k = PRESET_DATA_KEYS[i]
			data[k] = sanitize_value(k, preset[k])
		end
		data.preset_index = idx
		data.potato_mode = (idx == 4)
		if idx >= 1 and idx <= 3 then
			self._prev_non_potato_preset = idx
		end
		self.active_preset = name
	end

	if not skip_save then
		self:save()
	end

	self:apply_live()
	return true
end

-- Backward-compatible alias for apply_preset
function M:set_preset(name)
	return self:apply_preset(name)
end

-- Quick toggle for Potato Mode (preset 4 when enabled; restores previous non-potato preset when disabled)
function M:set_potato_mode(flag)
	local enable_potato = (flag == true or flag == "on")
	local data = self:get()

	if enable_potato then
		if data.preset_index >= 1 and data.preset_index <= 3 then
			self._prev_non_potato_preset = data.preset_index
		end
		return self:apply_preset(4)
	end

	if data.preset_index == 4 or data.potato_mode then
		local restore_idx = self._prev_non_potato_preset
		if type(restore_idx) ~= "number" or restore_idx < 1 or restore_idx > 3 then
			restore_idx = 2
		end
		return self:apply_preset(restore_idx)
	end

	data.potato_mode = false
	self:save()
	self:apply_live()
	return true
end

-- Updates an individual setting, switching preset_index to 5 ("custom") & potato_mode to false for optimization tweaks
function M:set_custom_value(key, val)
	if not self.SCHEMA[key] then
		return false
	end

	local data = self:get()
	data[key] = sanitize_value(key, val)

	if key ~= "enabled" and key ~= "language_choice" and key ~= "preset_index" and key ~= "potato_mode" then
		data.preset_index = 5
		data.potato_mode = false
		self.active_preset = "custom"
	end

	self:save()
	self:apply_live()
	return true
end

-- Cycles live through presets 1 -> 2 -> 3 -> 4 -> 1 and displays an in-game HUD hint
function M:cycle_preset()
	local data = self:get()
	local current_idx = tonumber(data.preset_index) or 2
	local next_idx = 1

	if current_idx >= 1 and current_idx < 4 then
		next_idx = current_idx + 1
	else
		next_idx = 1
	end

	local next_name = self.PRESET_ORDER[next_idx] or "high"
	self:apply_preset(next_idx)

	if type(self.refresh_menu_ui) == "function" then
		pcall(self.refresh_menu_ui, self)
	end

	if managers and managers.hud and type(managers.hud.show_hint) == "function" then
		local label = self.PRESET_LABELS[next_name] or next_name
		local prefix = "PD2 Performance Boost: "
		if managers.localization and type(managers.localization.text) == "function" then
			local loc_key = self.PRESET_LOC_KEYS[next_name]
			if loc_key then
				local ok_l, loc_text = pcall(managers.localization.text, managers.localization, loc_key)
				if ok_l and type(loc_text) == "string" and loc_text ~= "" and loc_text ~= loc_key then
					label = loc_text
				end
			end
			local ok_p, loc_prefix = pcall(managers.localization.text, managers.localization, "pd2_perf_hint_preset")
			if ok_p and type(loc_prefix) == "string" and loc_prefix ~= "" and loc_prefix ~= "pd2_perf_hint_preset" then
				prefix = loc_prefix .. " "
			end
		end
		pcall(managers.hud.show_hint, managers.hud, {
			text = prefix .. tostring(label)
		})
	end

	return next_name
end

-- Restores factory defaults (High Performance preset, enabled = true, Auto language)
function M:reset_defaults()
	local defaults = build_default_data()
	local data = self:get()
	for k, v in pairs(defaults) do
		data[k] = v
	end
	self._prev_non_potato_preset = 2
	self.active_preset = "high"
	self:save()
	self:apply_live()
	return data
end

-- Load persisted settings immediately on startup
M:load()

return M
