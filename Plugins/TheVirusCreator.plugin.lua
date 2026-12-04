--!strict
-- THE VIRUS CREATOR | Rustudio local editor plugin
-- Toolbar registration intentionally follows the working MapBuilder.plugin.lua
-- pattern from Parkour-core: CreateToolbar -> CreateButton -> Button.Click.
-- Import this .plugin.lua file using Rustudio's Import Plugin command.

local Selection = game:GetService("Selection")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local TOOLBAR_NAME = "THE VIRUS CREATOR"
local BUTTON_ID = "OpenTheVirusCreator"
local WIDGET_ID = "TheVirusCreator_MobilePanel"

local toolbar = plugin:CreateToolbar(TOOLBAR_NAME)
local openButton = toolbar:CreateButton(
    BUTTON_ID,
    "Abrir o painel The Virus Creator",
    "",
    "Open Creator"
)
openButton.ClickableWhenViewportHidden = true

local widgetInfo = DockWidgetPluginGuiInfo.new(
    Enum.InitialDockState.Right,
    false,
    true,
    360,
    560,
    300,
    420
)
local widget = plugin:CreateDockWidgetPluginGui(WIDGET_ID, widgetInfo)
widget.Title = "THE VIRUS CREATOR"

local COLORS = {
    bg = Color3.fromRGB(13, 14, 19),
    panel = Color3.fromRGB(23, 25, 33),
    panel2 = Color3.fromRGB(31, 33, 43),
    red = Color3.fromRGB(190, 25, 48),
    redBright = Color3.fromRGB(255, 65, 85),
    text = Color3.fromRGB(245, 245, 250),
    muted = Color3.fromRGB(165, 169, 182),
    green = Color3.fromRGB(90, 210, 145),
    amber = Color3.fromRGB(255, 190, 85),
}

local oldGui = widget:FindFirstChild("VirusCreatorRoot")
if oldGui then oldGui:Destroy() end

local root = Instance.new("Frame")
root.Name = "VirusCreatorRoot"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = COLORS.bg
root.BorderSizePixel = 0
root.Parent = widget

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 14)
padding.PaddingBottom = UDim.new(0, 14)
padding.PaddingLeft = UDim.new(0, 14)
padding.PaddingRight = UDim.new(0, 14)
padding.Parent = root

local scroll = Instance.new("ScrollingFrame")
scroll.Name = "Content"
scroll.Size = UDim2.fromScale(1, 1)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = root

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 10)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = parent
end

local function makeLabel(parent, text, height, color, size, font)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 0, height)
    label.Text = text
    label.TextColor3 = color or COLORS.text
    label.TextSize = size or 14
    label.Font = font or Enum.Font.Gotham
    label.TextWrapped = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

local function section(titleText, description)
    local card = Instance.new("Frame")
    card.BackgroundColor3 = COLORS.panel
    card.BorderSizePixel = 0
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.Parent = scroll
    corner(card, 12)
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, 11)
    p.PaddingBottom = UDim.new(0, 11)
    p.PaddingLeft = UDim.new(0, 11)
    p.PaddingRight = UDim.new(0, 11)
    p.Parent = card
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, 7)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = card
    makeLabel(card, titleText, 22, COLORS.redBright, 15, Enum.Font.GothamBold)
    if description then
        makeLabel(card, description, 34, COLORS.muted, 12)
    end
    return card
end

local function actionButton(parent, text, color, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 42)
    b.BackgroundColor3 = color or COLORS.panel2
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    b.Text = text
    b.TextColor3 = COLORS.text
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.Parent = parent
    corner(b, 9)
    b.MouseButton1Click:Connect(callback)
    return b
end

local header = Instance.new("Frame")
header.BackgroundColor3 = COLORS.panel
header.BorderSizePixel = 0
header.Size = UDim2.new(1, 0, 0, 88)
header.Parent = scroll
corner(header, 12)
local headerLayout = Instance.new("UIListLayout")
headerLayout.Padding = UDim.new(0, 4)
headerLayout.SortOrder = Enum.SortOrder.LayoutOrder
headerLayout.Parent = header
local hp = Instance.new("UIPadding")
hp.PaddingTop = UDim.new(0, 12)
hp.PaddingBottom = UDim.new(0, 10)
hp.PaddingLeft = UDim.new(0, 12)
hp.PaddingRight = UDim.new(0, 12)
hp.Parent = header
makeLabel(header, "🩸  THE VIRUS CREATOR", 28, COLORS.redBright, 19, Enum.Font.GothamBlack)
makeLabel(header, "Crie, posicione e teste o organismo no seu mapa.", 30, COLORS.muted, 12)

local statusCard = section("STATUS DO PROJETO", "O painel está carregado. Defina a área de nascimento do núcleo.")
local statusLabel = makeLabel(statusCard, "● Aguardando os pontos A e B", 30, COLORS.amber, 12, Enum.Font.GothamBold)

local pointA, pointB
local picking
local regionPart

local function setStatus(message, color)
    statusLabel.Text = "● " .. message
    statusLabel.TextColor3 = color or COLORS.amber
end

local areaCard = section("01  |  ÁREA DE NASCIMENTO", "Marque dois cantos no mapa. O coração surgirá em um ponto aleatório, até 10 studs do centro marcado.")
actionButton(areaCard, "＋  Marcar ponto A", COLORS.panel2, function()
    picking = "A"
    setStatus("Toque/clique no mapa para marcar A")
end)
actionButton(areaCard, "＋  Marcar ponto B", COLORS.panel2, function()
    picking = "B"
    setStatus("Toque/clique no mapa para marcar B")
end)
actionButton(areaCard, "▣  Criar / atualizar região", COLORS.red, function()
    if not pointA or not pointB then
        setStatus("Marque A e B antes de criar a região", COLORS.redBright)
        return
    end
    if regionPart and regionPart.Parent then regionPart:Destroy() end
    local center = (pointA + pointB) / 2
    local size = Vector3.new(
        math.max(8, math.abs(pointA.X - pointB.X)),
        2,
        math.max(8, math.abs(pointA.Z - pointB.Z))
    )
    regionPart = Instance.new("Part")
    regionPart.Name = "VirusSpawnRegion"
    regionPart.Anchored = true
    regionPart.CanCollide = false
    regionPart.CanTouch = false
    regionPart.Transparency = 0.62
    regionPart.Material = Enum.Material.ForceField
    regionPart.Color = COLORS.redBright
    regionPart.Size = size
    regionPart.Position = Vector3.new(center.X, math.max(pointA.Y, pointB.Y) + 1, center.Z)
    regionPart.Parent = workspace
    Selection:Set({regionPart})
    ChangeHistoryService:SetWaypoint("The Virus - região criada")
    setStatus("Região criada com sucesso", COLORS.green)
end)

local installCard = section("02  |  INSTALAÇÃO", "Adiciona o controlador do monstro em ServerScriptService. Depois, pressione Play para testar.")
local function runtimeSource()
    return [==[
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local region = Workspace:WaitForChild("VirusSpawnRegion", 30)
if not region then warn("[TheVirus] Região não encontrada."); return end

local old = Workspace:FindFirstChild("TheVirusWorld")
if old then old:Destroy() end
local world = Instance.new("Folder")
world.Name = "TheVirusWorld"
world.Parent = Workspace

local CFG = {
    SpawnRadius = 10, DetectRange = 48, AttackDistance = 5,
    Damage = 18, DamageCooldown = 1.6, BranchInterval = 0.8,
    MaxBranches = 140, MultiplyAfter = 45, MaxHearts = 3,
    HoldSeconds = 4,
}
local rng = Random.new()
local branches = 0
local lastDamage = {}
local detected = {}
local alive = true

local function spawnPoint()
    local radius = math.min(CFG.SpawnRadius, math.max(1, region.Size.X / 2), math.max(1, region.Size.Z / 2))
    local angle = rng:NextNumber(0, math.pi * 2)
    local r = math.sqrt(rng:NextNumber()) * radius
    return Vector3.new(region.Position.X + math.cos(angle) * r, region.Position.Y + 3, region.Position.Z + math.sin(angle) * r)
end

local function part(name, size, color)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Color = color
    p.Material = Enum.Material.Neon
    p.Anchored = true
    p.CanCollide = false
    p.CanTouch = false
    p.Parent = world
    return p
end

local function nearest(pos, maxDistance)
    local best, bestDistance
    for _, player in ipairs(Players:GetPlayers()) do
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.Health > 0 then
            local distance = (root.Position - pos).Magnitude
            if distance <= maxDistance and (not bestDistance or distance < bestDistance) then
                best, bestDistance = player, distance
            end
        end
    end
    return best, bestDistance
end

local function visibleTo(pos, character)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {world, character}
    return Workspace:Raycast(pos, root.Position - pos, params) == nil
end

local function grow(fromPos, toPos, thickness, life)
    if branches >= CFG.MaxBranches then return end
    local delta = toPos - fromPos
    if delta.Magnitude < 1 then return end
    branches += 1
    local vein = part("VirusVein", Vector3.new(thickness, thickness, 0.2), Color3.fromRGB(150, 0, 24))
    local midpoint = (fromPos + toPos) / 2
    vein.CFrame = CFrame.lookAt(midpoint, toPos) * CFrame.Angles(math.pi / 2, 0, 0)
    local goal = {
        Size = Vector3.new(thickness, thickness, delta.Magnitude),
        CFrame = CFrame.lookAt(midpoint, toPos) * CFrame.new(0, 0, -delta.Magnitude / 2) * CFrame.Angles(math.pi / 2, 0, 0)
    }
    TweenService:Create(vein, TweenInfo.new(math.clamp(delta.Magnitude / 24, 0.25, 1.4), Enum.EasingStyle.Quad), goal):Play()
    Debris:AddItem(vein, life or 16)
    task.delay(life or 16, function() branches = math.max(0, branches - 1) end)
end

local function makeHeart(position, isMain)
    local heart = part(isMain and "VirusHeart" or "VirusSeed", Vector3.new(4, 4, 4), Color3.fromRGB(190, 0, 25))
    heart.CFrame = CFrame.new(position)
    local light = Instance.new("PointLight")
    light.Color = Color3.fromRGB(255, 0, 30)
    light.Brightness = 3
    light.Range = 22
    light.Parent = heart
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "DestroyVirusPrompt"
    prompt.ActionText = "Destruir coração"
    prompt.ObjectText = "Núcleo do vírus"
    prompt.HoldDuration = CFG.HoldSeconds
    prompt.MaxActivationDistance = 9
    prompt.RequiresLineOfSight = false
    prompt.Enabled = false
    prompt.Parent = heart
    prompt.Triggered:Connect(function(player)
        if not alive or not heart.Parent or detected[player] then return end
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health <= 0 or (root.Position - heart.Position).Magnitude > 11 then return end
        alive = false
        world:Destroy()
        local message = Instance.new("Message")
        message.Text = player.Name .. " destruiu o coração do vírus!"
        message.Parent = Workspace
        Debris:AddItem(message, 4)
    end)
    return heart, prompt
end

local heart, prompt = makeHeart(spawnPoint(), true)
local startTime = os.clock()
local lastBranch, lastSeed = 0, startTime
local decoyMade = {}

local function makeDecoy(player, at)
    local char = player.Character
    if not char or not char.Archivable then return end
    local clone = char:Clone()
    if not clone then return end
    clone.Name = "VirusDecoy"
    for _, obj in ipairs(clone:GetDescendants()) do
        if obj:IsA("Script") or obj:IsA("LocalScript") or obj:IsA("Tool") then
            obj:Destroy()
        elseif obj:IsA("BasePart") then
            obj.Anchored = true
            obj.CanCollide = false
            obj.CanTouch = false
            obj.Color = Color3.fromRGB(95, 0, 18)
            obj.Material = Enum.Material.Neon
        end
    end
    clone.Parent = world
    local root = clone:FindFirstChild("HumanoidRootPart")
    if root then root.CFrame = CFrame.new(at) end
    Debris:AddItem(clone, 10)
end

while alive and heart.Parent do
    local player, distance = nearest(heart.Position, CFG.DetectRange)
    local canDestroy = false
    if player then
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local sees = root and visibleTo(heart.Position, char)
        if sees then
            detected[player] = true
            if not decoyMade[player] and root then
                decoyMade[player] = true
                makeDecoy(player, root.Position + Vector3.new(7, 0, 7))
            end
            if os.clock() - lastBranch >= CFG.BranchInterval and root then
                lastBranch = os.clock()
                grow(heart.Position, root.Position, 1.1, 12)
                local direction = root.Position - heart.Position
                if direction.Magnitude > 0 then
                    local side = Vector3.new(-direction.Z, 0, direction.X).Unit
                    for n = -1, 1 do
                        grow(heart.Position, root.Position + side * n * 4, 0.9, 10)
                    end
                end
            end
            if distance < CFG.AttackDistance and os.clock() - (lastDamage[player] or 0) >= CFG.DamageCooldown then
                lastDamage[player] = os.clock()
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then hum:TakeDamage(CFG.Damage) end
            end
        else
            detected[player] = nil
            canDestroy = distance < 11
        end
    end
    prompt.Enabled = canDestroy
    if os.clock() - startTime >= CFG.MultiplyAfter and os.clock() - lastSeed >= CFG.MultiplyAfter then
        lastSeed = os.clock()
        local seeds = 0
        for _, obj in ipairs(world:GetChildren()) do
            if obj.Name == "VirusSeed" then seeds += 1 end
        end
        if seeds < CFG.MaxHearts - 1 then
            local offset = Vector3.new(rng:NextNumber(-18, 18), 3, rng:NextNumber(-18, 18))
            makeHeart(region.Position + offset, false)
        end
    end
    task.wait(0.12)
end
]==]
end

actionButton(installCard, "⚡  Instalar / atualizar The Virus", COLORS.red, function()
    local region = workspace:FindFirstChild("VirusSpawnRegion")
    if not region then
        setStatus("Crie a região antes de instalar o monstro", COLORS.redBright)
        return
    end
    local ok, err = pcall(function()
        local server = game:GetService("ServerScriptService")
        local old = server:FindFirstChild("TheVirusRuntime")
        if old then old:Destroy() end
        local runtime = Instance.new("Script")
        runtime.Name = "TheVirusRuntime"
        runtime.Source = runtimeSource()
        runtime.Parent = server
        ChangeHistoryService:SetWaypoint("The Virus - runtime instalado")
    end)
    if ok then
        setStatus("Instalado! Pressione Play para testar.", COLORS.green)
    else
        setStatus("Falha ao instalar: " .. tostring(err), COLORS.redBright)
    end
end)

local cleanupCard = section("03  |  MANUTENÇÃO", "Remova a área e o controlador gerado sem apagar o restante do seu mapa.")
actionButton(cleanupCard, "⌫  Remover região", COLORS.panel2, function()
    local found = workspace:FindFirstChild("VirusSpawnRegion")
    if found then found:Destroy() end
    regionPart = nil
    pointA, pointB, picking = nil, nil, nil
    setStatus("Região removida")
end)
actionButton(cleanupCard, "⌫  Remover controlador", COLORS.panel2, function()
    local server = game:GetService("ServerScriptService")
    local runtime = server:FindFirstChild("TheVirusRuntime")
    if runtime then runtime:Destroy() end
    setStatus("Controlador removido", COLORS.green)
end)

local footer = section("DICA PARA RUSTUDIO", "Se acabou de importar o arquivo, abra um projeto/Place primeiro. O Rustudio carrega plugins locais quando um lugar está aberto; depois toque no botão THE VIRUS na barra Plugins.")
makeLabel(footer, "Versão 1.1  •  Interface mobile  •  Plugin local", 20, COLORS.muted, 10)

local mouse = plugin:GetMouse()
mouse.Button1Down:Connect(function()
    if not widget.Enabled or not picking then return end
    local hit = mouse.Hit
    if not hit then return end
    if picking == "A" then
        pointA = hit.Position
        picking = nil
        setStatus("Ponto A marcado. Agora marque B.")
    elseif picking == "B" then
        pointB = hit.Position
        picking = nil
        setStatus("Ponto B marcado. Crie a região.")
    end
end)

openButton.Click:Connect(function()
    widget.Enabled = not widget.Enabled
end)

setStatus("Plugin carregado. Abra o painel pela barra THE VIRUS.", COLORS.green)
print("[TheVirusCreator] Plugin carregado com sucesso.")
