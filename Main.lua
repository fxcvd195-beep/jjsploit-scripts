--[[
    JJSploit Main Hub
    A full-featured script hub: tabbed UI, sliders, toggles, keybinds,
    notifications, player ESP, fly, speed/jump, walkmode, infinite jump.

    Load with:
    loadstring(game:HttpGet("https://raw.githubusercontent.com/fxcvd195-beep/jjsploit-scripts/main/Main.lua"))()
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local DEFAULT_WALKSPEED = 16
local DEFAULT_JUMPPOWER = 50

-- ============================================================
-- NOTIFICATIONS
-- ============================================================
local Notification = {}
do
    local holder = Instance.new("ScreenGui")
    holder.Name = "JJHubNotifications"
    holder.ResetOnSpawn = false
    holder.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    holder.Parent = (CoreGui:FindFirstChild("JJHubNotifications") and CoreGui) or LocalPlayer:WaitForChild("PlayerGui")

    function Notification.Send(text, duration)
        duration = duration or 3
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 0, 0, 34)
        frame.Position = UDim2.new(1, -10, 1, -44)
        frame.AnchorPoint = Vector2.new(1, 0)
        frame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
        frame.BorderSizePixel = 0
        frame.Parent = holder

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = frame

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -20, 1, 0)
        label.Position = UDim2.new(0, 10, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.Font = Enum.Font.Gotham
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.Parent = frame

        local width = math.clamp(label.TextBounds.X + 24, 120, 320)
        TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, width, 0, 34),
        }):Play()

        task.delay(duration, function()
            local t = TweenService:Create(frame, TweenInfo.new(0.25), {
                Size = UDim2.new(0, 0, 0, 34),
                BackgroundTransparency = 1,
            })
            t:Play()
            t.Completed:Once(function() frame:Destroy() end)
        end)
    end
end

-- ============================================================
-- UI LIBRARY
-- ============================================================
local Library = {}
local UIHidden = false

local gui = Instance.new("ScreenGui")
gui.Name = "JJHubMain"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local window = Instance.new("Frame")
window.Size = UDim2.new(0, 560, 0, 400)
window.Position = UDim2.new(0.5, -280, 0.5, -200)
window.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
window.BorderSizePixel = 0
window.Active = true
window.Draggable = true
window.Parent = gui

local windowCorner = Instance.new("UICorner")
windowCorner.CornerRadius = UDim.new(0, 12)
windowCorner.Parent = window

local windowStroke = Instance.new("UIStroke")
windowStroke.Color = Color3.fromRGB(70, 70, 90)
windowStroke.Thickness = 1
windowStroke.Parent = window

-- Title bar
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 40)
titleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
titleBar.BorderSizePixel = 0
titleBar.Parent = window

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = titleBar

local titlePatch = Instance.new("Frame")
titlePatch.Size = UDim2.new(1, 0, 0, 12)
titlePatch.Position = UDim2.new(0, 0, 1, -12)
titlePatch.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
titlePatch.BorderSizePixel = 0
titlePatch.Parent = titleBar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -80, 1, 0)
title.Position = UDim2.new(0, 14, 0, 0)
title.BackgroundTransparency = 1
title.Text = "JJSploit Hub  |  " .. game.Name
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

local hideButton = Instance.new("TextButton")
hideButton.Size = UDim2.new(0, 28, 0, 28)
hideButton.Position = UDim2.new(1, -36, 0, 6)
hideButton.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
hideButton.Text = "–"
hideButton.TextColor3 = Color3.fromRGB(255, 255, 255)
hideButton.Font = Enum.Font.GothamBold
hideButton.TextSize = 18
hideButton.Parent = titleBar
local hideCorner = Instance.new("UICorner")
hideCorner.CornerRadius = UDim.new(0, 6)
hideCorner.Parent = hideButton

hideButton.MouseButton1Click:Connect(function()
    UIHidden = not UIHidden
    window.Visible = not UIHidden
    if UIHidden then
        Notification.Send("UI hidden — press RightCtrl to show")
    end
end)

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        UIHidden = not UIHidden
        window.Visible = not UIHidden
    end
end)

-- Tab bar
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(0, 120, 1, -40)
tabBar.Position = UDim2.new(0, 0, 0, 40)
tabBar.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
tabBar.BorderSizePixel = 0
tabBar.Parent = window

local tabList = Instance.new("UIListLayout")
tabList.Padding = UDim.new(0, 6)
tabList.SortOrder = Enum.SortOrder.LayoutOrder
tabList.Parent = tabBar

local tabPadding = Instance.new("UIPadding")
tabPadding.PaddingTop = UDim.new(0, 8)
tabPadding.PaddingLeft = UDim.new(0, 8)
tabPadding.Parent = tabBar

-- Content area
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -120, 1, -40)
content.Position = UDim2.new(0, 120, 0, 40)
content.BackgroundTransparency = 1
content.Parent = window

local contentList = Instance.new("UIListLayout")
contentList.Padding = UDim.new(0, 4)
contentList.SortOrder = Enum.SortOrder.LayoutOrder
contentList.Parent = content

local contentPadding = Instance.new("UIPadding")
contentPadding.PaddingTop = UDim.new(0, 8)
contentPadding.PaddingLeft = UDim.new(0, 10)
contentPadding.PaddingRight = UDim.new(0, 10)
contentPadding.Parent = content

local activeTab = nil

function Library:Tab(name)
    local tab = {}

    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 32)
    button.BackgroundColor3 = Color3.fromRGB(38, 38, 50)
    button.Text = name
    button.TextColor3 = Color3.fromRGB(200, 200, 210)
    button.Font = Enum.Font.Gotham
    button.TextSize = 13
    button.AutoButtonColor = true
    button.Parent = tabBar
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = button

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Color3.fromRGB(90, 90, 120)
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = content

    button.MouseButton1Click:Connect(function()
        if activeTab then
            activeTab.button.BackgroundColor3 = Color3.fromRGB(38, 38, 50)
            activeTab.page.Visible = false
        end
        activeTab = tab
        button.BackgroundColor3 = Color3.fromRGB(70, 110, 200)
        page.Visible = true
    end)

    tab.page = page
    tab.button = button

    -- First tab opens by default
    if not activeTab then
        activeTab = tab
        button.BackgroundColor3 = Color3.fromRGB(70, 110, 200)
        page.Visible = true
    end

    function tab:Section(titleText)
        local section = {}

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 0, 24)
        label.BackgroundTransparency = 1
        label.Text = string.upper(titleText or "")
        label.TextColor3 = Color3.fromRGB(140, 150, 180)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 11
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = page
        section.label = label

        function section:Toggle(text, default, callback)
            local state = default or false

            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, 0, 0, 30)
            row.BackgroundColor3 = Color3.fromRGB(34, 34, 44)
            row.Text = ""
            row.AutoButtonColor = true
            row.Parent = page
            local rc = Instance.new("UICorner")
            rc.CornerRadius = UDim.new(0, 6)
            rc.Parent = row

            local box = Instance.new("Frame")
            box.Size = UDim2.new(0, 18, 0, 18)
            box.Position = UDim2.new(0, 8, 0.5, -9)
            box.BackgroundColor3 = state and Color3.fromRGB(70, 160, 90) or Color3.fromRGB(55, 55, 70)
            box.Parent = row
            local bc = Instance.new("UICorner")
            bc.CornerRadius = UDim.new(0, 4)
            bc.Parent = box

            local check = Instance.new("TextLabel")
            check.Size = UDim2.new(1, 0, 1, 0)
            check.BackgroundTransparency = 1
            check.Text = "✓"
            check.TextColor3 = Color3.fromRGB(255, 255, 255)
            check.Font = Enum.Font.GothamBold
            check.TextSize = 12
            check.TextVisible = state
            check.Parent = box

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -44, 1, 0)
            lbl.Position = UDim2.new(0, 34, 0, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = text
            lbl.TextColor3 = Color3.fromRGB(230, 230, 235)
            lbl.Font = Enum.Font.Gotham
            lbl.TextSize = 13
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = row

            row.MouseButton1Click:Connect(function()
                state = not state
                box.BackgroundColor3 = state and Color3.fromRGB(70, 160, 90) or Color3.fromRGB(55, 55, 70)
                check.TextVisible = state
                if callback then callback(state) end
            end)

            return { Set = function(_, v)
                if state ~= v then row.MouseButton1Click:Fire() end
            end }
        end

        function section:Slider(text, min, max, default, callback)
            local value = default

            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 44)
            row.BackgroundColor3 = Color3.fromRGB(34, 34, 44)
            row.Parent = page
            local rc = Instance.new("UICorner")
            rc.CornerRadius = UDim.new(0, 6)
            rc.Parent = row

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -16, 0, 20)
            lbl.Position = UDim2.new(0, 8, 0, 2)
            lbl.BackgroundTransparency = 1
            lbl.Text = text .. ": " .. tostring(value)
            lbl.TextColor3 = Color3.fromRGB(230, 230, 235)
            lbl.Font = Enum.Font.Gotham
            lbl.TextSize = 13
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = row

            local track = Instance.new("TextButton")
            track.Size = UDim2.new(1, -16, 0, 8)
            track.Position = UDim2.new(0, 8, 0, 28)
            track.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
            track.Text = ""
            track.AutoButtonColor = false
            track.Parent = row
            local tc = Instance.new("UICorner")
            tc.CornerRadius = UDim.new(0, 4)
            tc.Parent = track

            local fill = Instance.new("Frame")
            fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
            fill.BackgroundColor3 = Color3.fromRGB(70, 110, 200)
            fill.Parent = track
            local fc = Instance.new("UICorner")
            fc.CornerRadius = UDim.new(0, 4)
            fc.Parent = fill

            local dragging = false
            local function update(inputPos)
                local x = math.clamp((inputPos.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                value = math.floor((min + (max - min) * x) * 10 + 0.5) / 10
                fill.Size = UDim2.new(x, 0, 1, 0)
                lbl.Text = text .. ": " .. tostring(value)
                if callback then callback(value) end
            end

            track.MouseButton1Down:Connect(function()
                dragging = true
                update(Vector2.new(Mouse.X, Mouse.Y))
            end)
            track.MouseLeave:Connect(function() dragging = false end)
            Mouse.Move:Connect(function()
                if dragging then update(Vector2.new(Mouse.X, Mouse.Y)) end
            end)
            UserInputService.InputEnded:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
            end)
        end

        function section:Button(text, callback)
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 30)
            btn.BackgroundColor3 = Color3.fromRGB(70, 110, 200)
            btn.Text = text
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.Font = Enum.Font.Gotham
            btn.TextSize = 13
            btn.AutoButtonColor = true
            btn.Parent = page
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 6)
            c.Parent = btn
            btn.MouseButton1Click:Connect(function()
                if callback then callback() end
            end)
        end

        return section
    end

    return tab
end

-- ============================================================
-- FEATURES
-- ============================================================
local Settings = {
    Speed = DEFAULT_WALKSPEED,
    JumpPower = DEFAULT_JUMPPOWER,
    Gravity = 196.2,
    FlySpeed = 50,
    ESPEnabled = false,
    ESPBox = false,
    NameEnabled = true,
    InfJump = false,
}

local function getCharacter()
    return LocalPlayer.Character
end

local function getHumanoid()
    local char = getCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function applyMovement()
    local hum = getHumanoid()
    if hum then
        hum.WalkSpeed = Settings.Speed
        hum.JumpPower = Settings.JumpPower
        hum.UseJumpPower = true
    end
    workspace.CurrentCamera.FieldOfView = Settings.FOV or 70
end

-- Re-apply on respawn
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    applyMovement()
end)

-- ============================================================
-- TABS
-- ============================================================
local playerTab = Library:Tab("Player")
local playerSection = playerTab:Section("Movement")

playerSection:Slider("WalkSpeed", 16, 250, DEFAULT_WALKSPEED, function(v)
    Settings.Speed = v
    applyMovement()
end)

playerSection:Slider("JumpPower", 50, 400, DEFAULT_JUMPPOWER, function(v)
    Settings.JumpPower = v
    applyMovement()
end)

playerSection:Slider("Gravity", 0, 196.2, 196.2, function(v)
    Settings.Gravity = v
    workspace.Gravity = v
end)

playerSection:Toggle("Infinite Jump", false, function(state)
    Settings.InfJump = state
end)

UserInputService.JumpRequest:Connect(function()
    if Settings.InfJump then
        local hum = getHumanoid()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

playerSection:Button("Reset Speed/Jump", function()
    Settings.Speed = DEFAULT_WALKSPEED
    Settings.JumpPower = DEFAULT_JUMPPOWER
    applyMovement()
    Notification.Send("Speed and Jump reset")
end)

-- ===== Visuals tab =====
local visualTab = Library:Tab("Visuals")
local visualSection = visualTab:Section("ESP")

local espFolder = Instance.new("Folder")
espFolder.Name = "JJHubESP"
espFolder.Parent = LocalPlayer:WaitForChild("PlayerGui")

local function makeESP(player)
    if player == LocalPlayer then return end

    local highlight = Instance.new("Highlight")
    highlight.FillColor = Color3.fromRGB(70, 160, 90)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.6
    highlight.Adornee = nil
    highlight.Enabled = false
    highlight.Name = "Highlight"
    highlight.Parent = espFolder

    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = nil
    billboard.Size = UDim2.new(0, 120, 0, 24)
    billboard.StudsOffset = Vector3.new(0, 2.6, 0)
    billboard.AlwaysOnTop = true
    billboard.Name = "NameTag"
    billboard.Parent = espFolder

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 1, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLabel.TextStrokeTransparency = 0.4
    nameLabel.Font = Enum.Font.Gotham
    nameLabel.TextSize = 13
    nameLabel.Parent = billboard

    local function attach(char)
        local root = char:WaitForChild("HumanoidRootPart", 5)
        if not root then return end
        highlight.Adornee = char
        billboard.Adornee = root
    end

    if player.Character then attach(player.Character) end
    player.CharacterAdded:Connect(attach)

    return { highlight = highlight, billboard = billboard }
end

local espCache = {}

local function refreshESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            if not espCache[p] then
                espCache[p] = makeESP(p)
            end
            local esp = espCache[p]
            esp.highlight.Enabled = Settings.ESPEnabled
            esp.billboard.Enabled = Settings.ESPEnabled and Settings.NameEnabled
        end
    end
    -- Clean up leavers
    for p, esp in pairs(espCache) do
        if not p.Parent then
            esp.highlight:Destroy()
            esp.billboard:Destroy()
            espCache[p] = nil
        end
    end
end

Players.PlayerAdded:Connect(refreshESP)
Players.PlayerRemoving:Connect(function(p)
    if espCache[p] then
        espCache[p].highlight:Destroy()
        espCache[p].billboard:Destroy()
        espCache[p] = nil
    end
end)

visualSection:Toggle("ESP", false, function(state)
    Settings.ESPEnabled = state
    refreshESP()
end)

visualSection:Toggle("Name Tags", true, function(state)
    Settings.NameEnabled = state
    refreshESP()
end)

visualSection:Slider("Field of View", 30, 120, 70, function(v)
    Settings.FOV = v
    workspace.CurrentCamera.FieldOfView = v
end)

-- ===== Misc tab =====
local miscTab = Library:Tab("Misc")
local miscSection = miscTab:Section("Server")

miscSection:Button("Respawn", function()
    local hum = getHumanoid()
    if hum then hum.Health = 0 end
end)

miscSection:Button("Full Bright", function()
    local lighting = game:GetService("Lighting")
    lighting.Brightness = 2
    lighting.ClockTime = 14
    lighting.FogEnd = 100000
    lighting.GlobalShadows = false
    Notification.Send("Full bright applied")
end)

miscSection:Button("Server Hop (lowest id)", function()
    local target, bestId
    for _, s in ipairs(Players:GetPlayers()) do
        if s.UserId and (not bestId or s.UserId < bestId) then
            bestId = s.UserId
        end
    end
    if bestId then
        pcall(function()
            LocalPlayer:TeleportToPlaceInstance(game.PlaceId, game.JobId)
        end)
        Notification.Send("Teleport requested")
    end
end)

miscSection:Button("Copy Join Script", function()
    local ok = pcall(function()
        setclipboard(tostring(LocalPlayer:FindFirstChild("PlayerGui") and game.JobId))
    end)
    Notification.Send(ok and "JobId copied" or "Clipboard unavailable")
end)

-- ============================================================
-- FLY (render loop)
-- ============================================================
local flying = false
local flyBV = nil

local function setFly(state)
    flying = state
    local char = getCharacter()
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    if state then
        if not flyBV then
            flyBV = Instance.new("BodyVelocity")
            flyBV.MaxForce = Vector3.new(9e4, 9e4, 9e4)
            flyBV.Name = "JJHubFly"
        end
        flyBV.Vel = Vector3.zero
        flyBV.Parent = root
    elseif flyBV then
        flyBV:Destroy()
        flyBV = nil
    end
end

RunService.RenderStepped:Connect(function()
    if not flying or not flyBV then return end
    local char = getCharacter()
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local look = workspace.CurrentCamera.CFrame
    local dir = Vector3.zero
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + look.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - look.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - look.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + look.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0, 1, 0) end
    flyBV.Vel = dir.Magnitude > 0 and dir.Unit * Settings.FlySpeed or Vector3.zero
end)

local playerSection2 = Library:Tab("Fly")
local flySection = playerSection2:Section("Flight")
flySection:Toggle("Fly (WASD + Space/Shift)", false, setFly)
flySection:Slider("Fly Speed", 10, 300, 50, function(v)
    Settings.FlySpeed = v
end)

-- ============================================================
-- INIT
-- ============================================================
applyMovement()
workspace.Gravity = Settings.Gravity
refreshESP()
Notification.Send("JJSploit Hub loaded — RightCtrl toggles UI")
print("JJSploit Main Hub loaded!")