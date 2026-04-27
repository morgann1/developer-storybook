--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Foundation = require(DeveloperStorybook.Packages.Foundation)
local React = require(DeveloperStorybook.Packages.React)
local ReactCharm = require(DeveloperStorybook.Packages.ReactCharm)

local Controls = require(DeveloperStorybook.Source.Common.Controls)
local Footer = require(DeveloperStorybook.Source.Common.Footer)
local PanelEntry = require(DeveloperStorybook.Source.Common.PanelEntry)
local PropsList = require(DeveloperStorybook.Source.Common.PropsList)
local StoriesStore = require(DeveloperStorybook.Source.StoriesStore)
local StoryHost = require(DeveloperStorybook.Source.Common.StoryHost)
local Types = require(DeveloperStorybook.Source.Types)
local createNextOrder = require(DeveloperStorybook.Source.Util.createNextOrder)
local loadStory = require(DeveloperStorybook.Source.Util.loadStory)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize

local e = React.createElement

local function HomeScreen()
	local selectedStory = ReactCharm.useAtom(StoriesStore.selectedStory)
	local theme = ReactCharm.useAtom(StoriesStore.theme)
	local platform = ReactCharm.useAtom(StoriesStore.platform)
	local userSettings = ReactCharm.useAtom(StoriesStore.settings)

	local result = React.useMemo(function()
		if selectedStory == nil or selectedStory.Script == nil then
			return nil
		end
		return loadStory(selectedStory)
	end, { selectedStory } :: { any })

	local defaults: Types.StoryControls = React.useMemo(function()
		if result == nil or not result.ok then
			return {} :: Types.StoryControls
		end
		local first = result.value.entries[1]
		if first == nil then
			return {} :: Types.StoryControls
		end
		return table.clone(first.storyProps.controls)
	end, { result } :: { any })

	local controlState, setControlState = React.useState(defaults)
	local hostRef = React.useRef(nil :: Frame?)

	React.useEffect(function()
		setControlState(defaults)
	end, { defaults } :: { any })

	local setControl = React.useCallback(function(key: string, value: any)
		setControlState(function(prev)
			local next_ = table.clone(prev)
			next_[key] = value
			return next_
		end)
	end, {})

	if selectedStory == nil then
		return e(View, {
			tag = "size-full-full col gap-medium align-y-center align-x-center",
		}, {
			Banner = e(Icon, {
				name = IconName.BookOpen,
				size = IconSize.XLarge,
				LayoutOrder = 1,
			}),
			Prompt = e(Text, {
				Text = "Select a story from the tree",
				tag = "auto-xy",
				LayoutOrder = 2,
			}),
		})
	end

	if selectedStory.StorybookLoadError ~= nil then
		return e("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.fromScale(1, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			Content = e(View, {
				tag = "size-full-0 auto-y padding-medium",
			}, {
				Prompt = e(Text, {
					Text = `An error occurred when loading the story:\n\n{selectedStory.StorybookLoadError}`,
					tag = "text-wrap auto-xy text-align-x-left",
				}),
			}),
		})
	end

	if selectedStory.Script == nil or result == nil then
		return e(View, {
			tag = "size-full-full col gap-medium align-x-center align-y-center",
		}, {
			Prompt = e(Text, {
				Text = "Select a story from the tree",
				tag = "auto-xy",
			}),
		})
	end

	if not result.ok then
		return e("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.fromScale(1, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			Content = e(View, {
				tag = "size-full-0 auto-y padding-medium",
			}, {
				Prompt = e(Text, {
					Text = `An error occurred when loading the story:\n\n{result.err}`,
					tag = "text-wrap auto-xy text-align-x-left",
				}),
			}),
		})
	end

	local definition = result.value.definition
	local controlSpec: Types.StoryControls = definition.controls or {}
	local fixedSize = (definition :: any).fixedSize == true

	local nextOrder = createNextOrder()
	local children: { [string]: any } = {}

	children.Header = e(PanelEntry, {
		header = definition.name or selectedStory.Name,
		description = definition.summary,
		isTitle = true,
		LayoutOrder = nextOrder(),
	}, {
		Path = if selectedStory.Path ~= nil
			then e(Text, {
				Text = selectedStory.Path,
				tag = "size-full-0 auto-y text-align-x-left text-body-small",
			})
			else nil,
	})

	if next(controlState) ~= nil then
		children.Controls = e(Controls, {
			controls = controlSpec,
			controlState = controlState,
			setControl = setControl,
			LayoutOrder = nextOrder(),
		})
	end

	for index, entry in result.value.entries do
		local key = `Story_{entry.name}_{index}`
		children[key] = e(PanelEntry, {
			header = entry.name,
			description = entry.summary,
			Size = if fixedSize then UDim2.fromScale(1, 1) else nil,
			LayoutOrder = nextOrder(),
		}, {
			Host = e(StoryHost, {
				entry = entry,
				controls = controlState,
				setControl = setControl,
				theme = theme,
				platform = platform,
				settings = userSettings,
				fixedSize = fixedSize,
			}),
		})
	end

	local docs: any = (definition :: any).docs
	if docs ~= nil and typeof(docs.Props) == "table" and #docs.Props > 0 then
		children.Props = e(PropsList, {
			header = "Props",
			props = docs.Props,
			LayoutOrder = nextOrder(),
		})
	end

	children.Footer = e(Footer, {
		hostRef = hostRef,
		LayoutOrder = nextOrder(),
	})

	if fixedSize then
		return e(View, {
			tag = "size-full-full col gap-medium padding-medium",
			ref = hostRef :: any,
		}, children)
	end

	return e("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.fromScale(1, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
	}, {
		Content = e(View, {
			tag = "size-full-0 auto-y col gap-medium padding-medium",
			ref = hostRef :: any,
		}, children),
	})
end

return React.memo(HomeScreen)
