--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Foundation = require(DeveloperStorybook.Packages.Foundation)
local React = require(DeveloperStorybook.Packages.React)

local markdownToRichText = require(DeveloperStorybook.Source.Util.markdownToRichText)

local Text = Foundation.Text
local View = Foundation.View

local e = React.createElement

type Props = {
	header: string?,
	description: string?,
	isTitle: boolean?,
	Size: UDim2?,
	LayoutOrder: number?,
	children: React.ReactNode?,
}

local function PanelEntry(props: Props)
	local headerTag = if props.isTitle == true
		then "size-full-0 auto-y text-wrap text-align-x-left text-heading-medium"
		else "size-full-0 auto-y text-wrap text-align-x-left text-heading-small"

	local children: { [string]: any } = {}
	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	if props.header ~= nil and props.header ~= "" then
		children.Header = e(Text, {
			Text = props.header,
			tag = headerTag,
			LayoutOrder = nextOrder(),
		})
	end

	if props.description ~= nil and props.description ~= "" then
		children.Description = e(Text, {
			Text = markdownToRichText(props.description),
			RichText = true,
			tag = "size-full-0 auto-y text-wrap text-align-x-left text-body-medium",
			LayoutOrder = nextOrder(),
		})
	end

	if props.children ~= nil then
		children.Content = e(View, {
			tag = "size-full-0 auto-y col gap-medium",
			LayoutOrder = nextOrder(),
		}, props.children)
	end

	return e(View, {
		tag = "size-full-0 auto-y col gap-medium padding-medium",
		Size = props.Size,
		LayoutOrder = props.LayoutOrder,
	}, children)
end

return React.memo(PanelEntry)
