--[[
	The module loader allows scripts to be required recursively, clearing the cache of any module
	script whose source has changed between loads.
]]
local Main = script.Parent
local noYield = require(Main.NoYield)

local function forEach<K, V>(t: { [K]: V }, fn: (V, K) -> ())
	for k, v in pairs(t) do
		fn(v, k)
	end
end

local function getOrSet<K, V>(t: { [K]: V }, key: K, makeDefault: () -> V): V
	local existing = t[key]
	if existing ~= nil then
		return existing
	end
	local value = makeDefault()
	t[key] = value
	return value
end

local ModuleLoader = {
	requirers = {},
	connections = {},
	cache = {},
	errors = {},
	listeners = {},
}

-- debug.loadmodule is RobloxScriptSecurity; only available to internal plugins.
-- pcall the probe so normal plugins fall back to plain `require`.
local loadModule = (debug :: any).loadmodule
local loadModuleOk = false
if loadModule then
	loadModuleOk = pcall(function()
		loadModule(script)
	end)
end

function ModuleLoader:usingLoadModule()
	return loadModuleOk
end

function ModuleLoader:connect(listener: (ModuleScript) -> ())
	self.listeners[listener] = true
end

function ModuleLoader:disconnect(listener: (ModuleScript) -> ())
	self.listeners[listener] = nil
end

function ModuleLoader:load(moduleScript: ModuleScript)
	return noYield(function()
		return self:attemptLoad(moduleScript)
	end)
end

function ModuleLoader:attemptLoad(moduleScript: ModuleScript)
	if not self:usingLoadModule() then
		return require(moduleScript)
	end

	local moduleFn, err = loadModule(moduleScript)
	assert(moduleFn, err)
	getfenv(moduleFn).require = function(childScript: ModuleScript)
		local requirers = getOrSet(self.requirers, childScript, function()
			return {}
		end)
		requirers[moduleScript] = true
		return self:_require(childScript)
	end

	-- We can't access Source in a running place
	pcall(function()
		getOrSet(self.connections, moduleScript, function()
			return moduleScript:GetPropertyChangedSignal("Source"):Connect(function()
				self:clear(moduleScript)
				forEach(self.listeners, function(_true, listener)
					listener(moduleScript)
				end)
			end)
		end)
	end)

	return moduleFn()
end

function ModuleLoader:_require(moduleScript: ModuleScript)
	return getOrSet(self.cache, moduleScript, function()
		return self:load(moduleScript)
	end)
end

function ModuleLoader:clear(moduleScript: ModuleScript)
	-- Avoid clearing scripts which have not been cached to avoid cycles
	if not self.cache[moduleScript] then
		return
	end
	self.cache[moduleScript] = nil
	-- Clear any cached requirers
	if self.requirers[moduleScript] then
		forEach(self.requirers[moduleScript], function(_true: boolean, requirer: ModuleScript)
			self:clear(requirer)
		end)
	end
	self.requirers[moduleScript] = nil
end

function ModuleLoader:reset()
	forEach(self.connections, function(connection)
		connection:Disconnect()
	end)
	self.requirers = {}
	self.connections = {}
	self.cache = {}
	self.errors = {}
end

return ModuleLoader
