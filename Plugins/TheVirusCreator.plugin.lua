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
if not model then warn("[TheVirus] Modelo TheVirus não foi encontrado no Workspace."); return end
local core = model:WaitForChild("VirusCore", 10)
if not core then warn("[TheVirus] VirusCore não foi encontrado."); return end

local upperLegs, lowerLegs, feet = {}, {}, {}
for _, obj in ipairs(model:GetChildren()) do
    if obj.Name == "VirusUpper" then table.insert(upperLegs, obj)
    elseif obj.Name == "VirusLower" then table.insert(lowerLegs, obj)
    elseif obj.Name == "VirusFoot" then table.insert(feet, obj) end
end

local CFG = {Range = 500, Speed = 12, Turn = 7, HitRange = 5, Damage = 12, HitDelay = 1.25, Probe = 6}
local phase, hitTimes = 0, {}
local direction = Vector3.new(0, 0, -1)
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Exclude
ray.FilterDescendantsInstances = {model}

local function nearest()
    local bestPlayer, bestRoot, bestDistance
    for _, player in ipairs(Players:GetPlayers()) do
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hum and hrp and hum.Health > 0 then
            local d = (hrp.Position - core.Position).Magnitude
            if d <= CFG.Range and (not bestDistance or d < bestDistance) then
                bestPlayer, bestRoot, bestDistance = player, hrp, d
            end
        end
    end
    return bestPlayer, bestRoot, bestDistance
end

local function ground(position)
    local result = Workspace:Raycast(position + Vector3.new(0, 18, 0), Vector3.new(0, -80, 0), ray)
    if result then return result.Position end
    return position
end

local function rod(part, a, b, thickness)
    local delta = b - a
    local length = math.max(delta.Magnitude, 0.15)
    part.Size = Vector3.new(thickness, length, thickness)
    part.CFrame = CFrame.lookAt((a + b) * 0.5, b) * CFrame.Angles(math.pi / 2, 0, 0)
end

local lastTarget = nil
RunService.Heartbeat:Connect(function(dt)
    if not core.Parent then return end
    dt = math.min(dt, 0.05)
    phase += dt * 9

    local player, target, distance = nearest()
    local moving = false
    if target then
        local offset = Vector3.new(target.Position.X - core.Position.X, 0, target.Position.Z - core.Position.Z)
        if offset.Magnitude > CFG.HitRange then
            local desired = offset.Unit
            local origin = core.Position + Vector3.new(0, 1, 0)
            local obstacle = Workspace:Raycast(origin, desired * CFG.Probe, ray)
            if obstacle then
                local right = Vector3.new(-desired.Z, 0, desired.X)
                local leftClear = not Workspace:Raycast(origin, (desired + right * 1.2).Unit * CFG.Probe, ray)
                local rightClear = not Workspace:Raycast(origin, (desired - right * 1.2).Unit * CFG.Probe, ray)
                if leftClear then desired = (desired + right * 1.2).Unit
                elseif rightClear then desired = (desired - right * 1.2).Unit
                else desired = (desired + right * 0.7).Unit end
            end
            direction = (direction:Lerp(desired, math.clamp(dt * CFG.Turn, 0, 1))).Unit
            local candidate = core.Position + direction * CFG.Speed * dt
            local floorPosition = ground(candidate) + Vector3.new(0, 2.15, 0)
            -- Do not walk into a wall: if the forward step is blocked, try a short side step.
            local bodyBlock = Workspace:Raycast(core.Position + Vector3.new(0, 1, 0), direction * 3.2, ray)
            if bodyBlock then
                local side = Vector3.new(-direction.Z, 0, direction.X)
                local sideStep = core.Position + side * CFG.Speed * dt
                floorPosition = ground(sideStep) + Vector3.new(0, 2.15, 0)
            end
            core.CFrame = CFrame.lookAt(floorPosition, floorPosition + direction)
            moving = true
        end

        if distance and distance <= CFG.HitRange then
            local now = os.clock()
            if now - (hitTimes[player] or 0) >= CFG.HitDelay then
                hitTimes[player] = now
                local hum = target.Parent and target.Parent:FindFirstChildOfClass("Humanoid")
                if hum then hum:TakeDamage(CFG.Damage) end
            end
        end
    end

    -- Pulse the virus core even while idle.
    local pulse = 1 + math.sin(phase * 0.65) * 0.045
    core.Size = Vector3.new(4, 4, 4) * pulse

    -- Six independent procedural tendril legs with planted/stepping feet.
    local count = math.min(#upperLegs, #lowerLegs, #feet)
    for i = 1, count do
        local angle = ((i - 1) / count) * math.pi * 2
        local side = Vector3.new(math.cos(angle), 0, math.sin(angle))
        local swing = math.sin(phase + (i % 2) * math.pi + math.floor((i - 1) / 2) * 0.7)
        local stride = moving and swing * 1.35 or math.sin(phase * 0.35 + i) * 0.18
        local hip = core.Position + side * 1.35 + Vector3.new(0, 0.2, 0)
        local footXZ = core.Position + side * (3.1 + stride) + (moving and direction * (swing * 0.9) or Vector3.zero)
        local footPos = ground(footXZ) + Vector3.new(0, 0.08 + math.max(0, swing) * (moving and 0.9 or 0.15), 0)
        local knee = hip:Lerp(footPos, 0.52) + Vector3.new(0, 1.15 + math.abs(swing) * 0.45, 0)
        rod(upperLegs[i], hip, knee, 0.42)
        rod(lowerLegs[i], knee, footPos, 0.32)
        feet[i].CFrame = CFrame.new(footPos)
    end
end)

print("[TheVirus] Runtime ativo: perseguição e tentáculos procedurais iniciados.")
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
        local upper = Instance.new("Part")
        upper.Name = "VirusUpper"
        upper.Size = Vector3.new(0.42, 1.5, 0.42)
        upper.Anchored = true
        upper.CanCollide = false
        upper.Material = Enum.Material.Neon
        upper.Color = Color3.fromRGB(125, 0, 24)
        upper.Parent = model

        local lower = Instance.new("Part")
        lower.Name = "VirusLower"
        lower.Size = Vector3.new(0.32, 1.5, 0.32)
        lower.Anchored = true
        lower.CanCollide = false
        lower.Material = Enum.Material.Neon
        lower.Color = Color3.fromRGB(80, 0, 18)
        lower.Parent = model

        local foot = Instance.new("Part")
        foot.Name = "VirusFoot"
        foot.Shape = Enum.PartType.Ball
        foot.Size = Vector3.new(0.7, 0.35, 0.7)
        foot.Anchored = true
        foot.CanCollide = false
        foot.Material = Enum.Material.Neon
        foot.Color = Color3.fromRGB(175, 0, 30)
        foot.Parent = model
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
