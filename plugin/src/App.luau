--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Charm = require(DeveloperStorybook.Packages.Charm)
local Foundation = require(DeveloperStorybook.Packages.Foundation)
local React = require(DeveloperStorybook.Packages.React)

local ContextProviders = require(DeveloperStorybook.Source.Common.ContextProviders)
local HomeScreen = require(DeveloperStorybook.Source.Screens.HomeScreen)
local SettingsStore = require(DeveloperStorybook.Source.SettingsStore)
local Sidebar = require(DeveloperStorybook.Source.Common.Sidebar)
local SplitPane = require(DeveloperStorybook.Source.Common.SplitPane)
local StoriesStore = require(DeveloperStorybook.Source.StoriesStore)
local TopBar = require(DeveloperStorybook.Source.Common.TopBar)

local View = Foundation.View

local e = React.createElement

type Props = {
	plugin: Plugin,
	overlayGui: DockWidgetPluginGui,
}

local function App(props: Props)
	React.useEffect(function()
		local restored = false
		local disposeRestore = Charm.effect(function()
			if restored or SettingsStore.getIsLoading() then
				return
			end
			restored = true
			StoriesStore.restoreState(SettingsStore.getSnapshot())
		end)

		local disposePersist = Charm.effect(function()
			local selected = StoriesStore.selectedStory()
			SettingsStore.patch({
				lastStoryName = if selected ~= nil then selected.Name else "",
				searchFilter = StoriesStore.searchFilter(),
				embedded = StoriesStore.embedded(),
				theme = StoriesStore.theme(),
				platform = StoriesStore.platform(),
				settings = StoriesStore.settings(),
			})
		end)

		return function()
			disposeRestore()
			disposePersist()
		end
	end, {})

	return e(ContextProviders, {
		overlayGui = props.overlayGui :: GuiBase2d,
	}, {
		Root = e(SplitPane, {
			initialLeftWidth = 300,
			left = e(Sidebar, {}),
			right = e(View, {
				tag = "clip col flex-fill size-full-full bg-surface-0",
			}, {
				TopBar = e(TopBar, {
					LayoutOrder = 1,
				}),
				Body = e(HomeScreen),
			}),
		}),
	})
end

return App
