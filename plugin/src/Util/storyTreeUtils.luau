--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Types = require(DeveloperStorybook.Source.Types)

local function copyItem(item: Types.StoryItem): Types.StoryItem
	return {
		Name = item.Name,
		Icon = item.Icon,
		Path = item.Path,
		Children = item.Children,
		Storybook = item.Storybook,
		Script = item.Script,
		StorybookLoadError = item.StorybookLoadError,
	}
end

local function search(children: { Types.StoryItem }, filter: string): { Types.StoryItem }
	local result: { Types.StoryItem } = {}
	for _, child in children do
		local nextChild = copyItem(child)
		local filteredChildren = search(child.Children, filter)
		local ok, matchesName = pcall(function()
			return nextChild.Name:lower():match(filter) ~= nil
		end)
		if ok and matchesName then
			table.insert(result, nextChild)
		elseif #filteredChildren > 0 then
			nextChild.Children = filteredChildren
			table.insert(result, nextChild)
		end
	end
	return result
end

local function applySearch(children: { Types.StoryItem }, filter: string): { Types.StoryItem }
	if filter == "" then
		return children
	end
	return search(children, filter:lower())
end

local function findFirst(
	children: { Types.StoryItem },
	predicate: (Types.StoryItem) -> boolean
): Types.StoryItem?
	for _, item in children do
		if predicate(item) then
			return item
		end
		if #item.Children ~= 0 then
			local found = findFirst(item.Children, predicate)
			if found then
				return found
			end
		end
	end
	return nil
end

return {
	applySearch = applySearch,
	findFirst = findFirst,
}
