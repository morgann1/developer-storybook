--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local React = require(DeveloperStorybook.Packages.React)
local ReactRoblox = require(DeveloperStorybook.Packages.ReactRoblox)

local App = require(DeveloperStorybook.Source.App)

local e = React.createElement

local function mountApp(plugin: Plugin, widget: DockWidgetPluginGui): () -> ()
	local container = Instance.new("Folder")
	local root = ReactRoblox.createRoot(container)

	root:render(ReactRoblox.createPortal(
		e(App, {
			plugin = plugin,
			overlayGui = widget,
		}),
		widget
	))

	return function()
		root:unmount()
		container:Destroy()
	end
end

return mountApp
