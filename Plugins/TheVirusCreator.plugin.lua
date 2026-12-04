-- THE VIRUS CREATOR | Rustudio local editor plugin
-- One-tap placement: choose "Colocar núcleo", then tap a surface in the 3D viewport.
-- Press Test/Play in Rustudio: the server runtime wakes the core and starts pursuit.

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local Selection = game:GetService("Selection")

local toolbar = plugin:CreateToolbar("THE VIRUS")
local button = toolbar:CreateButton("TheVirusCreator", "Abrir The Virus Creator", "", "THE VIRUS")
button.ClickableWhenViewportHidden = true

local widgetInfo = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, true, 330, 430, 280, 300)
local widget = plugin:CreateDockWidgetPluginGui("TheVirusCreator_Panel", widgetInfo)
widget.Title = "THE VIRUS CREATOR"

local C = {
    bg = Color3.fromRGB(13, 14, 19),
    card = Color3.fromRGB(25, 26, 34),
    red = Color3.fromRGB(195, 20, 43),
    bright = Color3.fromRGB(255, 65, 82),
    white = Color3.fromRGB(245, 245, 248),
    muted = Color3.fromRGB(165, 168, 180),
    green = Color3.fromRGB(80, 220, 145),
    amber = Color3.fromRGB(255, 190, 75),
}

local old = widget:FindFirstChild("Root")
if old then old:Destroy() end

local root = Instance.new("Frame")
root.Name = "Root"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = C.bg
root.BorderSizePixel = 0
root.Parent = widget

local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 14)
pad.PaddingBottom = UDim.new(0, 14)
pad.PaddingLeft = UDim.new(0, 14)
pad.PaddingRight = UDim.new(0, 14)
pad.Parent = root

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 10)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = root

local function round(obj, radius)
    local u = Instance.new("UICorner")
    u.CornerRadius = UDim.new(0, radius or 10)
    u.Parent = obj
end

local function label(parent, text, height, size, color, font)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Size = UDim2.new(1, 0, 0, height)
    t.Text = text
    t.TextWrapped = true
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.TextYAlignment = Enum.TextYAlignment.Center
    t.Font = font or Enum.Font.Gotham
    t.TextSize = size or 13
    t.TextColor3 = color or C.white
    t.Parent = parent
    return t
end

local function card(height)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, height)
    f.BackgroundColor3 = C.card
    f.BorderSizePixel = 0
    f.Parent = root
    round(f, 12)
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, 10)
    p.PaddingBottom = UDim.new(0, 10)
    p.PaddingLeft = UDim.new(0, 11)
    p.PaddingRight = UDim.new(0, 11)
    p.Parent = f
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, 5)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = f
    return f
end

local function action(parent, text, color, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 44)
    b.BackgroundColor3 = color
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = C.white
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.Parent = parent
    round(b, 9)
    b.MouseButton1Click:Connect(callback)
    return b
end

local head = card(76)
label(head, "🩸  THE VIRUS CREATOR", 30, 19, C.bright, Enum.Font.GothamBlack)
label(head, "Posicione o núcleo com um único toque no mapa.", 25, 12, C.muted)

local statusCard = card(55)
local status = label(statusCard, "● Pronto para criar", 30, 12, C.green, Enum.Font.GothamBold)

local placeCard = card(105)
label(placeCard, "01  /  POSICIONAR", 22, 14, C.bright, Enum.Font.GothamBold)
label(placeCard, "Toque no botão e depois toque no chão ou em um bloco do mapa.", 32, 11, C.muted)
local placing = false
local function setStatus(msg, color)
    status.Text = "● " .. msg
    status.TextColor3 = color or C.amber
end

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

local function createVirus(position)
    local previous = workspace:FindFirstChild("TheVirus")
    if previous then previous:Destroy() end

    local model = Instance.new("Model")
    model.Name = "TheVirus"
    model.Parent = workspace

    local core = Instance.new("Part")
    core.Name = "VirusCore"
    core.Shape = Enum.PartType.Block
    core.Size = Vector3.new(4, 4, 4)
    core.Position = position + Vector3.new(0, 2.5, 0)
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

    local pulse = Instance.new("ParticleEmitter")
    pulse.Name = "VirusSparks"
    pulse.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    pulse.Color = ColorSequence.new(Color3.fromRGB(255, 20, 45))
    pulse.Rate = 7
    pulse.Lifetime = NumberRange.new(0.3, 0.8)
    pulse.Speed = NumberRange.new(1, 3)
    pulse.SpreadAngle = Vector2.new(180, 180)
    pulse.Parent = core

    for i = 1, 6 do
        local limb = Instance.new("Part")
        limb.Name = "VirusTendril"
        limb.Size = Vector3.new(0.45, 0.45, 2)
        limb.Anchored = true
        limb.CanCollide = false
        limb.Material = Enum.Material.Neon
        limb.Color = Color3.fromRGB(105, 0, 20)
        limb.Parent = model
    end

    local server = game:GetService("ServerScriptService")
    local oldScript = server:FindFirstChild("TheVirusRuntime")
    if oldScript then oldScript:Destroy() end
    local runtime = Instance.new("Script")
    runtime.Name = "TheVirusRuntime"
    runtime.Source = runtimeSource
    runtime.Parent = server

    Selection:Set({model})
    ChangeHistoryService:SetWaypoint("The Virus - núcleo colocado")
    return model
end

action(placeCard, "＋  ESCOLHER LOCAL E COLOCAR NÚCLEO", C.red, function()
    placing = true
    setStatus("Agora toque em um bloco ou no chão do mapa.", C.amber)
end)

local testCard = card(100)
label(testCard, "02  /  TESTAR", 22, 14, C.bright, Enum.Font.GothamBold)
label(testCard, "Depois de posicionar, pressione Test/Play na barra superior. O núcleo ganha vida e começa a perseguir.", 42, 11, C.muted)
action(testCard, "✓  PRONTO PARA TESTAR", Color3.fromRGB(38, 105, 72), function()
    if not workspace:FindFirstChild("TheVirus") then
        setStatus("Coloque o núcleo primeiro.", C.amber)
    else
        setStatus("Núcleo instalado. Pressione Test/Play na barra superior.", C.green)
    end
end)

local removeCard = card(65)
label(removeCard, "03  /  LIMPEZA", 22, 14, C.bright, Enum.Font.GothamBold)
action(removeCard, "REMOVER O MONSTRO", Color3.fromRGB(65, 28, 35), function()
    local existing = workspace:FindFirstChild("TheVirus")
    if existing then existing:Destroy() end
    local server = game:GetService("ServerScriptService")
    local runtime = server:FindFirstChild("TheVirusRuntime")
    if runtime then runtime:Destroy() end
    setStatus("Monstro removido.", C.muted)
end)

local mouse = plugin:GetMouse()
mouse.Button1Down:Connect(function()
    if not placing or not widget.Enabled then return end
    local hit = mouse.Hit
    if not hit then
        setStatus("Não consegui ler o ponto. Toque diretamente em uma superfície.", C.bright)
        return
    end
    local position = hit.Position
    local ok, result = pcall(function()
        return createVirus(position)
    end)
    placing = false
    if ok then
        setStatus("Núcleo colocado! Agora pressione Test/Play.", C.green)
    else
        setStatus("Falha ao criar: " .. tostring(result), C.bright)
    end
end)

button.Click:Connect(function()
    widget.Enabled = not widget.Enabled
end)

print("[TheVirusCreator] Carregado. Abra THE VIRUS e escolha o local do núcleo.")
