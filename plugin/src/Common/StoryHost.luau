--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local React = require(DeveloperStorybook.Packages.React)

local Types = require(DeveloperStorybook.Source.Types)
local loadStory = require(DeveloperStorybook.Source.Util.loadStory)

local e = React.createElement

type Props = {
	entry: loadStory.StoryEntry,
	controls: Types.StoryControls,
	setControl: (key: string, value: any) -> (),
	theme: string?,
	platform: string,
	settings: Types.Settings,
	fixedSize: boolean?,
	LayoutOrder: number?,
}

local function StoryHost(props: Props)
	local hostRef = React.useRef(nil :: Frame?)
	local rootRef = React.useRef(nil :: any)
	local errorState, setErrorState = React.useState(nil :: string?)

	React.useEffect(function()
		local frame = hostRef.current
		if frame == nil then
			return
		end

		local root = props.entry.reactRoblox.createRoot(frame)
		rootRef.current = root
		setErrorState(nil)

		return function()
			rootRef.current = nil
			pcall(function()
				root:unmount()
			end)
		end
	end, { props.entry } :: { any })

	React.useEffect(function()
		local root = rootRef.current
		if root == nil then
			return
		end

		local entry = props.entry
		local mergedStoryProps = table.clone(entry.storyProps)
		mergedStoryProps.controls = props.controls
		mergedStoryProps.setControls = function(changes: Types.StoryControls)
			for key, value in changes do
				props.setControl(key, value)
			end
		end
		local safeSettings = table.clone(props.settings)
		if typeof(safeSettings.preferredTextSize) ~= "EnumItem" then
			safeSettings.preferredTextSize = Enum.PreferredTextSize:GetEnumItems()[1]
		end

		mergedStoryProps.theme = props.theme
		mergedStoryProps.platform = props.platform
		mergedStoryProps.settings = safeSettings
		mergedStoryProps.host = hostRef.current

		local providerTheme = props.theme
		if providerTheme == nil or providerTheme == "Default" then
			providerTheme = if settings().Studio.Theme.Name == "Light" then "Light" else "Dark"
		end

		local inner = entry.react.createElement(entry.component, mergedStoryProps)
		local element = if entry.foundation ~= nil and entry.foundation.FoundationProvider ~= nil
			then entry.react.createElement(entry.foundation.FoundationProvider, {
				theme = providerTheme,
			}, inner)
			else inner

		local renderOk, renderErr = pcall(function()
			root:render(element)
		end)
		if not renderOk then
			setErrorState(tostring(renderErr))
		else
			setErrorState(nil)
		end
	end, { props.entry, props.controls } :: { any })

	return e("Frame", {
		Size = if props.fixedSize then UDim2.fromScale(1, 1) else UDim2.fromScale(1, 0),
		AutomaticSize = if props.fixedSize then Enum.AutomaticSize.None else Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		ref = hostRef :: any,
	}, {
		Error = if errorState ~= nil
			then e("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Text = `Story failed to render:\n\n{errorState}`,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextColor3 = Color3.fromRGB(220, 90, 90),
				Font = Enum.Font.SourceSans,
				TextSize = 14,
				ZIndex = 10,
			})
			else nil,
	})
end

return React.memo(StoryHost)
