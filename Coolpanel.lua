--// UNIVERSAL ADMIN PANEL - Fly, Noclip, Invisible
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")

local flying = false
local noclipping = false
local invisible = false

-- Services
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Création du GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "UniversalPanel"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Name = "MainPanel"
frame.Size = UDim2.new(0, 220, 0, 180)
frame.Position = UDim2.new(0.5, -110, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "🎮 Universal Panel"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

-- Fonction pour créer un bouton toggle
local function createToggleButton(name, yOffset, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.9, 0, 0, 35)
    button.Position = UDim2.new(0.05, 0, 0, yOffset)
    button.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextScaled = true
    button.Font = Enum.Font.GothamSemibold
    button.Parent = frame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = button
    
    local function updateVisual(state)
        if state then
            button.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
            button.Text = name .. " : ON"
        else
            button.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
            button.Text = name .. " : OFF"
        end
    end
    
    button.MouseButton1Click:Connect(function()
        callback()
        updateVisual(_G["toggle_"..name]) -- mise à jour visuelle
    end)
    
    return button, updateVisual
end

-- === FLY MODE ===
local flyButton, updateFly = createToggleButton("Fly (Vol)", 50, function()
    flying = not flying
    _G.toggle_Fly = flying
    
    if flying then
        local bv = Instance.new("BodyVelocity")
        local bg = Instance.new("BodyGyro")
        bv.MaxForce = Vector3.new(0, math.huge, 0)
        bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bv.Parent = root
        bg.Parent = root
        
        spawn(function()
            while flying and character and character.Parent do
                local cam = workspace.CurrentCamera
                local moveDir = Vector3.new()
                
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - cam.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + cam.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0,1,0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir - Vector3.new(0,1,0) end
                
                bv.Velocity = moveDir.Unit * 50
                bg.CFrame = cam.CFrame
                RunService.RenderStepped:Wait()
            end
            if bv then bv:Destroy() end
            if bg then bg:Destroy() end
        end)
    end
end)

-- === NOCLIP ===
local noclipButton, updateNoclip = createToggleButton("Noclip", 95, function()
    noclipping = not noclipping
    _G.toggle_Noclip = noclipping
    
    if noclipping then
        spawn(function()
            while noclipping and character do
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
                RunService.Stepped:Wait()
            end
            -- Restauration
            if character then
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true
                    end
                end
            end
        end)
    end
end)

-- === INVISIBLE ===
local invisibleButton, updateInvisible = createToggleButton("Invisible", 140, function()
    invisible = not invisible
    _G.toggle_Invisible = invisible
    
    if character then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                part.Transparency = invisible and 1 or 0
            end
        end
    end
end)

-- Mise à jour initiale
updateFly(flying)
updateNoclip(noclipping)
updateInvisible(invisible)

print("✅ Universal Panel chargé !")
