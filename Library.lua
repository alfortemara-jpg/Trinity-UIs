local oldGui = game.CoreGui:FindFirstChild("Trinity")
if oldGui then
	oldGui:Destroy()
end

local Trinity = {}

local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

function Trinity:CreateWindow(title)

	local Window = {}

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "Trinity"
	ScreenGui.Parent = game.CoreGui
	ScreenGui.ResetOnSpawn = false

	local MainFrame = Instance.new("Frame")
	MainFrame.Parent = ScreenGui
	MainFrame.Size = UDim2.new(0.4,0,0.55,0)
	MainFrame.Position = UDim2.new(0.3,0,0.2,0)
	MainFrame.BackgroundColor3 = Color3.fromRGB(30,30,30)

	Instance.new("UICorner",MainFrame)

	local Stroke = Instance.new("UIStroke",MainFrame)
	Stroke.Thickness = 2
	Stroke.Color = Color3.fromRGB(0,170,255)
	Stroke.Transparency = 0.25

	local TopBar = Instance.new("Frame")
	TopBar.Parent = MainFrame
	TopBar.Size = UDim2.new(1,0,0,40)
	TopBar.BackgroundColor3 = Color3.fromRGB(40,40,40)

	local Title = Instance.new("TextLabel")
	Title.Parent = TopBar
	Title.Size = UDim2.new(1,-80,1,0)
	Title.Position = UDim2.new(0,10,0,0)
	Title.BackgroundTransparency = 1
	Title.Text = title
	Title.TextScaled = true
	Title.TextColor3 = Color3.new(1,1,1)
	Title.TextXAlignment = Enum.TextXAlignment.Left

	local Close = Instance.new("TextButton")
	Close.Parent = TopBar
	Close.Size = UDim2.new(0,35,1,0)
	Close.Position = UDim2.new(1,-35,0,0)
	Close.Text = "X"
	Close.BackgroundColor3 = Color3.fromRGB(170,0,0)

	local Minimize = Instance.new("TextButton")
	Minimize.Parent = TopBar
	Minimize.Size = UDim2.new(0,35,1,0)
	Minimize.Position = UDim2.new(1,-70,0,0)
	Minimize.Text = "-"
	Minimize.BackgroundColor3 = Color3.fromRGB(80,80,80)

	local ScrollingFrame = Instance.new("ScrollingFrame")
	ScrollingFrame.Parent = MainFrame
	ScrollingFrame.Position = UDim2.new(0,0,0,40)
	ScrollingFrame.Size = UDim2.new(1,0,1,-40)
	ScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ScrollingFrame.ScrollBarThickness = 6
	ScrollingFrame.BackgroundTransparency = 0.3

	local Layout = Instance.new("UIListLayout")
	Layout.Parent = ScrollingFrame
	Layout.Padding = UDim.new(0,5)

	local Padding = Instance.new("UIPadding")
	Padding.Parent = ScrollingFrame
	Padding.PaddingTop = UDim.new(0,5)
	Padding.PaddingBottom = UDim.new(0,5)

	Window.Container = ScrollingFrame

	-- CLOSE
	Close.MouseButton1Click:Connect(function()
		ScreenGui:Destroy()
	end)

	-- MINIMIZE
	local minimized = false

	Minimize.MouseButton1Click:Connect(function()

		minimized = not minimized

		ScrollingFrame.Visible = not minimized

		local size = minimized and UDim2.new(0.4,0,0,40) or UDim2.new(0.4,0,0.55,0)

		TweenService:Create(
			MainFrame,
			TweenInfo.new(0.25,Enum.EasingStyle.Quad),
			{Size = size}
		):Play()

	end)

	-- DRAG SYSTEM
	local dragging = false
	local dragStart
	local startPos

	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = MainFrame.Position
		end
	end)

	TopBar.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)

	UIS.InputChanged:Connect(function(input)

		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then

			local delta = input.Position - dragStart

			MainFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)

		end

	end)

	-- TAB SYSTEM
	function Window:CreateTab(name)

		local Tab = {}

		local TabFrame = Instance.new("Frame")
		TabFrame.Parent = Window.Container
		TabFrame.Size = UDim2.new(1,-10,0,0)
		TabFrame.BackgroundTransparency = 1

		local Layout = Instance.new("UIListLayout")
		Layout.Parent = TabFrame
		Layout.Padding = UDim.new(0,6)

		Tab.Container = TabFrame

		function Tab:CreateSection(text)

			local Section = Instance.new("TextLabel")
			Section.Parent = Tab.Container
			Section.Size = UDim2.new(1,0,0,30)
			Section.BackgroundTransparency = 1
			Section.Text = text
			Section.TextScaled = true
			Section.TextColor3 = Color3.fromRGB(0,170,255)

		end

		function Tab:CreateDivider()

			local Divider = Instance.new("Frame")
			Divider.Parent = Tab.Container
			Divider.Size = UDim2.new(1,0,0,2)
			Divider.BackgroundColor3 = Color3.fromRGB(70,70,70)

		end

		function Tab:CreateButton(settings)

			local Button = Instance.new("TextButton")
			Button.Parent = Tab.Container
			Button.Size = UDim2.new(1,-10,0,40)
			Button.Text = settings.Name
			Button.BackgroundColor3 = Color3.fromRGB(50,50,50)
			Button.TextColor3 = Color3.new(1,1,1)

			Instance.new("UICorner",Button)

			Button.MouseButton1Click:Connect(function()

				if settings.Callback then
					settings.Callback()
				end

			end)

		end

		function Tab:CreateToggle(settings)

			local Toggle = Instance.new("TextButton")
			Toggle.Parent = Tab.Container
			Toggle.Size = UDim2.new(1,-10,0,40)
			Toggle.Text = settings.Name.." : OFF"

			local state = false

			Toggle.MouseButton1Click:Connect(function()

				state = not state

				Toggle.Text = settings.Name.." : "..(state and "ON" or "OFF")

				if settings.Callback then
					settings.Callback(state)
				end

			end)

		end

		function Tab:CreateTextbox(settings)

			local Box = Instance.new("TextBox")
			Box.Parent = Tab.Container
			Box.Size = UDim2.new(1,-10,0,40)
			Box.PlaceholderText = settings.Name

			Box.FocusLost:Connect(function()

				if settings.Callback then
					settings.Callback(Box.Text)
				end

			end)

		end

		function Tab:CreateSlider(settings)

			local value = settings.Min

			local Slider = Instance.new("TextButton")
			Slider.Parent = Tab.Container
			Slider.Size = UDim2.new(1,-10,0,40)
			Slider.Text = settings.Name.." : "..value

			Slider.MouseButton1Click:Connect(function()

				value += 1

				if value > settings.Max then
					value = settings.Min
				end

				Slider.Text = settings.Name.." : "..value

				if settings.Callback then
					settings.Callback(value)
				end

			end)

		end

		return Tab

	end

	return Window

end

function Trinity:Notify(text)

	game.StarterGui:SetCore("SendNotification",{
		Title = "Trinity",
		Text = text,
		Duration = 5
	})

end

return Trinity
