-- TELEKINESIS SCRIPT v5.0 (GUI toggle + Neon Outline)
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local char = player.Character or player.CharacterAdded:Wait()

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TelekinesisGUI"
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 350, 0, 220)
frame.Position = UDim2.new(0.3, 0, 0.25, 0)
frame.BackgroundColor3 = Color3.new(0, 0, 0)
frame.BorderSizePixel = 2
frame.Parent = screenGui
frame.Active = true
frame.Draggable = true

local title = Instance.new("TextLabel")
title.Text = "Telekinesis v5.0"
title.Size = UDim2.new(1, 0, 0, 30)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.SourceSansBold
title.TextScaled = true
title.Parent = frame

local speedLabel = Instance.new("TextLabel")
speedLabel.Text = "Speed: 50"
speedLabel.Size = UDim2.new(0, 120, 0, 25)
speedLabel.Position = UDim2.new(0, 10, 0, 40)
speedLabel.BackgroundTransparency = 1
speedLabel.TextColor3 = Color3.new(1,1,1)
speedLabel.Font = Enum.Font.SourceSans
speedLabel.TextScaled = true
speedLabel.Parent = frame

local speedSlider = Instance.new("TextButton")
speedSlider.Size = UDim2.new(0, 200, 0, 25)
speedSlider.Position = UDim2.new(0, 130, 0, 40)
speedSlider.Text = "Adjust Speed"
speedSlider.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
speedSlider.TextColor3 = Color3.new(1,1,1)
speedSlider.Font = Enum.Font.SourceSans
speedSlider.Parent = frame

local scaleUp = Instance.new("TextButton")
scaleUp.Text = "+"
scaleUp.Size = UDim2.new(0, 30, 0, 30)
scaleUp.Position = UDim2.new(1, -70, 0, 0)
scaleUp.TextColor3 = Color3.new(1,1,1)
scaleUp.BackgroundColor3 = Color3.new(0.2,0.2,0.2)
scaleUp.Font = Enum.Font.SourceSansBold
scaleUp.Parent = frame

local scaleDown = Instance.new("TextButton")
scaleDown.Text = "-"
scaleDown.Size = UDim2.new(0, 30, 0, 30)
scaleDown.Position = UDim2.new(1, -105, 0, 0)
scaleDown.TextColor3 = Color3.new(1,1,1)
scaleDown.BackgroundColor3 = Color3.new(0.2,0.2,0.2)
scaleDown.Font = Enum.Font.SourceSansBold
scaleDown.Parent = frame

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 30, 0, 30)
closeButton.Position = UDim2.new(1, -35, 0, 0)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.new(1,1,1)
closeButton.BackgroundColor3 = Color3.new(0.2,0.2,0.2)
closeButton.Font = Enum.Font.SourceSansBold
closeButton.Parent = frame
closeButton.MouseButton1Click:Connect(function()
	screenGui:Destroy()
end)

local target = nil
local pulling = false
local throwSpeed = 50
local bodyPos
local bodyGyro
local outlineBox

local UIS = game:GetService("UserInputService")
speedSlider.MouseButton1Down:Connect(function()
	local dragging = true
	local connection
	connection = UIS.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
			local x = math.clamp(input.Position.X - speedSlider.AbsolutePosition.X, 0, speedSlider.AbsoluteSize.X)
			throwSpeed = math.floor((x / speedSlider.AbsoluteSize.X) * 200)
			speedLabel.Text = "Speed: "..throwSpeed
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
			connection:Disconnect()
		end
	end)
end)

scaleUp.MouseButton1Click:Connect(function()
	frame.Size = frame.Size + UDim2.new(0, 20, 0, 20)
end)
scaleDown.MouseButton1Click:Connect(function()
	frame.Size = frame.Size - UDim2.new(0, 20, 0, 20)
end)

UIS.InputBegan:Connect(function(input, gameProcessed)
	if input.KeyCode == Enum.KeyCode.RightAlt and not gameProcessed then
		frame.Visible = not frame.Visible
	end
end)

local function attachTelekinesis(obj)
	if obj:IsA("BasePart") or (obj.Parent:FindFirstChildOfClass("Humanoid")) then
		bodyPos = Instance.new("BodyPosition", obj)
		bodyPos.MaxForce = Vector3.new(1e5,1e5,1e5)
		bodyPos.D = 5
		bodyGyro = Instance.new("BodyGyro", obj)
		bodyGyro.MaxTorque = Vector3.new(1e5,1e5,1e5)
		outlineBox = Instance.new("SelectionBox")
		outlineBox.Adornee = obj
		outlineBox.LineThickness = 0.05
		outlineBox.Color3 = Color3.fromRGB(148,0,211)
		outlineBox.SurfaceTransparency = 0.5
		outlineBox.Parent = obj
		return true
	end
	return false
end

local function detachTelekinesis()
	if target then
		if bodyPos then bodyPos:Destroy() end
		if bodyGyro then bodyGyro:Destroy() end
		if outlineBox then outlineBox:Destroy() end
		target = nil
		pulling = false
	end
end

mouse.Button1Down:Connect(function()
	local mTarget = mouse.Target
	if mTarget then
		if attachTelekinesis(mTarget) then
			target = mTarget
			pulling = true
		end
	end
end)

mouse.Button1Up:Connect(function()
	if target and bodyPos then
		local dir = (mouse.Hit.Position - target.Position).Unit
		target.Velocity = dir * throwSpeed
		detachTelekinesis()
	end
end)

game:GetService("RunService").RenderStepped:Connect(function()
	if pulling and target and bodyPos then
		local holdPos = char:FindFirstChild("Head") and char.Head.Position + char.Head.CFrame.LookVector * 10 or char.PrimaryPart.Position + char.PrimaryPart.CFrame.LookVector * 10
		bodyPos.Position = holdPos
		bodyGyro.CFrame = CFrame.new(target.Position, holdPos)
	end
end)
