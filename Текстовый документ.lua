local P = game:GetService("Players")
local LP = P.LocalPlayer
local R = game:GetService("RunService")
local U = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")

local S = { farm = false }

local par = (gethui and gethui()) or LP:WaitForChild("PlayerGui")
local old = par:FindFirstChild("JJ_FarmUI") if old then old:Destroy() end

local g = Instance.new("ScreenGui", par)
g.Name = "JJ_FarmUI"
g.ResetOnSpawn = false
g.DisplayOrder = 999

local f = Instance.new("Frame", g)
f.Size = UDim2.fromOffset(240, 140)
f.Position = UDim2.new(0.5, -120, 0.5, -70)
f.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
f.BorderSizePixel = 0
Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)

local stroke = Instance.new("UIStroke", f)
stroke.Color = Color3.fromRGB(0, 200, 255)
stroke.Thickness = 1.5
stroke.Transparency = 0.5

local dragBar = Instance.new("Frame", f)
dragBar.Size = UDim2.new(1, 0, 0, 30)
dragBar.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
dragBar.BorderSizePixel = 0
dragBar.Active = true
Instance.new("UICorner", dragBar).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel", dragBar)
title.Size = UDim2.new(1, -40, 1, 0)
title.Position = UDim2.fromOffset(15, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextColor3 = Color3.fromRGB(0, 200, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "AUTO FARM (E-KEY)"

local closeBtn = Instance.new("TextButton", dragBar)
closeBtn.Size = UDim2.fromOffset(20, 20)
closeBtn.Position = UDim2.new(1, -25, 0, 5)
closeBtn.BackgroundTransparency = 1
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
closeBtn.Text = "X"
closeBtn.MouseButton1Click:Connect(function() f.Visible = false end)

local btn = Instance.new("TextButton", f)
btn.Size = UDim2.new(1, -30, 0, 34)
btn.Position = UDim2.fromOffset(15, 45)
btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
btn.BorderSizePixel = 0
btn.Font = Enum.Font.GothamSemibold
btn.TextSize = 13
btn.TextColor3 = Color3.new(1, 1, 1)
btn.Text = "ВЫКЛЮЧЕН"
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

local status = Instance.new("TextLabel", f)
status.Size = UDim2.new(1, -30, 0, 30)
status.Position = UDim2.fromOffset(15, 85)
status.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
status.BorderSizePixel = 0
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextColor3 = Color3.fromRGB(180, 180, 190)
status.Text = "Поиск..."
status.TextXAlignment = Enum.TextXAlignment.Center
Instance.new("UICorner", status).CornerRadius = UDim.new(0, 6)
status.ClipsDescendants = true

-- Драг
local dragging, dragInput, dragStart, startPos
dragBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = f.Position
        input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
    end
end)
dragBar.InputChanged:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end end)
U.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        f.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

btn.MouseButton1Click:Connect(function()
    S.farm = not S.farm
    if S.farm then
        btn.Text = "ВКЛЮЧЕН"
        btn.BackgroundColor3 = Color3.fromRGB(0, 150, 220)
        stroke.Color = Color3.fromRGB(0, 255, 150)
    else
        btn.Text = "ВЫКЛЮЧЕН"
        btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
        stroke.Color = Color3.fromRGB(0, 200, 255)
    end
end)

local targets = {"locacaca", "arrow", "camera", "fruit", "lucky", "green", "stand"}
local cooldown = 0
local isPressing = false

-- Имитация нажатия E
local function pressE()
    if not isPressing then
        isPressing = true
        VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game)
        task.delay(2.5, function()
            VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game)
            isPressing = false
        end)
    end
end

R.RenderStepped:Connect(function(dt)
    if not S.farm then return end
    cooldown = cooldown + dt
    
    if cooldown >= 1.0 then -- Раз в секунду ищем и телепортируемся
        cooldown = 0
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local nearest = nil
        local minDist = math.huge
        local folder = workspace:FindFirstChild("SpawnedItems")
        local searchArea = folder or workspace

        for _, obj in ipairs(searchArea:GetDescendants()) do
            if obj:IsA("Model") or obj:IsA("BasePart") then
                local name = obj.Name:lower()
                for _, t in ipairs(targets) do
                    if name:find(t) then
                        local pos = nil
                        if obj:IsA("Model") then
                            if obj.PrimaryPart then pos = obj.PrimaryPart.Position
                            else
                                local part = obj:FindFirstChildWhichIsA("BasePart")
                                if part then pos = part.Position end
                            end
                        else
                            pos = obj.Position
                        end

                        if pos then
                            local dist = (pos - hrp.Position).Magnitude
                            if dist < minDist then
                                minDist = dist
                                nearest = pos
                            end
                        end
                        break
                    end
                end
            end
        end

        if nearest then
            status.Text = "ТП к: " .. math.floor(minDist) .. "m"
            local targetCFrame = CFrame.new(nearest + Vector3.new(0, 2, 0))
            if char.PrimaryPart then char:PivotTo(targetCFrame) else hrp.CFrame = targetCFrame end
            
            -- Нажимаем E после телепорта
            task.spawn(function()
                task.wait(0.2)
                pressE()
            end)
        else
            status.Text = "Предметы не найдены."
        end
    end
end)