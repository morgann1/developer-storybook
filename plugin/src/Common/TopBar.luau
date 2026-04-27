--!strict

local GuiService = game:GetService("GuiService")

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Foundation = require(DeveloperStorybook.Packages.Foundation)
local React = require(DeveloperStorybook.Packages.React)
local ReactCharm = require(DeveloperStorybook.Packages.ReactCharm)

local StoriesStore = require(DeveloperStorybook.Source.StoriesStore)
local Types = require(DeveloperStorybook.Source.Types)
local createNextOrder = require(DeveloperStorybook.Source.Util.createNextOrder)

local Checkbox = Foundation.Checkbox
local Dropdown = Foundation.Dropdown
local Icon = Foundation.Icon
local NumberInput = Foundation.NumberInput
local Slider = Foundation.Slider
local Text = Foundation.Text
local Tooltip = Foundation.Tooltip
local View = Foundation.View
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local Visibility = Foundation.Enums.Visibility

local e = React.createElement

local INPUT_WIDTH = UDim.new(0, 80)
local SLIDER_INPUT_WIDTH = UDim.new(0, 60)

local THEMES = {
	{ id = "Default", text = "Default" },
	{ id = "Light", text = "Light" },
	{ id = "Dark", text = "Dark" },
}

local PLATFORMS = {
	{ id = "Default", text = "Default" },
	{ id = "Console", text = "Console" },
	{ id = "Desktop", text = "Desktop" },
}

type SliderProps = {
	value: number,
	onValueChanged: (number) -> (),
	text: string,
	range: NumberRange,
	step: number?,
	precision: number?,
	LayoutOrder: number?,
}

local function SliderWithInput(props: SliderProps)
	return e(View, {
		tag = "auto-xy row gap-small align-y-center",
		LayoutOrder = props.LayoutOrder,
	}, {
		Label = e(Text, {
			Text = props.text,
			tag = "auto-xy text-align-x-left text-label-small",
			LayoutOrder = 1,
		}),
		Slider = e(Slider, {
			range = props.range,
			width = INPUT_WIDTH,
			value = props.value,
			size = InputSize.Small,
			knobVisibility = Visibility.Always,
			onValueChanged = props.onValueChanged,
			LayoutOrder = 2,
		}),
		Input = e(NumberInput, {
			label = "",
			onChanged = props.onValueChanged,
			value = props.value,
			size = InputSize.XSmall,
			width = SLIDER_INPUT_WIDTH,
			step = props.step or 0.1,
			precision = props.precision or 2,
			minimum = props.range.Min,
			maximum = props.range.Max,
			LayoutOrder = 3,
		}),
	})
end

type Props = {
	LayoutOrder: number?,
}

local function TopBar(props: Props)
	local theme = ReactCharm.useAtom(StoriesStore.theme)
	local platform = ReactCharm.useAtom(StoriesStore.platform)
	local live = ReactCharm.useAtom(StoriesStore.live)
	local userSettings = ReactCharm.useAtom(StoriesStore.settings)

	local nextOrder = createNextOrder()

	local updateSetting = React.useCallback(function(key: string, value: any)
		StoriesStore.setSettings((function()
			local current = StoriesStore.settings()
			local merged: any = table.clone(current)
			merged[key] = value
			return merged :: Types.Settings
		end)())
	end, {})

	React.useEffect(function()
		local connection = GuiService:GetPropertyChangedSignal("PreferredTextSize"):Connect(function()
			updateSetting("preferredTextSize", (GuiService :: any).PreferredTextSize)
		end)
		return function()
			connection:Disconnect()
		end
	end, { updateSetting } :: { any })

	return e("ScrollingFrame", {
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(1, 0, 0, 32),
		AutomaticSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollBarThickness = 0,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, {
		Row = e(View, {
			tag = "row gap-small align-y-center padding-small",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
		}, {
			Refresh = e(Tooltip, {
				title = "Reload stories",
				LayoutOrder = nextOrder(),
			}, {
				Button = e(View, {
					onActivated = StoriesStore.loadStories,
					tag = "auto-xy padding-small radius-small",
				}, {
					Glyph = e(Icon, {
						name = IconName.ArrowRotateRight,
						size = IconSize.Small,
					}),
				}),
			}),

			Live = e(Checkbox, {
				LayoutOrder = nextOrder(),
				isChecked = live,
				onActivated = function()
					StoriesStore.setLive(not live)
				end,
				label = "Live",
				size = InputSize.XSmall,
			}),

			ThemeLabel = e(Text, {
				Text = "Theme:",
				tag = "auto-xy text-align-x-left text-label-small",
				LayoutOrder = nextOrder(),
			}),

			ThemeDropdown = e(Dropdown.Root, {
				label = "",
				width = INPUT_WIDTH,
				value = theme or "Default",
				items = THEMES,
				onItemChanged = function(id: string)
					StoriesStore.setTheme(id)
				end,
				size = InputSize.XSmall,
				LayoutOrder = nextOrder(),
			}),

			PlatformLabel = e(Text, {
				Text = "Platform:",
				tag = "auto-xy text-align-x-left text-label-small",
				LayoutOrder = nextOrder(),
			}),

			PlatformDropdown = e(Dropdown.Root, {
				label = "",
				width = INPUT_WIDTH,
				value = platform,
				items = PLATFORMS,
				onItemChanged = function(id: string)
					StoriesStore.setPlatform(id)
				end,
				size = InputSize.XSmall,
				LayoutOrder = nextOrder(),
			}),

			ReducedMotion = e(Checkbox, {
				LayoutOrder = nextOrder(),
				isChecked = userSettings.reducedMotion,
				onActivated = function()
					updateSetting("reducedMotion", not userSettings.reducedMotion)
				end,
				label = "Reduced Motion",
				size = InputSize.XSmall,
			}),

			PreferredTransparency = e(SliderWithInput, {
				range = NumberRange.new(0, 1),
				value = userSettings.preferredTransparency,
				onValueChanged = function(value: number)
					updateSetting("preferredTransparency", value)
				end,
				text = "Preferred Transparency:",
				LayoutOrder = nextOrder(),
			}),

			PreferredTextSizeLabel = e(Text, {
				Text = `Preferred Text Size: <b>{if typeof(userSettings.preferredTextSize) == "EnumItem" then userSettings.preferredTextSize.Name else tostring(userSettings.preferredTextSize)}</b>`,
				RichText = true,
				tag = "auto-xy text-align-x-left text-label-small",
				LayoutOrder = nextOrder(),
			}),

			Scale = e(SliderWithInput, {
				range = NumberRange.new(0, 3),
				value = userSettings.scale,
				onValueChanged = function(value: number)
					updateSetting("scale", value)
				end,
				text = "Scale:",
				step = 0.1,
				precision = 2,
				LayoutOrder = nextOrder(),
			}),
		}),
	})
end

return React.memo(TopBar)
