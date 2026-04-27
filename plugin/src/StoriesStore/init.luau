--!strict

local GuiService = game:GetService("GuiService")

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Charm = require(DeveloperStorybook.Packages.Charm)

local PluginStore = require(DeveloperStorybook.Source.Plugin.PluginStore)
local Types = require(DeveloperStorybook.Source.Types)
local findStorybooks = require(DeveloperStorybook.Source.Util.findStorybooks)
local storyTreeUtils = require(DeveloperStorybook.Source.Util.storyTreeUtils)

type Expansion = { [Types.StoryItem]: boolean }

local function readPreferredTextSize(): EnumItem
	local ok, value = pcall(function()
		return (GuiService :: any).PreferredTextSize
	end)
	if ok and typeof(value) == "EnumItem" then
		return value
	end
	return Enum.PreferredTextSize:GetEnumItems()[1]
end

local DEFAULT_SETTINGS: Types.Settings = {
	reducedMotion = false,
	preferredTransparency = 1,
	preferredTextSize = readPreferredTextSize(),
	scale = 1,
}

local stories = Charm.atom({} :: { Types.StoryItem })
local searchFilter = Charm.atom("")
local searchStories = Charm.atom({} :: { Types.StoryItem })
local expandedStories = Charm.atom({} :: Expansion)
local expandedSearchStories = Charm.atom({} :: Expansion)
local selectedStory = Charm.atom(nil :: Types.StoryItem?)
local theme = Charm.atom(nil :: string?)
local platform = Charm.atom("Default")
local embedded = Charm.atom(false)
local live = Charm.atom(false)
local settings = Charm.atom(DEFAULT_SETTINGS)

local function expandAll(items: { Types.StoryItem }, mut: Expansion)
	for _, item in items do
		mut[item] = true
		expandAll(item.Children, mut)
	end
end

local function setStories(nextStories: { Types.StoryItem })
	stories(nextStories)
	local nextSearch = storyTreeUtils.applySearch(nextStories, searchFilter())
	searchStories(nextSearch)
	local nextExpanded: Expansion = {}
	expandAll(nextSearch, nextExpanded)
	expandedSearchStories(nextExpanded)
end

local function setSearch(nextFilter: string)
	searchFilter(nextFilter)
	local nextSearch = storyTreeUtils.applySearch(stories(), nextFilter)
	searchStories(nextSearch)
	local nextExpanded: Expansion = {}
	expandAll(nextSearch, nextExpanded)
	expandedSearchStories(nextExpanded)
end

local function expansionKey(): "expandedSearchStories" | "expandedStories"
	return if #searchFilter() > 0 then "expandedSearchStories" else "expandedStories"
end

local function activeExpansionAtom(): Charm.Atom<Expansion>
	return if expansionKey() == "expandedSearchStories" then expandedSearchStories else expandedStories
end

local function selectStory(story: Types.StoryItem)
	selectedStory(story)
	local atom = activeExpansionAtom()
	local current = atom()
	local nextValue = table.clone(current)
	nextValue[story] = not current[story]
	atom(nextValue)
end

local function toggleStory(change: Expansion)
	local atom = activeExpansionAtom()
	local current = atom()
	local nextValue = table.clone(current)
	for item, value in change do
		nextValue[item] = value
	end
	atom(nextValue)
end

local function collapseTree()
	expandedStories({})
end

local function setSettings(next: Types.Settings)
	settings(next)
end

local function setTheme(nextTheme: string?)
	theme(nextTheme)
end

local function setPlatform(nextPlatform: string)
	platform(nextPlatform)
end

local function toggleEmbedded()
	embedded(not embedded())
end

local function setLive(value: boolean)
	live(value)
end

local function loadStories()
	setStories(findStorybooks(PluginStore.get().getPlugin()))
end

export type RestoreSnapshot = {
	lastStoryName: string?,
	searchFilter: string?,
	settings: Types.Settings?,
	embedded: boolean?,
	theme: string?,
	platform: string?,
}

local function restoreState(snapshot: RestoreSnapshot)
	if snapshot.settings ~= nil then
		settings(snapshot.settings)
	end
	if snapshot.embedded ~= nil then
		embedded(snapshot.embedded)
	end
	if snapshot.theme ~= nil then
		theme(snapshot.theme)
	end
	if snapshot.platform ~= nil then
		platform(snapshot.platform)
	end

	local nextStories = findStorybooks(PluginStore.get().getPlugin())
	setStories(nextStories)

	if snapshot.searchFilter ~= nil and snapshot.searchFilter ~= "" then
		setSearch(snapshot.searchFilter)
	end

	local lastStoryName = snapshot.lastStoryName
	if lastStoryName ~= nil and lastStoryName ~= "" then
		local match = storyTreeUtils.findFirst(nextStories, function(item)
			return #item.Children == 0 and item.Name == lastStoryName
		end)
		if match ~= nil then
			selectStory(match)
		end
	elseif #nextStories > 0 then
		local first = storyTreeUtils.findFirst(nextStories, function(item)
			return #item.Children == 0
		end)
		if first ~= nil then
			selectStory(first)
		end
	end
end

return {
	stories = stories,
	searchFilter = searchFilter,
	searchStories = searchStories,
	expandedStories = expandedStories,
	expandedSearchStories = expandedSearchStories,
	selectedStory = selectedStory,
	theme = theme,
	platform = platform,
	embedded = embedded,
	live = live,
	settings = settings,

	setStories = setStories,
	setSearch = setSearch,
	selectStory = selectStory,
	toggleStory = toggleStory,
	collapseTree = collapseTree,
	setSettings = setSettings,
	setTheme = setTheme,
	setPlatform = setPlatform,
	toggleEmbedded = toggleEmbedded,
	setLive = setLive,
	loadStories = loadStories,
	restoreState = restoreState,
}
