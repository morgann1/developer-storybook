--!strict

local RunService = game:GetService("RunService")
local StudioService = game:GetService("StudioService")

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local DoCleanup = require(DeveloperStorybook.Packages.DoCleanup)
local Interposer = require(DeveloperStorybook.Packages.Interposer)
local Leader = require(DeveloperStorybook.Packages.Leader)
local PluginStore = require(DeveloperStorybook.Source.Plugin.PluginStore)
local SharedToolbar = require(DeveloperStorybook.Packages.SharedToolbar)
local createLogger = require(DeveloperStorybook.Source.Util.createLogger)

type IconRamp = { { size: number, variants: { ["light" | "dark" | "mono"]: string } } }

local ICON_ASSET = "rbxasset://textures/DeveloperStorybook/ToolbarIcon.png"

local buildConfig = {
	pluginName = "DeveloperStorybook",
	widgetId = "DeveloperStorybook 0.1.0",
	widgetTitle = "DeveloperStorybook 0.1.0",
	widgetName = "DeveloperStorybook 0.1.0",
	buttonId = "developerstorybook",
	buttonTitle = "Storybook",
	buttonTooltip = "TBD",
	peerId = "morgann1/developer-storybook",
	toolbarTitle = "22:43",
	mediumName = "  22:43 Plugin Suite",
	icon = ({
		{
			size = 64,
			variants = {
				light = ICON_ASSET,
				dark = ICON_ASSET,
				mono = ICON_ASSET,
			} :: { ["light" | "dark" | "mono"]: string },
		},
	}) :: IconRamp,
}

local logger = createLogger.createLogger("plugin.bootstrap")

local WIDGET_INFO = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Bottom, false, true, 640, 480, 250, 200)

local PROTOCOL_NAMESPACE = "@22:43/shared-toolbar"
local TOOLBAR_ID = "22:43"

local function setupPlugin(plugin: Plugin): ()
	if RunService:IsRunning() then
		return
	end

	if StudioService:GetUserId() == 0 then
		logger.warn("Studio is not signed in (GetUserId == 0); plugin will not initialize")
		return
	end

	plugin.Name = buildConfig.pluginName

	PluginStore.get().setPlugin(plugin)

	local widget = plugin:CreateDockWidgetPluginGuiAsync(buildConfig.widgetId, WIDGET_INFO)
	widget.Title = buildConfig.widgetTitle
	widget.Name = buildConfig.widgetName
	widget.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local destroyApp: (() -> ())? = nil

	local function mount()
		if destroyApp ~= nil then
			return
		end
		local mountApp = require(DeveloperStorybook.Source.Plugin.mountApp)
		destroyApp = mountApp(plugin, widget)
	end

	local scope: { unknown } = {}

	local interposer = Interposer.logon(buildConfig.mediumName, buildConfig.mediumName, scope)
	local leader = Leader.track(scope, interposer)

	local toolbar = SharedToolbar.connect(
		scope,
		plugin,
		buildConfig.mediumName,
		interposer,
		leader,
		PROTOCOL_NAMESPACE,
		TOOLBAR_ID,
		buildConfig.toolbarTitle,
		buildConfig.peerId,
		{},
		{
			[buildConfig.buttonId] = {
				displayName = buildConfig.buttonTitle,
				toolTip = buildConfig.buttonTooltip,
				iconRamp = buildConfig.icon,
				clickableWhenViewportHidden = true,
				creationOrder = 0,
			},
		}
	)

	table.insert(
		scope,
		toolbar.onClick(function(buttonId: string)
			if buttonId == buildConfig.buttonId then
				widget.Enabled = not widget.Enabled
			end
		end)
	)

	local function setActive(isActive: boolean)
		toolbar.setActive(buildConfig.buttonId, isActive)
	end

	local enabledConn = widget:GetPropertyChangedSignal("Enabled"):Connect(function()
		setActive(widget.Enabled)
		if widget.Enabled then
			mount()
		end
	end)

	if widget.Enabled then
		setActive(true)
		mount()
	end

	plugin.Unloading:Connect(function()
		enabledConn:Disconnect()
		DoCleanup(scope)
		if destroyApp ~= nil then
			destroyApp()
			destroyApp = nil
		end
	end)
end

return setupPlugin
