--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local setupPlugin = require(DeveloperStorybook.Source.Plugin.setupPlugin)

setupPlugin(plugin)
