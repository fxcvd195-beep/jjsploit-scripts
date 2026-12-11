--[[
    ============================================================
       UNANCHOR FX  —  Fancy Animated Physics Playground
    ============================================================
    Grabs every unanchored object in the workspace and makes it
    do fancy animated things: float, orbit, spin, explode,
    magnet, rain, dance, shield and more.

    Load with:
    loadstring(game:HttpGet("https://raw.githubusercontent.com/fxcvd195-beep/jjsploit-scripts/main/UnanchorFX.lua"))()

    Controls:
      RightCtrl  - toggle UI
      K          - cycle modes
      X          - explode burst
      Z          - reset all objects
    ============================================================
]]

-- ============================================================
-- SERVICES
-- ============================================================
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local Debris            = game:GetService("Debris")
local Lighting          = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Mouse       = LocalPlayer:GetMouse()
local Camera      = workspace.CurrentCamera

-- ============================================================
-- CONFIG
-- ============================================================
local Config = {
    Mode            = "Float",
    MaxObjects      = 500,
    FloatHeight     = 6,
    FloatSpeed      = 1.2,
    OrbitRadius     = 14,
    OrbitSpeed      = 0.8,
    SpinSpeed       = 4,
    ExplodePower    = 60,
    MagnetStrength  = 40,
    RainInterval    = 0.15,
    DanceSpeed      = 2,
    ShieldRadius    = 10,
    RainbowSpeed    = 0.5,
    TrailEnabled    = true,
    ParticleEnabled = true,
    Theme           = "Ocean",
}

local THEMES = {
    Ocean = {
        Accent  = Color3.fromRGB(60, 140, 220),
        Accent2 = Color3.fromRGB(90, 220, 200),
        BG      = Color3.fromRGB(18, 22, 32),
        BG2     = Color3.fromRGB(26, 32, 46),
        Text    = Color3.fromRGB(235, 240, 250),
    },
    Sunset = {
        Accent  = Color3.fromRGB(240, 110, 80),
        Accent2 = Color3.fromRGB(250, 190, 90),
        BG      = Color3.fromRGB(30, 20, 26),
        BG2     = Color3.fromRGB(44, 28, 36),
        Text    = Color3.fromRGB(250, 238, 232),
    },
    Toxic = {
        Accent  = Color3.fromRGB(110, 220, 80),
        Accent2 = Color3.fromRGB(200, 250, 90),
        BG      = Color3.fromRGB(18, 26, 20),
        BG2     = Color3.fromRGB(26, 38, 28),
        Text    = Color3.fromRGB(235, 248, 235),
    },
    Grape = {
        Accent  = Color3.fromRGB(160, 90, 230),
        Accent2 = Color3.fromRGB(230, 120, 200),
        BG      = Color3.fromRGB(24, 18, 32),
        BG2     = Color3.fromRGB(34, 26, 46),
        Text    = Color3.fromRGB(240, 232, 250),
    },
    Mono = {
        Accent  = Color3.fromRGB(200, 200, 210),
        Accent2 = Color3.fromRGB(140, 140, 155),
        BG      = Color3.fromRGB(20, 20, 22),
        BG2     = Color3.fromRGB(30, 30, 34),
        Text    = Color3.fromRGB(240, 240, 242),
    },
}

local MODES = {
    "Float",
    "Orbit",
    "Spin",
    "Explode",
    "Magnet",
    "Rain",
    "Dance",
    "Shield",
    "Off",
}

-- ============================================================
-- UTILITIES
-- ============================================================
local Util = {}

function Util.Clamp(v, a, b)
    return math.max(a, math.min(b, v))
end

function Util.Lerp(a, b, t)
    return a + (b - a) * t
end

function Util.RandomBetween(a, b)
    return a + math.random() * (b - a)
end

function Util.RandomSign()
    return math.random() < 0.5 and -1 or 1
end

function Util.RandomColor3()
    return Color3.fromRGB(
        math.random(0, 255),
        math.random(0, 255),
        math.random(0, 255)
    )
end

function Util.HSVToRGB(h, s, v)
    return Color3.fromHSV(h % 1, s, v)
end

function Util.FadeTween(obj, props, time, style, dir)
    local info = TweenInfo.new(
        time or 0.3,
        style or Enum.EasingStyle.Quad,
        dir or Enum.EasingDirection.Out
    )
    local tween = TweenService:Create(obj, info, props)
    tween:Play()
    return tween
end

function Util.CleanName(name)
    if #name > 18 then
        return name:sub(1, 15) .. "..."
    end
    return name
end

-- ============================================================
-- NOTIFICATIONS (animated)
-- ============================================================
local Notifications = {}
do
    local holder = Instance.new("ScreenGui")
    holder.Name = "UnanchorFXNotifications"
    holder.ResetOnSpawn = false
    holder.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    holder.DisplayOrder = 50
    holder.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 8)
    list.HorizontalAlignment = Enum.HorizontalAlignment.Right
    list.VerticalAlignment = Enum.VerticalAlignment.Bottom
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = holder

    local pad = Instance.new("UIPadding")
    pad.PaddingRight = UDim.new(0, 14)
    pad.PaddingBottom = UDim.new(0, 14)
    pad.Parent = holder

    local order = 0

    function Notifications.Send(text, accentColor, duration)
        accentColor = accentColor or THEMES[Config.Theme].Accent
        duration = duration or 3
        order = order + 1

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 0, 0, 40)
        frame.BackgroundColor3 = THEMES[Config.Theme].BG2
        frame.BorderSizePixel = 0
        frame.LayoutOrder = order
        frame.Parent = holder

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 10)
        corner.Parent = frame

        local stroke = Instance.new("UIStroke")
        stroke.Color = accentColor
        stroke.Thickness = 1.5
        stroke.Transparency = 0.3
        stroke.Parent = frame

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(0, 4, 1, -12)
        bar.Position = UDim2.new(0, 6, 0, 6)
        bar.BackgroundColor3 = accentColor
        bar.BorderSizePixel = 0
        bar.Parent = frame
        local barCorner = Instance.new("UICorner")
        barCorner.CornerRadius = UDim.new(1, 0)
        barCorner.Parent = bar

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -26, 1, 0)
        label.Position = UDim2.new(0, 18, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = THEMES[Config.Theme].Text
        label.Font = Enum.Font.Gotham
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.Parent = frame

        local width = math.clamp(label.TextBounds.X + 34, 140, 340)

        -- Slide in
        frame.BackgroundTransparency = 1
        label.TextTransparency = 1
        Util.FadeTween(frame, {
            Size = UDim2.new(0, width, 0, 40),
            BackgroundTransparency = 0,
        }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        Util.FadeTween(label, { TextTransparency = 0 }, 0.3)

        -- Progress bar shrink
        local progress = Instance.new("Frame")
        progress.Size = UDim2.new(1, 0, 0, 2)
        progress.Position = UDim2.new(0, 0, 1, -2)
        progress.BackgroundColor3 = accentColor
        progress.BackgroundTransparency = 0.4
        progress.BorderSizePixel = 0
        progress.Parent = frame

        local progTween = TweenService:Create(progress, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
            Size = UDim2.new(0, 0, 0, 2),
        })
        progTween:Play()

        -- Slide out
        task.delay(duration, function()
            local out = Util.FadeTween(frame, {
                Size = UDim2.new(0, 0, 0, 40),
                BackgroundTransparency = 1,
            }, 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            Util.FadeTween(label, { TextTransparency = 1 }, 0.25)
            out.Completed:Once(function()
                frame:Destroy()
            end)
        end)
    end
end

-- ============================================================
-- OBJECT REGISTRY
-- ============================================================
local Registry = {}
Registry.Objects = {}       -- [BasePart] = data
Registry.Count = 0

local OriginalStates = {}   -- [BasePart] = {CFrame, Color, Material, Transparency}

function Registry.Register(part)
    if Registry.Objects[part] then return end
    if part.Anchored then return end
    if Registry.Count >= Config.MaxObjects then return end
    if not part:IsA("BasePart") then return end

    Registry.Count = Registry.Count + 1

    OriginalStates[part] = {
        CFrame = part.CFrame,
        Color = part.Color,
        Material = part.Material,
        Transparency = part.Transparency,
        CanCollide = part.CanCollide,
        Size = part.Size,
    }

    Registry.Objects[part] = {
        part = part,
        seed = math.random() * 100,
        phase = math.random() * math.pi * 2,
        orbitAngle = math.random() * math.pi * 2,
        spinAxis = Vector3.new(
            math.random() - 0.5,
            math.random() - 0.5,
            math.random() - 0.5
        ).Unit,
        velocity = Vector3.zero,
        homeCFrame = part.CFrame,
        hue = math.random(),
    }
end

function Registry.Unregister(part)
    local data = Registry.Objects[part]
    if not data then return end
    Registry.Objects[part] = nil
    Registry.Count = Registry.Count - 1
end

function Registry.Clear()
    for part in pairs(Registry.Objects) do
        if part.Parent then
            Registry.Unregister(part)
        end
    end
end

function Registry.Scan()
    Registry.Clear()
    local count = 0
    for _, obj in ipairs(workspace:GetDescendants()) do
        if count >= Config.MaxObjects then break end
        if obj:IsA("BasePart") and not obj.Anchored then
            -- Skip player characters and effects
            local parent = obj.Parent
            local skip = false
            while parent do
                if parent:IsA("Accessory") or parent:IsA("Humanoid") then
                    skip = true
                    break
                end
                parent = parent.Parent
            end
            if not skip then
                Registry.Register(obj)
                count = count + 1
            end
        end
    end
    return count
end

function Registry.RestoreAll()
    for part, data in pairs(Registry.Objects) do
        if part.Parent then
            local orig = OriginalStates[part]
            if orig then
                part.CFrame = orig.CFrame
                part.Color = orig.Color
                part.Material = orig.Material
                part.Transparency = orig.Transparency
                part.CanCollide = orig.CanCollide
            end
        end
    end
end

-- Watch for new unanchored parts appearing
workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("BasePart") and not obj.Anchored then
        task.wait()
        Registry.Register(obj)
    end
end)

-- ============================================================
-- EFFECTS: trails + particles per object
-- ============================================================
local Effects = {}

function Effects.AttachTrail(part)
    if not Config.TrailEnabled then return end
    if part:FindFirstChild("FXTrail") then return end

    local attachment0 = Instance.new("Attachment")
    attachment0.Name = "FXTrail"
    attachment0.Position = Vector3.new(0, part.Size.Y / 2, 0)
    attachment0.Parent = part

    local attachment1 = Instance.new("Attachment")
    attachment1.Name = "FXTrail1"
    attachment1.Position = Vector3.new(0, -part.Size.Y / 2, 0)
    attachment1.Parent = part

    local trail = Instance.new("Trail")
    trail.Attachment0 = attachment0
    trail.Attachment1 = attachment1
    trail.Lifetime = 0.5
    trail.LightEmission = 0.6
    trail.LightInfluence = 0
    trail.Transparency = NumberSequence.new(0.4, 1)
    trail.Color = ColorSequence.new(THEMES[Config.Theme].Accent)
    trail.WidthScale = NumberSequence.new(0.8, 0)
    trail.Parent = part
end

function Effects.RemoveTrail(part)
    local t = part:FindFirstChild("FXTrail")
    if t then t:Destroy() end
    local t1 = part:FindFirstChild("FXTrail1")
    if t1 then t1:Destroy() end
end

function Effects.BurstParticles(position, color, amount)
    if not Config.ParticleEnabled then return end

    local att = Instance.new("Attachment")
    att.Position = Vector3.zero
    att.Parent = workspace:FindFirstChild("FXParticles") or (function()
        local f = Instance.new("Folder")
        f.Name = "FXParticles"
        f.Parent = workspace
        return f
    end)()
    att.WorldCFrame = CFrame.new(position)

    local p = Instance.new("ParticleEmitter")
    p.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    p.Color = ColorSequence.new(color)
    p.Size = NumberSequence.new(
        Util.RandomBetween(0.3, 0.6),
        0
    )
    p.Lifetime = NumberRange.new(0.4, 0.9)
    p.Speed = NumberRange.new(6, 14)
    p.SpreadAngle = Vector2.new(180, 180)
    p.LightEmission = 0.8
    p.RotSpeed = NumberRange.new(-90, 90)
    p.Parent = att

    p:Emit(amount or 12)

    Debris:AddItem(att, 1.2)
end

-- ============================================================
-- MODE IMPLEMENTATIONS
-- ============================================================
local ModeFX = {}

-- ----- FLOAT -----
function ModeFX.Float(data, dt, time)
    local part = data.part
    local target = data.homeCFrame.Position + Vector3.new(
        math.sin(time * Config.FloatSpeed + data.phase) * 1.5,
        Config.FloatHeight + math.sin(time * Config.FloatSpeed * 0.7 + data.seed) * 1.2,
        math.cos(time * Config.FloatSpeed + data.phase) * 1.5
    )

    local current = part.Position
    local desired = target
    local alpha = 1 - math.exp(-dt * 3)
    local newPos = current:Lerp(desired, alpha)

    local targetCFrame = CFrame.new(newPos) * CFrame.Angles(
        math.sin(time * 0.5 + data.seed) * 0.15,
        time * 0.3 + data.phase,
        math.cos(time * 0.5 + data.seed) * 0.15
    )

    part.CFrame = part.CFrame:Lerp(targetCFrame, alpha)
end

-- ----- ORBIT -----
function ModeFX.Orbit(data, dt, time)
    local part = data.part
    local center = LocalPlayer.Character
        and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        and LocalPlayer.Character.HumanoidRootPart.Position
        or Vector3.zero

    data.orbitAngle = data.orbitAngle + dt * Config.OrbitSpeed * (0.5 + data.seed * 0.01)

    local radius = Config.OrbitRadius + math.sin(data.seed) * 4
    local height = math.sin(time * 0.8 + data.phase) * 3

    local target = center + Vector3.new(
        math.cos(data.orbitAngle) * radius,
        4 + height,
        math.sin(data.orbitAngle) * radius
    )

    local alpha = 1 - math.exp(-dt * 4)
    part.CFrame = part.CFrame:Lerp(CFrame.new(part.Position, center) * CFrame.new(0, 0, 0), alpha)
    part.CFrame = CFrame.new(
        part.Position:Lerp(target, alpha),
        center
    )
end

-- ----- SPIN -----
function ModeFX.Spin(data, dt, time)
    local part = data.part
    local speed = Config.SpinSpeed * (0.5 + data.seed * 0.02)

    local spinCFrame = CFrame.Angles(
        data.spinAxis.X * speed * dt,
        data.spinAxis.Y * speed * dt,
        data.spinAxis.Z * speed * dt
    )

    part.CFrame = part.CFrame * spinCFrame

    -- Gentle hover so they don't fall
    local target = data.homeCFrame.Position + Vector3.new(0, Config.FloatHeight * 0.5, 0)
    local alpha = 1 - math.exp(-dt * 2)
    local newPos = part.Position:Lerp(target, alpha * 0.3)
    part.CFrame = CFrame.new(newPos) * (part.CFrame - part.CFrame.Position)
end

-- ----- EXPLODE (one-shot burst) -----
function ModeFX.ExplodeBurst()
    local center = LocalPlayer.Character
        and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        and LocalPlayer.Character.HumanoidRootPart.Position
        or Vector3.zero

    for _, data in pairs(Registry.Objects) do
        local part = data.part
        if part.Parent then
            local dir = (part.Position - center)
            if dir.Magnitude < 0.5 then
                dir = Vector3.new(math.random() - 0.5, 1, math.random() - 0.5)
            end
            dir = dir.Unit

            data.velocity = dir * Config.ExplodePower * Util.RandomBetween(0.6, 1.4)
            data.velocity = data.velocity + Vector3.new(0, 20, 0)

            Effects.BurstParticles(part.Position, Util.RandomColor3(), 6)
        end
    end

    Notifications.Send("BOOM! " .. Registry.Count .. " objects launched", THEMES[Config.Theme].Accent2)
end

-- Physics-driven mode: applies stored velocity with gravity
function ModeFX.Physics(data, dt)
    local part = data.part
    if data.velocity.Magnitude < 0.1 then return end

    data.velocity = data.velocity + Vector3.new(0, -90 * dt, 0)
    data.velocity = data.velocity * (1 - dt * 0.4)

    local delta = data.velocity * dt
    local newPos = part.Position + delta

    -- Bounce off floor
    local floorY = 1
    if newPos.Y < floorY then
        newPos = Vector3.new(newPos.X, floorY, newPos.Z)
        data.velocity = Vector3.new(data.velocity.X * 0.7, math.abs(data.velocity.Y) * 0.5, data.velocity.Z * 0.7)
        if data.velocity.Magnitude < 2 then
            data.velocity = Vector3.zero
        end
    end

    part.CFrame = part.CFrame + delta
    part.CFrame = CFrame.new(newPos) * (part.CFrame - part.CFrame.Position)
end

-- ----- MAGNET -----
function ModeFX.Magnet(data, dt, time)
    local part = data.part
    local center = LocalPlayer.Character
        and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        and LocalPlayer.Character.HumanoidRootPart.Position
        or Vector3.zero

    local toCenter = center - part.Position
    local dist = toCenter.Magnitude

    if dist > 1 then
        local pull = toCenter.Unit * Config.MagnetStrength * dt
        local swirl = toCenter:Cross(Vector3.yAxis).Unit * math.sin(time + data.seed) * 8 * dt
        data.velocity = data.velocity * (1 - dt * 2) + pull + swirl
    end

    if data.velocity.Magnitude > 0.1 then
        part.CFrame = CFrame.new(part.Position + data.velocity * dt)
            * (part.CFrame - part.CFrame.Position)
    end

    -- Orbit tightly when close
    if dist < 3 then
        data.orbitAngle = data.orbitAngle + dt * 3
        local target = center + Vector3.new(
            math.cos(data.orbitAngle) * 2.5,
            math.sin(time * 2 + data.phase) * 1.5,
            math.sin(data.orbitAngle) * 2.5
        )
        local alpha = 1 - math.exp(-dt * 6)
        part.CFrame = CFrame.new(part.Position:Lerp(target, alpha))
            * (part.CFrame - part.CFrame.Position)
    end
end

-- ----- RAIN -----
local rainTimer = 0
function ModeFX.Rain(data, dt, time)
    local part = data.part
    local target = data.homeCFrame.Position + Vector3.new(0, 25, 0)

    local alpha = 1 - math.exp(-dt * 1.5)
    local newPos = part.Position:Lerp(target, alpha * 0.5)

    if newPos.Y > target.Y - 1 then
        -- Falling
        data.velocity = data.velocity + Vector3.new(0, -60 * dt, 0)
        newPos = newPos + data.velocity * dt
        if newPos.Y <= data.homeCFrame.Position.Y then
            newPos = data.homeCFrame.Position
            data.velocity = Vector3.zero
            Effects.BurstParticles(newPos, THEMES[Config.Theme].Accent2, 4)
        end
    end

    part.CFrame = CFrame.new(newPos)
        * CFrame.Angles(0, time * 2 + data.phase, 0)
end

-- ----- DANCE -----
function ModeFX.Dance(data, dt, time)
    local part = data.part
    local speed = Config.DanceSpeed

    local bounce = math.abs(math.sin(time * speed + data.phase)) * 3
    local sway = math.sin(time * speed * 0.5 + data.seed) * 0.6
    local twist = math.sin(time * speed + data.phase) * 0.8

    local target = data.homeCFrame.Position + Vector3.new(sway, bounce, 0)
    local alpha = 1 - math.exp(-dt * 5)

    local targetCFrame = CFrame.new(target)
        * CFrame.Angles(twist * 0.3, twist, sway * 0.5)

    part.CFrame = part.CFrame:Lerp(targetCFrame, alpha)
end

-- ----- SHIELD -----
function ModeFX.Shield(data, dt, time)
    local part = data.part
    local center = LocalPlayer.Character
        and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        and LocalPlayer.Character.HumanoidRootPart.Position
        or Vector3.zero

    -- Distribute objects on a sphere around the player
    local golden = math.pi * (3 - math.sqrt(5))
    local index = data.seed * 1000 % Registry.Count
    local y = 1 - (index / math.max(Registry.Count, 1)) * 2
    local radiusAtY = math.sqrt(math.max(0, 1 - y * y))
    local theta = golden * index

    local dir = Vector3.new(
        math.cos(theta) * radiusAtY,
        y,
        math.sin(theta) * radiusAtY
    )

    local target = center + dir * Config.ShieldRadius
        + Vector3.new(0, math.sin(time * 1.5 + data.phase) * 0.5, 0)

    local alpha = 1 - math.exp(-dt * 3)
    part.CFrame = CFrame.new(part.Position:Lerp(target, alpha), center)
end

-- ============================================================
-- RAINBOW COLOR CYCLER
-- ============================================================
local RainbowEnabled = false

local function RainbowStep(dt)
    if not RainbowEnabled then return end
    for _, data in pairs(Registry.Objects) do
        local part = data.part
        if part.Parent then
            data.hue = (data.hue + dt * Config.RainbowSpeed) % 1
            part.Color = Util.HSVToRGB(data.hue, 0.75, 1)
        end
    end
end

-- ============================================================
-- MAIN UPDATE LOOP
-- ============================================================
local lastTime = os.clock()

local function Update()
    local now = os.clock()
    local dt = math.min(now - lastTime, 0.1)
    lastTime = now
    local time = now

    local mode = Config.Mode

    for _, data in pairs(Registry.Objects) do
        local part = data.part
        if not part.Parent then
            Registry.Unregister(part)
        else
            if mode == "Float" then
                ModeFX.Float(data, dt, time)
            elseif mode == "Orbit" then
                ModeFX.Orbit(data, dt, time)
            elseif mode == "Spin" then
                ModeFX.Spin(data, dt, time)
            elseif mode == "Explode" then
                ModeFX.Physics(data, dt)
            elseif mode == "Magnet" then
                ModeFX.Magnet(data, dt, time)
            elseif mode == "Rain" then
                ModeFX.Rain(data, dt, time)
            elseif mode == "Dance" then
                ModeFX.Dance(data, dt, time)
            elseif mode == "Shield" then
                ModeFX.Shield(data, dt, time)
            end
        end
    end

    RainbowStep(dt)
end

RunService.Heartbeat:Connect(Update)

-- ============================================================
-- UI
-- ============================================================
local UI = {}

local gui = Instance.new("ScreenGui")
gui.Name = "UnanchorFX"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local window = Instance.new("Frame")
window.Size = UDim2.new(0, 620, 0, 440)
window.Position = UDim2.new(0.5, -310, 0.5, -220)
window.BackgroundColor3 = THEMES[Config.Theme].BG
window.BorderSizePixel = 0
window.Active = true
window.Draggable = true
window.Parent = gui

local windowCorner = Instance.new("UICorner")
windowCorner.CornerRadius = UDim.new(0, 14)
windowCorner.Parent = window

local windowStroke = Instance.new("UIStroke")
windowStroke.Color = THEMES[Config.Theme].Accent
windowStroke.Thickness = 1.5
windowStroke.Transparency = 0.5
windowStroke.Parent = window

-- Animated gradient overlay on the title bar
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 46)
titleBar.BackgroundColor3 = THEMES[Config.Theme].BG2
titleBar.BorderSizePixel = 0
titleBar.Parent = window

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 14)
titleCorner.Parent = titleBar

local titlePatch = Instance.new("Frame")
titlePatch.Size = UDim2.new(1, 0, 0, 14)
titlePatch.Position = UDim2.new(0, 0, 1, -14)
titlePatch.BackgroundColor3 = THEMES[Config.Theme].BG2
titlePatch.BorderSizePixel = 0
titlePatch.Parent = titleBar

local titleGradient = Instance.new("UIGradient")
titleGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, THEMES[Config.Theme].Accent),
    ColorSequenceKeypoint.new(0.5, THEMES[Config.Theme].Accent2),
    ColorSequenceKeypoint.new(1, THEMES[Config.Theme].Accent),
})
titleGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.85),
    NumberSequenceKeypoint.new(0.5, 0.6),
    NumberSequenceKeypoint.new(1, 0.85),
})
titleGradient.Parent = titleBar

-- Animate the gradient sliding across
task.spawn(function()
    while gui.Parent do
        TweenService:Create(titleGradient, TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            Offset = Vector2.new(1, 0),
        }):Play()
        task.wait(4)
        TweenService:Create(titleGradient, TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            Offset = Vector2.new(0, 0),
        }):Play()
        task.wait(4)
    end
end)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -120, 1, 0)
title.Position = UDim2.new(0, 16, 0, 0)
title.BackgroundTransparency = 1
title.Text = "✦ UNANCHOR FX ✦"
title.TextColor3 = THEMES[Config.Theme].Text
title.Font = Enum.Font.GothamBlack
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -120, 0, 12)
subtitle.Position = UDim2.new(0, 17, 0, 30)
subtitle.BackgroundTransparency = 1
subtitle.Text = "fancy animated physics playground"
subtitle.TextColor3 = THEMES[Config.Theme].Accent2
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 11
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.TextTransparency = 0.2
subtitle.Parent = titleBar

local statsLabel = Instance.new("TextLabel")
statsLabel.Size = UDim2.new(0, 150, 1, 0)
statsLabel.Position = UDim2.new(1, -190, 0, 0)
statsLabel.BackgroundTransparency = 1
statsLabel.Text = "Objects: 0"
statsLabel.TextColor3 = THEMES[Config.Theme].Text
statsLabel.Font = Enum.Font.Gotham
statsLabel.TextSize = 12
statsLabel.TextXAlignment = Enum.TextXAlignment.Right
statsLabel.TextTransparency = 0.2
statsLabel.Parent = titleBar

local hideButton = Instance.new("TextButton")
hideButton.Size = UDim2.new(0, 30, 0, 30)
hideButton.Position = UDim2.new(1, -40, 0, 8)
hideButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
hideButton.BackgroundTransparency = 0.85
hideButton.Text = "–"
hideButton.TextColor3 = THEMES[Config.Theme].Text
hideButton.Font = Enum.Font.GothamBold
hideButton.TextSize = 18
hideButton.Parent = titleBar
local hideCorner = Instance.new("UICorner")
hideCorner.CornerRadius = UDim.new(0, 8)
hideCorner.Parent = hideButton

local UIHidden = false
hideButton.MouseButton1Click:Connect(function()
    UIHidden = not UIHidden
    if UIHidden then
        Util.FadeTween(window, {
            Size = UDim2.new(0, 620, 0, 0),
        }, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.wait(0.3)
        window.Visible = false
    else
        window.Visible = true
        window.Size = UDim2.new(0, 620, 0, 0)
        Util.FadeTween(window, {
            Size = UDim2.new(0, 620, 0, 440),
        }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end
end)

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        hideButton.MouseButton1Click:Fire()
    elseif input.KeyCode == Enum.KeyCode.K then
        -- Cycle modes
        local idx = table.find(MODES, Config.Mode) or 1
        idx = idx % #MODES + 1
        UI.SetMode(MODES[idx])
    elseif input.KeyCode == Enum.KeyCode.X then
        ModeFX.ExplodeBurst()
    elseif input.KeyCode == Enum.KeyCode.Z then
        Registry.RestoreAll()
        Notifications.Send("All objects restored")
    end
end)

-- Hover effect helper
local function HoverEffect(button, upColor, hoverColor)
    button.MouseEnter:Connect(function()
        Util.FadeTween(button, { BackgroundColor3 = hoverColor }, 0.15)
    end)
    button.MouseLeave:Connect(function()
        Util.FadeTween(button, { BackgroundColor3 = upColor }, 0.15)
    end)
end

-- ============================================================
-- MODE BUTTON GRID
-- ============================================================
local modeGrid = Instance.new("Frame")
modeGrid.Size = UDim2.new(1, -24, 0, 108)
modeGrid.Position = UDim2.new(0, 12, 0, 58)
modeGrid.BackgroundTransparency = 1
modeGrid.Parent = window

local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize = UDim2.new(0, 112, 0, 30)
gridLayout.CellPadding = UDim2.new(0, 8, 0, 8)
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.Parent = modeGrid

local modeButtons = {}

local function CreateModeButton(mode, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 112, 0, 30)
    btn.BackgroundColor3 = THEMES[Config.Theme].BG2
    btn.Text = mode
    btn.TextColor3 = THEMES[Config.Theme].Text
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.AutoButtonColor = false
    btn.LayoutOrder = order
    btn.Parent = modeGrid

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = btn

    local s = Instance.new("UIStroke")
    s.Color = THEMES[Config.Theme].Accent
    s.Thickness = 1
    s.Transparency = 1
    s.Parent = btn

    HoverEffect(btn, THEMES[Config.Theme].BG2, Color3.fromRGB(
        THEMES[Config.Theme].BG2.R * 255 * 1.4,
        THEMES[Config.Theme].BG2.G * 255 * 1.4,
        THEMES[Config.Theme].BG2.B * 255 * 1.4
    ))

    modeButtons[mode] = { button = btn, stroke = s }
    return btn
end

function UI.SetMode(mode)
    Config.Mode = mode
    for m, data in pairs(modeButtons) do
        if m == mode then
            data.button.BackgroundColor3 = THEMES[Config.Theme].Accent
            data.button.TextColor3 = Color3.new(1, 1, 1)
            data.stroke.Transparency = 0
            -- Pulse animation
            data.button.Size = UDim2.new(0, 118, 0, 33)
            Util.FadeTween(data.button, {
                Size = UDim2.new(0, 112, 0, 30),
            }, 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        else
            data.button.BackgroundColor3 = THEMES[Config.Theme].BG2
            data.button.TextColor3 = THEMES[Config.Theme].Text
            data.stroke.Transparency = 1
        end
    end

    if mode == "Explode" then
        ModeFX.ExplodeBurst()
    elseif mode == "Off" then
        Registry.RestoreAll()
    end

    Notifications.Send("Mode: " .. mode, THEMES[Config.Theme].Accent)
end

for i, mode in ipairs(MODES) do
    local btn = CreateModeButton(mode, i)
    btn.MouseButton1Click:Connect(function()
        UI.SetMode(mode)
    end)
end

-- ============================================================
-- SETTINGS PANEL (sliders + toggles)
-- ============================================================
local settingsFrame = Instance.new("ScrollingFrame")
settingsFrame.Size = UDim2.new(1, -24, 1, -190)
settingsFrame.Position = UDim2.new(0, 12, 0, 178)
settingsFrame.BackgroundTransparency = 1
settingsFrame.BorderSizePixel = 0
settingsFrame.ScrollBarThickness = 4
settingsFrame.ScrollBarImageColor3 = THEMES[Config.Theme].Accent
settingsFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
settingsFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
settingsFrame.Parent = window

local settingsList = Instance.new("UIListLayout")
settingsList.Padding = UDim.new(0, 8)
settingsList.SortOrder = Enum.SortOrder.LayoutOrder
settingsList.Parent = settingsFrame

local settingOrder = 0

local function NextOrder()
    settingOrder = settingOrder + 1
    return settingOrder
end

local function AddSlider(text, min, max, default, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 48)
    row.BackgroundColor3 = THEMES[Config.Theme].BG2
    row.BorderSizePixel = 0
    row.LayoutOrder = NextOrder()
    row.Parent = settingsFrame

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 0, 22)
    lbl.Position = UDim2.new(0, 10, 0, 3)
    lbl.BackgroundTransparency = 1
    lbl.Text = text .. ":  " .. tostring(default)
    lbl.TextColor3 = THEMES[Config.Theme].Text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local track = Instance.new("TextButton")
    track.Size = UDim2.new(1, -20, 0, 8)
    track.Position = UDim2.new(0, 10, 0, 30)
    track.BackgroundColor3 = Color3.fromRGB(50, 50, 62)
    track.Text = ""
    track.AutoButtonColor = false
    track.Parent = row

    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(1, 0)
    tc.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = THEMES[Config.Theme].Accent
    fill.BorderSizePixel = 0
    fill.Parent = track

    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(1, 0)
    fc.Parent = fill

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = track
    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(1, 0)
    kc.Parent = knob

    local dragging = false

    local function update(inputPos)
        local x = Util.Clamp((inputPos.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local value = min + (max - min) * x
        if max - min > 20 then
            value = math.floor(value + 0.5)
        else
            value = math.floor(value * 10 + 0.5) / 10
        end
        fill.Size = UDim2.new(x, 0, 1, 0)
        knob.Position = UDim2.new(x, 0, 0.5, 0)
        lbl.Text = text .. ":  " .. tostring(value)
        if callback then callback(value) end
    end

    track.MouseButton1Down:Connect(function()
        dragging = true
        update(Vector2.new(Mouse.X, Mouse.Y))
    end)

    Mouse.Move:Connect(function()
        if dragging then
            update(Vector2.new(Mouse.X, Mouse.Y))
        end
    end)

    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    return row
end

local function AddToggle(text, default, callback)
    local state = default

    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -8, 0, 40)
    row.BackgroundColor3 = THEMES[Config.Theme].BG2
    row.Text = ""
    row.AutoButtonColor = false
    row.LayoutOrder = NextOrder()
    row.Parent = settingsFrame

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = THEMES[Config.Theme].Text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, 40, 0, 20)
    pill.Position = UDim2.new(1, -52, 0.5, -10)
    pill.BackgroundColor3 = state and THEMES[Config.Theme].Accent or Color3.fromRGB(55, 55, 68)
    pill.Parent = row
    local pc = Instance.new("UICorner")
    pc.CornerRadius = UDim.new(1, 0)
    pc.Parent = pill

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 16, 0, 16)
    dot.Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    dot.BackgroundColor3 = Color3.new(1, 1, 1)
    dot.Parent = pill
    local dc = Instance.new("UICorner")
    dc.CornerRadius = UDim.new(1, 0)
    dc.Parent = dot

    HoverEffect(row, THEMES[Config.Theme].BG2, Color3.fromRGB(
        THEMES[Config.Theme].BG2.R * 255 * 1.3,
        THEMES[Config.Theme].BG2.G * 255 * 1.3,
        THEMES[Config.Theme].BG2.B * 255 * 1.3
    ))

    row.MouseButton1Click:Connect(function()
        state = not state
        Util.FadeTween(pill, {
            BackgroundColor3 = state and THEMES[Config.Theme].Accent or Color3.fromRGB(55, 55, 68),
        }, 0.2)
        Util.FadeTween(dot, {
            Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
        }, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        if callback then callback(state) end
    end)

    return row
end

local function AddButton(text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 38)
    btn.BackgroundColor3 = THEMES[Config.Theme].Accent
    btn.Text = text
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.AutoButtonColor = false
    btn.LayoutOrder = NextOrder()
    btn.Parent = settingsFrame

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = btn

    HoverEffect(btn, THEMES[Config.Theme].Accent, THEMES[Config.Theme].Accent2)

    btn.MouseButton1Click:Connect(function()
        -- Press animation
        btn.Size = UDim2.new(1, -16, 0, 34)
        Util.FadeTween(btn, {
            Size = UDim2.new(1, -8, 0, 38),
        }, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        if callback then callback() end
    end)

    return btn
end

-- ============================================================
-- BUILD SETTINGS
-- ============================================================
AddSlider("Float Height", 2, 30, Config.FloatHeight, function(v)
    Config.FloatHeight = v
end)

AddSlider("Float Speed", 0.2, 5, Config.FloatSpeed, function(v)
    Config.FloatSpeed = v
end)

AddSlider("Orbit Radius", 4, 40, Config.OrbitRadius, function(v)
    Config.OrbitRadius = v
end)

AddSlider("Orbit Speed", 0.1, 4, Config.OrbitSpeed, function(v)
    Config.OrbitSpeed = v
end)

AddSlider("Spin Speed", 0.5, 15, Config.SpinSpeed, function(v)
    Config.SpinSpeed = v
end)

AddSlider("Explode Power", 10, 150, Config.ExplodePower, function(v)
    Config.ExplodePower = v
end)

AddSlider("Magnet Strength", 5, 120, Config.MagnetStrength, function(v)
    Config.MagnetStrength = v
end)

AddSlider("Dance Speed", 0.5, 8, Config.DanceSpeed, function(v)
    Config.DanceSpeed = v
end)

AddSlider("Shield Radius", 4, 30, Config.ShieldRadius, function(v)
    Config.ShieldRadius = v
end)

AddSlider("Rainbow Speed", 0.1, 3, Config.RainbowSpeed, function(v)
    Config.RainbowSpeed = v
end)

AddToggle("Rainbow Colors", false, function(state)
    RainbowEnabled = state
    if not state then
        for _, data in pairs(Registry.Objects) do
            local orig = OriginalStates[data.part]
            if orig and data.part.Parent then
                data.part.Color = orig.Color
            end
        end
    end
end)

AddToggle("Trails", Config.TrailEnabled, function(state)
    Config.TrailEnabled = state
    for _, data in pairs(Registry.Objects) do
        if state then
            Effects.AttachTrail(data.part)
        else
            Effects.RemoveTrail(data.part)
        end
    end
end)

AddToggle("Particles", Config.ParticleEnabled, function(state)
    Config.ParticleEnabled = state
end)

AddButton("⟳  Rescan World", function()
    local count = Registry.Scan()
    Notifications.Send("Found " .. count .. " unanchored objects")
end)

AddButton("✦  Restore Everything", function()
    Registry.RestoreAll()
    Notifications.Send("All objects restored home")
end)

AddButton("✕  Explode Burst", function()
    ModeFX.ExplodeBurst()
end)

-- Theme buttons
local themeRow = Instance.new("Frame")
themeRow.Size = UDim2.new(1, -8, 0, 38)
themeRow.BackgroundTransparency = 1
themeRow.LayoutOrder = NextOrder()
themeRow.Parent = settingsFrame

local themeLayout = Instance.new("UIGridLayout")
themeLayout.CellSize = UDim2.new(0, 112, 0, 34)
themeLayout.CellPadding = UDim2.new(0, 8, 0, 4)
themeLayout.SortOrder = Enum.SortOrder.LayoutOrder
themeLayout.Parent = themeRow

local themeButtons = {}

local function ApplyTheme(name)
    Config.Theme = name
    local theme = THEMES[name]

    window.BackgroundColor3 = theme.BG
    titleBar.BackgroundColor3 = theme.BG2
    titlePatch.BackgroundColor3 = theme.BG2
    title.TextColor3 = theme.Text
    subtitle.TextColor3 = theme.Accent2
    statsLabel.TextColor3 = theme.Text
    windowStroke.Color = theme.Accent
    titleGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, theme.Accent),
        ColorSequenceKeypoint.new(0.5, theme.Accent2),
        ColorSequenceKeypoint.new(1, theme.Accent),
    })

    for tName, tData in pairs(themeButtons) do
        tData.button.BackgroundColor3 = tName == name and theme.Accent or theme.BG2
        tData.button.TextColor3 = tName == name and Color3.new(1, 1, 1) or theme.Text
    end

    for _, data in pairs(modeButtons) do
        data.button.BackgroundColor3 = theme.BG2
        data.button.TextColor3 = theme.Text
        data.stroke.Color = theme.Accent
    end

    Notifications.Send("Theme: " .. name, theme.Accent)
end

for name in pairs(THEMES) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 112, 0, 34)
    btn.BackgroundColor3 = THEMES[Config.Theme].BG2
    btn.Text = name
    btn.TextColor3 = THEMES[Config.Theme].Text
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.Parent = themeRow

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = btn

    themeButtons[name] = { button = btn }

    btn.MouseButton1Click:Connect(function()
        ApplyTheme(name)
    end)
end

-- ============================================================
-- STATS UPDATER
-- ============================================================
task.spawn(function()
    while gui.Parent do
        statsLabel.Text = "Objects: " .. Registry.Count .. "  |  " .. Config.Mode
        task.wait(0.5)
    end
end)

-- ============================================================
-- TRAIL AUTO-ATTACH for active modes
-- ============================================================
task.spawn(function()
    while gui.Parent do
        if Config.TrailEnabled then
            for _, data in pairs(Registry.Objects) do
                if data.part.Parent and not data.part:FindFirstChild("FXTrail") then
                    Effects.AttachTrail(data.part)
                end
            end
        end
        task.wait(2)
    end
end)

-- ============================================================
-- AMBIENT LIGHTING PULSE
-- ============================================================
local AmbientFX = {}
do
    local baseBrightness = Lighting.Brightness
    local baseAmbient = Lighting.Ambient
    local pulseEnabled = false

    local function Pulse()
        if not pulseEnabled then return end
        local theme = THEMES[Config.Theme]
        local target = Color3.new(
            baseAmbient.R + theme.Accent.R * 0.15,
            baseAmbient.G + theme.Accent.G * 0.15,
            baseAmbient.B + theme.Accent.B * 0.15
        )
        local up = Util.FadeTween(Lighting, {
            Ambient = target,
            Brightness = baseBrightness + 0.3,
        }, 1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        up.Completed:Once(function()
            if pulseEnabled then
                local down = Util.FadeTween(Lighting, {
                    Ambient = baseAmbient,
                    Brightness = baseBrightness,
                }, 1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                down.Completed:Once(Pulse)
            end
        end)
    end

    function AmbientFX.Set(state)
        pulseEnabled = state
        if state then
            Pulse()
        else
            Lighting.Ambient = baseAmbient
            Lighting.Brightness = baseBrightness
        end
    end
end

AddToggle("Ambient Light Pulse", false, function(state)
    AmbientFX.Set(state)
end)

-- ============================================================
-- SPARKLE AURA around the player
-- ============================================================
local Aura = {}
do
    local auraEnabled = false
    local auraAttachment = nil
    local auraEmitter = nil

    local function GetRoot()
        local char = LocalPlayer.Character
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    local function BuildAura()
        local root = GetRoot()
        if not root then return end

        auraAttachment = Instance.new("Attachment")
        auraAttachment.Name = "FXAura"
        auraAttachment.Parent = root

        auraEmitter = Instance.new("ParticleEmitter")
        auraEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
        auraEmitter.Color = ColorSequence.new(THEMES[Config.Theme].Accent2)
        auraEmitter.Size = NumberSequence.new(0.4, 0)
        auraEmitter.Lifetime = NumberRange.new(0.6, 1.2)
        auraEmitter.Speed = NumberRange.new(2, 5)
        auraEmitter.SpreadAngle = Vector2.new(180, 180)
        auraEmitter.LightEmission = 1
        auraEmitter.Rate = 40
        auraEmitter.Parent = auraAttachment
    end

    function Aura.Set(state)
        auraEnabled = state
        if auraAttachment then
            auraAttachment:Destroy()
            auraAttachment = nil
            auraEmitter = nil
        end
        if state then
            BuildAura()
            Notifications.Send("Aura on ✦")
        end
    end

    LocalPlayer.CharacterAdded:Connect(function()
        task.wait(1)
        if auraEnabled then
            BuildAura()
        end
    end)
end

AddToggle("Player Sparkle Aura", false, function(state)
    Aura.Set(state)
end)

-- ============================================================
-- CAMERA SHAKE on explode
-- ============================================================
local Shake = {}
do
    local shakeTime = 0
    local shakePower = 0

    function Shake.Kick(power)
        shakePower = power or 1
        shakeTime = 0.4
    end

    RunService:BindToRenderStep("FXCameraShake", Enum.RenderPriority.Camera.Value + 1, function(dt)
        if shakeTime <= 0 then return end
        shakeTime = shakeTime - dt
        local decay = shakeTime / 0.4
        local offset = Vector3.new(
            math.random() - 0.5,
            math.random() - 0.5,
            math.random() - 0.5
        ) * shakePower * decay * 0.6
        Camera.CFrame = Camera.CFrame + offset
    end)
end

-- Hook explode to also shake the camera
local OriginalExplodeBurst = ModeFX.ExplodeBurst
function ModeFX.ExplodeBurst()
    OriginalExplodeBurst()
    Shake.Kick(1.5)
end

-- ============================================================
-- AUTO-ROTATE showcase: slowly orbit objects when idle
-- ============================================================
local IdleFX = {}
do
    local idleTime = 0
    local IDLE_THRESHOLD = 20 -- seconds without mode change

    local lastMode = Config.Mode

    RunService.Heartbeat:Connect(function(dt)
        if Config.Mode ~= lastMode then
            lastMode = Config.Mode
            idleTime = 0
        else
            idleTime = idleTime + dt
        end

        IdleFX.Active = idleTime > IDLE_THRESHOLD
    end)

    function IdleFX.Apply(data, time, dt)
        if not IdleFX.Active then return end
        local part = data.part
        if not part.Parent then return end

        local center = LocalPlayer.Character
            and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            and LocalPlayer.Character.HumanoidRootPart.Position
            or Vector3.zero

        local angle = time * 0.15 + data.seed
        local radius = (Config.OrbitRadius * 1.5) + math.sin(data.seed) * 5
        local target = center + Vector3.new(
            math.cos(angle) * radius,
            6 + math.sin(time * 0.4 + data.phase) * 2,
            math.sin(angle) * radius
        )

        local alpha = 1 - math.exp(-dt * 0.5)
        part.CFrame = CFrame.new(part.Position:Lerp(target, alpha * 0.2))
            * (part.CFrame - part.CFrame.Position)
    end
end


-- Apply idle drift inside the main loop (patch Update)
local OriginalUpdate = Update
Update = function()
    local time = os.clock()
    local dt = math.min(time - lastTime, 0.1)
    lastTime = time

    local mode = Config.Mode

    for _, data in pairs(Registry.Objects) do
        local part = data.part
        if not part.Parent then
            Registry.Unregister(part)
        else
            if mode == "Float" then
                ModeFX.Float(data, dt, time)
            elseif mode == "Orbit" then
                ModeFX.Orbit(data, dt, time)
            elseif mode == "Spin" then
                ModeFX.Spin(data, dt, time)
            elseif mode == "Explode" then
                ModeFX.Physics(data, dt)
            elseif mode == "Magnet" then
                ModeFX.Magnet(data, dt, time)
            elseif mode == "Rain" then
                ModeFX.Rain(data, dt, time)
            elseif mode == "Dance" then
                ModeFX.Dance(data, dt, time)
            elseif mode == "Shield" then
                ModeFX.Shield(data, dt, time)
            end

            if IdleFX.Active then
                IdleFX.Apply(data, time, dt)
            end
        end
    end

    RainbowStep(dt)
end

-- ============================================================
-- FOOTER with version + credits
-- ============================================================
local footer = Instance.new("Frame")
footer.Size = UDim2.new(1, 0, 0, 26)
footer.Position = UDim2.new(0, 0, 1, -26)
footer.BackgroundColor3 = THEMES[Config.Theme].BG2
footer.BorderSizePixel = 0
footer.Parent = window

local footerCorner = Instance.new("UICorner")
footerCorner.CornerRadius = UDim.new(0, 14)
footerCorner.Parent = footer

local footerPatch = Instance.new("Frame")
footerPatch.Size = UDim2.new(1, 0, 0, 14)
footerPatch.Position = UDim2.new(0, 0, 0, 0)
footerPatch.BackgroundColor3 = THEMES[Config.Theme].BG2
footerPatch.BorderSizePixel = 0
footerPatch.Parent = footer

local footerText = Instance.new("TextLabel")
footerText.Size = UDim2.new(1, -20, 1, 0)
footerText.Position = UDim2.new(0, 10, 0, 0)
footerText.BackgroundTransparency = 1
footerText.Text = "Unanchor FX v1.0  •  made for JJSploit  •  K/X/Z hotkeys"
footerText.TextColor3 = THEMES[Config.Theme].Text
footerText.Font = Enum.Font.Gotham
footerText.TextSize = 11
footerText.TextTransparency = 0.35
footerText.TextXAlignment = Enum.TextXAlignment.Center
footerText.Parent = footer

-- Keep footer colors in sync with theme
local OriginalApplyTheme = ApplyTheme
ApplyTheme = function(name)
    OriginalApplyTheme(name)
    local theme = THEMES[name]
    footer.BackgroundColor3 = theme.BG2
    footerPatch.BackgroundColor3 = theme.BG2
    footerText.TextColor3 = theme.Text
end

-- ============================================================
-- EXTRA: floating name labels above big objects
-- ============================================================
local NameTags = {}
local NameTagsEnabled = false

local function BuildNameTag(part)
    if part:FindFirstChild("FXNameTag") then return end
    if part.Size.Magnitude < 3 then return end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "FXNameTag"
    billboard.Size = UDim2.new(0, 140, 0, 26)
    billboard.StudsOffset = Vector3.new(0, part.Size.Y / 2 + 1, 0)
    billboard.AlwaysOnTop = false
    billboard.MaxDistance = 60
    billboard.Parent = part

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = Util.CleanName(part.Name)
    label.TextColor3 = THEMES[Config.Theme].Accent2
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.TextStrokeTransparency = 0.5
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextTransparency = 0.2
    label.Parent = billboard

    NameTags[part] = billboard
end

local function RefreshNameTags()
    for _, data in pairs(Registry.Objects) do
        if NameTagsEnabled then
            BuildNameTag(data.part)
        elseif NameTags[data.part] then
            NameTags[data.part]:Destroy()
            NameTags[data.part] = nil
        end
    end
end

AddToggle("Object Name Tags", false, function(state)
    NameTagsEnabled = state
    RefreshNameTags()
end)

-- ============================================================
-- EXTRA: click an object to launch it
-- ============================================================
Mouse.Button1Down:Connect(function()
    local target = Mouse.Target
    if not target or not target:IsA("BasePart") then return end
    local data = Registry.Objects[target]
    if not data then return end

    local dir = (target.Position - Camera.CFrame.Position).Unit
    data.velocity = dir * Config.ExplodePower * 0.8 + Vector3.new(0, 25, 0)
    Effects.BurstParticles(target.Position, THEMES[Config.Theme].Accent, 8)
    Shake.Kick(0.4)
end)

-- ============================================================
-- EXTRA: combo counter for explosions
-- ============================================================
local Combo = { count = 0, timer = 0 }

local function RegisterCombo()
    Combo.count = Combo.count + 1
    Combo.timer = 2
    if Combo.count >= 5 then
        Notifications.Send("COMBO x" .. Combo.count .. "! ✦", THEMES[Config.Theme].Accent2, 2)
    end
end

RunService.Heartbeat:Connect(function(dt)
    if Combo.timer > 0 then
        Combo.timer = Combo.timer - dt
        if Combo.timer <= 0 then
            Combo.count = 0
        end
    end
end)

local OriginalExplodeBurst2 = ModeFX.ExplodeBurst
ModeFX.ExplodeBurst = function()
    OriginalExplodeBurst2()
    RegisterCombo()
end

-- ============================================================
-- EXTRA: auto theme cycle option
-- ============================================================
local AutoTheme = { enabled = false, elapsed = 0 }

local THEME_NAMES = {}
for name in pairs(THEMES) do
    table.insert(THEME_NAMES, name)
end
table.sort(THEME_NAMES)

RunService.Heartbeat:Connect(function(dt)
    if not AutoTheme.enabled then return end
    AutoTheme.elapsed = AutoTheme.elapsed + dt
    if AutoTheme.elapsed >= 15 then
        AutoTheme.elapsed = 0
        local idx = table.find(THEME_NAMES, Config.Theme) or 1
        idx = idx % #THEME_NAMES + 1
        ApplyTheme(THEME_NAMES[idx])
    end
end)

AddToggle("Auto Theme Cycle", false, function(state)
    AutoTheme.enabled = state
    AutoTheme.elapsed = 0
end)

-- ============================================================
-- EXTRA: gravity well mode helper (pull objects into a point)
-- ============================================================
local GravityWell = { active = false, position = Vector3.zero }

function GravityWell.Set(pos)
    GravityWell.position = pos or Vector3.new(0, 10, 0)
    GravityWell.active = true
    Notifications.Send("Gravity well placed", THEMES[Config.Theme].Accent)
end

function GravityWell.Clear()
    GravityWell.active = false
end

RunService.Heartbeat:Connect(function(dt)
    if not GravityWell.active then return end
    for _, data in pairs(Registry.Objects) do
        local part = data.part
        if part.Parent then
            local toWell = GravityWell.position - part.Position
            local dist = toWell.Magnitude
            if dist > 2 then
                local force = toWell.Unit * (Config.MagnetStrength * 0.5) * dt
                data.velocity = data.velocity * (1 - dt) + force
                part.CFrame = CFrame.new(part.Position + data.velocity * dt)
                    * (part.CFrame - part.CFrame.Position)
            end
        end
    end
end)

-- ============================================================
-- EXTRA: slow-motion toggle
-- ============================================================
local SlowMo = { enabled = false }

AddToggle("Slow Motion", false, function(state)
    SlowMo.enabled = state
    if state then
        RunService:SetTimeScale(0.35)
        Notifications.Send("Slow motion on 🐌", THEMES[Config.Theme].Accent)
    else
        RunService:SetTimeScale(1)
    end
end)

-- ============================================================
-- EXTRA: giant mode (scale objects up with animation)
-- ============================================================
local GiantMode = { enabled = false }

AddToggle("Giantify Objects", false, function(state)
    GiantMode.enabled = state
    for _, data in pairs(Registry.Objects) do
        local part = data.part
        if part.Parent then
            local orig = OriginalStates[part]
            if orig and orig.Size then
                if state then
                    part.Size = orig.Size * 2.5
                else
                    part.Size = orig.Size
                end
            end
        end
    end
    if state then
        Notifications.Send("GIANT MODE 🦖", THEMES[Config.Theme].Accent2)
    end
end)

-- ============================================================
-- EXTRA: teleport objects to a formation (grid / circle / spiral)
-- ============================================================
local Formation = {}

local function GetPlayerRoot()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

function Formation.Grid(spacing)
    local root = GetPlayerRoot()
    if not root then return end
    spacing = spacing or 6
    local parts = {}
    for _, data in pairs(Registry.Objects) do
        if data.part.Parent then table.insert(parts, data.part) end
    end
    local cols = math.ceil(math.sqrt(#parts))
    for i, part in ipairs(parts) do
        local row = math.floor((i - 1) / cols)
        local col = (i - 1) % cols
        local target = root.Position + Vector3.new(
            (col - cols / 2) * spacing,
            4 + row * 0.5,
            (row - cols / 2) * spacing
        )
        local data = Registry.Objects[part]
        if data then
            data.homeCFrame = CFrame.new(target)
            data.velocity = Vector3.zero
        end
    end
    Notifications.Send("Formation: GRID", THEMES[Config.Theme].Accent)
end

function Formation.Circle(radius)
    local root = GetPlayerRoot()
    if not root then return end
    radius = radius or Config.OrbitRadius
    local parts = {}
    for _, data in pairs(Registry.Objects) do
        if data.part.Parent then table.insert(parts, data.part) end
    end
    for i, part in ipairs(parts) do
        local angle = (i / #parts) * math.pi * 2
        local target = root.Position + Vector3.new(
            math.cos(angle) * radius,
            4 + math.sin(angle * 3) * 2,
            math.sin(angle) * radius
        )
        local data = Registry.Objects[part]
        if data then
            data.homeCFrame = CFrame.new(target)
            data.velocity = Vector3.zero
        end
    end
    Notifications.Send("Formation: CIRCLE", THEMES[Config.Theme].Accent)
end

function Formation.Spiral(turns)
    local root = GetPlayerRoot()
    if not root then return end
    turns = turns or 4
    local parts = {}
    for _, data in pairs(Registry.Objects) do
        if data.part.Parent then table.insert(parts, data.part) end
    end
    for i, part in ipairs(parts) do
        local t = i / #parts
        local angle = t * math.pi * 2 * turns
        local radius = 2 + t * Config.OrbitRadius * 1.5
        local target = root.Position + Vector3.new(
            math.cos(angle) * radius,
            2 + t * 14,
            math.sin(angle) * radius
        )
        local data = Registry.Objects[part]
        if data then
            data.homeCFrame = CFrame.new(target)
            data.velocity = Vector3.zero
        end
    end
    Notifications.Send("Formation: SPIRAL 🌀", THEMES[Config.Theme].Accent2)
end

AddButton("▦  Formation: Grid", function()
    Formation.Grid()
end)

AddButton("◯  Formation: Circle", function()
    Formation.Circle()
end)

AddButton("🌀  Formation: Spiral", function()
    Formation.Spiral()
end)

-- ============================================================
-- EXTRA: freeze / unfreeze toggle
-- ============================================================
local Frozen = false

AddToggle("Freeze Objects", false, function(state)
    Frozen = state
    for _, data in pairs(Registry.Objects) do
        if data.part.Parent then
            data.part.Anchored = state
        end
    end
    if state then
        Notifications.Send("Objects frozen ❄", THEMES[Config.Theme].Accent)
    end
end)

-- ============================================================
-- EXTRA: material swap roulette
-- ============================================================
local MATERIALS = {
    Enum.Material.Neon,
    Enum.Material.Glass,
    Enum.Material.ForceField,
    Enum.Material.SmoothPlastic,
    Enum.Material.Marble,
    Enum.Material.Slate,
    Enum.Material.Ice,
    Enum.Material.Gold,
    Enum.Material.DiamondPlate,
}

local MaterialRoulette = { enabled = false, elapsed = 0 }

RunService.Heartbeat:Connect(function(dt)
    if not MaterialRoulette.enabled then return end
    MaterialRoulette.elapsed = MaterialRoulette.elapsed + dt
    if MaterialRoulette.elapsed >= 1 then
        MaterialRoulette.elapsed = 0
        local mat = MATERIALS[math.random(1, #MATERIALS)]
        for _, data in pairs(Registry.Objects) do
            if data.part.Parent then
                data.part.Material = mat
            end
        end
    end
end)

AddToggle("Material Roulette", false, function(state)
    MaterialRoulette.enabled = state
    if not state then
        for _, data in pairs(Registry.Objects) do
            local orig = OriginalStates[data.part]
            if orig and data.part.Parent then
                data.part.Material = orig.Material
            end
        end
    end
end)

-- ============================================================
-- EXTRA: sound effects on explode (if sound available)
-- ============================================================
local function PlayBoomSound()
    local root = GetPlayerRoot()
    if not root then return end
    local ok, sound = pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = "rbxasset://sounds/electronicpingshort.wav"
        s.Volume = 0.5
        s.PlayOnRemove = true
        s.Parent = root
        s:Destroy()
        return s
    end)
    return ok
end

local OriginalExplodeBurst3 = ModeFX.ExplodeBurst
ModeFX.ExplodeBurst = function()
    OriginalExplodeBurst3()
    PlayBoomSound()
end

-- ============================================================
-- INTRO ANIMATION
-- ============================================================
window.Size = UDim2.new(0, 620, 0, 0)
Util.FadeTween(window, {
    Size = UDim2.new(0, 620, 0, 440),
}, 0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

-- Initial scan
task.wait(1)
local found = Registry.Scan()
Notifications.Send("Unanchor FX loaded — " .. found .. " objects found", THEMES[Config.Theme].Accent2, 4)
Notifications.Send("Press K to cycle modes, X to explode", THEMES[Config.Theme].Accent, 5)

UI.SetMode("Float")

print("Unanchor FX loaded! " .. found .. " unanchored objects registered.")