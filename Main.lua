local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- GUI SETUP (To turn it on/off easily)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FlingGUI"
ScreenGui.Parent = game.CoreGui -- Use CoreGui to hide it from the game

local Button = Instance.new("TextButton")
Button.Name = "ToggleFling"
Button.Size = UDim2.new(0, 150, 0, 50)
Button.Position = UDim2.new(0.5, -75, 0.1, 0) -- Top Center
Button.Text = "FLING: OFF"
Button.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
Button.TextColor3 = Color3.fromRGB(255, 255, 255)
Button.Parent = ScreenGui

-- FLING LOGIC
local isSpinning = false
local bodyVelocity = nil
local bodyAngularVelocity = nil

local function toggleFling()
    isSpinning = not isSpinning
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    if isSpinning then
        -- TURN ON
        Button.Text = "FLING: ON"
        Button.BackgroundColor3 = Color3.fromRGB(0, 255, 0)

        -- 1. Create Rotation (The Blender)
        bodyAngularVelocity = Instance.new("BodyAngularVelocity")
        bodyAngularVelocity.MaxTorque = Vector3.new(0, math.huge, 0) -- Infinite power on Y axis
        bodyAngularVelocity.AngularVelocity = Vector3.new(0, 10000, 0) -- Super Speed Spin
        bodyAngularVelocity.Parent = root

        -- 2. Create Velocity (To keep you stable-ish)
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.MaxForce = Vector3.new(0, 0, 0) -- We only want to spin, not fly away
        bodyVelocity.Parent = root

        -- 3. Noclip (So you don't fling yourself when hitting walls)
        -- Note: This is a basic noclip loop
        _G.NoclipLoop = RunService.Stepped:Connect(function()
            for _, part in pairs(char:GetChildren()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end)

    else
        -- TURN OFF
        Button.Text = "FLING: OFF"
        Button.BackgroundColor3 = Color3.fromRGB(255, 0, 0)

        if bodyAngularVelocity then bodyAngularVelocity:Destroy() end
        if bodyVelocity then bodyVelocity:Destroy() end
        
        -- Stop Noclip
        if _G.NoclipLoop then
            _G.NoclipLoop:Disconnect()
            _G.NoclipLoop = nil
        end
    end
end

Button.MouseButton1Click:Connect(toggleFling)
