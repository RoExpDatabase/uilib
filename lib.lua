local lib = {}
lib.flags = {}

local function isMobile()
	return game:GetService("UserInputService").TouchEnabled
end

local scaleFactor = isMobile() and 0.66 or 1

local function makeDraggable(frame, dragHandle)
	local dragging, dragInput, dragStart, startPos
	dragHandle.InputBegan:Connect(function(input)
		if not frame.Visible then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	game:GetService("UserInputService").InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

local function scaleUI(frame)
	frame.Size = UDim2.new(frame.Size.X.Scale * scaleFactor, frame.Size.X.Offset * scaleFactor, frame.Size.Y.Scale * scaleFactor, frame.Size.Y.Offset * scaleFactor)
	for _, child in pairs(frame:GetChildren()) do
		if child:IsA("Frame") or child:IsA("TextLabel") or child:IsA("TextButton") then
			scaleUI(child)
		end
	end
end

function lib:CreateWindow(name)
	local ScreenGui = Instance.new("ScreenGui", game.Players.LocalPlayer.PlayerGui)
	ScreenGui.Name = name
	ScreenGui.ResetOnSpawn = false

	local Main = Instance.new("Frame", ScreenGui)
	Main.Name = name
	Main.Size = UDim2.new(0, 220, 0, 500)
	Main.Position = UDim2.new(0, 50, 0.5, -250)
	Main.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	Main.BorderSizePixel = 0
	Main.ClipsDescendants = true

	if isMobile() then
		scaleUI(Main)
	end

	local Header = Instance.new("TextLabel", Main)
	Header.Size = UDim2.new(1, 0, 0, 40)
	Header.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
	Header.Text = name
	Header.Font = Enum.Font.GothamBold
	Header.TextSize = 18 * scaleFactor
	Header.TextColor3 = Color3.fromRGB(230, 230, 230)
	Header.TextXAlignment = Enum.TextXAlignment.Center
	Header.TextYAlignment = Enum.TextYAlignment.Center
	makeDraggable(Main, Header)

	local Container = Instance.new("Frame", Main)
	Container.Size = UDim2.new(1, 0, 1, -40)
	Container.Position = UDim2.new(0, 0, 0, 40)
	Container.BackgroundTransparency = 1

	local UIListLayout = Instance.new("UIListLayout", Container)
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.Padding = UDim.new(0, 2)

	local elements = {}

	function elements:CreateToggle(name, default, callback)
		local Holder = Instance.new("Frame", Container)
		Holder.Size = UDim2.new(1, -6, 0, 35)
		Holder.BackgroundColor3 = Color3.fromRGB(28, 28, 28)

		local Label = Instance.new("TextLabel", Holder)
		Label.Size = UDim2.new(1, -30, 1, 0)
		Label.Position = UDim2.new(0, 6, 0, 0)
		Label.BackgroundTransparency = 1
		Label.Font = Enum.Font.Gotham
		Label.Text = name
		Label.TextColor3 = Color3.fromRGB(230, 230, 230)
		Label.TextSize = 16 * scaleFactor
		Label.TextXAlignment = Enum.TextXAlignment.Left

		local state = default or false
		if state then Holder.BackgroundColor3 = Color3.fromRGB(0, 120, 255) end

		Holder.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				state = not state
				if state then
					Holder.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
				else
					Holder.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
				end
				if callback then callback(state) end
			end
		end)
		return Holder
	end

	function elements:AddSlider(label, min, max, default, cb)
		local frame = Instance.new("Frame", Container)
		frame.Size = UDim2.new(1, 0, 0, 40)
		frame.BackgroundColor3 = Color3.fromRGB(48, 48, 48)

		local text = Instance.new("TextLabel", frame)
		text.Size = UDim2.new(1, -50, 0, 15)
		text.Position = UDim2.new(0,0,0,0)
		text.BackgroundTransparency = 1
		text.Text = label..": "..default
		text.Font = Enum.Font.Gotham
		text.TextColor3 = Color3.fromRGB(220,220,220)
		text.TextSize = 14 * scaleFactor

		local slider = Instance.new("TextButton", frame)
		slider.Size = UDim2.new(1, -10, 0, 15)
		slider.Position = UDim2.new(0,5,0,20)
		slider.BackgroundColor3 = Color3.fromRGB(60,60,60)
		slider.Text = ""

		local fill = Instance.new("Frame", slider)
		fill.Size = UDim2.new((default-min)/(max-min),0,1,0)
		fill.BackgroundColor3 = Color3.fromRGB(0,120,255)

		local inputBox = Instance.new("TextBox", frame)
		inputBox.Size = UDim2.new(0, 50, 0, 15)
		inputBox.Position = UDim2.new(1, -55, 0, 0)
		inputBox.BackgroundColor3 = Color3.fromRGB(60,60,60)
		inputBox.TextColor3 = Color3.fromRGB(220,220,220)
		inputBox.Text = tostring(default)
		inputBox.Font = Enum.Font.Gotham
		inputBox.TextSize = 14 * scaleFactor
		inputBox.ClearTextOnFocus = false

		local function updateValue(val)
			val = math.clamp(tonumber(val) or default, min, max)
			fill.Size = UDim2.new((val-min)/(max-min),0,1,0)
			text.Text = label..": "..val
			inputBox.Text = tostring(val)
			if cb then cb(val) end
		end

		inputBox.FocusLost:Connect(function()
			updateValue(inputBox.Text)
		end)

		local dragging = false
		slider.MouseButton1Down:Connect(function() dragging = true end)
		game:GetService("UserInputService").InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
		end)
		game:GetService("UserInputService").InputChanged:Connect(function(input)
			if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
				local rel = math.clamp((input.Position.X - slider.AbsolutePosition.X)/slider.AbsoluteSize.X,0,1)
				local val = min + (max-min)*rel
				val = math.floor(val*100)/100
				updateValue(val)
			end
		end)
		return frame
	end

	function elements:AddTextbox(label, cb)
		local frame = Instance.new("Frame", Container)
		frame.Size = UDim2.new(1, 0, 0, 30)
		frame.BackgroundColor3 = Color3.fromRGB(48, 48, 48)
		local box = Instance.new("TextBox", frame)
		box.Size = UDim2.new(1, -10, 1, -6)
		box.Position = UDim2.new(0,5,0,3)
		box.BackgroundColor3 = Color3.fromRGB(60,60,60)
		box.Font = Enum.Font.Gotham
		box.PlaceholderText = label
		box.TextColor3 = Color3.fromRGB(220,220,220)
		box.TextSize = 14 * scaleFactor
		box.FocusLost:Connect(function()
			if cb then cb(box.Text) end
		end)
		return frame
	end

	return elements
end

return lib
