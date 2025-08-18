-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local PathfindingService = game:GetService("PathfindingService")
local player = Players.LocalPlayer

local MY_BASE_NAME = "zimek100912Base" -- Nazwa Twojej bazy w Workspace!

local function getChar()
	return player.Character or player.CharacterAdded:Wait()
end

local function getHRP()
	local char = getChar()
	return char:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
	local char = getChar()
	return char:FindFirstChildOfClass("Humanoid")
end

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

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,280,0,180)
frame.Position = UDim2.new(0.5,-140,0.5,-90)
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
title.Text = "Chudy Safe Path"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.Parent = frame

local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1,0,0,25)
infoLabel.Position = UDim2.new(0,0,0,40)
infoLabel.BackgroundTransparency = 1
infoLabel.TextColor3 = Color3.fromRGB(180,200,255)
infoLabel.Font = Enum.Font.Gotham
infoLabel.TextSize = 16
infoLabel.Text = "Wybierz bazę startową i docelową!"
infoLabel.Parent = frame

local function createButton(text, yPos)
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

local setStartBtn = createButton("Wybierz bazę startową", 70)
local goToMyBaseBtn = createButton("Leć do mojej bazy", 120)

circleBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
end)

-- Global CFrames
local startBase = nil -- CFrame startowej bazy

-- Wybierz bazę innego gracza jako startową (najbliższy gracz, inny niż Ty)
setStartBtn.MouseButton1Click:Connect(function()
	local hrp = getHRP()
	if hrp then
		local closestBase = nil
		local minDist = math.huge
		for _,plr in pairs(Players:GetPlayers()) do
			if plr ~= player then
				local baseObj = Workspace:FindFirstChild(plr.Name.."Base")
				if baseObj and baseObj:IsA("BasePart") then
					local dist = (hrp.Position - baseObj.Position).Magnitude
					if dist < minDist then
						minDist = dist
						closestBase = baseObj
					end
				end
			end
		end
		if closestBase then
			startBase = closestBase
			setStartBtn.Text = "Start: "..closestBase.Name
			infoLabel.Text = "Wybrano bazę: "..closestBase.Name
		else
			setStartBtn.Text = "Brak innych baz!"
			infoLabel.Text = "Nie znaleziono baz innych graczy!"
		end
		task.wait(1)
		setStartBtn.Text = "Wybierz bazę startową"
	else
		setStartBtn.Text = "Brak HRP!"
		infoLabel.Text = "Nie znaleziono postaci!"
		task.wait(1)
		setStartBtn.Text = "Wybierz bazę startową"
	end
end)

-- Pathfinding logic
local pathConnection = nil
local moving = false

local function stopPath()
	if pathConnection then
		pathConnection:Disconnect()
		pathConnection = nil
	end
	moving = false
end

local function moveToMyBase()
	local hrp = getHRP()
	local humanoid = getHumanoid()
	if not hrp or not humanoid or humanoid.Health <= 0 then
		infoLabel.Text = "Brak postaci lub martwy!"
		return
	end
	if not startBase then
		infoLabel.Text = "Najpierw wybierz bazę startową!"
		return
	end
	local myBaseObj = Workspace:FindFirstChild(MY_BASE_NAME)
	if not myBaseObj or not myBaseObj:IsA("BasePart") then
		infoLabel.Text = "Nie znaleziono Twojej bazy!"
		return
	end

	infoLabel.Text = "Wyznaczam ścieżkę..."
	local path = PathfindingService:CreatePath({
		AgentRadius = 2,
		AgentHeight = 5,
		AgentCanJump = true,
		AgentJumpHeight = 10,
		AgentMaxSlope = 45,
	})
	path:ComputeAsync(startBase.Position, myBaseObj.Position)

	if path.Status ~= Enum.PathStatus.Complete then
		infoLabel.Text = "Nie można wyznaczyć ścieżki!"
		return
	end

	infoLabel.Text = "Poruszam się do Twojej bazy..."
	moving = true

	-- Poruszaj się po punktach ścieżki
	local waypoints = path:GetWaypoints()
	local current = 1

	stopPath()
	pathConnection = RunService.Heartbeat:Connect(function()
		if not moving then return end
		if humanoid.Health <= 0 then
			stopPath()
			infoLabel.Text = "Zginąłeś!"
			return
		end
		if current > #waypoints then
			stopPath()
			infoLabel.Text = "Dotarłeś do bazy!"
			return
		end
		local wp = waypoints[current]
		local goal = wp.Position + Vector3.new(0,3,0)
		hrp.CFrame = CFrame.new(goal)
		if (hrp.Position - goal).Magnitude < 2 then
			current = current + 1
		end
	end)
end

goToMyBaseBtn.MouseButton1Click:Connect(function()
	if moving then
		infoLabel.Text = "Już trwa ruch!"
		return
	end
	moveToMyBase()
end)

player.CharacterAdded:Connect(function()
	infoLabel.Text = "Postać zrespawnowana!"
	stopPath()
end)

screenGui.Parent = player:WaitForChild("PlayerGui")
infoLabel.Text = "Wybierz bazę startową i docelową!"
