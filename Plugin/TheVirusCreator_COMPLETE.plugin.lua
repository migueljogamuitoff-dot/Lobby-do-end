-- THE VIRUS CREATOR - plugin + runtime installer
-- Install this file as a Studio plugin. Use the panel to mark two points and install.
-- Runtime is generated into ServerScriptService when you press Install Monster.

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local Selection = game:GetService("Selection")
local toolbar = plugin:CreateToolbar("THE VIRUS")
local openButton = toolbar:CreateButton("Virus Creator", "Open The Virus Creator", "")
openButton.ClickableWhenViewportHidden = true

local widgetInfo = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 330, 470, 280, 360)
local widget = plugin:CreateDockWidgetPluginGui("TheVirusCreator_Main", widgetInfo)
widget.Title = "THE VIRUS CREATOR"

local gui = Instance.new("Frame")
gui.Size = UDim2.fromScale(1,1)
gui.BackgroundColor3 = Color3.fromRGB(18,18,22)
gui.Parent = widget
local pad = Instance.new("UIPadding", gui)
pad.PaddingTop = UDim.new(0,12); pad.PaddingBottom = UDim.new(0,12)
pad.PaddingLeft = UDim.new(0,12); pad.PaddingRight = UDim.new(0,12)
local layout = Instance.new("UIListLayout", gui)
layout.Padding = UDim.new(0,8)
layout.SortOrder = Enum.SortOrder.LayoutOrder

local function label(text, height, color)
 local l=Instance.new("TextLabel"); l.Size=UDim2.new(1,0,0,height or 42); l.BackgroundTransparency=1
 l.Text=text; l.TextColor3=color or Color3.fromRGB(245,245,245); l.TextWrapped=true
 l.Font=Enum.Font.GothamBold; l.TextSize=height and height>35 and 15 or 13; l.Parent=gui; return l
end
local function button(text, color)
 local b=Instance.new("TextButton"); b.Size=UDim2.new(1,0,0,42); b.BackgroundColor3=color or Color3.fromRGB(135,25,35)
 b.Text=text; b.TextColor3=Color3.new(1,1,1); b.Font=Enum.Font.GothamBold; b.TextSize=14
 b.AutoButtonColor=true; b.Parent=gui; Instance.new("UICorner",b).CornerRadius=UDim.new(0,7); return b
end
label("THE VIRUS CREATOR",34,Color3.fromRGB(255,65,75))
label("Marque dois pontos no mapa para definir a área. O coração nasce aleatoriamente dentro dela, limitado a 10 studs do centro.",58,Color3.fromRGB(205,205,215))
local status=label("Status: aguardando pontos A e B",36,Color3.fromRGB(255,190,90))
local pointA, pointB
local picking=nil
local mouse=plugin:GetMouse()

local function setStatus(t) status.Text="Status: "..t end
local function mark(which)
 picking=which
 setStatus("clique no mapa para marcar o ponto "..which)
end
mouse.Button1Down:Connect(function()
 if not picking then return end
 local hit=mouse.Hit
 if not hit then return end
 local p=hit.Position
 if picking=="A" then pointA=p else pointB=p end
 picking=nil
 setStatus((pointA and "A definido" or "A pendente").." | "..(pointB and "B definido" or "B pendente"))
end)

button("1 • Marcar ponto A",Color3.fromRGB(75,75,95)).MouseButton1Click:Connect(function() mark("A") end)
button("2 • Marcar ponto B",Color3.fromRGB(75,75,95)).MouseButton1Click:Connect(function() mark("B") end)
button("3 • Criar / atualizar região",Color3.fromRGB(95,45,55)).MouseButton1Click:Connect(function()
 if not pointA or not pointB then setStatus("marque A e B primeiro"); return end
 local center=(pointA+pointB)/2
 local size=Vector3.new(math.max(8,math.abs(pointA.X-pointB.X)),4,math.max(8,math.abs(pointA.Z-pointB.Z)))
 local region=workspace:FindFirstChild("VirusSpawnRegion") or Instance.new("Part")
 region.Name="VirusSpawnRegion"; region.Anchored=true; region.CanCollide=false; region.CanTouch=false
 region.Transparency=0.72; region.Material=Enum.Material.ForceField
 region.Color=Color3.fromRGB(255,40,55); region.Size=size; region.CFrame=CFrame.new(center); region.Parent=workspace
 Selection:Set({region}); ChangeHistoryService:SetWaypoint("The Virus - region")
 setStatus("região criada; centro definido")
end)
button("4 • Instalar monstro",Color3.fromRGB(160,25,40)).MouseButton1Click:Connect(function()
 local region=workspace:FindFirstChild("VirusSpawnRegion")
 if not region then setStatus("crie a região antes de instalar"); return end
 local server=game:GetService("ServerScriptService")
 local old=server:FindFirstChild("TheVirusRuntime")
 if old then old:Destroy() end
 local runtime=Instance.new("Script")
 runtime.Name="TheVirusRuntime"
 runtime.Source = [==[
-- THE VIRUS RUNTIME
-- Server-authoritative horror monster. All distances are in studs.
local Players=game:GetService("Players")
local TweenService=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local Debris=game:GetService("Debris")
local Workspace=game:GetService("Workspace")

local region=Workspace:WaitForChild("VirusSpawnRegion",30)
if not region then warn("[TheVirus] VirusSpawnRegion not found"); return end
local old=Workspace:FindFirstChild("TheVirusWorld")
if old then old:Destroy() end
local world=Instance.new("Folder"); world.Name="TheVirusWorld"; world.Parent=Workspace

local CFG={
 SpawnRadius=10, DetectRange=48, DetectAngle=115, BranchRange=42,
 AttackDistance=5, Damage=18, DamageCooldown=1.6,
 BranchInterval=0.75, BranchLength=20, MaxBranches=150,
 MultiplyAfter=45, MaxHearts=3, HoldSeconds=4
}
local rng=Random.new()
local branches=0
local lastDamage={}
local detected={}
local heart
local alive=true
local function randomSpawn()
 local center=region.Position
 local angle=rng:NextNumber(0,math.pi*2)
 local radius=math.sqrt(rng:NextNumber())*math.min(CFG.SpawnRadius,math.max(1,region.Size.X/2),math.max(1,region.Size.Z/2))
 return Vector3.new(center.X+math.cos(angle)*radius, center.Y+3, center.Z+math.sin(angle)*radius)
end
local function makePart(name,size,color,material,parent)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Color=color
 p.Material=material or Enum.Material.Neon; p.Anchored=true; p.CanCollide=false
 p.CanTouch=false; p.CanQuery=true; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
 p.Parent=parent or world; return p
end
local function nearest(position,maxDist)
 local best,bestD=nil,maxDist
 for _,plr in ipairs(Players:GetPlayers()) do
  local ch=plr.Character; local root=ch and ch:FindFirstChild("HumanoidRootPart")
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  if root and hum and hum.Health>0 then
   local d=(root.Position-position).Magnitude
   if d<bestD then best,bestD=plr,d end
  end
 end
 return best,bestD
end
local function hasLineOfSight(fromPos,character)
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if not root then return false end
 local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={world,character}
 local result=Workspace:Raycast(fromPos,root.Position-fromPos,params)
 return result==nil
end
local function makeBranch(startPos,targetPos,thickness,life)
 if branches>=CFG.MaxBranches then return end
 branches+=1
 local delta=targetPos-startPos
 if delta.Magnitude<1 then branches-=1; return end
 local part=makePart("VirusVein",Vector3.new(thickness,thickness,0.5),Color3.fromRGB(145,0,18),Enum.Material.Neon)
 part.CFrame=CFrame.lookAt((startPos+targetPos)/2,targetPos)*CFrame.Angles(math.pi/2,0,0)
 part.Size=Vector3.new(thickness,thickness,0.2)
 local goal={Size=Vector3.new(thickness,thickness,delta.Magnitude),CFrame=CFrame.lookAt((startPos+targetPos)/2,targetPos)*CFrame.new(0,0,-delta.Magnitude/2)*CFrame.Angles(math.pi/2,0,0)}
 local tw=TweenService:Create(part,TweenInfo.new(math.clamp(delta.Magnitude/22,0.25,1.5),Enum.EasingStyle.Quad,Enum.EasingDirection.Out),goal)
 tw:Play()
 if life then Debris:AddItem(part,life) end
 task.delay(life or 18,function() branches=math.max(0,branches-1) end)
end
local function createHeart(position,index)
 local core=makePart(index==1 and "VirusHeart" or "VirusSeed",Vector3.new(4,4,4),Color3.fromRGB(190,0,24),Enum.Material.Neon)
 core.Shape=Enum.PartType.Block; core.CFrame=CFrame.new(position); core.CanTouch=true
 local light=Instance.new("PointLight",core); light.Color=Color3.fromRGB(255,0,30); light.Brightness=3; light.Range=24
 local pulse=Instance.new("Attachment",core)
 local prompt=Instance.new("ProximityPrompt")
 prompt.Name="DestroyVirusPrompt"; prompt.ActionText="Destruir coração"; prompt.ObjectText="Núcleo do vírus"
 prompt.HoldDuration=CFG.HoldSeconds; prompt.MaxActivationDistance=9; prompt.RequiresLineOfSight=false
 prompt.KeyboardKeyCode=Enum.KeyCode.E; prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
 prompt.Parent=core
 prompt.Enabled=false
 prompt.Triggered:Connect(function(plr)
  if not alive or not core.Parent then return end
  local ch=plr.Character; local root=ch and ch:FindFirstChild("HumanoidRootPart")
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  if not root or not hum or hum.Health<=0 then return end
  if detected[plr] then return end
  if (root.Position-core.Position).Magnitude>11 then return end
  alive=false
  local boom=Instance.new("Explosion"); boom.Position=core.Position; boom.BlastRadius=0; boom.Parent=Workspace
  core:Destroy()
  for _,v in ipairs(world:GetChildren()) do
   if v.Name=="VirusVein" or v.Name=="VirusDecoy" or v.Name=="VirusSeed" then v:Destroy() end
  end
  local msg=Instance.new("Message"); msg.Text=plr.Name.." destruiu o coração do vírus!"; msg.Parent=Workspace
  Debris:AddItem(msg,4)
 end)
 return core,prompt
end
local function spawnDecoy(plr,position)
 -- A temporary red silhouette copies the player's current body proportions/clothes.
 local character=plr.Character
 if not character then return end
 local clone=character:Clone()
 clone.Name="VirusDecoy"
 for _,d in ipairs(clone:GetDescendants()) do
  if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Tool") then d:Destroy()
  elseif d:IsA("BasePart") then
   d.Anchored=true; d.CanCollide=false; d.CanTouch=false
   d.Color=Color3.fromRGB(90,0,18); d.Material=Enum.Material.Neon
  end
 end
 local h=clone:FindFirstChildOfClass("Humanoid"); if h then h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
 clone.Parent=world
 local root=clone:FindFirstChild("HumanoidRootPart")
 if root then root.CFrame=CFrame.new(position) end
 Debris:AddItem(clone,12)
end
local function attackPlayer(plr,dist)
 local ch=plr.Character; local root=ch and ch:FindFirstChild("HumanoidRootPart")
 local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 if not root or not hum or hum.Health<=0 then return end
 local now=os.clock()
 if dist<CFG.AttackDistance and now-(lastDamage[plr] or 0)>=CFG.DamageCooldown then
  lastDamage[plr]=now; hum:TakeDamage(CFG.Damage)
 end
 local origin=heart and heart.Position or region.Position
 local direction=(root.Position-origin)
 if direction.Magnitude>1 then
  local side=Vector3.new(-direction.Z,0,direction.X).Unit
  for i=-1,1 do
   local target=root.Position+side*i*3+Vector3.new(0,rng:NextNumber(-1,3),0)
   makeBranch(origin,target,rng:NextNumber(0.7,1.5),8)
  end
 end
end

heart=createHeart(randomSpawn(),1)
local prompt=heart:FindFirstChildOfClass("ProximityPrompt")
local startTime=os.clock()
local lastBranch=0
local lastSeed=startTime
local decoyDone={}
RunService.Heartbeat:Connect(function()
 if not alive or not heart or not heart.Parent then return end
 local now=os.clock()
 local nearestPlayer,dist=nearest(heart.Position,CFG.DetectRange)
 local canWin=false
 if nearestPlayer then
  local ch=nearestPlayer.Character
  local root=ch and ch:FindFirstChild("HumanoidRootPart")
  local visible=root and hasLineOfSight(heart.Position,ch)
  local angleOK=false
  if root then
   local toward=(root.Position-heart.Position).Unit
   angleOK=heart.CFrame.LookVector:Dot(toward)>math.cos(math.rad(CFG.DetectAngle/2))
  end
  local isDetected=visible and angleOK and dist<CFG.DetectRange
  if isDetected then
   detected[nearestPlayer]=true
   if not decoyDone[nearestPlayer] then
    decoyDone[nearestPlayer]=true
    spawnDecoy(nearestPlayer,root.Position+Vector3.new(7,0,7))
   end
   if now-lastBranch>CFG.BranchInterval then
    lastBranch=now; attackPlayer(nearestPlayer,dist)
   end
  else
   detected[nearestPlayer]=nil
   if root and dist<11 and prompt then canWin=true end
  end
 end
 if prompt then prompt.Enabled=canWin end
 if now-startTime>CFG.MultiplyAfter and now-lastSeed>CFG.MultiplyAfter and CFG.MaxHearts>1 then
  lastSeed=now
  local count=0
  for _,v in ipairs(world:GetChildren()) do if v.Name=="VirusSeed" then count+=1 end end
  if count<CFG.MaxHearts-1 then
   local offset=Vector3.new(rng:NextNumber(-18,18),0,rng:NextNumber(-18,18))
   createHeart(region.Position+offset+Vector3.new(0,3,0),count+2)
  end
 end
end)
print("[TheVirus] Runtime active. Approach the heart unseen and hold the prompt to destroy it.")
]==]
 runtime.Parent=server
 ChangeHistoryService:SetWaypoint("The Virus - install runtime")
 setStatus("instalado! dê Play para iniciar")
end)
button("5 • Limpar região",Color3.fromRGB(65,65,75)).MouseButton1Click:Connect(function()
 local r=workspace:FindFirstChild("VirusSpawnRegion"); if r then r:Destroy() end
 pointA=nil; pointB=nil; setStatus("região removida")
end)
label("Dica: use Play para testar. O botão de destruir aparece como prompt de segurar no celular quando o coração não detecta você.",58,Color3.fromRGB(170,170,185))
openButton.Click:Connect(function() widget.Enabled=not widget.Enabled end)
