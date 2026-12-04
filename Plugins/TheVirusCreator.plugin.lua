-- THE VIRUS CREATOR | One-button selected-object workflow
-- Select a BasePart or Model in the viewport/Explorer, open the widget, click "COLOCAR VÍRUS".

local Selection = game:GetService("Selection")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local toolbar = plugin:CreateToolbar("THE VIRUS")
local openButton = toolbar:CreateButton("TheVirusCreator", "Abrir The Virus Creator", "", "THE VIRUS")
openButton.ClickableWhenViewportHidden = true

local widgetInfo = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Float, true, false, 310, 190, 260, 150)
local widget = plugin:CreateDockWidgetPluginGui("TheVirusCreator_OneButton", widgetInfo)
widget.Title = "THE VIRUS"

local oldRoot = widget:FindFirstChild("Root")
if oldRoot then oldRoot:Destroy() end

local root = Instance.new("Frame")
root.Name = "Root"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = Color3.fromRGB(13, 14, 19)
root.BorderSizePixel = 0
root.Parent = widget

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 14)
padding.PaddingBottom = UDim.new(0, 14)
padding.PaddingLeft = UDim.new(0, 14)
padding.PaddingRight = UDim.new(0, 14)
padding.Parent = root

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 9)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = root

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Size = UDim2.new(1, 0, 0, 28)
title.Font = Enum.Font.GothamBlack
title.Text = "🩸  THE VIRUS"
title.TextColor3 = Color3.fromRGB(255, 65, 82)
title.TextSize = 19
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = root

local status = Instance.new("TextLabel")
status.BackgroundTransparency = 1
status.Size = UDim2.new(1, 0, 0, 26)
status.Font = Enum.Font.Gotham
status.Text = "Selecione um bloco ou modelo no mapa."
status.TextColor3 = Color3.fromRGB(185, 188, 200)
status.TextSize = 11
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = root

local placeButton = Instance.new("TextButton")
placeButton.Name = "PlaceVirus"
placeButton.Size = UDim2.new(1, 0, 0, 54)
placeButton.BackgroundColor3 = Color3.fromRGB(190, 15, 42)
placeButton.BorderSizePixel = 0
placeButton.Font = Enum.Font.GothamBlack
placeButton.Text = "COLOCAR VÍRUS"
placeButton.TextColor3 = Color3.new(1, 1, 1)
placeButton.TextSize = 16
placeButton.Parent = root
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = placeButton

local runtimeSource = [==[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local model = Workspace:WaitForChild("TheVirus", 20)
if not model then warn("[TheVirus] Núcleo não encontrado."); return end
local core = model:WaitForChild("VirusCore")
local tendrils = {}
for _, item in ipairs(model:GetChildren()) do
    if item.Name == "VirusTendril" then table.insert(tendrils, item) end
end

local CONFIG = {
    DetectDistance = 180,
    Speed = 10,
    TurnRate = 5,
    DamageDistance = 5,
    Damage = 12,
    DamageDelay = 1.2,
    ObstacleProbe = 7,
}
local lastHit = {}
local phase = 0
local currentDirection = Vector3.new(0, 0, 1)
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.FilterDescendantsInstances = {model}

local function nearestPlayer(position)
    local chosen, chosenRoot, best
    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if hum and root and hum.Health > 0 then
            local distance = (root.Position - position).Magnitude
            if distance < CONFIG.DetectDistance and (not best or distance < best) then
                chosen, chosenRoot, best = player, root, distance
            end
        end
    end
    return chosen, chosenRoot, best
end

local function groundAt(position)
    local result = Workspace:Raycast(position + Vector3.new(0, 12, 0), Vector3.new(0, -50, 0), rayParams)
    if result then return result.Position + Vector3.new(0, 2.5, 0) end
    return position
end

local function makeRodCFrame(a, b)
    local delta = b - a
    if delta.Magnitude < 0.05 then return CFrame.new(a) end
    return CFrame.lookAt((a + b) * 0.5, b) * CFrame.Angles(math.pi / 2, 0, 0)
end

local lastPosition = core.Position
RunService.Heartbeat:Connect(function(dt)
    if not core.Parent then return end
    phase += dt * 7

    local player, targetRoot, distance = nearestPlayer(core.Position)
    local moving = false
    if targetRoot then
        local flat = Vector3.new(targetRoot.Position.X - core.Position.X, 0, targetRoot.Position.Z - core.Position.Z)
        if flat.Magnitude > 1 then
            local desired = flat.Unit
            local origin = core.Position + Vector3.new(0, 1.5, 0)
            local obstacle = Workspace:Raycast(origin, desired * CONFIG.ObstacleProbe, rayParams)
            if obstacle then
                local right = Vector3.new(-desired.Z, 0, desired.X)
                local leftHit = Workspace:Raycast(origin, (desired + right * 0.9).Unit * CONFIG.ObstacleProbe, rayParams)
                local rightHit = Workspace:Raycast(origin, (desired - right * 0.9).Unit * CONFIG.ObstacleProbe, rayParams)
                if leftHit and not rightHit then desired = (desired - right * 0.9).Unit
                elseif rightHit and not leftHit then desired = (desired + right * 0.9).Unit
                else desired = (desired + right * 0.85).Unit end
            end
            local alpha = math.clamp(dt * CONFIG.TurnRate, 0, 1)
            currentDirection = (currentDirection:Lerp(desired, alpha)).Unit
            local nextXZ = core.Position + currentDirection * CONFIG.Speed * dt
            local nextPosition = groundAt(nextXZ)
            local facing = CFrame.lookAt(nextPosition, nextPosition + currentDirection)
            core.CFrame = core.CFrame:Lerp(facing, math.clamp(dt * 7, 0, 1))
            moving = true

            if distance and distance <= CONFIG.DamageDistance then
                local now = os.clock()
                if now - (lastHit[player] or 0) >= CONFIG.DamageDelay then
                    lastHit[player] = now
                    local hum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
                    if hum then hum:TakeDamage(CONFIG.Damage) end
                end
            end
        end
    end

    local base = core.Position
    for index, limb in ipairs(tendrils) do
        if limb.Parent then
            local angle = ((index - 1) / math.max(#tendrils, 1)) * math.pi * 2
            local side = Vector3.new(math.cos(angle), 0, math.sin(angle))
            local wave = math.sin(phase + index * 1.7)
            local reach = 3.0 + wave * 0.7
            local footXZ = base + side * reach + currentDirection * (moving and wave * 0.8 or 0)
            local foot = groundAt(footXZ)
            local shoulder = base + side * 1.15 + Vector3.new(0, 0.3, 0)
            local mid = shoulder:Lerp(foot, 0.52) + Vector3.new(0, 0.7 + math.abs(wave) * 0.55, 0)
            local length = (mid - shoulder).Magnitude
            limb.Size = Vector3.new(0.48, 0.48, math.max(length, 0.2))
            limb.CFrame = makeRodCFrame(shoulder, mid)
        end
    end
end)
]==]

local function getSelectedTarget()
    local selected = Selection:Get()
    if #selected == 0 then
        return nil, "Selecione primeiro um bloco ou modelo no mapa."
    end
    local target = selected[1]
    if target:IsA("BasePart") or target:IsA("Model") then
        return target
    end
    local model = target:FindFirstAncestorOfClass("Model")
    if model then return model end
    return nil, "O item selecionado precisa ser um bloco ou modelo."
end

local function getTopPosition(target)
    local cf, size
    if target:IsA("BasePart") then
        cf, size = target.CFrame, target.Size
    elseif target:IsA("Model") then
        cf, size = target:GetBoundingBox()
    else
        error("Tipo selecionado não suportado.")
    end
    return (cf * CFrame.new(0, size.Y / 2 + 2.6, 0)).Position
end

local function createVirus(target)
    local position = getTopPosition(target)
    local previous = workspace:FindFirstChild("TheVirus")
    if previous then previous:Destroy() end

    local model = Instance.new("Model")
    model.Name = "TheVirus"
    model.Parent = workspace

    local core = Instance.new("Part")
    core.Name = "VirusCore"
    core.Size = Vector3.new(4, 4, 4)
    core.Position = position
    core.Anchored = true
    core.CanCollide = false
    core.Material = Enum.Material.Neon
    core.Color = Color3.fromRGB(185, 0, 25)
    core.Parent = model
    model.PrimaryPart = core

    local glow = Instance.new("PointLight")
    glow.Color = Color3.fromRGB(255, 15, 40)
    glow.Brightness = 2.5
    glow.Range = 18
    glow.Parent = core

    local particles = Instance.new("ParticleEmitter")
    particles.Name = "VirusSparks"
    particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    particles.Color = ColorSequence.new(Color3.fromRGB(255, 20, 45))
    particles.Rate = 7
    particles.Lifetime = NumberRange.new(0.3, 0.8)
    particles.Speed = NumberRange.new(1, 3)
    particles.SpreadAngle = Vector2.new(180, 180)
    particles.Parent = core

    for i = 1, 6 do
        local tendril = Instance.new("Part")
        tendril.Name = "VirusTendril"
        tendril.Size = Vector3.new(0.45, 0.45, 2)
        tendril.Anchored = true
        tendril.CanCollide = false
        tendril.Material = Enum.Material.Neon
        tendril.Color = Color3.fromRGB(105, 0, 20)
        tendril.Parent = model
    end

    local server = game:GetService("ServerScriptService")
    local oldRuntime = server:FindFirstChild("TheVirusRuntime")
    if oldRuntime then oldRuntime:Destroy() end
    local runtime = Instance.new("Script")
    runtime.Name = "TheVirusRuntime"
    runtime.Source = runtimeSource
    runtime.Parent = server

    Selection:Set({model})
    ChangeHistoryService:SetWaypoint("The Virus colocado no objeto selecionado")
end

placeButton.MouseButton1Click:Connect(function()
    local target, message = getSelectedTarget()
    if not target then
        status.Text = message
        status.TextColor3 = Color3.fromRGB(255, 100, 110)
        return
    end
    local ok, err = pcall(createVirus, target)
    if ok then
        status.Text = "Vírus colocado sobre: " .. target.Name .. ". Pressione Test/Play!"
        status.TextColor3 = Color3.fromRGB(90, 230, 150)
    else
        status.Text = "Erro: " .. tostring(err)
        status.TextColor3 = Color3.fromRGB(255, 100, 110)
    end
end)

openButton.Click:Connect(function()
    widget.Enabled = not widget.Enabled
end)

print("[TheVirusCreator] Pronto. Selecione um objeto e clique em COLOCAR VÍRUS.")
