--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Foundation = require(DeveloperStorybook.Packages.Foundation)
local React = require(DeveloperStorybook.Packages.React)

local PanelEntry = require(DeveloperStorybook.Source.Common.PanelEntry)
local Types = require(DeveloperStorybook.Source.Types)
local createNextOrder = require(DeveloperStorybook.Source.Util.createNextOrder)

local Checkbox = Foundation.Checkbox
local Dropdown = Foundation.Dropdown
local Text = Foundation.Text
local TextInput = Foundation.TextInput
local View = Foundation.View
local InputSize = Foundation.Enums.InputSize

local e = React.createElement

local INPUT_WIDTH = UDim.new(0, 120)

type Props = {
	controls: Types.StoryControls,
	controlState: Types.StoryControls,
	setControl: (key: string, value: any) -> (),
	LayoutOrder: number?,
}

local function renderBoolean(key: string, value: any, props: Props)
	return e(Checkbox, {
		size = InputSize.XSmall,
		isChecked = value == true,
		label = key,
		onActivated = function()
			props.setControl(key, not (value == true))
		end,
	})
end

local function renderTextInput(key: string, value: any, props: Props)
	local nextOrder = createNextOrder()
	return e(View, {
		tag = "auto-xy row gap-small align-y-center",
	}, {
		Label = e(Text, {
			Text = key,
			tag = "auto-xy text-align-x-left text-label-small",
			LayoutOrder = nextOrder(),
		}),
		Input = e(TextInput, {
			label = "",
			size = InputSize.Small,
			width = INPUT_WIDTH,
			text = tostring(value),
			onChanged = function(next: string)
				local initial = props.controls[key]
				if typeof(initial) == "number" then
					props.setControl(key, tonumber(next) or 0)
				else
					props.setControl(key, next)
				end
			end,
			LayoutOrder = nextOrder(),
		}),
	})
end

local function renderDropdown(key: string, value: any, props: Props)
	local options = props.controls[key]
	if typeof(options) ~= "table" then
		return nil
	end
	local nextOrder = createNextOrder()
	local items: { { id: number, text: string } } = {}
	local selectedId = 1
	for index, option in options :: any do
		table.insert(items, { id = index, text = tostring(option) })
		if tostring(option) == tostring(value) then
			selectedId = index
		end
	end
	return e(View, {
		tag = "auto-xy row gap-small align-y-center",
	}, {
		Label = e(Text, {
			Text = key,
			tag = "auto-xy text-align-x-left text-label-small",
			LayoutOrder = nextOrder(),
		}),
		Input = e(Dropdown.Root, {
			label = "",
			width = INPUT_WIDTH,
			size = InputSize.Small,
			items = items,
			value = selectedId,
			onItemChanged = function(id: number)
				props.setControl(key, (options :: any)[id])
			end,
			LayoutOrder = nextOrder(),
		}),
	})
end

local function Controls(props: Props)
	local sortedKeys: { string } = {}
	for key in props.controlState do
		table.insert(sortedKeys, key)
	end
	table.sort(sortedKeys)

	local nextOrder = createNextOrder()
	local children: { [string]: any } = {}

	for _, key in sortedKeys do
		local initial = props.controls[key]
		local value = props.controlState[key]
		local field
		if typeof(initial) == "boolean" then
			field = renderBoolean(key, value, props)
		elseif typeof(initial) == "table" then
			field = renderDropdown(key, value, props)
		else
			field = renderTextInput(key, value, props)
		end

		if field ~= nil then
			children[key] = e(View, {
				tag = "auto-xy row gap-small align-y-center",
				LayoutOrder = nextOrder(),
			}, {
				Field = field,
			})
		end
	end

	if next(children) == nil then
		return nil
	end

	return e(PanelEntry, {
		header = "Controls",
		description = "Configuration options for the story",
		LayoutOrder = props.LayoutOrder,
	}, {
		Grid = e(View, {
			tag = "size-full-0 auto-y row wrap gap-large align-y-center",
		}, children),
	})
end

return React.memo(Controls)
