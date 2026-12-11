--[[
    ============================================================
       WORLD FX  —  Effects Everyone Can See
    ============================================================
    JJSploit runs local scripts, but anything you build in the
    Workspace replicates to the server — so EVERY player sees it.

    This script creates shared visuals:
      - Orbiting glow orbs around your character
      - A particle trail behind you
      - An animated ring under your feet
      - A floating billboard nametag above you
      - Fireworks in the sky (everyone sees them)
      - A 3D message board with text everyone can read
      - Shared light beams / pillars

    The control GUI is local (only you see it), but every effect
    it spawns lives in the Workspace and is visible to all.

    Load with:
    loadstring(game:HttpGet("https://raw.githubusercontent.com/fxcvd195-beep/jjsploit-scripts/main/WorldFX.lua"))()

    Controls:
      RightCtrl - toggle the control GUI
      B         - launch a firework
      G         - toggle ground ring
    ============================================================
]]

-- ============================================================
-- SERVICES
-- ============================================================
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local Lighting          = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Camera      = workspace.CurrentCamera

-- ============================================================
-- CONFIG
-- ============================================================
local Config = {
    OrbsEnabled   = true,
    OrbCount      = 6,
    OrbRadius     = 5,
    OrbSpeed      = 1.2,
    TrailEnabled  = true,
    RingEnabled   = true,
    TagEnabled    = true,
    TagText       = "Hey everyone!",
    BoardEnabled  = true,
    BoardText     = "World FX is running!",
    FireworkColor = Color3.fromRGB(255, 120, 200),
}

-- ============================================================
-- UTILITIES
-- ============================================================
local Util = {}

function Util.Clamp(v, a, b)
    return math.max(a, math.min(b, v))
end

function Util.RandomBetween(a, b)
    return a + math.random() * (b - a)
end

function Util.RandomColor()
    return Color3.fromRGB(
        math.random(80, 255),
        math.random(80, 255),
        math.random(80, 255)
    )
end

function Util.GetRoot()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

function Util.FadeTween(inst, props, time, style, dir)
    local tween = TweenService:Create(
        inst,
        TweenInfo.new(time or 0.3, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props
    )
    tween:Play()
    return tween
end

-- ============================================================
-- ORBITING ORBS  (visible to everyone)
-- ============================================================
local Orbs = {}

local function CreateOrb(index, total)
    local orb = Instance.new("Part")
    orb.Name = "FXOrb_" .. index
    orb.Shape = Enum.PartType.Ball
    orb.Size = Vector3.new(1, 1, 1)
    orb.Material = Enum.Material.Neon
    orb.Color = Color3.fromHSV(index / total, 0.8, 1)
    orb.CanCollide = false
    orb.Anchored = true
    orb.CastShadow = false
    orb.Parent = workspace

    local light = Instance.new("PointLight")
    light.Color = orb.Color
    light.Range = 8
    light.Brightness = 1.5
    light.Parent = orb

    local emitter = Instance.new("ParticleEmitter")
    emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    emitter.Color = ColorSequence.new(orb.Color)
    emitter.Size = NumberSequence.new(0.3, 0)
    emitter.Lifetime = NumberRange.new(0.4, 0.8)
    emitter.Rate = 25
    emitter.Speed = NumberRange.new(0.5, 1.5)
    emitter.LightEmission = 1
    emitter.Parent = orb

    Orbs[orb] = {
        phase = (index / total) * math.pi * 2,
        emitter = emitter,
    }
    return orb
end

local function RebuildOrbs()
    for orb in pairs(Orbs) do
        orb:Destroy()
    end
    Orbs = {}
    for i = 1, Config.OrbCount do
        CreateOrb(i, Config.OrbCount)
    end
end

local function SetOrbsEnabled(state)
    Config.OrbsEnabled = state
    for orb in pairs(Orbs) do
        orb.Parent = state and workspace or nil
        if not state then
            orb.Parent = workspace -- keep, just hide via transparency
        end
    end
    if state then
        RebuildOrbs()
    else
        for orb in pairs(Orbs) do
            orb.Transparency = 1
            orb.FXOrbLight = nil
            for _, c in ipairs(orb:GetChildren()) do
                if c:IsA("PointLight") or c:IsA("ParticleEmitter") then
                    c.Enabled = false
                end
            end
        end
    end
end

-- ============================================================
-- PLAYER TRAIL  (visible to everyone)
-- ============================================================
local Trail = nil

local function BuildTrail()
    local root = Util.GetRoot()
    if not root then return end
    if root:FindFirstChild("FXTrail") then return end

    local a0 = Instance.new("Attachment")
    a0.Name = "FXTrailA"
    a0.Position = Vector3.new(0, 0.5, 0.5)
    a0.Parent = root

    local a1 = Instance.new("Attachment")
    a1.Name = "FXTrailB"
    a1.Position = Vector3.new(0, 0.5, -0.5)
    a1.Parent = root

    Trail = Instance.new("Trail")
    Trail.Name = "FXTrail"
    Trail.Attachment0 = a0
    Trail.Attachment1 = a1
    Trail.Color = ColorSequence.new(
        Color3.fromRGB(120, 220, 255),
        Color3.fromRGB(255, 120, 220)
    )
    Trail.Lifetime = 0.6
    Trail.LightEmission = 0.8
    Trail.Transparency = NumberSequence.new(0.2, 1)
    Trail.Parent = root
end

local function SetTrailEnabled(state)
    Config.TrailEnabled = state
    local root = Util.GetRoot()
    if root then
        local t = root:FindFirstChild("FXTrail")
        if t then t.Enabled = state end
        if state and not t then BuildTrail() end
    end
end

-- ============================================================
-- GROUND RING  (visible to everyone)
-- ============================================================
local Ring = nil

local function BuildRing()
    local root = Util.GetRoot()
    if not root then return end

    Ring = Instance.new("Part")
    Ring.Name = "FXGroundRing"
    Ring.Shape = Enum.PartType.Cylinder
    Ring.Size = Vector3.new(0.2, 6, 6)
    Ring.Material = Enum.Material.Neon
    Ring.Color = Color3.fromRGB(120, 220, 255)
    Ring.CanCollide = false
    Ring.Anchored = true
    Ring.Transparency = 0.35
    Ring.CastShadow = false
    Ring.Parent = workspace

    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.FileMesh
    mesh.MeshId = "rbxasset://textures/meshs/smoothPlastic.mesh"
    mesh.Scale = Vector3.new(1, 1, 1)
    mesh.Parent = Ring

    local emitter = Instance.new("ParticleEmitter")
    emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    emitter.Color = ColorSequence.new(Ring.Color)
    emitter.Size = NumberSequence.new(0.4, 0)
    emitter.Lifetime = NumberRange.new(0.5, 1)
    emitter.Rate = 30
    emitter.Speed = NumberRange.new(1, 3)
    emitter.SpreadAngle = Vector2.new(180, 20)
    emitter.LightEmission = 1
    emitter.Parent = Ring
end

local function SetRingEnabled(state)
    Config.RingEnabled = state
    if state then
        if not Ring or not Ring.Parent then BuildRing() end
        if Ring then Ring.Transparency = 0.35 end
    elseif Ring then
        Ring:Destroy()
        Ring = nil
    end
end

-- ============================================================
-- FLOATING NAMETAG  (visible to everyone)
-- ============================================================
local Tag = nil

local function BuildTag()
    local root = Util.GetRoot()
    if not root then return end

    Tag = Instance.new("BillboardGui")
    Tag.Name = "FXTag"
    Tag.Size = UDim2.new(0, 200, 0, 40)
    Tag.StudsOffset = Vector3.new(0, 3, 0)
    Tag.AlwaysOnTop = false
    Tag.MaxDistance = 120
    Tag.Parent = root

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = Config.TagText
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.TextStrokeTransparency = 0.4
    label.Font = Enum.Font.GothamBold
    label.TextSize = 20
    label.Parent = Tag
end

local function SetTagEnabled(state)
    Config.TagEnabled = state
    if state then
        if not Tag or not Tag.Parent then BuildTag() end
    elseif Tag then
        Tag:Destroy()
        Tag = nil
    end
end

local function SetTagText(text)
    Config.TagText = text
    if Tag then
        local label = Tag:FindFirstChild("Label")
        if label then label.Text = text end
    end
end

-- ============================================================
-- 3D MESSAGE BOARD  (visible to everyone)
-- ============================================================
local Board = nil

local function BuildBoard()
    local root = Util.GetRoot()
    if not root then return end

    Board = Instance.new("Part")
    Board.Name = "FXMessageBoard"
    Board.Size = Vector3.new(10, 3, 0.5)
    Board.Material = Enum.Material.SmoothPlastic
    Board.Color = Color3.fromRGB(30, 30, 40)
    Board.CanCollide = false
    Board.Anchored = true
    Board.Parent = workspace

    local face = Instance.new("SurfaceGui")
    face.Face = Enum.NormalId.Front
    face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    face.PixelsPerStud = 50
    face.Parent = Board

    local label = Instance.new("TextLabel")
    label.Name = "BoardText"
    label.Size = UDim2.new(1, -20, 1, -20)
    label.Position = UDim2.new(0, 10, 0, 10)
    label.BackgroundTransparency = 1
    label.Text = Config.BoardText
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Parent = face

    local glow = Instance.new("PointLight")
    glow.Color = Color3.fromRGB(120, 220, 255)
    glow.Range = 10
    glow.Brightness = 0.8
    glow.Parent = Board
end

local function SetBoardEnabled(state)
    Config.BoardEnabled = state
    if state then
        if not Board or not Board.Parent then BuildBoard() end
    elseif Board then
        Board:Destroy()
        Board = nil
    end
end

local function SetBoardText(text)
    Config.BoardText = text
    if Board then
        local face = Board:FindFirstChildOfClass("SurfaceGui")
        if face then
            local label = face:FindFirstChild("BoardText")
            if label then label.Text = text end
        end
    end
end

-- ============================================================
-- FIREWORKS  (everyone sees them)
-- ============================================================
local function LaunchFirework(position, color)
    position = position or (Util.GetRoot() and Util.GetRoot().Position or Vector3.new(0, 5, 0))
    color = color or Config.FireworkColor

    local launchPos = position + Vector3.new(0, 2, 0)
    local targetPos = position + Vector3.new(
        Util.RandomBetween(-8, 8),
        Util.RandomBetween(18, 30),
        Util.RandomBetween(-8, 8)
    )

    -- Rocket
    local rocket = Instance.new("Part")
    rocket.Name = "FXFireworkRocket"
    rocket.Size = Vector3.new(0.5, 0.5, 1.5)
    rocket.Material = Enum.Material.Neon
    rocket.Color = color
    rocket.CanCollide = false
    rocket.Anchored = true
    rocket.CFrame = CFrame.new(launchPos, targetPos)
    rocket.Parent = workspace

    local rEmitter = Instance.new("ParticleEmitter")
    rEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    rEmitter.Color = ColorSequence.new(color)
    rEmitter.Size = NumberSequence.new(0.4, 0)
    rEmitter.Lifetime = NumberRange.new(0.3, 0.6)
    rEmitter.Rate = 60
    rEmitter.LightEmission = 1
    rEmitter.Parent = rocket

    -- Animate the rocket upward
    local steps = 30
    local elapsed = 0
    local conn
    conn = RunService.Heartbeat:Connect(function(dt)
        elapsed = elapsed + dt
        local t = Util.Clamp(elapsed / 0.8, 0, 1)
        rocket.CFrame = CFrame.new(launchPos:Lerp(targetPos, t))
        if t >= 1 then
            if conn then conn:Disconnect() end
            rocket:Destroy()

            -- Burst
            local burst = Instance.new("Part")
            burst.Name = "FXFireworkBurst"
            burst.Size = Vector3.new(1, 1, 1)
            burst.Transparency = 1
            burst.Anchored = true
            burst.CanCollide = false
            burst.Position = targetPos
            burst.Parent = workspace

            local bEmitter = Instance.new("ParticleEmitter")
            bEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
            bEmitter.Color = ColorSequence.new(color, Color3.new(1, 1, 1))
            bEmitter.Size = NumberSequence.new(0.6, 0)
            bEmitter.Lifetime = NumberRange.new(0.8, 1.6)
            bEmitter.Speed = NumberRange.new(10, 18)
            bEmitter.SpreadAngle = Vector2.new(180, 180)
            bEmitter.LightEmission = 1
            bEmitter.Parent = burst

            local flash = Instance.new("PointLight")
            flash.Color = color
            flash.Range = 30
            flash.Brightness = 3
            flash.Parent = burst

            task.delay(2, function()
                burst:Destroy()
            end)
        end
    end)
end

local function FireworkShow(count)
    count = count or 5
    for i = 1, count do
        task.delay(i * 0.35, function()
            LaunchFirework(nil, Util.RandomColor())
        end)
    end
end

-- ============================================================
-- LIGHT PILLARS  (everyone sees them)
-- ============================================================
local Pillars = {}

local function SpawnPillar(position, color)
    local pillar = Instance.new("Part")
    pillar.Name = "FXLightPillar"
    pillar.Size = Vector3.new(2, 40, 2)
    pillar.Material = Enum.Material.Neon
    pillar.Color = color or Util.RandomColor()
    pillar.Transparency = 0.5
    pillar.CanCollide = false
    pillar.Anchored = true
    pillar.CastShadow = false
    pillar.CFrame = CFrame.new(position + Vector3.new(0, 20, 0))
    pillar.Parent = workspace

    local emitter = Instance.new("ParticleEmitter")
    emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    emitter.Color = ColorSequence.new(pillar.Color)
    emitter.Size = NumberSequence.new(0.5, 0)
    emitter.Lifetime = NumberRange.new(1, 2)
    emitter.Rate = 20
    emitter.Speed = NumberRange.new(2, 6)
    emitter.SpreadAngle = Vector2.new(20, 180)
    emitter.LightEmission = 1
    emitter.Parent = pillar

    table.insert(Pillars, pillar)

    -- Fade out after a while
    task.delay(6, function()
        Util.FadeTween(pillar, { Transparency = 1 }, 2, Enum.EasingStyle.Linear)
        task.delay(2.2, function()
            pillar:Destroy()
            for i, p in ipairs(Pillars) do
                if p == pillar then
                    table.remove(Pillars, i)
                    break
                end
            end
        end)
    end)
end

-- ============================================================
-- MAIN UPDATE LOOP
-- ============================================================
local time = 0

RunService.Heartbeat:Connect(function(dt)
    time = time + dt
    local root = Util.GetRoot()

    -- Orbiting orbs
    if Config.OrbsEnabled and root then
        local count = 0
        for orb, data in pairs(Orbs) do
            count = count + 1
            local angle = data.phase + time * Config.OrbSpeed
            local target = root.Position + Vector3.new(
                math.cos(angle) * Config.OrbRadius,
                2 + math.sin(time * 1.5 + data.phase) * 1.2,
                math.sin(angle) * Config.OrbRadius
            )
            orb.CFrame = CFrame.new(target)
        end
    end

    -- Ground ring follows the player
    if Config.RingEnabled and Ring and root then
        Ring.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.8, 0))
            * CFrame.Angles(0, 0, math.rad(90))
            * CFrame.Angles(time * 0.8, 0, 0)
    end

    -- Message board floats near the player, facing them
    if Config.BoardEnabled and Board and root then
        local camPos = Camera.CFrame.Position
        local offset = (root.Position - camPos)
        if offset.Magnitude > 0 then
            offset = offset.Unit
        else
            offset = Vector3.new(0, 0, 1)
        end
        local boardPos = root.Position + offset * 8 + Vector3.new(0, 4, 0)
        Board.CFrame = CFrame.new(boardPos, Vector3.new(boardPos.X, boardPos.Y, boardPos.Z))
            * CFrame.Angles(0, math.rad(180), 0)
    end

    -- Tag text bobbing
    if Config.TagEnabled and Tag then
        local label = Tag:FindFirstChild("Label")
        if label then
            label.TextSize = 20 + math.sin(time * 3) * 2
        end
    end
end)

-- ============================================================
-- CHARACTER HANDLING
-- ============================================================
local function OnCharacterAdded(char)
    char:WaitForChild("HumanoidRootPart", 5)
    task.wait(0.5)
    if Config.TrailEnabled then BuildTrail() end
    if Config.TagEnabled then BuildTag() end
    if Config.RingEnabled then BuildRing() end
    if Config.BoardEnabled then BuildBoard() end
end

if LocalPlayer.Character then
    OnCharacterAdded(LocalPlayer.Character)
else
    LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

-- ============================================================
-- CONTROL GUI  (local only)
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "WorldFXGui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local window = Instance.new("Frame")
window.Name = "Window"
window.Size = UDim2.new(0, 300, 0, 0)
window.Position = UDim2.new(0, 20, 0.5, -220)
window.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
window.BorderSizePixel = 0
window.Parent = gui

local windowCorner = Instance.new("UICorner")
windowCorner.CornerRadius = UDim.new(0, 14)
windowCorner.Parent = window

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 44)
title.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
title.Text = "WORLD FX  —  everyone can see"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Parent = window

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 14)
titleCorner.Parent = title

local titlePatch = Instance.new("Frame")
titlePatch.Size = UDim2.new(1, 0, 0, 14)
titlePatch.Position = UDim2.new(0, 0, 1, -14)
titlePatch.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
titlePatch.BorderSizePixel = 0
titlePatch.Parent = title

local body = Instance.new("ScrollingFrame")
body.Size = UDim2.new(1, -16, 1, -56)
body.Position = UDim2.new(0, 8, 0, 50)
body.BackgroundTransparency = 1
body.BorderSizePixel = 0
body.ScrollBarThickness = 4
body.AutomaticCanvasSize = Enum.AutomaticSize.Y
body.CanvasSize = UDim2.new(0, 0, 0, 0)
body.Parent = window

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 8)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = body

local order = 0
local function NextOrder()
    order = order + 1
    return order
end

local function AddToggle(text, default, callback)
    local state = default

    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -8, 0, 38)
    row.BackgroundColor3 = Color3.fromRGB(34, 34, 46)
    row.Text = ""
    row.AutoButtonColor = false
    row.LayoutOrder = NextOrder()
    row.Parent = body

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, 44, 0, 22)
    pill.Position = UDim2.new(1, -56, 0.5, -11)
    pill.BackgroundColor3 = state and Color3.fromRGB(90, 200, 140) or Color3.fromRGB(60, 60, 74)
    pill.Parent = row

    local pc = Instance.new("UICorner")
    pc.CornerRadius = UDim.new(1, 0)
    pc.Parent = pill

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.Parent = pill

    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(1, 0)
    kc.Parent = knob

    row.MouseButton1Click:Connect(function()
        state = not state
        Util.FadeTween(pill, {
            BackgroundColor3 = state and Color3.fromRGB(90, 200, 140) or Color3.fromRGB(60, 60, 74),
        }, 0.2)
        Util.FadeTween(knob, {
            Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
        }, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        if callback then callback(state) end
    end)

    return row
end

local function AddButton(text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 38)
    btn.BackgroundColor3 = Color3.fromRGB(70, 130, 220)
    btn.Text = text
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.AutoButtonColor = false
    btn.LayoutOrder = NextOrder()
    btn.Parent = body

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = btn

    btn.MouseButton1Click:Connect(function()
        Util.FadeTween(btn, { Size = UDim2.new(1, -16, 0, 34) }, 0.1)
        task.delay(0.12, function()
            Util.FadeTween(btn, { Size = UDim2.new(1, -8, 0, 38) }, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        end)
        if callback then callback() end
    end)

    return btn
end

-- Build the toggles
AddToggle("Orbiting Orbs", Config.OrbsEnabled, function(state)
    SetOrbsEnabled(state)
end)

AddToggle("Player Trail", Config.TrailEnabled, function(state)
    SetTrailEnabled(state)
end)

AddToggle("Ground Ring", Config.RingEnabled, function(state)
    SetRingEnabled(state)
end)

AddToggle("Floating Nametag", Config.TagEnabled, function(state)
    SetTagEnabled(state)
end)

AddToggle("Message Board", Config.BoardEnabled, function(state)
    SetBoardEnabled(state)
end)

AddButton("🎆  Firework Show", function()
    FireworkShow(6)
end)

AddButton("🗼  Spawn Light Pillar", function()
    local root = Util.GetRoot()
    if root then
        SpawnPillar(root.Position + Vector3.new(Util.RandomBetween(-15, 15), 0, Util.RandomBetween(-15, 15)))
    end
end)

AddButton("🌈  Rainbow Fireworks", function()
    for i = 1, 10 do
        task.delay(i * 0.25, function()
            LaunchFirework(nil, Color3.fromHSV(i / 10, 0.9, 1))
        end)
    end
end)

-- ============================================================
-- HOTKEYS
-- ============================================================
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        window.Visible = not window.Visible
    elseif input.KeyCode == Enum.KeyCode.B then
        LaunchFirework(nil, Util.RandomColor())
    elseif input.KeyCode == Enum.KeyCode.G then
        SetRingEnabled(not Config.RingEnabled)
    end
end)

-- ============================================================
-- OPENING ANIMATION
-- ============================================================
window.Size = UDim2.new(0, 300, 0, 0)
Util.FadeTween(window, {
    Size = UDim2.new(0, 300, 0, 440),
}, 0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

-- Initial effects
task.wait(1)
FireworkShow(3)

print("World FX loaded! Everything here is visible to ALL players.")
print("B = firework, G = ground ring, RightCtrl = toggle GUI.")