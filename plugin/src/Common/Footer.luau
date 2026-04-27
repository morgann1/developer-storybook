--!strict

local Selection = game:GetService("Selection")

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Foundation = require(DeveloperStorybook.Packages.Foundation)
local React = require(DeveloperStorybook.Packages.React)
local ReactCharm = require(DeveloperStorybook.Packages.ReactCharm)

local PluginStore = require(DeveloperStorybook.Source.Plugin.PluginStore)
local StoriesStore = require(DeveloperStorybook.Source.StoriesStore)

local Button = Foundation.Button
local View = Foundation.View

local e = React.createElement

local function findTestEZ(script: ModuleScript): any?
	local current: Instance? = script.Parent
	while current ~= nil do
		if current.Name == "Packages" then
			local module = current:FindFirstChild("TestEZ")
			if module ~= nil then
				local ok, value = pcall(require, module :: ModuleScript)
				if ok then
					return value
				end
			end
		end
		current = current.Parent
	end
	return nil
end

type Props = {
	hostRef: { current: Frame? },
	LayoutOrder: number?,
}

local function Footer(props: Props)
	local selectedStory = ReactCharm.useAtom(StoriesStore.selectedStory)

	if selectedStory == nil or selectedStory.Script == nil then
		return nil
	end

	local script = selectedStory.Script :: ModuleScript

	local onExplore = React.useCallback(function()
		local frame = props.hostRef.current
		if frame ~= nil then
			Selection:Set({ frame })
		end
	end, { props.hostRef })

	local onViewSource = React.useCallback(function()
		local plugin = PluginStore.get().getPlugin()
		if plugin ~= nil then
			plugin:OpenScript(script)
		end
		Selection:Set({ script })
	end, { script })

	local onRunTests = React.useCallback(function()
		local TestEZ = findTestEZ(script)
		if TestEZ == nil then
			warn(
				"[DeveloperStorybook] Run Tests requires TestEZ to be installed in your project's Packages folder."
			)
			return
		end

		local storybook = selectedStory.Storybook
		local children: { Instance }
		if storybook ~= nil and (storybook :: any).mapTests ~= nil then
			children = (storybook :: any):mapTests(script)
		elseif script.Parent ~= nil then
			children = { script.Parent :: Instance }
		else
			warn("[DeveloperStorybook] Cannot determine test root for", script:GetFullName())
			return
		end

		local TestBootstrap = (TestEZ :: any).TestBootstrap
		local TextReporter = (TestEZ :: any).Reporters and (TestEZ :: any).Reporters.TextReporter
		if TestBootstrap == nil then
			warn("[DeveloperStorybook] TestEZ.TestBootstrap not found.")
			return
		end
		TestBootstrap:run(children, TextReporter)
	end, { script, selectedStory } :: { any })

	return e(View, {
		tag = "size-full-0 row gap-medium align-x-right padding-medium auto-y grow",
		LayoutOrder = props.LayoutOrder,
	}, {
		Explore = e(Button, {
			text = "Explore",
			onActivated = onExplore,
			LayoutOrder = 1,
		}),
		RunTests = e(Button, {
			text = "Run Tests",
			onActivated = onRunTests,
			LayoutOrder = 2,
		}),
		ViewSource = e(Button, {
			text = "View Source",
			onActivated = onViewSource,
			LayoutOrder = 3,
		}),
	})
end

return React.memo(Footer)
