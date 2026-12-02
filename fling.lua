
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local rotating = false
local rotationSpeed = 10000

local connection

local gui = Instance.new("ScreenGui")
gui.Name = "SpinGUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Size = UDim2.fromOffset(190, 50)
button.Position = UDim2.new(0.5, -95, 0.8, 0)
button.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
button.TextColor3 = Color3.new(1, 1, 1)
button.TextSize = 17
button.Font = Enum.Font.GothamBold
button.Text = "SPIN: OFF"
button.Parent = gui

local function stopSpin()
    rotating = false

    if connection then
        connection:Disconnect()
        connection = nil
    end

    button.Text = "SPIN: OFF"
    button.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
end

local function startSpin()
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not root then return end

    rotating = true

    button.Text = "SPIN: ON"
    button.BackgroundColor3 = Color3.fromRGB(180, 45, 45)

    connection = RunService.Heartbeat:Connect(function(dt)
        if not root.Parent then
            stopSpin()
            return
        end

        root.CFrame = root.CFrame *
            CFrame.Angles(0, math.rad(rotationSpeed) * dt, 0)
    end)
end

local function toggleSpin()
    if rotating then
        stopSpin()
    else
        startSpin()
    end
end

button.MouseButton1Click:Connect(toggleSpin)

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.F then
        toggleSpin()
    end
end)

player.CharacterAdded:Connect(function()
    stopSpin()
end)
