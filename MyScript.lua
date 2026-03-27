local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local MaxDistance = 400.5

local NametagsEnabled = true

--// CREATE NAMETAG
local function CreateNametag(Player)
    if Player == LocalPlayer then return end

    local function Setup(Character)
        local Head = Character:FindFirstChild("Head")
        if not Head then return end

        -- Remove old
        local Old = Head:FindFirstChild("Nametag")
        if Old then Old:Destroy() end

        local Billboard = Instance.new("BillboardGui")
        Billboard.Name = "Nametag"
        Billboard.Adornee = Head
        Billboard.Size = UDim2.new(0, 75, 0, 150)
        Billboard.StudsOffset = Vector3.new(0, 2, 0)
        Billboard.AlwaysOnTop = true

        local Label = Instance.new("TextLabel")
        Label.Size = UDim2.new(1, 0, 1, 0)
        Label.BackgroundTransparency = 1
        Label.Text = Player.Name
        Label.TextColor3 = Color3.fromRGB(0, 255, 0) -- Bright Green
        Label.TextStrokeTransparency = 0.75
        Label.Font = Enum.Font.Code
        Label.TextScaled = true
        Label.Parent = Billboard

        Billboard.Parent = Head

        -- Update visibility
        local function Update()
            if NametagsEnabled
                and Player.Character
                and Player.Character:FindFirstChild("Head")
                and LocalPlayer.Character
                and LocalPlayer.Character:FindFirstChild("Head")
            then
                local dist = (Player.Character.Head.Position - LocalPlayer.Character.Head.Position).Magnitude
                Billboard.Enabled = dist <= MaxDistance
            else
                Billboard.Enabled = false
            end
        end

        local Connection
        Connection = RunService.Heartbeat:Connect(function()
            if not Character:FindFirstChild("Head") then
                Billboard:Destroy()
                Connection:Disconnect()
                return
            end
            Update()
        end)
    end

    if Player.Character then Setup(Player.Character) end
    Player.CharacterAdded:Connect(Setup)
end

--// HIGHLIGHT ESP
local function ApplyHighlight(Player)
    if Player == LocalPlayer then return end

    local function Setup(Character)
        -- Remove old highlights
        for _, v in ipairs(Character:GetChildren()) do
            if v:IsA("Highlight") then v:Destroy() end
        end

        local H = Instance.new("Highlight")
        H.FillColor = Color3.fromRGB(0, 140, 255) -- Defined Blue
        H.OutlineColor = Color3.fromRGB(255, 255, 255)
        H.Parent = Character

        local Humanoid = Character:FindFirstChildOfClass("Humanoid")
        if Humanoid then
            Humanoid.Died:Connect(function()
                H:Destroy()
            end)
        end
    end

    if Player.Character then Setup(Player.Character) end
    Player.CharacterAdded:Connect(Setup)
end

--// TOGGLE NAMETAGS
local function ToggleNametags()
    NametagsEnabled = not NametagsEnabled
    print("Nametags Enabled:", NametagsEnabled)

    for _, Player in ipairs(Players:GetPlayers()) do
        if Player ~= LocalPlayer and Player.Character and Player.Character:FindFirstChild("Head") then
            local Tag = Player.Character.Head:FindFirstChild("Nametag")
            if Tag then Tag.Enabled = NametagsEnabled end
        end
    end
end

UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.LeftBracket then
        ToggleNametags()
    end
end)

--// APPLY TO ALL PLAYERS
for _, Player in ipairs(Players:GetPlayers()) do
    CreateNametag(Player)
    ApplyHighlight(Player)
end

Players.PlayerAdded:Connect(function(Player)
    CreateNametag(Player)
    ApplyHighlight(Player)
end)
