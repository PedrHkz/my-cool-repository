
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = ReplicatedStorage:FindFirstChild("FlingEvent")

if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = "FlingEvent"
    remote.Parent = ReplicatedStorage
end

local cooldowns = {}

local RANGE = 15
local COOLDOWN = 3
local MAX_POWER = 150

remote.OnServerEvent:Connect(function(player, targetName, requestedPower)
    if typeof(targetName) ~= "string" then return end
    if typeof(requestedPower) ~= "number" then return end

    local power = math.clamp(requestedPower, 20, MAX_POWER)

    local now = os.clock()
    if cooldowns[player] and now - cooldowns[player] < COOLDOWN then
        return
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local target = Players:FindFirstChild(targetName)
    if not target or target == player then return end

    local targetCharacter = target.Character
    local targetRoot = targetCharacter
        and targetCharacter:FindFirstChild("HumanoidRootPart")
    local humanoid = targetCharacter
        and targetCharacter:FindFirstChildOfClass("Humanoid")

    if not targetRoot or not humanoid or humanoid.Health <= 0 then
        return
    end

    if (targetRoot.Position - root.Position).Magnitude > RANGE then
        return
    end

    cooldowns[player] = now

    local direction = targetRoot.Position - root.Position
    if direction.Magnitude < 0.01 then
        direction = root.CFrame.LookVector
    else
        direction = direction.Unit
    end

    targetRoot:ApplyImpulse(
        (direction * power + Vector3.new(0, power * 0.4, 0))
        * targetRoot.AssemblyMass
    )
end)

Players.PlayerRemoving:Connect(function(player)
    cooldowns[player] = nil
end)
