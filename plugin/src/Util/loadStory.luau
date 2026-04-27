--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local React = require(DeveloperStorybook.Packages.React)

local Types = require(DeveloperStorybook.Source.Types)
local makeInstanceHost = require(DeveloperStorybook.Source.Util.makeInstanceHost)

local function isReactElement(value: any): boolean
	return typeof(value) == "table" and rawget(value, "$$typeof") ~= nil
end

local function isComponentLike(value: any): boolean
	if typeof(value) == "function" then
		return true
	end
	if typeof(value) == "table" then
		return rawget(value, "render") ~= nil or rawget(value, "__componentName") ~= nil
	end
	return false
end

local function wrapInstance(reactModule: any, instance: Instance): any
	local InstanceHost = makeInstanceHost(reactModule)
	return function()
		return reactModule.createElement(InstanceHost, { instance = instance })
	end
end

local function elementToComponent(reactModule: any, element: any): any
	return function()
		return element
	end
end

local function resolveStory(reactModule: any, value: any): any?
	if value == nil then
		return nil
	end
	if isReactElement(value) then
		return elementToComponent(reactModule, value)
	end
	if typeof(value) == "Instance" then
		return wrapInstance(reactModule, value)
	end
	if isComponentLike(value) then
		return value
	end
	return nil
end

local function defaultControls(controls: Types.StoryControls?): Types.StoryControls
	local result: Types.StoryControls = {}
	if controls == nil then
		return result
	end
	for key, value in controls do
		if typeof(value) == "table" then
			result[key] = (value :: any)[1]
		else
			result[key] = value
		end
	end
	return result
end

type ResolvedDeps = {
	react: any,
	reactRoblox: any,
	foundation: any?,
}

local function tryRequire(instance: Instance?): any?
	if instance == nil then
		return nil
	end
	local ok, value = pcall(require, instance :: ModuleScript)
	if ok then
		return value
	end
	return nil
end

local function resolveStoryDeps(script: ModuleScript, storybook: Types.Storybook?): ResolvedDeps
	local fallback: ResolvedDeps = {
		react = React,
		reactRoblox = require(DeveloperStorybook.Packages.ReactRoblox),
		foundation = require(DeveloperStorybook.Packages.Foundation),
	}

	if storybook ~= nil then
		local fromBook = (storybook :: any).react or storybook.roact
		local rrFromBook = (storybook :: any).reactRoblox
		if fromBook ~= nil and rrFromBook ~= nil then
			return {
				react = fromBook,
				reactRoblox = rrFromBook,
				foundation = (storybook :: any).foundation,
			}
		end
	end

	local current: Instance? = script.Parent
	while current ~= nil do
		if current.Name == "Packages" then
			local externalReact = tryRequire(current:FindFirstChild("React"))
			local externalReactRoblox = tryRequire(current:FindFirstChild("ReactRoblox"))
			if externalReact ~= nil and externalReactRoblox ~= nil then
				return {
					react = externalReact,
					reactRoblox = externalReactRoblox,
					foundation = tryRequire(current:FindFirstChild("Foundation")),
				}
			end
		end
		current = current.Parent
	end

	return fallback
end

export type StoryEntry = {
	name: string,
	summary: string?,
	component: any,
	storyProps: { [string]: any },
	react: any,
	reactRoblox: any,
	foundation: any?,
}

export type LoadedStory = {
	definition: Types.StoryDefinition,
	entries: { StoryEntry },
}

export type LoadResult =
	{
		ok: true,
		value: LoadedStory,
	}
	| {
		ok: false,
		err: string,
	}

local function loadStory(storyItem: Types.StoryItem): LoadResult
	if storyItem.Script == nil then
		return { ok = false, err = "Story has no script" }
	end

	local script = storyItem.Script :: ModuleScript
	local storybook = storyItem.Storybook

	local ok, raw = pcall(require, script)
	if not ok then
		return { ok = false, err = tostring(raw) }
	end

	local deps = resolveStoryDeps(script, storybook)

	local definition: Types.StoryDefinition = {
		name = storyItem.Name,
		summary = "",
		props = {},
		source = script,
	}

	local rawComponent = resolveStory(deps.react, raw)
	if rawComponent ~= nil then
		definition.story = raw
	elseif typeof(raw) == "table" then
		for key, value in raw :: any do
			(definition :: any)[key] = value
		end
	else
		return { ok = false, err = `Unsupported story shape ({typeof(raw)})` }
	end

	if storybook ~= nil and storybook.mapDefinition ~= nil then
		local mapped = storybook.mapDefinition(definition)
		if typeof(mapped) ~= "table" then
			return { ok = false, err = "storybook.mapDefinition returned non-table" }
		end
		definition = mapped
	end

	if storybook ~= nil and storybook.mapStory ~= nil then
		if definition.story ~= nil then
			definition.story = storybook.mapStory(definition.story)
		end
		if definition.stories ~= nil then
			local mapped: { [string | number]: any } = {}
			for key, sub in definition.stories do
				mapped[key] = if typeof(sub) == "table" and (sub :: any).story ~= nil
					then table.clone(sub :: any)
					else { story = sub }
				if mapped[key].story ~= nil then
					mapped[key].story = storybook.mapStory(mapped[key].story)
				end
			end
			definition.stories = mapped :: any
		end
	end

	local entries: { StoryEntry } = {}

	if definition.story ~= nil then
		local component = resolveStory(deps.react, definition.story)
		if component ~= nil then
			table.insert(entries, {
				name = definition.name or storyItem.Name,
				summary = definition.summary,
				component = component,
				storyProps = {
					controls = defaultControls(definition.controls),
					definition = definition,
				},
				react = deps.react,
				reactRoblox = deps.reactRoblox,
				foundation = deps.foundation,
			})
		end
	end

	if definition.stories ~= nil then
		local sortedKeys: { string | number } = {}
		for key in definition.stories do
			table.insert(sortedKeys, key)
		end
		table.sort(sortedKeys, function(a, b)
			return tostring(a) < tostring(b)
		end)

		for _, key in sortedKeys do
			local sub = definition.stories[key]
			local subStoryValue: any
			local subName: string = tostring(key)
			local subSummary: string? = nil

			if typeof(sub) == "table" and (sub :: any).story ~= nil then
				subStoryValue = (sub :: any).story
				if (sub :: any).name ~= nil then
					subName = (sub :: any).name
				end
				subSummary = (sub :: any).summary
			else
				subStoryValue = sub
			end

			local component = resolveStory(deps.react, subStoryValue)
			if component ~= nil then
				table.insert(entries, {
					name = subName,
					summary = subSummary,
					component = component,
					storyProps = {
						controls = defaultControls(definition.controls),
						definition = definition,
					},
					react = deps.react,
					reactRoblox = deps.reactRoblox,
					foundation = deps.foundation,
				})
			end
		end
	end

	if #entries == 0 then
		return { ok = false, err = "Story did not resolve to a renderable React component" }
	end

	return {
		ok = true,
		value = {
			definition = definition,
			entries = entries,
		},
	}
end

return loadStory
