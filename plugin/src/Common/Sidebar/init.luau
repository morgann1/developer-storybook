--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Foundation = require(DeveloperStorybook.Packages.Foundation)
local React = require(DeveloperStorybook.Packages.React)
local ReactCharm = require(DeveloperStorybook.Packages.ReactCharm)

local StoriesStore = require(DeveloperStorybook.Source.StoriesStore)
local Types = require(DeveloperStorybook.Source.Types)
local createNextOrder = require(DeveloperStorybook.Source.Util.createNextOrder)

local Item = require(script.Item)

local TextInput = Foundation.TextInput
local View = Foundation.View
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local useTokens = Foundation.Hooks.useTokens

local e = React.createElement

type Row = {
	item: Types.StoryItem,
	depth: number,
	hasChildren: boolean,
	isExpanded: boolean,
}

local function flattenTree(
	roots: { Types.StoryItem },
	expansion: { [Types.StoryItem]: boolean },
	out: { Row },
	depth: number
)
	for _, item in roots do
		local hasChildren = #item.Children > 0
		local isExpanded = hasChildren and expansion[item] == true
		table.insert(out, {
			item = item,
			depth = depth,
			hasChildren = hasChildren,
			isExpanded = isExpanded,
		})
		if isExpanded then
			flattenTree(item.Children, expansion, out, depth + 1)
		end
	end
end

type Props = {
	LayoutOrder: number?,
}

local function Sidebar(props: Props)
	local tokens = useTokens()
	local searchFilter = ReactCharm.useAtom(StoriesStore.searchFilter)
	local stories = ReactCharm.useAtom(StoriesStore.stories)
	local searchStories = ReactCharm.useAtom(StoriesStore.searchStories)
	local expandedStories = ReactCharm.useAtom(StoriesStore.expandedStories)
	local expandedSearchStories = ReactCharm.useAtom(StoriesStore.expandedSearchStories)
	local selectedStory = ReactCharm.useAtom(StoriesStore.selectedStory)

	local isSearching = #searchFilter > 0
	local roots = if isSearching then searchStories else stories
	local expansion = if isSearching then expandedSearchStories else expandedStories

	local rows = React.useMemo(function()
		local result: { Row } = {}
		flattenTree(roots, expansion, result, 0)
		return result
	end, { roots, expansion } :: { any })

	local rowOrder = createNextOrder()
	local rowChildren: { [string]: any } = {}
	for index, row in rows do
		local item = row.item
		local key = `{item.Name}#{index}`
		rowChildren[key] = e(Item, {
			item = item,
			depth = row.depth,
			hasChildren = row.hasChildren,
			isExpanded = row.isExpanded,
			isSelected = selectedStory == item,
			LayoutOrder = rowOrder(),
			onActivated = function()
				if #item.Children > 0 then
					StoriesStore.toggleStory({ [item] = not row.isExpanded })
				else
					StoriesStore.selectStory(item)
				end
			end,
		})
	end

	local nextOrder = createNextOrder()

	return e(View, {
		tag = "size-full col gap-medium flex-fill bg-surface-100",
		Size = UDim2.new(0, 300, 1, 0),
		LayoutOrder = props.LayoutOrder,
		padding = {
			top = UDim.new(0, tokens.Padding.Small),
			left = UDim.new(0, tokens.Padding.Small),
			bottom = UDim.new(0, tokens.Padding.Small),
			right = UDim.new(0, tokens.Padding.Small),
		},
		ZIndex = 2,
	}, {
		FilterInput = e(View, {
			tag = "size-full-0 auto-y",
			LayoutOrder = nextOrder(),
		}, {
			Search = e(TextInput, {
				iconLeading = IconName.MagnifyingGlass,
				label = "",
				size = InputSize.Small,
				width = UDim.new(1, 0),
				placeholder = "Search...",
				onChanged = StoriesStore.setSearch,
				text = searchFilter,
				iconTrailing = if #searchFilter > 0
					then {
						name = IconName.CircleX,
						onActivated = function()
							StoriesStore.setSearch("")
						end,
					}
					else nil,
			}),
		}),

		Tree = e("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			ScrollBarThickness = 4,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = nextOrder(),
		}, {
			Layout = e("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 2),
			}),
			Rows = e(React.Fragment, nil, rowChildren),
		}),
	})
end

return React.memo(Sidebar)
