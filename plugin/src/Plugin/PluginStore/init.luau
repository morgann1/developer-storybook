--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Charm = require(DeveloperStorybook.Packages.Charm)

local createPluginStore = require(script.createPluginStore)

return table.freeze({
	get = Charm.computed(createPluginStore),
})
