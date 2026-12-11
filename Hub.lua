--[[
    JJSploit Script Hub
    A simple GUI hub with a few classic scripts.
    Load with:
    loadstring(game:HttpGet("https://raw.githubusercontent.com/fxcvd195-beep/jjsploit-scripts/main/Hub.lua"))()
]]

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- ===== GUI =====
local gui = Instance.new("ScreenGui")
gui.Name = "JJSploitHub"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 220)
frame.Position = UDim2.new(0, 20, 0, 120)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 36)
title.BackgroundTransparency = 1
title.Text = "JJSploit Hub"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = frame

local toggles = {
    ["Speed"] = false,
    ["Jump"] = false,
    ["Fly"] = false,
    ["Inf Jump"] = false,
}

local function makeButton(name, y, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 32)
    btn.Position = UDim2.new(0, 10, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 14
    btn.Text = name .. ": OFF"
    btn.Parent = frame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn
    btn.MouseButton1Click:Connect(function()
        toggles[name] = not toggles[name]
        btn.Text = name .. ": " .. (toggles[name] and "ON" or "OFF")
        btn.BackgroundColor3 = toggles[name]
            and Color3.fromRGB(60, 160, 90)
            or Color3.fromRGB(60, 60, 80)
        if callback then callback(toggles[name]) end
    end)
    return btn
end

-- ===== Features =====
makeButton("Speed", 44, function(on)
    player.Character:SetAttribute("Speed", on and 60 or 50)
end)

makeButton("Jump", 82, function(on)
    player.Character:SetAttribute("Jump", on and 150 or 50)
end)

makeButton("Fly", 120, function(on)
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        if on then
            local bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(9e4, 9e4, 9e4)
            bv.Vel = Vector3.new(0, 0, 0)
            bv.Parent = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
            bv.Name = "FlyBV"
        else
            local bv = char:FindFirstChild("FlyBV")
            if bv then bv:Destroy() end
        end
    end
end)

makeButton("Inf Jump", 158)

-- Apply speed/jump attributes on spawn
Players.LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = toggles["Speed"] and 60 or 50
        hum.JumpPower = toggles["Jump"] and 150 or 50
    end
end)

-- Fly loop
game:GetService("RunService").RenderStepped:Connect(function()
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local bv = root and root:FindFirstChild("FlyBV")
    if bv then
        local move = mouse.Hit and (mouse.Hit - root.Position)
        if move then
            bv.Vel = move.Magnitude > 2 and move.Unit * 50 or Vector3.zero
        end
    end
end)

print("JJSploit Hub loaded!")