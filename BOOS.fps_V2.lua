-- LowGraphicsWithUI_MobileFPS_Anim.lua
-- วาง LocalScript ใน StarterPlayerScripts

local Config = { QualityLevel = 1 }
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LowGraphicsUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

-------------------
-- UI Helper Functions (Mouse + Touch Draggable)
-------------------
local function makeDraggable(frame)
    local dragging = false
    local dragInput, startPos, frameStart

    local function inputBegan(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startPos = input.Position
            frameStart = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end

    local function inputChanged(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end

    frame.InputBegan:Connect(inputBegan)
    frame.InputChanged:Connect(inputChanged)

    RunService.RenderStepped:Connect(function()
        if dragging and dragInput then
            local delta = dragInput.Position - startPos
            frame.Position = UDim2.new(frameStart.X.Scale, frameStart.X.Offset + delta.X,
                                       frameStart.Y.Scale, frameStart.Y.Offset + delta.Y)
        end
    end)
end

local function createButton(parent, text, y)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 200, 0, 40)
    btn.Position = UDim2.new(0, 25, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.Text = text
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 16
    btn.BorderSizePixel = 0
    btn.Parent = parent
    btn.AutoButtonColor = false
    btn.MouseEnter:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(70,70,70) end)
    btn.MouseLeave:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(50,50,50) end)
    return btn
end

-------------------
-- UI Elements
-------------------
local UI1Button = Instance.new("TextButton")
UI1Button.Size = UDim2.new(0,120,0,40)
UI1Button.Position = UDim2.new(0,20,0,20)
UI1Button.BackgroundColor3 = Color3.fromRGB(70,0,0)
UI1Button.TextColor3 = Color3.fromRGB(255,255,255)
UI1Button.Text = "Menu"
UI1Button.Font = Enum.Font.GothamBold
UI1Button.TextSize = 18
UI1Button.BorderSizePixel = 0
UI1Button.Parent = ScreenGui
UI1Button.AutoButtonColor = false
UI1Button.MouseEnter:Connect(function() UI1Button.BackgroundColor3=Color3.fromRGB(120,0,0) end)
UI1Button.MouseLeave:Connect(function() UI1Button.BackgroundColor3=Color3.fromRGB(70,0,0) end)

local UI2Frame = Instance.new("Frame")
UI2Frame.Size = UDim2.new(0,260,0,270)
UI2Frame.Position = UDim2.new(0,20,0,70)
UI2Frame.BackgroundColor3 = Color3.fromRGB(40,0,0)
UI2Frame.BorderSizePixel = 0
UI2Frame.Visible = false
UI2Frame.ClipsDescendants = true
UI2Frame.Parent = ScreenGui
Instance.new("UICorner",UI2Frame).CornerRadius=UDim.new(0,10)
makeDraggable(UI2Frame)

-- Buttons
local LowGFXButton = createButton(UI2Frame,"Low GFX",20)
local FPSToggle = createButton(UI2Frame,"FPS: OFF",70)
local ExtremeGFXButton = createButton(UI2Frame,"Extreme Low GFX",120)
local ResetGFXButton = createButton(UI2Frame,"Reset GFX",170)
local AnimToggleButton = createButton(UI2Frame,"Anim: ON",220)

-- FPS Label
local FpsLabel = Instance.new("TextLabel")
FpsLabel.Size = UDim2.new(0,120,0,30)
FpsLabel.Position=UDim2.new(0,300,0,20)
FpsLabel.BackgroundTransparency=0.3
FpsLabel.BackgroundColor3=Color3.fromRGB(0,0,0)
FpsLabel.TextColor3=Color3.fromRGB(0,255,0)
FpsLabel.Font=Enum.Font.GothamSemibold
FpsLabel.TextSize=16
FpsLabel.Text="FPS: 0"
FpsLabel.Visible=false
FpsLabel.Parent=ScreenGui
makeDraggable(FpsLabel)

-------------------
-- Graphics Variables
-------------------
local LowGFX_Enabled=false
local FPS_Enabled=false
local AnimationsDisabled=false

local function disableSkillEffects(obj)
    if obj:IsA("Smoke") or obj:IsA("Fire") then obj.Enabled=false
    elseif obj:IsA("ParticleEmitter") then obj.Rate=0 end
    if obj:IsA("Explosion") then obj.Visible=false; obj.BlastPressure=0; obj.BlastRadius=0 end
    if obj:IsA("Sound") then obj.Volume=0; obj.Playing=false end
    if obj:IsA("BasePart") then obj.CastShadow=false; obj.Material=Enum.Material.SmoothPlastic; obj.Reflectance=0 end
end

local function applyLowGraphics()
    local UserSettings = pcall(function() return game:GetService("UserSettings") end) and game:GetService("UserSettings") or nil
    local GameSettings
    if UserSettings then pcall(function() GameSettings=UserSettings:GetService("UserGameSettings") end) end
    if GameSettings and GameSettings.SetQualityLevel then pcall(function() GameSettings:SetQualityLevel(Config.QualityLevel) end) end
    Lighting.GlobalShadows=false
    Lighting.Brightness=1
    Lighting.Ambient=Color3.fromRGB(120,120,120)
    Lighting.OutdoorAmbient=Color3.fromRGB(120,120,120)
    Lighting.FogEnd=1000
    for _,v in ipairs(workspace:GetDescendants()) do disableSkillEffects(v) end
end

workspace.DescendantAdded:Connect(function(v) if LowGFX_Enabled then disableSkillEffects(v) end end)

-------------------
-- FPS Counter
-------------------
local frameCount = 0
local lastTime = tick()
RunService.RenderStepped:Connect(function()
    frameCount += 1
    local now = tick()
    if now - lastTime >= 0.5 then
        local fps = frameCount / (now - lastTime)
        FpsLabel.Text = "FPS: "..math.floor(fps+0.5)
        frameCount = 0
        lastTime = now
    end
end)

-------------------
-- Character Animations
-------------------
local function disableCharacterAnimations(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        local animator = humanoid:FindFirstChildOfClass("Animator")
        if animator then
            animator:Destroy()
        end
    end
end

local function enableCharacterAnimations(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        if not humanoid:FindFirstChildOfClass("Animator") then
            Instance.new("Animator", humanoid)
        end
    end
end

local function onCharacterAdded(character)
    if AnimationsDisabled then
        disableCharacterAnimations(character)
    end
end

player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then
    onCharacterAdded(player.Character)
end

-------------------
-- Button Actions
-------------------
LowGFXButton.MouseButton1Click:Connect(function()
    LowGFX_Enabled=true
    applyLowGraphics()
end)

ExtremeGFXButton.MouseButton1Click:Connect(function()
    LowGFX_Enabled=true
    applyLowGraphics()
    for _,v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") then v.Enabled=false end
        if v:IsA("Decal") or v:IsA("Texture") or v:IsA("SurfaceAppearance") then v.Transparency=1 end
        if v:IsA("PostEffect") then v.Enabled=false end
        if v:IsA("Trail") or v:IsA("Beam") then v.Enabled=false end
    end
    for _,s in ipairs(workspace:GetDescendants()) do if s:IsA("Sound") and s.Looped then s.Playing=false end end
    Lighting.GlobalShadows=false
    Lighting.Brightness=0.5
    Lighting.Ambient=Color3.fromRGB(150,150,150)
    Lighting.FogEnd=500
end)

FPSToggle.MouseButton1Click:Connect(function()
    FPS_Enabled = not FPS_Enabled
    FpsLabel.Visible = FPS_Enabled
    if FPS_Enabled then
        FPSToggle.BackgroundColor3 = Color3.fromRGB(0,170,80)
        FPSToggle.Text = "FPS: ON"
    else
        FPSToggle.BackgroundColor3 = Color3.fromRGB(50,50,50)
        FPSToggle.Text = "FPS: OFF"
    end
end)

AnimToggleButton.MouseButton1Click:Connect(function()
    AnimationsDisabled = not AnimationsDisabled
    if AnimationsDisabled then
        AnimToggleButton.BackgroundColor3 = Color3.fromRGB(0,170,80)
        AnimToggleButton.Text = "Anim: OFF"
        if player.Character then disableCharacterAnimations(player.Character) end
    else
        AnimToggleButton.BackgroundColor3 = Color3.fromRGB(50,50,50)
        AnimToggleButton.Text = "Anim: ON"
        if player.Character then enableCharacterAnimations(player.Character) end
    end
end)

ResetGFXButton.MouseButton1Click:Connect(function()
    LowGFX_Enabled=false
    Config.QualityLevel=1
    Lighting.GlobalShadows=true
    Lighting.Brightness=2
    Lighting.Ambient=Color3.fromRGB(255,255,255)
    Lighting.OutdoorAmbient=Color3.fromRGB(255,255,255)
    Lighting.FogEnd=100000
    for _,v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then v.Enabled=true end
        if v:IsA("Beam") or v:IsA("Sparkles") then v.Enabled=true end
        if v:IsA("SpecialMesh") then v.Scale=Vector3.new(1,1,1) end
        if v:IsA("MeshPart") then v.Material=Enum.Material.Plastic; v.Transparency=0 end
        if v:IsA("Decal") or v:IsA("Texture") or v:IsA("SurfaceAppearance") then v.Transparency=0 end
        if v:IsA("Explosion") then v.Visible=true; v.BlastPressure=5000; v.BlastRadius=10 end
        if v:IsA("Sound") then v.Volume=1; v.Playing=false end
        if v:IsA("BasePart") then v.CastShadow=true; v.Material=Enum.Material.Plastic; v.Reflectance=0 end
        if v:IsA("PostEffect") then v.Enabled=true end
    end
end)

UI1Button.MouseButton1Click:Connect(function()
    UI2Frame.Visible = not UI2Frame.Visible
end)

print("[LowGraphicsUI Mobile] โหลดเสร็จแล้ว: FPS + Anim Toggle + Low/Extreme/Reset GFX draggable UI มือถือ/PC")
