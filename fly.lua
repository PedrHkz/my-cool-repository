
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local flightEvent = Instance.new("RemoteEvent")
flightEvent.Name = "FlightControl"
flightEvent.Parent = ReplicatedStorage

local authorized = {}

Players.PlayerAdded:Connect(function(player)
    -- Habilitado para testes.
    -- Substitua por sua lógica de permissões.
    authorized[player] = true
end)

Players.PlayerRemoving:Connect(function(player)
    authorized[player] = nil
end)

flightEvent.OnServerEvent:Connect(function(player, enabled, direction)
    if not authorized[player] then return end
    if typeof(enabled) ~= "boolean" then return end

    local character = player.Character
    if not character then return end

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if not root or not humanoid then return end

    if enabled then
        if typeof(direction) ~= "Vector3" then return end
        if direction.Magnitude > 1.1 then return end

        local attachment = root:FindFirstChild("FlightAttachment")

        if not attachment then
            attachment = Instance.new("Attachment")
            attachment.Name = "FlightAttachment"
            attachment.Parent = root
        end

        local velocity = root:FindFirstChild("FlightVelocity")

        if not velocity then
            velocity = Instance.new("LinearVelocity")
            velocity.Name = "FlightVelocity"
            velocity.Attachment0 = attachment
            velocity.MaxForce = 100000
            velocity.RelativeTo = Enum.ActuatorRelativeTo.World
            velocity.Parent = root
        end

        velocity.VectorVelocity = direction * 50
    else
        local velocity = root:FindFirstChild("FlightVelocity")
        if velocity then velocity:Destroy() end
    end
end)
