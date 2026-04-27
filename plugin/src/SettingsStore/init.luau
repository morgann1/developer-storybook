--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Charm = require(DeveloperStorybook.Packages.Charm)
local ReactCharm = require(DeveloperStorybook.Packages.ReactCharm)

local Types = require(DeveloperStorybook.Source.Types)
local createPluginSettingsStore = require(DeveloperStorybook.Source.Plugin.createPluginSettingsStore)

export type SettingsSnapshot = {
	lastStoryName: string,
	searchFilter: string,
	embedded: boolean,
	theme: string?,
	platform: string,
	settings: Types.Settings,
}

local GuiService = game:GetService("GuiService")

local function readPreferredTextSize(): EnumItem
	local ok, value = pcall(function()
		return (GuiService :: any).PreferredTextSize
	end)
	if ok and typeof(value) == "EnumItem" then
		return value
	end
	return Enum.PreferredTextSize:GetEnumItems()[1]
end

local DEFAULT_INNER_SETTINGS: Types.Settings = {
	reducedMotion = false,
	preferredTransparency = 1,
	preferredTextSize = readPreferredTextSize(),
	scale = 1,
}

local DEFAULTS: SettingsSnapshot = {
	lastStoryName = "",
	searchFilter = "",
	embedded = false,
	theme = nil,
	platform = "Default",
	settings = DEFAULT_INNER_SETTINGS,
}

local function isString(value: any): boolean
	return typeof(value) == "string"
end

local function isOptionalString(value: any): boolean
	return value == nil or typeof(value) == "string"
end

local function isBoolean(value: any): boolean
	return typeof(value) == "boolean"
end

local function isInnerSettings(value: any): boolean
	if typeof(value) ~= "table" then
		return false
	end
	return typeof(value.reducedMotion) == "boolean"
		and typeof(value.preferredTransparency) == "number"
		and typeof(value.scale) == "number"
end

local VALIDATORS = {
	lastStoryName = isString,
	searchFilter = isString,
	embedded = isBoolean,
	theme = isOptionalString,
	platform = isString,
	settings = isInnerSettings,
}

local get = Charm.computed(function()
	return createPluginSettingsStore("DeveloperStorybook", DEFAULTS, VALIDATORS)
end)

local _disposeNormalizePreferredTextSize = Charm.effect(function()
	local store = get()
	if store.getIsLoading() then
		return
	end
	local snapshot = store.getStorage()
	if typeof(snapshot.settings.preferredTextSize) ~= "EnumItem" then
		store.setStorage(function(prev)
			local merged: any = table.clone(prev)
			merged.settings = table.clone(prev.settings)
			merged.settings.preferredTextSize = readPreferredTextSize()
			return merged
		end)
	end
end)

local function useSnapshot(): SettingsSnapshot
	local store = get()
	return ReactCharm.useAtom(store.getStorage)
end

local function getSnapshot(): SettingsSnapshot
	return get().getStorage()
end

local function getIsLoading(): boolean
	return get().getIsLoading()
end

local function setSnapshot(next: SettingsSnapshot)
	get().setStorage(next)
end

local function patch(partial: { [string]: any })
	get().setStorage(function(prev)
		local merged: any = table.clone(prev)
		for key, value in partial do
			merged[key] = value
		end
		return merged
	end)
end

return table.freeze({
	get = get,
	useSnapshot = useSnapshot,
	getSnapshot = getSnapshot,
	getIsLoading = getIsLoading,
	setSnapshot = setSnapshot,
	patch = patch,
	DEFAULTS = DEFAULTS,
})
