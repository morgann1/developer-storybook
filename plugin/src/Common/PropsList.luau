--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Foundation = require(DeveloperStorybook.Packages.Foundation)
local React = require(DeveloperStorybook.Packages.React)

local PanelEntry = require(DeveloperStorybook.Source.Common.PanelEntry)
local Types = require(DeveloperStorybook.Source.Types)

local Text = Foundation.Text
local View = Foundation.View

local e = React.createElement

local ARRAY_FORMAT = "Array<%s>"

local function formatCustomType(propName: string): string
	return propName:gsub("^%l", string.upper)
end

local function renderType(propName: string, propType: string | Types.PropType): string
	if typeof(propType) == "string" then
		return propType
	end
	local custom = formatCustomType(propName)
	if propType.Qualifier == "Array" then
		return string.format(ARRAY_FORMAT, custom)
	end
	return custom
end

type Props = {
	header: string,
	description: string?,
	props: { Types.Prop },
	LayoutOrder: number?,
}

local function PropsList(props: Props)
	local children: { [string]: any } = {}

	for index, prop in props.props do
		children[prop.Name] = e(View, {
			tag = "size-full-0 auto-y col gap-small padding-small",
			LayoutOrder = index,
		}, {
			Top = e(View, {
				tag = "size-full-0 auto-y row gap-medium align-y-center",
			}, {
				Name = e(Text, {
					Text = prop.Name .. (if prop.IsOptional then "?" else ""),
					tag = "auto-xy text-align-x-left text-title-medium",
					LayoutOrder = 1,
				}),
				Type = e(Text, {
					Text = renderType(prop.Name, prop.Type),
					tag = "auto-xy text-align-x-left text-body-small",
					LayoutOrder = 2,
				}),
				Default = if prop.Default ~= nil
					then e(Text, {
						Text = `(default: {tostring(prop.Default)})`,
						tag = "auto-xy text-align-x-left text-body-small",
						LayoutOrder = 3,
					})
					else nil,
			}),
			Comment = if prop.Comment ~= nil and prop.Comment ~= ""
				then e(Text, {
					Text = prop.Comment,
					tag = "size-full-0 auto-y text-wrap text-align-x-left text-body-medium",
				})
				else nil,
		})
	end

	return e(PanelEntry, {
		header = props.header,
		description = props.description,
		LayoutOrder = props.LayoutOrder,
	}, children)
end

return React.memo(PropsList)
