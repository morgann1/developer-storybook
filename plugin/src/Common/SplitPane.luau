--!strict

local UserInputService = game:GetService("UserInputService")

local DeveloperStorybook = script:FindFirstAncestor("DeveloperStorybook")

local Foundation = require(DeveloperStorybook.Packages.Foundation)
local React = require(DeveloperStorybook.Packages.React)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local e = React.createElement

local DEFAULT_LEFT_WIDTH = 300
local MIN_LEFT_WIDTH = 100
local MIN_RIGHT_WIDTH = 100
local SPLITTER_WIDTH = 4

type Props = {
	initialLeftWidth: number?,
	left: React.ReactNode,
	right: React.ReactNode,
}

local function SplitPane(props: Props)
	local tokens = useTokens()
	local containerRef = React.useRef(nil :: GuiObject?)
	local leftWidth, setLeftWidth = React.useState(props.initialLeftWidth or DEFAULT_LEFT_WIDTH)
	local dragOffsetRef = React.useRef(nil :: number?)
	local connectionsRef = React.useRef(nil :: { RBXScriptConnection }?)

	local cleanupConnections = React.useCallback(function()
		local connections = connectionsRef.current
		if connections == nil then
			return
		end
		for _, connection in connections do
			connection:Disconnect()
		end
		connectionsRef.current = nil
		dragOffsetRef.current = nil
	end, {})

	React.useEffect(function()
		return cleanupConnections
	end, { cleanupConnections })

	local onDragBegan = React.useCallback(function(_rbx: GuiObject, input: InputObject)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end

		local container = containerRef.current
		if container == nil then
			return
		end

		dragOffsetRef.current = input.Position.X - container.AbsolutePosition.X

		local moveConnection = UserInputService.InputChanged:Connect(function(moveInput: InputObject)
			if
				moveInput.UserInputType ~= Enum.UserInputType.MouseMovement
				and moveInput.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end
			local liveContainer = containerRef.current
			local offset = dragOffsetRef.current
			if liveContainer == nil or offset == nil then
				return
			end
			local relativeX = moveInput.Position.X - liveContainer.AbsolutePosition.X
			local maxLeft = liveContainer.AbsoluteSize.X - SPLITTER_WIDTH - MIN_RIGHT_WIDTH
			local clamped = math.clamp(relativeX, MIN_LEFT_WIDTH, math.max(MIN_LEFT_WIDTH, maxLeft))
			setLeftWidth(clamped)
		end)

		local endConnection: RBXScriptConnection
		endConnection = UserInputService.InputEnded:Connect(function(endInput: InputObject)
			if
				endInput.UserInputType ~= Enum.UserInputType.MouseButton1
				and endInput.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end
			cleanupConnections()
		end)

		connectionsRef.current = { moveConnection, endConnection }
	end, { cleanupConnections } :: { any })

	return e(View, {
		tag = "size-full row",
		ref = containerRef :: any,
	}, {
		Left = e("Frame", {
			Size = UDim2.new(0, leftWidth, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
		}, {
			Content = e(React.Fragment, nil, props.left),
		}),

		Splitter = e("Frame", {
			Size = UDim2.new(0, SPLITTER_WIDTH, 1, 0),
			BackgroundColor3 = tokens.Color.Stroke.Default.Color3,
			BackgroundTransparency = tokens.Color.Stroke.Default.Transparency,
			BorderSizePixel = 0,
			LayoutOrder = 2,
			Active = true,
			[React.Event.InputBegan] = onDragBegan,
		}),

		Right = e("Frame", {
			Size = UDim2.new(1, -(leftWidth + SPLITTER_WIDTH), 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 3,
		}, {
			Content = e(React.Fragment, nil, props.right),
		}),
	})
end

return React.memo(SplitPane)
