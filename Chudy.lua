local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local hrp = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")

-- Konfiguracja GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player:WaitForChild("PlayerGui")
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,260,0,170)
frame.Position = UDim2.new(0.5,-130,0.5,-85)
frame.BackgroundColor3 = Color3.fromRGB(18,18,18)
frame.Active = true
frame.Selectable = true
frame.Parent = screenGui

-- Drag&Drop okna
local dragging, dragInput, dragStart, startPos
frame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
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
frame.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,32)
title.BackgroundTransparency = 1
title.Text = "chudy v2"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 23
title.Parent = frame

local setBrianBtn = Instance.new("TextButton")
setBrianBtn.Size = UDim2.new(0.9,0,0,28)
setBrianBtn.Position = UDim2.new(0.05,0,0,38)
setBrianBtn.Text = "Set Brianrota Base"
setBrianBtn.Parent = frame

local setMojaBtn = Instance.new("TextButton")
setMojaBtn.Size = UDim2.new(0.9,0,0,28)
setMojaBtn.Position = UDim2.new(0.05,0,0,73)
setMojaBtn.Text = "Set Moja Baza"
setMojaBtn.Parent = frame

local autoPowrotBtn = Instance.new("TextButton")
autoPowrotBtn.Size = UDim2.new(0.9,0,0,28)
autoPowrotBtn.Position = UDim2.new(0.05,0,0,108)
autoPowrotBtn.Text = "Auto powrót"
autoPowrotBtn.Parent = frame

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1,0,0,24)
statusLbl.Position = UDim2.new(0,0,0,142)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = ""
statusLbl.TextColor3 = Color3.fromRGB(150,255,150)
statusLbl.Font = Enum.Font.GothamBold
statusLbl.TextSize = 17
statusLbl.Parent = frame

-- Zmienne bazowe
local brianCFrame = nil
local mojaCFrame = nil

setBrianBtn.MouseButton1Click:Connect(function()
	if hrp then
		brianCFrame = hrp.CFrame
		statusLbl.Text = "Brianrota baza ustawiona!"
		wait(1)
		statusLbl.Text = ""
	end
end)

setMojaBtn.MouseButton1Click:Connect(function()
	if hrp then
		mojaCFrame = hrp.CFrame
		statusLbl.Text = "Twoja baza ustawiona!"
		wait(1)
		statusLbl.Text = ""
	end
end)

-- Funkcja zaawansowanego tweena
local function chudyTweenToBaseAdvanced(targetCFrame)
	if not hrp or not humanoid or not targetCFrame then return end
	local startPos = hrp.Position
	local endPos = targetCFrame.Position
	local distance = (startPos - endPos).Magnitude
	local baseDuration = math.clamp(distance / math.random(13,18), 1.6, 6)
	local duration = baseDuration + math.random(-10,10)/10
	local randomOffset = Vector3.new(
		math.random(-4,4)/10,
		math.random(3,9)/10,
		math.random(-4,4)/10
	)
	local finalTarget = endPos + randomOffset
	local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
	local tween = TweenService:Create(hrp, tweenInfo, {Position = finalTarget})
	humanoid.AutoRotate = false
	humanoid:Move(Vector3.new(0,0,0), false)
	local startTime = tick()
	local lastPause = tick()
	local isPaused = false
	local finished = false
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local elapsed = tick() - startTime
		local progress = math.clamp(elapsed / duration, 0, 1)
		local microOffset = Vector3.new(
			math.sin(tick() * math.random(4,8)) * math.random(3,6)/100,
			math.sin(tick() * math.random(5,12)) * math.random(2,6)/100,
			math.sin(tick() * math.random(3,10)) * math.random(3,7)/100
		)
		hrp.Position = hrp.Position + microOffset
		if not isPaused and tick() - lastPause > math.random(1,2) and math.random() < 0.2 then
			isPaused = true
			local pauseDuration = math.random(6,18)/30
			wait(pauseDuration)
			lastPause = tick()
			isPaused = false
		end
		if math.random() < 0.03 then
			hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(math.random(-10,10)), 0)
		end
		if progress >= 1 and not finished then
			finished = true
			conn:Disconnect()
		end
	end)
	tween:Play()
	tween.Completed:Wait()
	humanoid.AutoRotate = true
end

-- Po ukradzeniu brianrota jedź do mojej bazy
autoPowrotBtn.MouseButton1Click:Connect(function()
	if not brianCFrame or not mojaCFrame then
		statusLbl.Text = "Ustaw obie bazy!"
		wait(1)
		statusLbl.Text = ""
		return
	end
	statusLbl.Text = "Jadę do brianrota..."
	chudyTweenToBaseAdvanced(brianCFrame)
	statusLbl.Text = "Kradnę brianrota... Wyjeżdżam!"
	wait(1.2) -- symulacja kradzieży
	statusLbl.Text = "Jadę do mojej bazy!"
	chudyTweenToBaseAdvanced(mojaCFrame)
	statusLbl.Text = "Dotarłeś do swojej bazy!"
	wait(1.5)
	statusLbl.Text = ""
end)
