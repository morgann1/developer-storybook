--!strict

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Foundation = require(DeveloperStorybook.Packages.Foundation)
local React = require(DeveloperStorybook.Packages.React)

local useThemeName = require(DeveloperStorybook.Source.Common.useThemeName)

local e = React.createElement

type Props = {
	overlayGui: GuiBase2d?,
	children: React.ReactNode,
}

local function ContextProviders(props: Props)
	local themeName = useThemeName()

	return e(Foundation.FoundationProvider, {
		theme = themeName,
		overlayGui = props.overlayGui,
	}, props.children)
end

return ContextProviders
