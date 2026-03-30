local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local screenGui = Instance.new("ScreenGui")
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local tracers = {}

local function createTracer(player)
    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    line.BorderSizePixel = 0
    line.Size = UDim2.new(0, 2, 0, 100)
    line.Parent = screenGui

    tracers[player] = line
end

local function setupCharacter(player, character)
    -- Highlight (legal)
    local highlight = Instance.new("Highlight")
    highlight.FillColor = Color3.fromRGB(255, 0, 0)
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = Color3.new(1,1,1)
    highlight.Parent = character
end

local function setupPlayer(player)
    if player == LocalPlayer then return end
    
    createTracer(player)

    player.CharacterAdded:Connect(function(character)
        setupCharacter(player, character)
    end)
end

for _, p in pairs(Players:GetPlayers()) do
    setupPlayer(p)
end

Players.PlayerAdded:Connect(setupPlayer)

RunService.RenderStepped:Connect(function()
    for player, line in pairs(tracers) do
        local character = player.Character
        if character and character:FindFirstChild("HumanoidRootPart") then
            local pos, onScreen = Camera:WorldToViewportPoint(character.HumanoidRootPart.Position)

            if onScreen then
                local startPos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                local endPos = Vector2.new(pos.X, pos.Y)

                local distance = (startPos - endPos).Magnitude

                line.Visible = true
                line.Position = UDim2.new(0, (startPos.X + endPos.X)/2, 0, (startPos.Y + endPos.Y)/2)
                line.Size = UDim2.new(0, 2, 0, distance)
                line.Rotation = math.deg(math.atan2(endPos.Y - startPos.Y, endPos.X - startPos.X)) + 90
            else
                line.Visible = false
            end
        else
            line.Visible = false
        end
    end
end)
