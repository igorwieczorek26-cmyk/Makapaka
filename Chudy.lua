local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local hrp = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")

-- Konfiguracja GUI (przykładowa, uproszczona)
local screenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,240,0,120)
frame.Position = UDim2.new(0.5,-120,0.5,-60)
frame.BackgroundColor3 = Color3.fromRGB(15,15,15)
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,30)
title.BackgroundTransparency = 1
title.Text = "chudy"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.Parent = frame

local setBaseBtn = Instance.new("TextButton")
setBaseBtn.Size = UDim2.new(0.9,0,0,30)
setBaseBtn.Position = UDim2.new(0.05,0,0,40)
setBaseBtn.Text = "Set Base"
setBaseBtn.Parent = frame

local tweenBtn = Instance.new("TextButton")
tweenBtn.Size = UDim2.new(0.9,0,0,30)
tweenBtn.Position = UDim2.new(0.05,0,0,80)
tweenBtn.Text = "Tween Speed To Base"
tweenBtn.Parent = frame

-- Zmienna bazowa
local baseCFrame = nil

setBaseBtn.MouseButton1Click:Connect(function()
	if hrp then
		baseCFrame = hrp.CFrame
		setBaseBtn.Text = "Base Set!"
		wait(1)
		setBaseBtn.Text = "Set Base"
	end
end)

-- Funkcja zaawansowanego bezpiecznego tweena
local function chudyTweenToBaseAdvanced(targetCFrame)
	if not hrp or not humanoid or not targetCFrame then return end

	local startPos = hrp.Position
	local endPos = targetCFrame.Position

	local distance = (startPos - endPos).Magnitude
	local baseDuration = math.clamp(distance / math.random(13,18), 1.6, 6) -- losowa bazowa prędkość
	local duration = baseDuration + math.random(-10,10)/10 -- losowa korekta czasu

	-- Losowy offset końcowy (imitacja niedokładności)
	local randomOffset = Vector3.new(
		math.random(-4,4)/10,
		math.random(3,9)/10,
		math.random(-4,4)/10
	)
	local finalTarget = endPos + randomOffset

	local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
	local tween = TweenService:Create(hrp, tweenInfo, {Position = finalTarget})

	-- Zablokuj ruch
	humanoid.AutoRotate = false
	humanoid:Move(Vector3.new(0,0,0), false)

	-- Zaawansowana randomizacja ruchu
	local startTime = tick()
	local lastPause = tick()
	local isPaused = false

	local conn
	conn = RunService.RenderStepped:Connect(function()
		local elapsed = tick() - startTime
		local progress = math.clamp(elapsed / duration, 0, 1)
		
		-- Mikrooscylacje pozycji (sinusy + losowość)
		local microOffset = Vector3.new(
			math.sin(tick() * math.random(4,8)) * math.random(3,6)/100,
			math.sin(tick() * math.random(5,12)) * math.random(2,6)/100,
			math.sin(tick() * math.random(3,10)) * math.random(3,7)/100
		)
		hrp.Position = hrp.Position + microOffset
		
		-- Losowa krótka pauza co ok. 1-2 sekundy (imitacja rozglądania się)
		if not isPaused and tick() - lastPause > math.random(1,2) and math.random() < 0.2 then
			isPaused = true
			local pauseDuration = math.random(6,18)/30
			wait(pauseDuration)
			lastPause = tick()
			isPaused = false
		end

		-- Losowa zmiana orientacji (imitacja wahnięcia ciała)
		if math.random() < 0.03 then
			hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(math.random(-10,10)), 0)
		end

		if progress >= 1 then
			conn:Disconnect()
		end
	end)

	tween:Play()
	tween.Completed:Wait()
	humanoid.AutoRotate = true
end

-- Obsługa przycisku
tweenBtn.MouseButton1Click:Connect(function()
	if not baseCFrame then
		tweenBtn.Text = "Set Base First!"
		wait(1)
		tweenBtn.Text = "Tween Speed To Base"
		return
	end
	tweenBtn.Text = "Tweening..."
	chudyTweenToBaseAdvanced(baseCFrame)
	tweenBtn.Text = "Tween Speed To Base"
end)
