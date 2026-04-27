--!strict

local function makeInstanceHost(reactModule: any): any
	local function InstanceHost(props: { instance: Instance })
		local ref = reactModule.useRef(nil)

		reactModule.useEffect(function()
			local frame = ref.current
			local instance = props.instance
			if frame == nil or instance == nil then
				return
			end

			pcall(function()
				instance.Parent = frame
			end)

			return function()
				pcall(function()
					instance.Parent = nil
				end)
			end
		end, { props.instance } :: { any })

		return reactModule.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ref = ref,
		})
	end

	return InstanceHost
end

return makeInstanceHost
