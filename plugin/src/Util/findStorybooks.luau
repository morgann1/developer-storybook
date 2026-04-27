--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Types = require(DeveloperStorybook.Source.Types)

local STORYBOOK_SUFFIX = ".storybook"
local STORY_SUFFIX = ".story"

local STORYBOOK_SOURCES: { string } = {
	"CoreGui",
	"ReplicatedStorage",
	"ReplicatedFirst",
	"ServerScriptService",
	"StarterGui",
}

local function endsWith(value: string, suffix: string): boolean
	return value:sub(-#suffix) == suffix
end

local function safeGetService(serviceName: string): Instance?
	local ok, service = pcall(function()
		local s = game:GetService(serviceName)
		s:GetChildren()
		return s
	end)
	return if ok then service else nil
end

local function isStory(instance: Instance): boolean
	return instance:IsA("ModuleScript") and endsWith(instance.Name, STORY_SUFFIX)
end

local function isStorybookConfig(instance: Instance): boolean
	return instance:IsA("ModuleScript") and endsWith(instance.Name, STORYBOOK_SUFFIX)
end

local function loadStorybookConfig(instance: ModuleScript): (Types.Storybook?, string?)
	local ok, result = pcall(require, instance)
	if not ok then
		return nil, tostring(result)
	end
	if typeof(result) ~= "table" then
		return nil, "storybook module did not return a table"
	end
	return result :: Types.Storybook, nil
end

local function findStorybookConfigInAncestors(start: Instance, ceiling: Instance): Types.Storybook?
	local current: Instance? = start
	while current ~= nil and current ~= ceiling do
		for _, sibling in current:GetChildren() do
			if isStorybookConfig(sibling) then
				local config = loadStorybookConfig(sibling :: ModuleScript)
				if config ~= nil then
					return config
				end
			end
		end
		current = current.Parent
	end
	return nil
end

local function createItem(name: string, icon: string, children: { Types.StoryItem }?): Types.StoryItem
	return {
		Name = name,
		Icon = icon,
		Children = children or {},
	}
end

local function ensureFolder(
	mut_foldersByPath: { [string]: Types.StoryItem },
	mut_roots: { Types.StoryItem },
	path: { string }
): Types.StoryItem?
	local pathPrefix = ""
	local currentItem: Types.StoryItem? = nil
	for _, segment in path do
		if segment == "" then
			continue
		end
		pathPrefix = `{pathPrefix}/{segment}`
		local existing = mut_foldersByPath[pathPrefix]
		if existing == nil then
			existing = createItem(segment, "Folder")
			mut_foldersByPath[pathPrefix] = existing
			if currentItem ~= nil then
				table.insert(currentItem.Children, existing)
			else
				table.insert(mut_roots, existing)
			end
		end
		currentItem = existing
	end
	return currentItem
end

local function compactItem(item: Types.StoryItem): Types.StoryItem
	if #item.Children == 1 and (item.Script == nil or item.Children[1].Script == nil) then
		local child = compactItem(item.Children[1])
		local merged = createItem(child.Name, child.Icon, child.Children)
		merged.Path = if child.Path ~= nil then `{item.Name}/{child.Path}` else item.Name
		merged.Script = item.Script or child.Script
		merged.Storybook = item.Storybook or child.Storybook
		return merged
	else
		local mapped: { Types.StoryItem } = {}
		for _, child in item.Children do
			table.insert(mapped, compactItem(child))
		end
		item.Children = mapped
		return item
	end
end

local function pathFromInstance(instance: Instance, ceiling: Instance): { string }
	local segments: { string } = {}
	local current: Instance? = instance.Parent
	while current ~= nil and current ~= ceiling do
		table.insert(segments, 1, current.Name)
		current = current.Parent
	end
	return segments
end

local function findStorybooks(plugin: Plugin?): { Types.StoryItem }
	local sources: { Instance } = {}
	for _, serviceName in STORYBOOK_SOURCES do
		local service = safeGetService(serviceName)
		if service ~= nil then
			table.insert(sources, service)
		end
	end

	local pluginDebugService = safeGetService("PluginDebugService")
	if pluginDebugService ~= nil then
		for _, source in pluginDebugService:GetChildren() do
			if source ~= plugin then
				table.insert(sources, source)
			end
		end
	end

	local foldersByPath: { [string]: Types.StoryItem } = {}
	local roots: { Types.StoryItem } = {}
	local missingItems: { Types.StoryItem } = {}

	for _, source in sources do
		for _, descendant in source:GetDescendants() do
			if not isStory(descendant) then
				continue
			end

			local config = findStorybookConfigInAncestors(descendant.Parent or source, source)
			if config and config.exclude ~= nil then
				local skip = false
				local current: Instance? = descendant
				while current ~= nil and current ~= source do
					for _, excluded in config.exclude do
						if current.Name == excluded then
							skip = true
							break
						end
					end
					if skip then
						break
					end
					current = current.Parent
				end
				if skip then
					continue
				end
			end

			local groupSegments: { string }
			if config ~= nil and config.group ~= nil then
				groupSegments = string.split(config.group, "/")
			else
				groupSegments = { source.Name }
			end

			local pathSegments = pathFromInstance(descendant, source)
			for _, segment in pathSegments do
				table.insert(groupSegments, segment)
			end

			local parentFolder = ensureFolder(foldersByPath, roots, groupSegments)

			local storyName = (descendant.Name):sub(1, -(#STORY_SUFFIX + 1))
			local storyItem = createItem(storyName, "Story")
			storyItem.Script = descendant :: ModuleScript
			storyItem.Storybook = config

			if parentFolder ~= nil then
				table.insert(parentFolder.Children, storyItem)
			else
				table.insert(roots, storyItem)
			end
		end
	end

	for _, source in sources do
		for _, descendant in source:GetDescendants() do
			if not isStorybookConfig(descendant) then
				continue
			end
			local _, err = loadStorybookConfig(descendant :: ModuleScript)
			if err ~= nil then
				local missing = createItem(descendant.Name, "Storybook")
				missing.StorybookLoadError = err
				table.insert(missingItems, missing)
			end
		end
	end

	local compacted: { Types.StoryItem } = {}
	for _, root in roots do
		table.insert(compacted, compactItem(root))
	end

	if #missingItems > 0 then
		local unavailable = createItem("Unavailable Storybooks", "Folder", missingItems)
		table.insert(compacted, unavailable)
	end

	return compacted
end

return findStorybooks
