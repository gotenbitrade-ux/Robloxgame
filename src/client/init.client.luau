-- Tampilan di layar pemain: kamera, tombol, dan animasi.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Views = require(Shared:WaitForChild("Views")) :: any
local Mesh = require(Shared:WaitForChild("Mesh")) :: any
Mesh.await("karakter", 15)
local Anim = require(Shared:WaitForChild("Anim")) :: any
local Rigs = require(Shared:WaitForChild("Rigs")) :: any
local Efek = require(Shared:WaitForChild("Efek")) :: any
local Kamera = require(Shared:WaitForChild("Kamera")) :: any
local Peta = require(Shared:WaitForChild("Peta")) :: any
local mapId = Config.MAP
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local stateEvent = remotes:WaitForChild("State") :: RemoteEvent
local actionEvent = remotes:WaitForChild("Action") :: RemoteEvent

local player = Players.LocalPlayer
local INK = Color3.fromRGB(28, 26, 44)
local PANEL = Color3.fromRGB(46, 43, 70)
local CREAM = Color3.fromRGB(242, 230, 206)
local AMBER = Color3.fromRGB(255, 176, 74)
local CORAL = Color3.fromRGB(226, 98, 84)

---------------------------------------------------------------- antarmuka
local gui = Instance.new("ScreenGui")
gui.Name = "MercusuarUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end

local function label(parent: Instance, text: string, size: UDim2, pos: UDim2, px: number, color: Color3?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.Text = text
	l.Size = size
	l.Position = pos
	l.TextColor3 = color or CREAM
	l.TextScaled = true
	l.TextWrapped = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = px
	limit.Parent = l
	l.Parent = parent
	return l
end

local function panel(parent: Instance, size: UDim2, pos: UDim2, anchor: Vector2): Frame
	local f = Instance.new("Frame")
	f.BackgroundColor3 = INK
	f.BackgroundTransparency = 0.15
	f.BorderSizePixel = 0
	f.Size = size
	f.Position = pos
	f.AnchorPoint = anchor
	f.Parent = parent
	corner(f, 10)
	return f
end

local top = panel(gui, UDim2.new(0.5, 0, 0, 44), UDim2.new(0.5, 0, 0, 4), Vector2.new(0.5, 0))
local baraText = label(top, "Bara 0", UDim2.new(0.3, -12, 0.7, 0), UDim2.new(0, 10, 0.15, 0), 20, AMBER)
local waveText = label(top, "Bersiap", UDim2.new(0.36, 0, 0.7, 0), UDim2.new(0.31, 0, 0.15, 0), 18)
local coreBack = Instance.new("Frame")
coreBack.BackgroundColor3 = PANEL
coreBack.BorderSizePixel = 0
coreBack.Size = UDim2.new(0.3, -10, 0.6, 0)
coreBack.Position = UDim2.new(0.7, 0, 0.2, 0)
coreBack.Parent = top
corner(coreBack, 6)
local coreFill = Instance.new("Frame")
coreFill.BackgroundColor3 = CORAL
coreFill.BorderSizePixel = 0
coreFill.Size = UDim2.fromScale(1, 1)
coreFill.Parent = coreBack
corner(coreFill, 6)
local coreText = label(coreBack, "Mercusuar", UDim2.fromScale(1, 0.8), UDim2.fromScale(0, 0.1), 14)

local message = label(gui, "", UDim2.new(0.6, 0, 0, 30), UDim2.new(0.2, 0, 0, 54), 22)
message.TextStrokeTransparency = 0.4
local banner = label(gui, "", UDim2.new(0.8, 0, 0, 70), UDim2.new(0.1, 0, 0.3, 0), 48, AMBER)
banner.TextStrokeTransparency = 0.2
banner.Visible = false

local messageToken = 0
local function say(text: string, color: Color3?)
	messageToken += 1
	local token = messageToken
	message.Text = text
	message.TextColor3 = color or CREAM
	task.delay(2, function()
		if token == messageToken then
			message.Text = ""
		end
	end)
end

local bannerToken = 0
local function shout(text: string, seconds: number)
	bannerToken += 1
	local token = bannerToken
	banner.Text = text
	banner.Visible = true
	task.delay(seconds, function()
		if token == bannerToken then
			banner.Visible = false
		end
	end)
end

local selected = "Tungku" -- nama penjaga, "naik", atau "bongkar"
local cards: { [string]: TextButton } = {}
local bar = panel(gui, UDim2.new(0.86, 0, 0.21, 0), UDim2.new(0.5, 0, 1, -4), Vector2.new(0.5, 1))
local barLimit = Instance.new("UISizeConstraint")
barLimit.MaxSize = Vector2.new(1120, 120)
barLimit.MinSize = Vector2.new(420, 72)
barLimit.Parent = bar

local function locked(def: any): boolean
	return def ~= nil and def.unlock ~= nil and (tonumber(player:GetAttribute("Bintang_" .. def.unlock)) or 0) < 1
end
local function starText(n: number): string
	return string.rep("★", n) .. string.rep("☆", 3 - n)
end

local function refreshCards(bara: number)
	for name, card in cards do
		local def = Config.UNITS[name]
		local shut = locked(def)
		local view = card:FindFirstChildOfClass("ViewportFrame")
		if view then
			view.ImageColor3 = if shut then Color3.fromRGB(60, 60, 72) else Color3.new(1, 1, 1)
		end
		local sub = card:FindFirstChild("Harga") :: TextLabel?
		if sub and def then
			sub.Text = if shut then "Terkunci" else tostring(def.cost)
		end
		card.BackgroundColor3 = if name == selected then Color3.fromRGB(92, 82, 138) else PANEL
		card.BackgroundTransparency = if def and bara < def.cost then 0.55 else 0
		local stroke = card:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Enabled = name == selected
		end
	end
end

local lastBara = 0
local function addCard(index: number, key: string, title: string, sub: string, hint: string)
	local count = #Config.UNIT_ORDER + 2
	local b = Instance.new("TextButton")
	b.Name = key
	b.Text = ""
	b.AutoButtonColor = true
	b.BorderSizePixel = 0
	b.Size = UDim2.new(1 / count, -6, 1, -10)
	b.Position = UDim2.new((index - 1) / count, 3, 0, 5)
	b.Parent = bar
	corner(b, 8)
	local stroke = Instance.new("UIStroke")
	stroke.Color = AMBER
	stroke.Thickness = 2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = b
	label(b, title, UDim2.new(1, -6, 0.24, 0), UDim2.new(0, 3, 0.54, 0), 14)
	label(b, sub, UDim2.new(1, -6, 0.2, 0), UDim2.new(0, 3, 0.78, 0), 14, AMBER).Name = "Harga"
	if Config.UNITS[key] then
		local view = Instance.new("ViewportFrame")
		view.BackgroundTransparency = 1
		view.Size = UDim2.new(1, 0, 0.54, 0)
		view.Ambient = Color3.fromRGB(200, 200, 210)
		view.LightColor = Color3.new(1, 1, 1)
		local cam = Instance.new("Camera")
		cam.FieldOfView = 35
		cam.CFrame = CFrame.lookAt(Vector3.new(9, 7, 10), Vector3.new(0, 2.4, 0))
		cam.Parent = view
		view.CurrentCamera = cam
		Views.unit(key).Parent = view
		view.Parent = b
	else
		label(b, if key == "naik" then "+" else "×", UDim2.new(1, 0, 0.5, 0), UDim2.new(0, 0, 0.04, 0), 40, if key == "naik" then AMBER else CORAL)
	end
	b.Activated:Connect(function()
		local def = Config.UNITS[key]
		if locked(def) then
			say("Menangkan " .. Peta.LIST[def.unlock].name .. " untuk membuka " .. def.name, CORAL)
			return
		end
		selected = key
		refreshCards(lastBara)
		say(hint)
	end)
	cards[key] = b
end

for i, kind in Config.UNIT_ORDER do
	local def = Config.UNITS[kind]
	addCard(i, kind, def.name, tostring(def.cost), def.info .. ". Tekan petak untuk memasang.")
end
addCard(#Config.UNIT_ORDER + 1, "naik", "Naikkan", "level", "Tekan penjaga untuk menaikkan levelnya.")
addCard(#Config.UNIT_ORDER + 2, "bongkar", "Bongkar", "+Bara", "Tekan penjaga untuk membongkarnya.")
refreshCards(0)
player.AttributeChanged:Connect(function()
	refreshCards(lastBara)
end)

---------------------------------------------------------------- kamera
local overview = true
local controls: any = nil
task.spawn(function()
	local ok, result = pcall(function()
		local module = player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 10)
		return (require(module :: any) :: any):GetControls()
	end)
	if ok then
		controls = result
		if overview then
			controls:Disable()
		end
	end
end)

local function button(text: string, size: UDim2, pos: UDim2, anchor: Vector2): TextButton
	local b = Instance.new("TextButton")
	b.Size = size
	b.AnchorPoint = anchor
	b.Position = pos
	b.BackgroundColor3 = PANEL
	b.TextColor3 = CREAM
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.Text = text
	b.Parent = gui
	corner(b, 8)
	return b
end

-- kamera memutar: seret untuk berputar 360 derajat, cubit atau roda tetikus untuk mendekat
local cam = { view = "atas", yaw = 0, pitch = 57, zoom = 1, focus = Vector3.new(28, 0, 6) }
local shown = { yaw = 0, pitch = 57, distance = 120, fov = Kamera.FOV, focus = Vector3.new(28, 0, 6) } -- yang sedang terlihat, menyusul cam dengan halus
local spinning = false
local viewButtons: { [string]: TextButton } = {}

local function markViews()
	for name, b in viewButtons do
		local on = if name == "putar" then spinning else name == cam.view
		b.BackgroundColor3 = if on then AMBER else PANEL
		b.TextColor3 = if on then INK else CREAM
		b.Visible = overview
	end
end

local function chooseView(name: string)
	if name == "putar" and spinning then
		spinning = false
		markViews()
		return
	end
	local v = Kamera.VIEWS[name]
	spinning = v.spin == true
	cam.view, cam.pitch, cam.zoom = name, v.pitch, 1
	cam.focus = Vector3.new(v.focus[1], v.focus[2], v.focus[3])
	if not spinning then
		cam.yaw += Kamera.turn(cam.yaw, v.yaw)
	end
	markViews()
end

for i, item in { { "atas", "Atas" }, { "penjaga", "Hadap laut" }, { "putar", "Putar 360°" }, { "depan", "Depan musuh" }, { "belakang", "Belakang musuh" } } do
	local b = button(item[2], UDim2.new(0, 124, 0, 32), UDim2.new(0, 8, 0, 54 + (i - 1) * 36), Vector2.zero)
	b.Activated:Connect(function()
		chooseView(item[1])
	end)
	viewButtons[item[1]] = b
end
markViews()

local camButton = button("Jalan kaki", UDim2.new(0, 92, 0, 40), UDim2.new(1, -8, 0, 56), Vector2.new(1, 0))
camButton.Activated:Connect(function()
	overview = not overview
	camButton.Text = if overview then "Jalan kaki" else "Kamera peta"
	markViews()
	if not overview then
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end
	if controls then
		if overview then
			controls:Disable()
		else
			controls:Enable()
		end
	end
end)

-- ganti peta sebelum gelombang pertama
local mapButton = button("Map", UDim2.new(0, 226, 0, 36), UDim2.new(1, -8, 0, 126), Vector2.new(1, 0))
mapButton.Activated:Connect(function()
	actionEvent:FireServer("peta", Peta.next(mapId))
end)

-- mercusuar dibuat tembus pandang bila menghalangi kamera
local towerParts: { BasePart } = {}
local towerHidden = false
local function findTower()
	local map = workspace:FindFirstChild("Dunia")
	if not map then
		return
	end
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "Petak" then
			local flat = Vector2.new(d.Position.X - Peta.LIST[mapId].tower[1], d.Position.Z - Peta.LIST[mapId].tower[2])
			local own = d:FindFirstAncestor("Mercusuar") ~= nil
			if own or (d:FindFirstAncestor("Hiasan") and flat.Magnitude < 5.5) then
				d.CanQuery = false
				table.insert(towerParts, d)
			end
		end
	end
end
local function hideTower(hidden: boolean)
	if hidden ~= towerHidden then
		towerHidden = hidden
		table.clear(towerParts) -- dicari ulang karena mesh detail bisa datang belakangan
		findTower()
		for _, p in towerParts do
			p.LocalTransparencyModifier = if hidden then 0.93 else 0
		end
	end
end

local function placeCamera(dt: number, target: Vector3?)
	local camera = workspace.CurrentCamera
	if not camera or not overview then
		hideTower(false)
		return
	end
	camera.CameraType = Enum.CameraType.Scriptable
	if spinning then
		cam.yaw += Kamera.SPIN * dt
	end
	local v = Kamera.VIEWS[cam.view]
	if v.follow and target then
		cam.focus = target + Vector3.new(0, 3, 0)
	end
	local screen = camera.ViewportSize
	local aspect = screen.X / math.max(screen.Y, 1)
	local distance = (v.distance or Kamera.fit(aspect)) * math.max(1, (v.wide or 0) / aspect) * cam.zoom
	local k = 1 - math.exp(-6 * dt)
	shown.yaw += (cam.yaw - shown.yaw) * k
	shown.fov += ((v.fov or Kamera.FOV) - shown.fov) * k
	camera.FieldOfView = shown.fov
	shown.pitch += (cam.pitch - shown.pitch) * k
	shown.distance += (distance - shown.distance) * k
	shown.focus = shown.focus:Lerp(cam.focus, 1 - math.exp(-3.5 * dt))
	local x, y, z = Kamera.eye(shown.yaw, shown.pitch, shown.distance)
	local eye = shown.focus + Vector3.new(x, y, z)
	camera.CFrame = CFrame.lookAt(eye, shown.focus)
	local tower = Peta.LIST[mapId].tower
	hideTower(Kamera.blocked(eye.X, eye.Z, shown.focus.X, shown.focus.Z, tower[1], tower[2]))
end

-- daftar pemain bawaan menutupi tombol, jadi rekor ditampilkan sendiri
local bestText = label(gui, "Rekor 0", UDim2.new(0, 92, 0, 20), UDim2.new(1, -100, 0, 100), 14, AMBER)
bestText.TextStrokeTransparency = 0.5
task.spawn(function()
	local best = player:WaitForChild("leaderstats"):WaitForChild("Rekor") :: IntValue
	bestText.Text = "Rekor " .. best.Value
	best.Changed:Connect(function(value)
		bestText.Text = "Rekor " .. value
	end)
end)

-- chat dimulai tertutup dan tetap bisa dibuka lewat ikonnya.
-- SetCore bisa gagal saat game baru dimuat, jadi dicoba beberapa kali.
task.spawn(function()
	for _ = 1, 20 do
		local ok = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
			StarterGui:SetCore("ChatActive", false)
		end)
		if ok then
			break
		end
		task.wait(0.5)
	end
end)

---------------------------------------------------------------- petak
local folder = Instance.new("Folder")
folder.Name = "Tampilan"
folder.Parent = workspace

local function press(lane: number, col: number)
	if selected == "naik" or selected == "bongkar" then
		actionEvent:FireServer(selected, lane, col)
	else
		actionEvent:FireServer("pasang", lane, col, selected)
	end
end


-- cari petak atau penjaga di bawah jari
local function tap(at: Vector3)
	local camera = workspace.CurrentCamera
	local ray = camera:ScreenPointToRay(at.X, at.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = if player.Character then { player.Character } else {}
	params.IgnoreWater = true
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 2000, params)
	local node: Instance? = hit and hit.Instance
	while node and node ~= workspace do
		local lane, col = node:GetAttribute("Lane"), node:GetAttribute("Col")
		if type(lane) == "number" and type(col) == "number" then
			press(lane, col)
			return
		end
		node = node.Parent
	end
end

-- geser = putar kamera, ketuk tanpa geser = pasang penjaga
local fingers = 0
local drag: { input: InputObject, start: Vector3, last: Vector3, moved: boolean }? = nil
UserInputService.InputBegan:Connect(function(input, processed)
	local touch = input.UserInputType == Enum.UserInputType.Touch
	if touch then
		fingers += 1
		if fingers > 1 and drag then
			drag.moved = true -- dua jari berarti mencubit, bukan mengetuk
		end
	end
	if processed or drag or not (touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
		return
	end
	drag = { input = input, start = input.Position, last = input.Position, moved = fingers > 1 }
end)
UserInputService.InputChanged:Connect(function(input, processed)
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		if overview and not processed then
			cam.zoom = math.clamp(cam.zoom * (1 - input.Position.Z * 0.1), Kamera.MIN_ZOOM, Peta.LIST[mapId].zoom or Kamera.MAX_ZOOM)
		end
		return
	end
	local d = drag
	if not d or not (input == d.input or input.UserInputType == Enum.UserInputType.MouseMovement) then
		return
	end
	local delta = input.Position - d.last
	d.last = input.Position
	if (input.Position - d.start).Magnitude > 12 then
		d.moved = true
	end
	if d.moved and overview and fingers < 2 then
		if spinning then
			spinning = false
			markViews()
		end
		cam.yaw -= delta.X * 0.35
		cam.pitch = math.clamp(cam.pitch + delta.Y * 0.25, Kamera.MIN_PITCH, Kamera.MAX_PITCH)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		fingers = math.max(fingers - 1, 0)
	end
	local d = drag
	if d and (input == d.input or input.UserInputType == Enum.UserInputType.MouseButton1) then
		drag = nil
		if not d.moved then
			tap(input.Position)
		end
	end
end)
local pinchStart = 1
UserInputService.TouchPinch:Connect(function(_, scale, _, state)
	if state == Enum.UserInputState.Begin then
		pinchStart = cam.zoom
	elseif overview then
		cam.zoom = math.clamp(pinchStart / math.max(scale, 0.05), Kamera.MIN_ZOOM, Peta.LIST[mapId].zoom or Kamera.MAX_ZOOM)
	end
end)

---------------------------------------------------------------- objek bergerak
type Bar = { gui: BillboardGui, fill: Frame }
-- puppet + anim hanya ada pada karakter beranimasi (Rigs.luau)
type UnitView = { kind: string, model: Model, level: number, bar: Bar, base: CFrame, cell: number, hp: number, puppet: any, anim: any }
type EnemyView = { model: Model, bar: Bar, pos: Vector3, goal: Vector3, seed: number, hp: number, flinch: number, puppet: any, anim: any }
local unitAt: { [number]: UnitView } = {} -- kunci: jalur * 100 + petak
-- karakter yang sedang memainkan gerakan terakhirnya
type Farewell = { model: Model, puppet: any, anim: any, base: CFrame, left: number }
local dying: { Farewell } = {}
local unitViews: { [number]: UnitView } = {}
local enemyViews: { [number]: EnemyView } = {}

local function healthBar(model: Model, height: number, color: Color3): Bar
	local b = Instance.new("BillboardGui")
	b.Size = UDim2.fromScale(5, 0.6)
	b.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	b.Adornee = model.PrimaryPart :: BasePart
	b.Enabled = false
	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = INK
	back.BorderSizePixel = 0
	back.Parent = b
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = color
	fill.BorderSizePixel = 0
	fill.Parent = back
	b.Parent = model
	return { gui = b, fill = fill }
end

local function setBar(b: Bar, percent: number)
	b.gui.Enabled = percent < 100
	b.fill.Size = UDim2.fromScale(math.clamp(percent / 100, 0, 1), 1)
end

local function ghost(model: Model)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanQuery = false
		end
	end
end

local biteChips: (Vector3, number) -> () -- diisi di bagian efek; kuat 1 = digigit, 2.4 = retak besar
local fallen: { [number]: boolean } = {} -- petak Batu Kantuk yang baru saja lenyap, supaya runtuh sebagai batu

local function syncUnits(list: { any }, popped: { [number]: boolean })
	local seen: { [number]: boolean } = {}
	for _, u in list do
		local id, kind, lane, col, level, hp, armed = u[1], u[2], u[3], u[4], u[5], u[6], u[7]
		seen[id] = true
		local view = unitViews[id]
		local upgraded = view and view.level ~= level
		if upgraded then
			view.model:Destroy()
			view = nil :: any
		end
		if not view then
			local model = Views.unit(kind, level) :: Model
			local base = CFrame.new(Views.at(lane, col) :: Vector3)
			model:PivotTo(base)
			model.Parent = folder
			model:SetAttribute("Lane", lane) -- supaya penjaga bisa diketuk
			model:SetAttribute("Col", col)
			local puppet = Views.puppet(model)
			view = {
				kind = kind,
				model = model, level = level, bar = healthBar(model, if kind == "Mutiara" then 8.6 else 7, if kind == "Mutiara" then Color3.fromRGB(240, 168, 220) else Color3.fromRGB(122, 206, 140)),
				base = base, cell = lane * 100 + col, hp = hp, puppet = puppet,
				anim = puppet and Anim.new(kind, if upgraded then "aksi" else "muncul"),
			}
			unitViews[id] = view
			if kind ~= "Mutiara" then -- kubah berbagi petak dengan penjaga di dalamnya
				unitAt[view.cell] = view
			end
		end
		local hurt = hp < view.hp
		local broke = hp <= 50 and view.hp > 50
		view.hp = hp
		if view.anim then
			Anim.syncUnit(view.anim, hp, armed, hurt)
			if hurt and kind == "Jangkar" then
				biteChips(view.base.Position + Vector3.new(1.9, 2 + math.random() * 2.6, math.random() * 1.6 - 0.8), if broke then 2.4 else 1)
			end
		end
		setBar(view.bar, hp)
	end
	table.clear(fallen)
	for id, view in unitViews do
		if not seen[id] then
			fallen[view.cell] = fallen[view.cell] or view.kind == "Jangkar"
			unitViews[id] = nil
			if view.anim and popped[id] then
				view.bar.gui.Enabled = false
				Anim.play(view.anim, "aksi")
				table.insert(dying, { model = view.model, puppet = view.puppet, anim = view.anim, base = view.base, left = 0.28 })
			else
				view.model:Destroy()
			end
			if unitAt[view.cell] == view then
				unitAt[view.cell] = nil
			end
		end
	end
end

local function syncEnemies(list: { any }, died: { [number]: boolean })
	local seen: { [number]: boolean } = {}
	for _, e in list do
		local id, kind, lane, x, hp, biting = e[1], e[2], e[3], e[4], e[5], e[7]
		seen[id] = true
		local goal = Views.at(lane, x)
		local view = enemyViews[id]
		if not view then
			local model = Views.enemy(kind) :: Model
			ghost(model)
			model:PivotTo(CFrame.new(goal))
			model.Parent = folder
			local puppet = Views.puppet(model)
			local height = if puppet then puppet.height elseif kind == "Gurita" then 12 else 6
			view = {
				model = model, bar = healthBar(model, height, CORAL), pos = goal, goal = goal, seed = id,
				hp = hp, flinch = 0, puppet = puppet, anim = puppet and Anim.new(kind),
			}
			enemyViews[id] = view
		end
		view.goal = goal
		if hp < view.hp then
			view.flinch = 1
		end
		view.hp = hp
		if view.anim then
			Anim.setBase(view.anim, if biting then "serang" else "diam")
		end
		setBar(view.bar, hp)
	end
	for id, view in enemyViews do
		if not seen[id] then
			enemyViews[id] = nil
			if view.anim and died[id] then
				view.bar.gui.Enabled = false
				Anim.play(view.anim, "mati")
				table.insert(dying, { model = view.model, puppet = view.puppet, anim = view.anim, base = CFrame.new(view.pos), left = 1 })
			else
				view.model:Destroy()
			end
		end
	end
end

---------------------------------------------------------------- efek
local function orb(pos: Vector3, size: number, color: Color3): Part
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Size = Vector3.new(size, size, size)
	p.Position = pos
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Parent = folder
	return p
end

local function burst(pos: Vector3, from: number, to: number, seconds: number, color: Color3)
	local p = orb(pos, from, color)
	p.Transparency = 0.3
	TweenService:Create(p, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(to, to, to), Transparency = 1,
	}):Play()
	Debris:AddItem(p, seconds + 0.1)
end

-- butir percikan (Efek.luau) memakai ulang balok yang sama supaya ringan
local MAX_GRAINS = 500
local AWAY = CFrame.new(0, -500, 0)
local FLAT = CFrame.Angles(0, 0, math.pi / 2) -- gelang rebah, cincin tegak
type Live = { part: Part, grain: any, base: Vector3, age: number }
local live: { Live } = {}
local spare: { [string]: { Part } } = { bola = {}, cincin = {}, gelang = {} }

local function grain(g: any, base: Vector3)
	if #live >= MAX_GRAINS then
		return
	end
	local p = table.remove(spare[g.shape])
	if not p then
		p = orb(base, 1, CREAM)
		p.CastShadow = false
		if g.shape ~= "bola" then
			p.Shape = Enum.PartType.Cylinder
		end
	end
	p.Color = Color3.fromRGB(g.color[1], g.color[2], g.color[3])
	p.CFrame = AWAY
	table.insert(live, { part = p, grain = g, base = base, age = 0 })
end

local function sparks(name: string, base: Vector3)
	for _, g in Efek.make(name) do
		grain(g, base)
	end
end

-- Ledakan: kilat, bola api, asap, debu, dan bunga api memakai partikel bawaan Roblox; jumlahnya dari Efek.LEDAKAN
local shake = 0
local PARTICLES = "rbxasset://textures/particles/"
local function sizes(a: number, b: number): NumberSequence
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(0.35, a + (b - a) * 0.75), NumberSequenceKeypoint.new(1, b) })
end
local function fades(start: number, hold: number): NumberSequence
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, start), NumberSequenceKeypoint.new(hold, start), NumberSequenceKeypoint.new(1, 1) })
end
local function puff(parent: Instance, count: number, props: { [string]: any })
	local e = Instance.new("ParticleEmitter")
	e.Enabled = false
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-40, 40)
	e.SpreadAngle = Vector2.new(180, 180)
	for key, value in props do
		(e :: any)[key] = value
	end
	e.Parent = parent
	e:Emit(count)
end

local function explode(name: string, pos: Vector3)
	local r = Efek.LEDAKAN[name]
	local b: number = r.besar
	local smoke = Color3.fromRGB(r.asap[1], r.asap[2], r.asap[3])
	local dust = Color3.fromRGB(r.debu[1], r.debu[2], r.debu[3])
	local core = orb(pos, 0.2, CREAM)
	core.Transparency = 1
	local floor = orb(Vector3.new(pos.X, 1.6, pos.Z), 0.2, CREAM)
	floor.Transparency = 1
	Debris:AddItem(core, 4)
	Debris:AddItem(floor, 4)
	puff(core, r.asapBanyak, {
		Texture = PARTICLES .. "smoke_main.dds", Color = ColorSequence.new(smoke), Lifetime = NumberRange.new(1.6, 2.8),
		Speed = NumberRange.new(b * 0.4, b * 1.5), Drag = 3.4, Acceleration = Vector3.new(0, b * 0.9, 0),
		Size = sizes(b * 0.3, b * 0.95), Transparency = fades(0.25, 0.3), LightInfluence = 0.8, ZOffset = -1,
	})
	puff(core, r.api, {
		Texture = PARTICLES .. "fire_main.dds", Lifetime = NumberRange.new(0.45, 0.95),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 190)), ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 170, 60)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(220, 70, 20)), ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 24, 18)),
		}),
		Speed = NumberRange.new(b * 0.6, b * 3), Drag = 6.5, Acceleration = Vector3.new(0, b * 0.8, 0),
		Size = sizes(b * 0.25, b * 0.75), Transparency = fades(0, 0.45), LightEmission = 0.8, LightInfluence = 0, Brightness = 3,
	})
	puff(core, r.percik, {
		Texture = PARTICLES .. "sparkles_main.dds", Color = ColorSequence.new(Color3.fromRGB(255, 190, 90), Color3.fromRGB(255, 90, 30)),
		Lifetime = NumberRange.new(0.5, 1.2), Speed = NumberRange.new(b * 2, b * 5), Drag = 1.5, Acceleration = Vector3.new(0, -34, 0),
		Size = sizes(0.5, 0.1), Transparency = fades(0, 0.6), LightEmission = 1, LightInfluence = 0, Brightness = 4,
	})
	puff(floor, r.debuBanyak, {
		Texture = PARTICLES .. "smoke_main.dds", Color = ColorSequence.new(dust), Lifetime = NumberRange.new(0.7, 1.3),
		Speed = NumberRange.new(b * 3.5, b * 5.5), Drag = 5.2, SpreadAngle = Vector2.new(6, 180), EmissionDirection = Enum.NormalId.Front,
		Size = sizes(b * 0.2, b * 0.6), Transparency = fades(0.35, 0.2), LightInfluence = 1,
	})
	-- kilat dan cahaya yang menerangi papan
	burst(pos, b * 0.4, b * 1.5, 0.12, Color3.fromRGB(255, 236, 190))
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 160, 80)
	light.Range = 60
	light.Brightness = 12
	light.Parent = core
	TweenService:Create(light, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
	-- bekas gosong yang memudar
	local scorch = orb(Vector3.new(pos.X, 1.12, pos.Z), 1, Color3.fromRGB(26, 22, 20))
	scorch.Shape = Enum.PartType.Cylinder
	scorch.Material = Enum.Material.SmoothPlastic
	scorch.CastShadow = false
	scorch.Size = Vector3.new(0.08, b * 0.9, b * 0.9)
	scorch.CFrame = CFrame.new(scorch.Position) * FLAT
	scorch.Transparency = 0.35
	TweenService:Create(scorch, TweenInfo.new(r.hangus, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
	Debris:AddItem(scorch, r.hangus + 0.1)
	sparks(name, pos)
	shake = math.max(shake, b / 14)
end

-- tembakan meriam ke +X dan hantaman pelurunya
local POWDER = Color3.fromRGB(188, 182, 176)
local FIRE = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 236, 180)), ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 150, 50)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 40, 15)),
})
local function muzzle(pos: Vector3)
	local p = orb(pos, 0.2, CREAM)
	p.Transparency = 1
	Debris:AddItem(p, 1.6)
	local ahead = { EmissionDirection = Enum.NormalId.Right }
	local function jet(count: number, props: { [string]: any })
		for key, value in ahead do
			props[key] = value
		end
		puff(p, count, props)
	end
	jet(8, {
		Texture = PARTICLES .. "smoke_main.dds", Color = ColorSequence.new(POWDER), Lifetime = NumberRange.new(0.6, 1.25), Speed = NumberRange.new(7, 27),
		Drag = 6.5, Acceleration = Vector3.new(0, 2, 0), SpreadAngle = Vector2.new(12, 12), Size = sizes(0.8, 3.4), Transparency = fades(0.45, 0.15), LightInfluence = 0.9,
	})
	jet(8, {
		Texture = PARTICLES .. "fire_main.dds", Color = FIRE, Lifetime = NumberRange.new(0.1, 0.22), Speed = NumberRange.new(14, 36),
		Drag = 12, SpreadAngle = Vector2.new(9, 9), Size = sizes(0.7, 2), Transparency = fades(0, 0.4), LightEmission = 0.9, LightInfluence = 0, Brightness = 4,
	})
	jet(10, {
		Texture = PARTICLES .. "sparkles_main.dds", Color = ColorSequence.new(Color3.fromRGB(255, 190, 90)), Lifetime = NumberRange.new(0.18, 0.5), Speed = NumberRange.new(18, 46),
		Drag = 3, Acceleration = Vector3.new(0, -26, 0), SpreadAngle = Vector2.new(14, 14), Size = sizes(0.25, 0.05), LightEmission = 1, LightInfluence = 0, Brightness = 4,
	})
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 170, 90)
	light.Range = 16
	light.Brightness = 5
	light.Parent = p
	TweenService:Create(light, TweenInfo.new(0.16), { Brightness = 0 }):Play()
	sparks("moncong", pos)
end

local function impact(pos: Vector3)
	local p = orb(pos, 0.2, CREAM)
	p.Transparency = 1
	Debris:AddItem(p, 1.2)
	puff(p, 8, {
		Texture = PARTICLES .. "smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(150, 134, 116)), Lifetime = NumberRange.new(0.45, 0.95), Speed = NumberRange.new(3, 12),
		Drag = 6, Acceleration = Vector3.new(0, 3, 0), Size = sizes(0.7, 3.2), Transparency = fades(0.4, 0.15), LightInfluence = 0.9,
	})
	puff(p, 5, {
		Texture = PARTICLES .. "fire_main.dds", Color = FIRE, Lifetime = NumberRange.new(0.14, 0.3), Speed = NumberRange.new(2, 9),
		Drag = 9, Size = sizes(0.7, 2.2), Transparency = fades(0, 0.4), LightEmission = 0.9, LightInfluence = 0, Brightness = 3,
	})
	puff(p, 12, {
		Texture = PARTICLES .. "sparkles_main.dds", Color = ColorSequence.new(Color3.fromRGB(255, 180, 80)), Lifetime = NumberRange.new(0.25, 0.65), Speed = NumberRange.new(6, 20),
		Drag = 1.6, Acceleration = Vector3.new(0, -40, 0), Size = sizes(0.25, 0.05), LightEmission = 1, LightInfluence = 0, Brightness = 4,
	})
	sparks("kena", pos)
end

-- pecahan batu sungguhan: terpental, memantul di papan, lalu menghilang
local ROCKS = { Color3.fromRGB(127, 118, 132), Color3.fromRGB(104, 96, 112), Color3.fromRGB(146, 134, 140) }
local function chunks(pos: Vector3, count: number, size: number, spread: number, speed: number)
	for i = 1, count do
		local a, z = math.random() * math.pi * 2, size * (0.4 + math.random() * 0.6)
		local p = Instance.new("Part")
		p.Size = Vector3.new(z, z * 0.75, z * 0.9)
		p.Material = Enum.Material.Slate
		p.Color = ROCKS[i % #ROCKS + 1]
		p.CFrame = CFrame.new(pos + Vector3.new((math.random() - 0.5) * spread, (math.random() - 0.5) * spread, (math.random() - 0.5) * spread))
			* CFrame.Angles(a, a * 1.7, a * 2.3)
		p.CanQuery = false
		p.CanTouch = false
		p.Parent = folder
		p.AssemblyLinearVelocity = Vector3.new(math.cos(a) * speed + speed * 0.3, speed * (1.2 + math.random() * 1.6), math.sin(a) * speed)
		p.AssemblyAngularVelocity = Vector3.new(a * 4, a * 3, -a * 4)
		local life = 1.6 + math.random()
		task.delay(life - 0.35, function()
			if p.Parent then
				TweenService:Create(p, TweenInfo.new(0.35), { Transparency = 1 }):Play()
			end
		end)
		Debris:AddItem(p, life)
	end
end

local function stoneDust(pos: Vector3, count: number, size: number)
	local p = orb(pos, 0.2, CREAM)
	p.Transparency = 1
	Debris:AddItem(p, 1.8)
	puff(p, count, {
		Texture = PARTICLES .. "smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(168, 158, 164)), Lifetime = NumberRange.new(0.5, 1.2), Speed = NumberRange.new(1.5, 7),
		Drag = 5.5, Size = sizes(size * 0.3, size), Transparency = fades(0.4, 0.15), LightInfluence = 0.9,
	})
end

biteChips = function(pos, power)
	stoneDust(pos, math.floor(7 * power), 2 + power * 0.5)
	chunks(pos, math.floor(5 * power), 0.4 + 0.12 * power, 0.7, 8 + power)
	if power > 1 then
		shake = math.max(shake, 0.07 * power)
	end
end

-- Batu Kantuk habis dimakan: runtuh menjadi bongkahan dan awan debu
local function crumble(pos: Vector3)
	stoneDust(pos, 24, 4.5)
	chunks(pos, 22, 1.2, 3.4, 7)
	shake = math.max(shake, 0.25)
end

type Shot = { part: Part, from: Vector3, goal: Vector3, age: number, time: number, far: number, ice: boolean }
local shots: { Shot } = {}
local ICE = Color3.fromRGB(196, 232, 255)
local function shoot(from: Vector3, goal: Vector3, ice: boolean?)
	local far = (goal - from).Magnitude
	local p = orb(from, 1.15, Color3.fromRGB(58, 54, 56)) -- peluru besi berekor asap tipis
	p.Material = if ice then Enum.Material.Neon else Enum.Material.Metal
	if ice then
		p.Color = ICE
	end
	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = PARTICLES .. "smoke_main.dds"
	smoke.Color = ColorSequence.new(if ice then ICE else POWDER)
	smoke.Rate = 45
	smoke.Lifetime = NumberRange.new(0.35, 0.65)
	smoke.Speed = NumberRange.new(0, 1)
	smoke.Size = sizes(0.6, 1.7)
	smoke.Transparency = fades(0.65, 0.1)
	smoke.Parent = p
	table.insert(shots, { part = p, from = from, goal = goal, age = 0, time = Efek.flight(far), far = far, ice = ice == true })
end

-- gelombang suara terompet yang menyapu satu jalur
-- Terompet Kabut: kabut bertekanan dari corong ke +X, lalu dinding kabut yang menyapu jalur
local FOG = ColorSequence.new(Color3.fromRGB(214, 224, 234))
local function fogEmitter(parent: Instance, props: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = PARTICLES .. "smoke_main.dds"
	e.Color = FOG
	e.EmissionDirection = Enum.NormalId.Right
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-60, 60)
	e.LightInfluence = 0.8
	for key, value in props do
		(e :: any)[key] = value
	end
	e.Parent = parent
	return e
end
local function hornBlast(pos: Vector3)
	local p = orb(pos, 0.2, CREAM)
	p.Transparency = 1
	local fog = fogEmitter(p, {
		Rate = 130, Lifetime = NumberRange.new(0.55, 1.35), Speed = NumberRange.new(40, 85), Drag = 3.6, SpreadAngle = Vector2.new(13, 13),
		Size = sizes(2, 8), Transparency = fades(0.45, 0.2),
	})
	task.delay(0.65, function()
		fog.Enabled = false
	end)
	Debris:AddItem(p, 2.4)
	for i = 0, 2 do
		task.delay(i * 0.13, function()
			burst(pos + Vector3.new(2 + i * 3, 0, 0), 2, 9, 0.3, Color3.fromRGB(236, 242, 250))
		end)
	end
	sparks("tiup", pos)
	shake = math.max(shake, 0.35)
end
local function sweepFog(x: number, z: number): Part
	local p = orb(Vector3.new(x, 3.6, z), 0.2, CREAM)
	p.Transparency = 1
	p.Size = Vector3.new(1, 5, 7)
	fogEmitter(p, {
		Rate = 150, Lifetime = NumberRange.new(0.5, 1.15), Speed = NumberRange.new(20, 50), Drag = 3.2, SpreadAngle = Vector2.new(16, 12),
		Size = sizes(2.6, 7.5), Transparency = fades(0.5, 0.2),
	})
	fogEmitter(p, { -- kabut tipis yang tertinggal di jalur
		Rate = 40, Lifetime = NumberRange.new(1.6, 3), Speed = NumberRange.new(4, 14), Drag = 2.6, SpreadAngle = Vector2.new(20, 10),
		Size = sizes(2.6, 7), Transparency = fades(0.75, 0.2),
	})
	return p
end

local sweeps: { { z: number, x: number, last: number, part: Part } } = {}
local SWEEP_END = Views.at(1, Config.SPAWN_X).X

local function stepEffects(dt: number)
	for i = #sweeps, 1, -1 do
		local w = sweeps[i]
		w.x += Config.HORN.speed * 8 * dt
		w.part.Position = Vector3.new(w.x, 3.6, w.z)
		shake = math.max(shake, 0.08)
		while w.last < w.x do
			w.last += Efek.SWEEP_GAP
			sparks("sapu", Vector3.new(w.last, 4.2, w.z))
		end
		if w.x > SWEEP_END then
			for _, e in w.part:GetChildren() do
				(e :: ParticleEmitter).Enabled = false
			end
			Debris:AddItem(w.part, 3)
			table.remove(sweeps, i)
		end
	end
	for i = #shots, 1, -1 do
		local s = shots[i]
		s.age += dt
		local k = math.min(s.age / s.time, 1)
		local pos = s.from:Lerp(s.goal, k) + Vector3.new(0, Efek.arc(k, s.far), 0)
		s.part.Position = pos
		if k >= 1 then
			if s.ice then
				sparks("beku", s.goal)
			else
				impact(s.goal)
			end
			s.part:Destroy()
			table.remove(shots, i)
		end
	end
	for i = #live, 1, -1 do
		local l = live[i]
		l.age += dt
		local x, y, z, size, clear = Efek.at(l.grain, l.age)
		if x then
			l.part.Size = if l.grain.shape ~= "bola" then Vector3.new(0.15, size, size) else Vector3.new(size, size, size)
			l.part.Transparency = clear
			l.part.CFrame = CFrame.new(l.base + Vector3.new(x, y, z)) * (if l.grain.shape == "gelang" then FLAT else CFrame.identity)
		elseif l.age > l.grain.delay then
			l.part.CFrame = AWAY
			table.insert(spare[l.grain.shape], l.part)
			live[i] = live[#live]
			live[#live] = nil
		end
	end
end

-- sambaran listrik: garis patah menyala dari satu titik ke titik berikutnya
local function zap(points: { Vector3 })
	for i = 2, #points do
		task.delay((i - 2) * 0.05, function()
			local a, c = points[i - 1], points[i]
			local n = math.max(4, math.floor((c - a).Magnitude / 1.6))
			local from = a
			for j = 1, n do
				local to = a:Lerp(c, j / n)
				if j < n then
					to += Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 1.8
				end
				local p = orb(from, 1, Color3.fromRGB(255, 222, 96))
				p.Shape = Enum.PartType.Block
				p.Size = Vector3.new(0.24, 0.24, (to - from).Magnitude + 0.1)
				p.CFrame = CFrame.lookAt((from + to) / 2, to)
				TweenService:Create(p, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1, Size = Vector3.new(0.04, 0.04, p.Size.Z) }):Play()
				Debris:AddItem(p, 0.35)
				from = to
			end
			burst(c, 1, 5, 0.25, Color3.fromRGB(255, 226, 120))
		end)
	end
end

local function float(pos: Vector3, text: string)
	local p = orb(pos, 0.2, AMBER)
	p.Transparency = 1
	local b = Instance.new("BillboardGui")
	b.Size = UDim2.fromScale(6, 2.4)
	b.AlwaysOnTop = true
	b.Parent = p
	label(b, text, UDim2.fromScale(1, 1), UDim2.new(), 60, AMBER)
	TweenService:Create(p, TweenInfo.new(1), { Position = pos + Vector3.new(0, 5, 0) }):Play()
	Debris:AddItem(p, 1)
end

-- Terompet Kabut di pangkal tiap jalur; tempatnya mengikuti peta
local horns: { { base: CFrame, puppet: any, anim: any } } = {}
for lane = 1, Config.LANES do
	local model = Views.unit("Terompet") :: Model
	ghost(model)
	model.Parent = folder
	horns[lane] = { base = CFrame.new(), puppet = Views.puppet(model), anim = Anim.new("Terompet") }
end

-- dipanggil saat permainan dimulai dan setiap kali server mengganti peta
local beam: Model? = nil
local beamHome = CFrame.new()
local function adoptMap(world: Instance)
	local id = world:GetAttribute("Peta")
	if type(id) ~= "string" or not Peta.LIST[id] then
		return
	end
	mapId = id
	mapButton.Text = "Map: " .. Peta.LIST[id].name .. " >"
	towerHidden = false
	table.clear(towerParts)
	local spot = Peta.LIST[id].horn
	for lane, horn in horns do
		horn.base = CFrame.new(spot[1], spot[2], (Views.at(lane, 1) :: Vector3).Z)
	end
	cam.zoom = math.min(cam.zoom, Peta.LIST[id].zoom or Kamera.MAX_ZOOM)
	beam = nil
	task.spawn(function()
		local found = world:WaitForChild("Sinar", 20)
		if found and found:IsA("Model") and mapId == id then
			beamHome = found:GetPivot()
			beam = found
		end
	end)
end
workspace.ChildAdded:Connect(function(child)
	if child.Name == "Dunia" then
		adoptMap(child)
	end
end)
adoptMap(workspace:WaitForChild("Dunia"))

-- petir di peta badai: kilat jauh di langit dan layar yang sekejap terang
local flash = Instance.new("ColorCorrectionEffect")
flash.Parent = game:GetService("Lighting")
local nextBolt = os.clock() + 4
local function storm(now: number)
	if now < nextBolt then
		return
	end
	nextBolt = now + 4 + math.random() * 6
	if not Peta.LIST[mapId].storm then
		return
	end
	local a = math.random() * math.pi * 2
	local at = Vector3.new(30 + math.cos(a) * 300, 170, math.sin(a) * 300)
	while at.Y > 0 do
		local to = at + Vector3.new((math.random() - 0.5) * 34, -14 - math.random() * 16, (math.random() - 0.5) * 34)
		local p = orb(at, 1, Color3.fromRGB(190, 215, 255))
		p.Shape = Enum.PartType.Block
		p.Size = Vector3.new(2, 2, (to - at).Magnitude + 1)
		p.CFrame = CFrame.lookAt((at + to) / 2, to)
		TweenService:Create(p, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
		Debris:AddItem(p, 0.5)
		at = to
	end
	flash.Brightness = 0.22
	TweenService:Create(flash, TweenInfo.new(0.5), { Brightness = 0 }):Play()
end

-- bongkahan Bara melompat keluar dari lentera, melayang sebentar, lalu habis terbakar
local function ember(pos: Vector3)
	sparks("bara", pos)
	local p = orb(pos, 0.6, Color3.fromRGB(255, 120, 40))
	p.Material = Enum.Material.CrackedLava
	Views.flame(p, 0.8)
	TweenService:Create(p, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = pos + Vector3.new(0, 3.4, 0), Size = Vector3.one * 1.4,
	}):Play()
	task.delay(1, function()
		TweenService:Create(p, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = pos + Vector3.new(0, 5, 0), Size = Vector3.one * 0.1,
		}):Play()
	end)
	Debris:AddItem(p, 1.5)
end

local function playEvent(e: any)
	local pos = if e.lane then Views.at(e.lane, e.x) + Vector3.new(0, 2.4, 0) else Vector3.zero
	if e.t == "tembak" or e.t == "beku" then
		local goal = Views.at(e.lane, e.to) + Vector3.new(-2.7, 3, 0) -- bagian depan badan musuh
		local shooter = unitAt[e.lane * 100 + e.x]
		local start = pos + Vector3.new(3, 0, 0)
		if shooter and shooter.anim then
			local m = Rigs.LIST[shooter.kind].muzzle
			start = shooter.base.Position + Vector3.new(m[1], m[2], m[3])
			if e.n == 2 then -- kembaran Kuda Laut yang toska
				start += Vector3.new(0, 0.45, -2.6)
			else
				Anim.play(shooter.anim, "aksi")
			end
		end
		goal = Vector3.new(math.max(goal.X, start.X + 1), goal.Y, goal.Z)
		if e.t == "beku" then
			shoot(start, goal, true)
		else
			muzzle(start)
			shoot(start, goal)
		end
	elseif e.t == "semprot" then
		local buoy = unitAt[e.lane * 100 + e.x]
		local centre = pos + Vector3.new(2, 3, 0)
		if buoy and buoy.anim then
			Anim.play(buoy.anim, "aksi")
			local m = Rigs.LIST.Teritip.muzzle
			centre = buoy.base.Position + Vector3.new(m[1], m[2], m[3])
		end
		for _, hit in e.path do
			local start = centre + Vector3.new(0, 0, (hit[1] - e.lane) * 1.1)
			if hit[1] == e.lane then
				muzzle(start)
			end
			shoot(start, Views.at(hit[1], hit[2]) + Vector3.new(-2.7, 3, 0))
		end
	elseif e.t == "lontar" then
		local turtle = unitAt[e.lane * 100 + e.x]
		local start = pos + Vector3.new(0, 5, 0)
		if turtle and turtle.anim then
			Anim.play(turtle.anim, "aksi")
			local m = Rigs.LIST.Penyu.muzzle
			start = turtle.base.Position + Vector3.new(m[1], m[2], m[3])
		end
		local goal = Views.at(e.lane, e.to) + Vector3.new(0, 1.2, 0)
		local rock = orb(start, 2, Color3.fromRGB(128, 122, 134))
		rock.Material = Enum.Material.Slate
		task.spawn(function()
			local age, time = 0, Config.UNITS.Penyu.flight
			while age < time do
				age += RunService.Heartbeat:Wait()
				local k = math.min(age / time, 1)
				rock.CFrame = CFrame.new(start:Lerp(goal, k) + Vector3.new(0, 36 * k * (1 - k), 0)) * CFrame.Angles(age * 9, age * 6, 0)
			end
			rock:Destroy()
			biteChips(goal, 2.2)
		end)
	elseif e.t == "bakar" then
		for col = 0, 9 do
			task.delay(col * 0.08, function()
				explode("ranjau", Views.at(e.lane, col + 0.5) + Vector3.new(0, 1.5, 0))
			end)
		end
	elseif e.t == "cabut" then
		local snail = unitAt[e.lane * 100 + e.x]
		local from = Views.at(e.dari, e.to) + Vector3.new(0, 3.4, 0)
		local goal = pos + Vector3.new(0, 5, 0)
		if snail and snail.anim then
			Anim.play(snail.anim, "aksi")
			local m = Rigs.LIST.Magnet.muzzle
			goal = snail.base.Position + Vector3.new(m[1], m[2], m[3])
		end
		for _ = 1, 6 do
			local p = orb(from + Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2.6, 0.7, Color3.fromRGB(132, 82, 62))
			p.Material = Enum.Material.CorrodedMetal
			TweenService:Create(p, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = goal }):Play()
			Debris:AddItem(p, 0.45)
		end
	elseif e.t == "tusuk" then
		local reef = unitAt[e.lane * 100 + e.x]
		if reef and reef.anim then
			Anim.play(reef.anim, "aksi")
		end
		sparks("serpih", pos)
	elseif e.t == "lahap" then
		local clam = unitAt[e.lane * 100 + e.x]
		if clam and clam.anim then
			Anim.play(clam.anim, "aksi")
		end
		sparks("hancur", Views.at(e.lane, e.to) + Vector3.new(0, 3, 0))
	elseif e.t == "sambar" then
		local jelly = unitAt[e.lane * 100 + e.x]
		local start = pos + Vector3.new(2, 2, 0)
		if jelly and jelly.anim then
			Anim.play(jelly.anim, "aksi")
			local m = Rigs.LIST.Setrum.muzzle
			start = jelly.base.Position + Vector3.new(m[1], m[2], m[3])
		end
		local points = { start }
		for _, spot in e.path do
			table.insert(points, Views.at(spot[1], spot[2]) + Vector3.new(-0.6, 3.6, 0))
		end
		zap(points)
	elseif e.t == "gema" then
		burst(pos, 4, 24, 0.45, Color3.fromRGB(120, 200, 214))
	elseif e.t == "ledak" then
		explode("ledak", pos)
	elseif e.t == "bara" then
		local maker = unitAt[e.lane * 100 + e.x]
		if maker and maker.anim then
			Anim.play(maker.anim, "aksi")
		end
		task.delay(0.4, function()
			float(pos + Vector3.new(0, 4, 0), "+" .. e.n)
			ember(pos + Vector3.new(0, 3.4, 0))
		end)
	elseif e.t == "mati" then
		-- karakter beranimasi roboh dulu, baru menghilang di dalam kabut
		task.delay(if Rigs.LIST[e.kind] then 0.5 else 0, function()
			sparks("mati", pos)
			if e.kind == "Gurita" then
				burst(pos, 2, 26, 0.5, Color3.fromRGB(158, 140, 226))
			end
		end)
	elseif e.t == "ranjau" then
		task.delay(0.26, function()
			explode("ranjau", pos)
		end)
	elseif e.t == "tiup" then
		local horn = horns[e.lane]
		Anim.play(horn.anim, "aksi")
		local m = Rigs.LIST.Terompet.muzzle
		hornBlast(horn.base.Position + Vector3.new(m[1], m[2], m[3]))
		table.insert(sweeps, { z = pos.Z, x = -6, last = -4, part = sweepFog(-6, pos.Z) })
		say("Terompet Kabut menyelamatkan jalur " .. e.lane .. "!", AMBER)
	elseif e.t == "hancur" then
		if fallen[e.lane * 100 + e.x] then
			crumble(pos)
		else
			sparks("hancur", pos)
		end
	elseif e.t == "kena" then
		burst(Vector3.new(-9, 6, pos.Z), 3, 22, 0.5, CREAM)
		say("Mercusuar diserang!", CORAL)
	elseif e.t == "gelombang" then
		shout("Gelombang " .. e.n, 2)
	elseif e.t == "menang" then
		shout("Fajar tiba, mercusuar selamat!", 9)
	elseif e.t == "kalah" then
		shout("Lampu mercusuar padam…", 9)
	end
end

---------------------------------------------------------------- data dari server
stateEvent.OnClientEvent:Connect(function(what: string, a: any, b: any)
	if what == "pesan" then
		say(b, if a then CREAM else CORAL)
		return
	end
	local state = a
	local died: { [number]: boolean } = {}
	local popped: { [number]: boolean } = {}
	for _, e in state.events do
		if e.t == "mati" then
			died[e.id] = true
		elseif e.t == "ranjau" then
			popped[e.id] = true
		end
	end
	if state.units then
		syncUnits(state.units, popped)
	end
	for lane, ready in state.horns do
		Anim.setBase(horns[lane].anim, if ready then "diam" else "habis")
	end
	syncEnemies(state.enemies, died)
	for _, e in state.events do
		playEvent(e)
	end
	if state.bara ~= lastBara then
		lastBara = state.bara
		baraText.Text = "Bara " .. lastBara
		refreshCards(lastBara)
	end
	mapButton.Visible = state.wave == 0
	mapButton.Text = "Map: " .. Peta.LIST[mapId].name .. " " .. starText(tonumber(player:GetAttribute("Bintang_" .. mapId)) or 0) .. " >"
	if state.phase == "win" and banner.Visible then
		banner.Text = "Mercusuar selamat!  " .. starText(state.stars)
	end
	if state.phase == "prep" then
		waveText.Text = "Gelombang " .. (state.wave + 1) .. " dalam " .. state.timer
	elseif state.phase == "wave" then
		waveText.Text = "Gelombang " .. state.wave .. "/" .. state.waves
	else
		waveText.Text = "Mulai lagi sebentar…"
	end
	coreText.Text = "Mercusuar " .. state.core
	coreFill.Size = UDim2.fromScale(state.core / Config.CORE_HP, 1)
end)
actionEvent:FireServer("siap")
say("Pilih penjaga, lalu ketuk petak. Geser layar untuk memutar kamera.")

local unitClock = 0
RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	if beam and beam.Parent then
		beam:PivotTo(beamHome * CFrame.Angles(0, now * 0.35, 0))
	end
	storm(now)
	local lead: EnemyView? = nil -- musuh terdepan, diikuti kamera depan dan belakang
	for _, view in enemyViews do
		view.pos = view.pos:Lerp(view.goal, 1 - math.exp(-9 * dt))
		view.flinch = math.max(view.flinch - dt * 6, 0)
		if not lead or view.pos.X < lead.pos.X then
			lead = view
		end
		local pos = view.pos + Vector3.new(view.flinch * 0.5, 0, 0)
		if view.anim then
			Views.animate(view.puppet, CFrame.new(pos), Anim.step(view.anim, dt))
		else
			local bob = math.sin(now * 3 + view.seed) * 0.35 + 0.35
			view.model:PivotTo(CFrame.new(pos + Vector3.new(0, bob, 0)) * CFrame.Angles(0, math.sin(now * 2 + view.seed) * 0.12, 0))
		end
	end
	for i = #dying, 1, -1 do
		local d = dying[i]
		d.left -= dt
		if d.left <= 0 then
			d.model:Destroy()
			table.remove(dying, i)
		else
			Views.animate(d.puppet, d.base, Anim.step(d.anim, dt))
		end
	end
	-- penjaga cukup 30 kali per detik supaya ringan di HP
	unitClock += dt
	if unitClock >= 1 / 30 then
		for _, view in unitViews do
			if view.anim then
				Views.animate(view.puppet, view.base, Anim.step(view.anim, unitClock))
			end
		end
		for _, horn in horns do
			Views.animate(horn.puppet, horn.base, Anim.step(horn.anim, unitClock))
		end
		unitClock = 0
	end
	stepEffects(dt)
	placeCamera(dt, lead and lead.pos)
	if shake > 0.01 then
		shake *= math.exp(-6.5 * dt)
		local camera = workspace.CurrentCamera
		if camera then
			camera.CFrame *= CFrame.new(math.sin(now * 71) * shake, math.sin(now * 83 + 1) * shake, 0) * CFrame.Angles(0, 0, math.sin(now * 59) * shake * 0.012)
		end
	end
end)
