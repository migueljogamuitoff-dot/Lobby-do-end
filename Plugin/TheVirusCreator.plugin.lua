-- THE VIRUS CREATOR - Plugin local Roblox Studio/Rustudio
-- Marca dois cantos, cria a regiao e instala o nucleo do monstro.
local toolbar=plugin:CreateToolbar("The Virus")
local toggle=toolbar:CreateButton("TheVirusCreator","Abrir The Virus Creator","")
local info=DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,300,330,260,280)
local ui=plugin:CreateDockWidgetPluginGui("TheVirusCreator",info)
ui.Title="THE VIRUS CREATOR"
local mouse=plugin:GetMouse()
local a,b,mode,region=nil,nil,nil,nil
local frame=Instance.new("Frame"); frame.Size=UDim2.fromScale(1,1); frame.BackgroundColor3=Color3.fromRGB(25,18,20); frame.Parent=ui
local title=Instance.new("TextLabel"); title.Size=UDim2.new(1,0,0,45); title.BackgroundTransparency=1; title.Text="🩸 THE VIRUS CREATOR"; title.TextColor3=Color3.fromRGB(255,90,100); title.Font=Enum.Font.GothamBlack; title.TextSize=18; title.Parent=frame
local status=Instance.new("TextLabel"); status.Position=UDim2.new(0,8,1,-48); status.Size=UDim2.new(1,-16,0,42); status.BackgroundTransparency=1; status.TextWrapped=true; status.TextColor3=Color3.new(1,1,1); status.Text="Marque dois cantos da area onde o nucleo pode nascer."; status.Parent=frame
local function say(s) status.Text=s end
local function button(label,y,fn)
 local x=Instance.new("TextButton"); x.Position=UDim2.new(0,10,0,y); x.Size=UDim2.new(1,-20,0,38); x.BackgroundColor3=Color3.fromRGB(120,0,18); x.TextColor3=Color3.new(1,1,1); x.Font=Enum.Font.GothamBold; x.TextSize=14; x.Text=label; x.Parent=frame; x.MouseButton1Click:Connect(fn)
end
button("1. Marcar canto A",55,function() mode="A"; say("Clique no primeiro ponto do mapa.") end)
button("2. Marcar canto B",100,function() mode="B"; say("Clique no canto oposto do mapa.") end)
button("3. Criar / atualizar regiao",145,function()
 if not a or not b then say("Marque os cantos A e B primeiro."); return end
 if region then region:Destroy() end
 local minX,maxX=math.min(a.X,b.X),math.max(a.X,b.X); local minZ,maxZ=math.min(a.Z,b.Z),math.max(a.Z,b.Z)
 region=Instance.new("Part"); region.Name="VirusSpawnRegion"; region.Anchored=true; region.CanCollide=false; region.Transparency=0.72; region.Material=Enum.Material.ForceField; region.Color=Color3.fromRGB(180,0,25)
 region.Size=Vector3.new(math.max(8,maxX-minX),2,math.max(8,maxZ-minZ)); region.Position=Vector3.new((minX+maxX)/2,math.max(a.Y,b.Y)+1,(minZ+maxZ)/2); region.Parent=workspace
 say("Regiao criada. O nucleo sera sorteado dentro dela a cada Play.")
end)
button("4. Instalar monstro",190,function()
 if not region or not region.Parent then say("Crie a regiao primeiro."); return end
 local sss=game:GetService("ServerScriptService"); local old=sss:FindFirstChild("TheVirusRuntime"); if old then old:Destroy() end
 local runtime=Instance.new("Script"); runtime.Name="TheVirusRuntime"
 runtime.Source=[==[
local Players=game:GetService("Players")
local TweenService=game:GetService("TweenService")
local region=workspace:WaitForChild("VirusSpawnRegion")
local folder=workspace:FindFirstChild("TheVirusWorld") or Instance.new("Folder"); folder.Name="TheVirusWorld"; folder.Parent=workspace
local DETECT_RANGE=55
local CLOSE_RANGE=18
local BRANCH_INTERVAL=1.6
local BRANCH_SPEED=11
local MAX_BRANCHES=100
local branchCount=0
local function randomPoint()
 return region.Position+Vector3.new((math.random()-.5)*math.max(0,region.Size.X-5),2,(math.random()-.5)*math.max(0,region.Size.Z-5))
end
local heart=Instance.new("Part"); heart.Name="VirusHeart"; heart.Size=Vector3.new(4,4,4); heart.Position=randomPoint(); heart.Anchored=true; heart.Material=Enum.Material.Neon; heart.Color=Color3.fromRGB(115,0,12); heart.Parent=folder
local glow=Instance.new("PointLight"); glow.Color=heart.Color; glow.Brightness=2; glow.Range=16; glow.Parent=heart
local function nearest()
 local best,dist
 for _,p in ipairs(Players:GetPlayers()) do
  local c=p.Character; local h=c and c:FindFirstChildOfClass("Humanoid"); local r=c and c:FindFirstChild("HumanoidRootPart")
  if h and h.Health>0 and r then local d=(r.Position-heart.Position).Magnitude; if d<=DETECT_RANGE and (not dist or d<dist) then best,dist=p,d end end
 end
 return best,dist
end
local function grow(target)
 if branchCount>=MAX_BRANCHES then return end
 local start=heart.Position; local v=Vector3.new(target.X-start.X,0,target.Z-start.Z); if v.Magnitude<1 then return end
 local dir=v.Unit; local len=math.min(22,v.Magnitude)
 local p=Instance.new("Part"); p.Name="VirusVein"; p.Anchored=true; p.CanCollide=false; p.Material=Enum.Material.Neon; p.Color=Color3.fromRGB(150,0,20); p.Size=Vector3.new(1.2,1.2,.2); p.CFrame=CFrame.lookAt(start,start+dir); p.Parent=folder; branchCount+=1
 TweenService:Create(p,TweenInfo.new(len/BRANCH_SPEED),{Size=Vector3.new(1.2,1.2,len),CFrame=CFrame.lookAt(start+dir*(len/2),start+dir*len)}):Play()
end
local last=0; local attack={}
while heart.Parent do
 local player,d=nearest()
 if player and os.clock()-last>=BRANCH_INTERVAL then
  last=os.clock(); local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if root then
   grow(root.Position)
   if d<=CLOSE_RANGE then for n=-1,1 do grow(root.Position+Vector3.new(n*5,0,math.random(-5,5))) end end
  end
 end
 if player and d and d<5 and os.clock()-(attack[player] or 0)>2 then
  attack[player]=os.clock(); local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid"); if h then h:TakeDamage(8) end
 end
 task.wait(.15)
end
]==]
 runtime.Parent=sss
 say("Monstro instalado! O nucleo muda de lugar aleatoriamente a cada Play.")
end)
button("Limpar regiao",235,function() a=nil; b=nil; mode=nil; if region then region:Destroy(); region=nil end; say("Regiao removida. Marque A e B novamente.") end)
mouse.Button1Down:Connect(function()
 if not ui.Enabled or not mode then return end
 local hit=mouse.Hit; if not hit then return end
 if mode=="A" then a=hit.Position; mode=nil; say("Canto A marcado. Agora marque B.")
 elseif mode=="B" then b=hit.Position; mode=nil; say("Canto B marcado. Crie a regiao.") end
end)
toggle.Click:Connect(function() ui.Enabled=not ui.Enabled end)
