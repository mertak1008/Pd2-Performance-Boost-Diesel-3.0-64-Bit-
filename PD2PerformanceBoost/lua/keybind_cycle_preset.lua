-- PD2 Performance Boost v2.0 - Live Preset Cycle Keybind
-- Compatible with 64-bit Payday 2 & 64-bit SuperBLT (Lua 5.1 / LuaJIT).

if not _G.PD2PerfBoost or not _G.PD2PerfBoost._config_loaded then
	if type(ModPath) == "string" then
		pcall(dofile, ModPath .. "lua/config.lua")
	else
		pcall(dofile, "mods/PD2PerformanceBoost/lua/config.lua")
	end
end

if _G.PD2PerfBoost and type(_G.PD2PerfBoost.cycle_preset) == "function" then
	pcall(function()
		_G.PD2PerfBoost:cycle_preset()
	end)
end
