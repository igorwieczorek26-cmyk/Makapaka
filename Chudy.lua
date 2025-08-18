-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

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
title.Text = "Chudy Safe Tween"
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
infoLabel.Text = "Ustaw bazę, potem Tween!"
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

local setBaseBtn = createButton("Set Base", 70)
local speedTweenBtn = createButton("Speed Tween To Base", 120)

circleBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
end)

-- Base CFrame
local baseCFrame = nil

setBaseBtn.MouseButton1Click:Connect(function()
	local hrp = getHRP()
	if hrp then
		-- Find ground below player
		local ray = Ray.new(hrp.Position + Vector3.new(0,5,0), Vector3.new(0,-100,0))
		local hit, pos = Workspace:FindPartOnRay(ray, getChar())
		if hit then
			baseCFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) -- 3 stud powyżej podłoża
			setBaseBtn.Text = "Base Set!"
			infoLabel.Text = "Baza ustawiona na podłożu: "..hit.Name
			task.wait(1)
		else
			setBaseBtn.Text = "Brak podłoża!"
			infoLabel.Text = "Nie wykryto podłoża pod tobą!"
			task.wait(1)
		end
		setBaseBtn.Text = "Set Base"
	else
		setBaseBtn.Text = "Brak HRP!"
		infoLabel.Text = "Nie znaleziono postaci!"
		task.wait(1)
		setBaseBtn.Text = "Set Base"
	end
end)

-- Funkcja sprawdzania solidności podłoża (przed tweenem)
local function isSolidGround(cf)
	local ray = Ray.new(cf.p, Vector3.new(0,-10,0))
	local hit, pos = Workspace:FindPartOnRay(ray, getChar())
	if hit and hit.CanCollide and hit.Transparency < 0.9 then
		return pos, hit
	end
	return nil, nil
end

-- Tween logic
local activeTween = nil
local tweening = false

local function safeTweenToBase(targetCFrame)
	local hrp = getHRP()
	local humanoid = getHumanoid()

	if not hrp or not humanoid or humanoid.Health <= 0 then
		infoLabel.Text = "Brak postaci lub martwy!"
		return
	end

	local pos, ground = isSolidGround(targetCFrame)
	if not pos then
		infoLabel.Text = "Brak solidnego podłoża pod bazą!"
		return
	end

	local goalCF = CFrame.new(pos + Vector3.new(0, 3, 0))
	local distance = (hrp.Position - goalCF.p).Magnitude
	if distance < 2 then
		infoLabel.Text = "Już jesteś w bazie!"
		return
	end

	local tweenTime = math.clamp(distance/25, 1, 8)
	local tweenInfo = TweenInfo.new(tweenTime, Enum.EasingStyle.Linear)
	local tween = TweenService:Create(hrp, tweenInfo, {CFrame = goalCF})

	activeTween = tween
	tweening = true
	infoLabel.Text = "Tweening... ("..ground.Name..")"

	-- Zatrzymaj tween jeśli gracz zginie
	local diedConn
	diedConn = humanoid.Died:Connect(function()
		if activeTween then activeTween:Cancel() end
		infoLabel.Text = "Zginąłeś! Tween przerwany."
		tweening = false
		if diedConn then diedConn:Disconnect() end
	end)

	tween.Completed:Connect(function()
		infoLabel.Text = "Dotarto do bazy!"
		tweening = false
		if diedConn then diedConn:Disconnect() end
	end)

	tween:Play()
end

-- Button logic
speedTweenBtn.MouseButton1Click:Connect(function()
	if tweening then
		infoLabel.Text = "Już trwa Tween!"
		return
	end
	if not baseCFrame then
		infoLabel.Text = "Ustaw najpierw bazę!"
		return
	end
	safeTweenToBase(baseCFrame)
end)

-- Restart obsługi po respawnie postaci
player.CharacterAdded:Connect(function()
	infoLabel.Text = "Postać zrespawnowana!"
	activeTween = nil
	tweening = false
end)

-- Dodatkowe zabezpieczenie przed zniknięciem GUI
screenGui.Parent = player:WaitForChild("PlayerGui")

infoLabel.Text = "Ustaw bazę, potem Tween!"
