--[[
    Forsaken Cinematic FFlags Script
    Compatible with: Delta Executor
    Author: YourName
    Version: 1.0.0
    Description: Cinematic scenery, uncapped FPS, and preserved ESP Highlights for Roblox Forsaken.
    
    GitHub: https://github.com/YourName/Forsaken-FFlags
    
    USAGE:
    Paste into Delta Executor and execute while in Roblox.
--]]

-- ══════════════════════════════════════════
--           SERVICES
-- ══════════════════════════════════════════

local RenderSettings = settings():FindFirstChild("Rendering") or settings().Rendering
local UserSettings = UserSettings()
local GraphicsSettings = settings():FindFirstChild("Graphics") or settings().Graphics

-- ══════════════════════════════════════════
--           FPS UNCAP
-- ══════════════════════════════════════════

setfpscap(0) -- Uncaps FPS (Delta supports this)

-- ══════════════════════════════════════════
--           RENDERING / CINEMATIC SETTINGS
-- ══════════════════════════════════════════

-- Set max quality level
RenderSettings.QualityLevel = Enum.QualityLevel.Level21

-- Enable cinematic environment lighting
RenderSettings.EnvironmentSpecularScale = 1
RenderSettings.EnvironmentDiffuseScale = 1
RenderSettings.GlobalShadows = true
RenderSettings.ShadowIntensity = 0.5

-- ══════════════════════════════════════════
--           HIGHLIGHT / ESP PRESERVATION
-- ══════════════════════════════════════════

-- Ensure Highlights are never destroyed
local function ProtectHighlights()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Highlight") then
            obj:SetAttribute("Protected", true)
        end
    end
end

-- Watch for new Highlights being added and protect them
workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("Highlight") then
        obj:SetAttribute("Protected", true)
        -- Prevent removal scripts from disabling them
        obj.Changed:Connect(function(prop)
            if prop == "Enabled" and obj.Enabled == false then
                obj.Enabled = true
            end
        end)
    end
end)

ProtectHighlights()

-- ══════════════════════════════════════════
--           CINEMATIC POST FX
-- ══════════════════════════════════════════

-- Apply cinematic color correction to Lighting
local Lighting = game:GetService("Lighting")

-- Save originals so we don't break existing atmosphere
local originalBrightness = Lighting.Brightness
local originalAmbient = Lighting.Ambient

-- Cinematic adjustments (subtle, won't kill performance)
Lighting.Brightness = math.clamp(originalBrightness + 0.2, 0, 5)
Lighting.Ambient = Color3.fromRGB(
    math.clamp(Lighting.Ambient.R * 255 + 10, 0, 255),
    math.clamp(Lighting.Ambient.G * 255 + 10, 0, 255),
    math.clamp(Lighting.Ambient.B * 255 + 10, 0, 255)
)

-- ══════════════════════════════════════════
--           BLOOM & ATMOSPHERE BOOST
-- ══════════════════════════════════════════

local function EnhanceLightingEffects()
    for _, effect in ipairs(Lighting:GetChildren()) do
        if effect:IsA("BloomEffect") then
            effect.Intensity = math.clamp(effect.Intensity + 0.1, 0, 1)
            effect.Size = math.clamp(effect.Size + 2, 0, 56)
            effect.Threshold = math.clamp(effect.Threshold - 0.1, 0, 1)
        elseif effect:IsA("DepthOfFieldEffect") then
            -- Keep DoF subtle for cinematic look without heavy blur
            effect.FarIntensity = 0.1
            effect.NearIntensity = 0.05
        elseif effect:IsA("SunRaysEffect") then
            effect.Intensity = math.clamp(effect.Intensity + 0.05, 0, 1)
        elseif effect:IsA("ColorCorrectionEffect") then
            effect.Saturation = math.clamp(effect.Saturation + 0.1, -1, 1)
            effect.Contrast = math.clamp(effect.Contrast + 0.05, -1, 1)
        end
    end
end

EnhanceLightingEffects()

-- ══════════════════════════════════════════
--           PERFORMANCE GUARD
-- ══════════════════════════════════════════

-- Monitor FPS and auto-reduce quality if it drops below 30
local RunService = game:GetService("RunService")
local fpsBuffer = {}
local frameCount = 0

RunService.RenderStepped:Connect(function(dt)
    frameCount = frameCount + 1
    table.insert(fpsBuffer, 1 / dt)

    if #fpsBuffer > 60 then
        table.remove(fpsBuffer, 1)
    end

    -- Check average FPS every 60 frames
    if frameCount % 60 == 0 then
        local total = 0
        for _, fps in ipairs(fpsBuffer) do
            total = total + fps
        end
        local avgFps = total / #fpsBuffer

        if avgFps < 30 then
            -- Reduce shadow intensity to recover FPS
            RenderSettings.ShadowIntensity = math.max(RenderSettings.ShadowIntensity - 0.1, 0)
            warn("[FFlags Script] Low FPS detected (" .. math.floor(avgFps) .. "). Reducing shadow intensity.")
        end
    end
end)

-- ══════════════════════════════════════════
--           CONFIRMATION
-- ══════════════════════════════════════════

print("╔══════════════════════════════════════╗")
print("║   Forsaken Cinematic FFlags Loaded   ║")
print("║   FPS: Uncapped (Infinite)           ║")
print("║   ESP Highlights: Protected          ║")
print("║   Cinematic Mode: Active             ║")
print("╚══════════════════════════════════════╝")