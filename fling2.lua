
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = Instance.new("RemoteEvent")
remote.Name = "FlingEvent"
remote.Parent = ReplicatedStorage

local COOLDOWN = 3
local RANGE = 12
local POWER = 100
local UPWARD_POWER = 45

local lastUse = {}

remote.OnServerEvent:Connect(function(player)
    local now = os.clock()

    if lastUse[player] and now - lastUse[player] < COOLDOWN then
        return
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not root then return end

    local nearestPlayer = nil
    local nearestDistance = RANGE

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            local targetCharacter = target.Character
            local targetRoot = targetCharacter
                and targetCharacter:FindFirstChild("HumanoidRootPart")
            local humanoid = targetCharacter
                and targetCharacter:FindFirstChildOfClass("Humanoid")

            if targetRoot and humanoid and humanoid.Health > 0 then
                local distance = (targetRoot.Position - root.Position).Magnitude

                if distance < nearestDistance then
                    nearestDistance = distance
                    nearestPlayer = target
                end
            end
        end
    end

    if not nearestPlayer then return end

    local targetRoot = nearestPlayer.Character:FindFirstChild("HumanoidRootPart")
    local direction = targetRoot.Position - root.Position

    if direction.Magnitude == 0 then
        direction = root.CFrame.LookVector
    else
        direction = direction.Unit
    end

    lastUse[player] = now

    targetRoot:ApplyImpulse(
        (direction * POWER + Vector3.new(0, UPWARD_POWER, 0))
        * targetRoot.AssemblyMass
    )
end)

Players.PlayerRemoving:Connect(function(player)
    lastUse[player] = nil
end)
