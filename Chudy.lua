-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

-- GUI setup
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player:WaitForChild("PlayerGui")

local circleBtn = Instance.new("ImageButton")
circleBtn.Size = UDim2.new(0,80,0,80)
circleBtn.Position = UDim2.new(0,20,0.5,-40)
circleBtn.BackgroundTransparency = 1
circleBtn.Image = "rbxassetid://95609095181189"
circleBtn.Parent = screenGui

local circleStroke = Instance.new("UIStroke")
circleStroke.Thickness = 3
circleStroke.Parent = circleBtn

-- Rainbow stroke
local hue = 0
RunService.RenderStepped:Connect(function()
	hue = (hue + 0.005) % 1
	circleStroke.Color = Color3.fromHSV(hue, 1, 1)
end)

-- Frame
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,260,0,140)
frame.Position = UDim2.new(0.5,-130,0.5,-70)
frame.BackgroundColor3 = Color3.fromRGB(10,10,10)
frame.BackgroundTransparency = 0.2
frame.Visible = false
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

local frameStroke = Instance.new("UIStroke")
frameStroke.Thickness = 3
frameStroke.Parent = frame

RunService.RenderStepped:Connect(function()
	frameStroke.Color = Color3.fromHSV(hue, 1, 1)
end)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,40)
title.BackgroundTransparency = 1
title.Text = "chudy"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.Parent = frame

-- Buttons generator
local function createButton(text,yPos)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.8,0,0,40)
	btn.Position = UDim2.new(0.1,0,0,yPos)
	btn.BackgroundColor3 = Color3.fromRGB(30,30,30)
	btn.TextColor3 = Color3.fromRGB(255,255,255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 18
	btn.Text = text
	btn.Parent = frame
	return btn
end

local setBaseBtn = createButton("Set Base",50)
local speedTweenBtn = createButton("Speed Tween To Base",95)

-- Show/Hide GUI
circleBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
end)

-- Główna logika
local basePosition = nil

-- Ustawienie bazy
setBaseBtn.MouseButton1Click:Connect(function()
	local character = player.Character or player.CharacterAdded:Wait()
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if hrp then
		basePosition = hrp.Position
		setBaseBtn.Text = "Base Set!"
		task.wait(1)
		setBaseBtn.Text = "Set Base"
	end
end)

-- Lepsza funkcja sprawdzania kolizji
local function isSafePosition(pos)
	local rayOrigin = pos
	local rayDirection = Vector3.new(0, -10, 0) -- sprawdź 10 jednostek w dół
	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = {player.Character}
	raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
	local result = Workspace:Raycast(rayOrigin, rayDirection, raycastParams)
	if result then
		if result.Instance and result.Instance.CanCollide then
			return true
		end
	end
	return false
end

-- Funkcja płynnego przesuwania
local function safeTweenToBase()
	local character = player.Character or player.CharacterAdded:Wait()
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChild("Humanoid")
	if not hrp or not basePosition or not humanoid then
		speedTweenBtn.Text = "Brak postaci!"
		task.wait(1)
		speedTweenBtn.Text = "Speed Tween To Base"
		return
	end

	local targetPos = basePosition + Vector3.new(0,3,0) -- przesuwamy nad podłogę

	if not isSafePosition(targetPos) then
		speedTweenBtn.Text = "Miejsce zablokowane!"
		task.wait(1)
		speedTweenBtn.Text = "Speed Tween To Base"
		return
	end

	-- Wyłącz kolizje
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end

	-- Tween
	local distance = (targetPos - hrp.Position).Magnitude
	local tweenInfo = TweenInfo.new(
		math.max(distance / 60, 0.5), -- minimalny czas trwania
		Enum.EasingStyle.Linear
	)
	local goal = { Position = targetPos }
	local tween = TweenService:Create(hrp, tweenInfo, goal)

	-- Zablokuj sterowanie na czas tweena
	local originalWalkSpeed = humanoid.WalkSpeed
	local originalJumpPower = humanoid.JumpPower
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0

	speedTweenBtn.Text = "Przeliczam ścieżkę..."
	tween:Play()

	local completed = false
	tween.Completed:Connect(function()
		completed = true
	end)

	-- Czekaj aż tween zakończy się lub minie czas trwania
	local t = 0
	while not completed and t < tweenInfo.Time do
		task.wait(0.1)
		t = t + 0.1
	end

	-- Przywróć kolizje i sterowanie
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = true
		end
	end
	humanoid.WalkSpeed = originalWalkSpeed
	humanoid.JumpPower = originalJumpPower

	speedTweenBtn.Text = "Speed Tween To Base"
end

-- Przycisk tweenowania
speedTweenBtn.MouseButton1Click:Connect(function()
	if not basePosition then
		speedTweenBtn.Text = "Ustaw najpierw bazę!"
		task.wait(1)
		speedTweenBtn.Text = "Speed Tween To Base"
		return
	end
	safeTweenToBase()
end)
