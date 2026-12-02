
--[[
    FLY GUI - TESTE NO ROBLOX STUDIO
    Controles:
    F = Ativar / Desativar
    WASD = Movimentar
    SPACE = Subir
    CTRL = Descer
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local flying = false
local speed = 60

local attachment
local velocity
local humanoid
local root
local heartbeatConnection

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "FlyGUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(230, 155)
frame.Position = UDim2.new(0.5, -115, 0.5, -77)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundTransparency = 1
title.Text = "FLY CONTROL"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.Parent = frame

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0.85, 0, 0, 38)
toggle.Position = UDim2.new(0.075, 0, 0, 43)
toggle.BackgroundColor3 = Color3.fromRGB(180, 55, 55)
toggle.Text = "FLIGHT: OFF"
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.TextSize = 14
toggle.Font = Enum.Font.GothamBold
toggle.Parent = frame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = toggle

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0.5, 0, 0, 30)
speedLabel.Position = UDim2.new(0.05, 0, 0, 95)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Velocidade:"
speedLabel.TextColor3 = Color3.new(1, 1, 1)
speedLabel.TextSize = 13
speedLabel.Font = Enum.Font.Gotham
speedLabel.Parent = frame

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0.32, 0, 0, 28)
speedBox.Position = UDim2.new(0.62, 0, 0, 96)
speedBox.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
speedBox.Text = tostring(speed)
speedBox.TextColor3 = Color3.new(1, 1, 1)
speedBox.TextSize = 14
speedBox.Font = Enum.Font.Gotham
speedBox.ClearTextOnFocus = false
speedBox.Parent = frame

local function setupCharacter()
    local character = player.Character or player.CharacterAdded:Wait()

    humanoid = character:WaitForChild("Humanoid")
    root = character:WaitForChild("HumanoidRootPart")
end

local function stopFlight()
    flying = false

    if heartbeatConnection then
        heartbeatConnection:Disconnect()
        heartbeatConnection = nil
    end

    if velocity then
        velocity:Destroy()
        velocity = nil
    end

    if attachment then
        attachment:Destroy()
        attachment = nil
    end

    if humanoid then
        humanoid.PlatformStand = false
        humanoid.AutoRotate = true
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end

    toggle.Text = "FLIGHT: OFF"
    toggle.BackgroundColor3 = Color3.fromRGB(180, 55, 55)
end

local function startFlight()
    setupCharacter()

    if not root or not humanoid or humanoid.Health <= 0 then
        return
    end

    flying = true

    attachment = Instance.new("Attachment")
    attachment.Name = "FlyAttachment"
    attachment.Parent = root

    velocity = Instance.new("LinearVelocity")
    velocity.Name = "FlyVelocity"
    velocity.Attachment0 = attachment
    velocity.RelativeTo = Enum.ActuatorRelativeTo.World
    velocity.ForceLimitsEnabled = false
    velocity.VectorVelocity = Vector3.zero
    velocity.Parent = root

    humanoid.PlatformStand = true
    humanoid.AutoRotate = false
    humanoid:ChangeState(Enum.HumanoidStateType.Physics)

    toggle.Text = "FLIGHT: ON"
    toggle.BackgroundColor3 = Color3.fromRGB(40, 160, 90)

    heartbeatConnection = RunService.Heartbeat:Connect(function()
        if not flying or not root or not root.Parent then
            stopFlight()
            return
        end

        local camera = workspace.CurrentCamera
        local direction = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then
            direction += camera.CFrame.LookVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.S) then
            direction -= camera.CFrame.LookVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.D) then
            direction += camera.CFrame.RightVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.A) then
            direction -= camera.CFrame.RightVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            direction += Vector3.yAxis
        end

        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            direction -= Vector3.yAxis
        end

        if direction.Magnitude > 0 then
            direction = direction.Unit
        end

        velocity.VectorVelocity = direction * speed
    end)
end

local function toggleFlight()
    if flying then
        stopFlight()
    else
        startFlight()
    end
end

toggle.MouseButton1Click:Connect(toggleFlight)

speedBox.FocusLost:Connect(function()
    local value = tonumber(speedBox.Text)

    if value then
        speed = math.clamp(value, 10, 200)
        speedBox.Text = tostring(speed)
    else
        speedBox.Text = tostring(speed)
    end
end)

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.F then
        toggleFlight()
    end
end)

player.CharacterAdded:Connect(function()
    stopFlight()
    task.wait(1)
    setupCharacter()
end)

setupCharacter()
