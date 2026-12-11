--[[
    JJSploit FPS Boost
    Removes effects, lowers graphics quality for max FPS.
    Load with:
    loadstring(game:HttpGet("https://raw.githubusercontent.com/fxcvd195-beep/jjsploit-scripts/main/FPSBoost.lua"))()
]]

local Lighting = game:GetService("Lighting")
local terrain = workspace:FindFirstChildOfClass("Terrain")

-- Lower quality settings
settings().Rendering.QualityLevel = 1
pcall(function()
    UserSettings():GetService("UserGameSettings").SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
end)

-- Remove post-processing effects
for _, effect in ipairs(Lighting:GetChildren()) do
    if effect:IsA("PostEffect") or effect:IsA("BloomEffect")
        or effect:IsA("DepthOfFieldEffect") or effect:IsA("SunRaysEffect")
        or effect:IsA("ColorCorrectionEffect") then
        effect:Destroy()
    end
end

-- Remove decorations
for _, obj in ipairs(workspace:GetDescendants()) do
    if obj:IsA("ParticleEmitter") or obj:IsA("Trail")
        or obj:IsA("Smoke") or obj:IsA("Fire")
        or obj:IsA("Sparkles") then
        obj.Enabled = false
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        obj.Transparency = 0.5
    end
end

-- Lower terrain decorations
if terrain then
    terrain.WaterWaveSize = 0
    terrain.WaterWaveSpeed = 0
    terrain.WaterReflectance = 0
    terrain.WaterTransparency = 0.5
    pcall(function() terrain.EnvironmentDiffuseScale = 0 end)
    pcall(function() terrain.EnvironmentSpecularScale = 0 end)
end

print("FPS Boost applied!")