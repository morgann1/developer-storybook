--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Foundation = require(DeveloperStorybook.Packages.Foundation)
local React = require(DeveloperStorybook.Packages.React)

local Types = require(DeveloperStorybook.Source.Types)
local createNextOrder = require(DeveloperStorybook.Source.Util.createNextOrder)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local e = React.createElement

local INDENT_PIXELS = 16
local CHEVRON_SLOT = 16

local ICON_NAME_BY_KIND: { [string]: string } = {
	Storybook = IconName.BookClosed,
	Folder = IconName.Folder,
	Story = IconName.FrameCorners,
}

local function iconForItem(item: Types.StoryItem): string
	return ICON_NAME_BY_KIND[item.Icon] or "Folder"
end

type Props = {
	item: Types.StoryItem,
	depth: number,
	hasChildren: boolean,
	isExpanded: boolean,
	isSelected: boolean,
	onActivated: () -> (),
	LayoutOrder: number?,
}

local function Item(props: Props)
	local tokens = useTokens()
	local nextOrder = createNextOrder()

	local backgroundStyle = if props.isSelected then tokens.Color.ActionEmphasis.Background else nil
	local foregroundStyle = if props.isSelected then tokens.Color.ActionEmphasis.Foreground else nil

	return e(View, {
		tag = "size-full-1000 row align-y-center radius-small gap-xsmall padding-x-small",
		LayoutOrder = props.LayoutOrder,
		onActivated = props.onActivated,
		backgroundStyle = backgroundStyle,
	}, {
		Indent = e(View, {
			Size = UDim2.fromOffset(props.depth * INDENT_PIXELS, 1),
			BackgroundTransparency = 1,
			LayoutOrder = nextOrder(),
		}),

		Chevron = e(View, {
			Size = UDim2.fromOffset(CHEVRON_SLOT, CHEVRON_SLOT),
			BackgroundTransparency = 1,
			LayoutOrder = nextOrder(),
		}, {
			Glyph = if props.hasChildren
				then e(Icon, {
					name = if props.isExpanded then IconName.ChevronSmallDown else IconName.ChevronSmallRight,
					size = IconSize.XSmall,
					style = foregroundStyle,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
				})
				else nil,
		}),

		Icon = e(Icon, {
			name = iconForItem(props.item),
			size = IconSize.Small,
			style = foregroundStyle,
			LayoutOrder = nextOrder(),
		}),

		Label = e(Text, {
			tag = "grow auto-y text-align-x-left text-body-medium",
			Text = props.item.Name,
			textStyle = foregroundStyle,
			LayoutOrder = nextOrder(),
		}),
	})
end

return React.memo(Item)
