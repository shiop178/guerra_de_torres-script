local player = game:GetService("Players").LocalPlayer
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local GUI = Instance.new("ScreenGui", player.PlayerGui)
GUI.Name = "Ryzen_GUI"
GUI.ResetOnSpawn = false
local States = { Godmode = false, Fly = false, ESP = false, Invisibility = false }

RunService.Heartbeat:Connect(function()
    if States.Godmode and player.Character and player.Character:FindFirstChild("Humanoid") then
        local humanoid = player.Character.Humanoid
        humanoid.Health = humanoid.MaxHealth
    end
end)

local FlyMover = {}
function ToggleFly()
    States.Fly = not States.Fly
    local character = player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    local rootPart = character.HumanoidRootPart
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if States.Fly then
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
        FlyMover.Gyro = Instance.new("BodyGyro", rootPart)
        FlyMover.Gyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        FlyMover.Gyro.P = 50000
        FlyMover.Velocity = Instance.new("BodyVelocity", rootPart)
        FlyMover.Velocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        FlyMover.Control = RunService.RenderStepped:Connect(function()
            local cam_cf = Workspace.CurrentCamera.CFrame
            local move_dir = Vector3.new(0, 0, 0)
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move_dir = move_dir - cam_cf.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move_dir = move_dir + cam_cf.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move_dir = move_dir - cam_cf.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move_dir = move_dir + cam_cf.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move_dir = move_dir + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move_dir = move_dir - Vector3.new(0, 1, 0) end
            FlyMover.Velocity.Velocity = move_dir.Unit * 300
            FlyMover.Gyro.CFrame = cam_cf
        end)
    else
        if FlyMover.Control then FlyMover.Control:Disconnect() end
        if FlyMover.Gyro then FlyMover.Gyro:Destroy() end
        if FlyMover.Velocity then FlyMover.Velocity:Destroy() end
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, true)
    end
end

function ToggleESP()
    States.ESP = not States.ESP
    for i, v in pairs(GUI:GetChildren()) do
        if v:IsA("BillboardGui") then v.Enabled = States.ESP end
    end
end

function CreateESP(targetPlayer)
    local billboard = Instance.new("BillboardGui", GUI)
    billboard.Name = targetPlayer.Name
    billboard.Adornee = targetPlayer.Character.Head
    billboard.Size = UDim2.new(0, 100, 0, 50)
    billboard.AlwaysOnTop = true
    billboard.Enabled = States.ESP
    local nameLabel = Instance.new("TextLabel", billboard)
    nameLabel.Size = UDim2.new(1, 0, 0, 20)
    nameLabel.Text = targetPlayer.Name
    nameLabel.TextColor3 = Color3.new(1, 0, 0)
    nameLabel.BackgroundTransparency = 1
    local healthLabel = Instance.new("TextLabel", billboard)
    healthLabel.Size = UDim2.new(1, 0, 0, 20)
    healthLabel.Position = UDim2.new(0, 0, 0, 20)
    healthLabel.BackgroundTransparency = 1
    healthLabel.TextColor3 = Color3.new(0, 1, 0)
    RunService.RenderStepped:Connect(function()
        if targetPlayer.Character and targetPlayer.Character:FindFirstChild("Humanoid") then
            local humanoid = targetPlayer.Character.Humanoid
            healthLabel.Text = "HP: "..math.floor(humanoid.Health)
            billboard.Adornee = targetPlayer.Character.Head
        else
            billboard:Destroy()
        end
    end)
end

function ToggleInvisibility()
    States.Invisibility = not States.Invisibility
    if not player.Character then return end
    if States.Invisibility then
        local newPos = player.Character.HumanoidRootPart.CFrame * CFrame.new(0, 50, 0)
        game:GetService("TweenService"):Create(player.Character.HumanoidRootPart, TweenInfo.new(0.1), {CFrame = newPos}):Play()
    end
end

function KillAll()
    for _, targetPlayer in pairs(game.Players:GetPlayers()) do
        if targetPlayer ~= player and targetPlayer.Character and targetPlayer.Character:FindFirstChild("Humanoid") then
            game.ReplicatedStorage:FindFirstChildOfClass("RemoteEvent"):FireServer(targetPlayer, 1000)
        end
    end
end

for _, p in pairs(game.Players:GetPlayers()) do
    if p ~= player then
        p.CharacterAdded:Connect(function() wait(1); CreateESP(p) end)
        if p.Character then CreateESP(p) end
    end
end
game.Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function() wait(1); CreateESP(p) end)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    local key = input.KeyCode
    if key == Enum.KeyCode.G then States.Godmode = not States.Godmode end
    if key == Enum.KeyCode.F then ToggleFly() end
    if key == Enum.KeyCode.V then ToggleESP() end
    if key == Enum.KeyCode.B then ToggleInvisibility() end
    if key == Enum.KeyCode.K then KillAll() end
end)
