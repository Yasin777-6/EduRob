local UiFactory = {}

function UiFactory.create(className, props)
	local instance = Instance.new(className)

	for key, value in pairs(props) do
		if key ~= "Parent" then
			instance[key] = value
		end
	end

	instance.Parent = props.Parent

	return instance
end

function UiFactory.createCorner(parent, cornerRadius)
	return UiFactory.create("UICorner", {
		CornerRadius = cornerRadius,
		Parent = parent,
	})
end

function UiFactory.createPadding(parent, padding)
	return UiFactory.create("UIPadding", {
		PaddingTop = UDim.new(0, padding),
		PaddingLeft = UDim.new(0, padding),
		PaddingRight = UDim.new(0, padding),
		PaddingBottom = UDim.new(0, padding),
		Parent = parent,
	})
end

return UiFactory
