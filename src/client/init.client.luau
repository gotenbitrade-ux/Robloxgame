-- Tampilan di layar pemain: kamera, tombol, dan animasi.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Views = require(Shared:WaitForChild("Views")) :: any
local Anim = require(Shared:WaitForChild("Anim")) :: any
local Rigs = require(Shared:WaitForChild("Rigs")) :: any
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
barLimit.MaxSize = Vector2.new(820, 120)
barLimit.MinSize = Vector2.new(420, 72)
barLimit.Parent = bar

local function refreshCards(bara: number)
	for name, card in cards do
		local def = Config.UNITS[name]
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
	label(b, sub, UDim2.new(1, -6, 0.2, 0), UDim2.new(0, 3, 0.78, 0), 14, AMBER)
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

local camButton = Instance.new("TextButton")
camButton.Size = UDim2.new(0, 92, 0, 40)
camButton.AnchorPoint = Vector2.new(1, 0)
camButton.Position = UDim2.new(1, -8, 0, 56)
camButton.BackgroundColor3 = PANEL
camButton.TextColor3 = CREAM
camButton.Font = Enum.Font.GothamBold
camButton.TextSize = 14
camButton.Text = "Jalan kaki"
camButton.Parent = gui
corner(camButton, 8)
camButton.Activated:Connect(function()
	overview = not overview
	camButton.Text = if overview then "Jalan kaki" else "Lihat atas"
	local camera = workspace.CurrentCamera
	if not overview then
		camera.CameraType = Enum.CameraType.Custom
	end
	if controls then
		if overview then
			controls:Disable()
		else
			controls:Enable()
		end
	end
end)

-- mundurkan kamera sampai semua jalur muat, apa pun ukuran layarnya
local function placeCamera()
	local camera = workspace.CurrentCamera
	if not camera or not overview then
		return
	end
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = 45
	local view = camera.ViewportSize
	local aspect = view.X / math.max(view.Y, 1)
	local tan = math.tan(math.rad(camera.FieldOfView / 2))
	local distance = math.max(62 / tan / 1.75, 54 / (tan * aspect))
	local focus = Vector3.new(28, 0, 6)
	camera.CFrame = CFrame.lookAt(focus + Vector3.new(0, 0.84, 0.54).Unit * distance, focus)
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
local world = workspace:WaitForChild("Dunia")
local tiles = world:WaitForChild("Petak")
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

local function clickable(target: Instance, lane: number, col: number)
	local click = Instance.new("ClickDetector")
	click.MaxActivationDistance = 5000
	click.Parent = target
	click.MouseClick:Connect(function()
		press(lane, col)
	end)
end

local function setupTile(tile: Instance)
	local lane, col = tile:GetAttribute("Lane"), tile:GetAttribute("Col")
	if type(lane) == "number" and type(col) == "number" then
		clickable(tile, lane, col)
	end
end
for _, tile in tiles:GetChildren() do
	setupTile(tile)
end
tiles.ChildAdded:Connect(setupTile)

---------------------------------------------------------------- objek bergerak
type Bar = { gui: BillboardGui, fill: Frame }
-- puppet + anim hanya ada pada karakter beranimasi (Rigs.luau)
type UnitView = { model: Model, level: number, bar: Bar, base: CFrame, cell: number, puppet: any, anim: any }
type EnemyView = { model: Model, bar: Bar, pos: Vector3, goal: Vector3, seed: number, hp: number, flinch: number, puppet: any, anim: any }
local unitAt: { [number]: UnitView } = {} -- kunci: jalur * 100 + petak
local dying: { [EnemyView]: number } = {}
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

local function syncUnits(list: { any })
	local seen: { [number]: boolean } = {}
	for _, u in list do
		local id, kind, lane, col, level, hp = u[1], u[2], u[3], u[4], u[5], u[6]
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
			clickable(model, lane, col)
			local puppet = Views.puppet(model)
			view = {
				model = model, level = level, bar = healthBar(model, 7, Color3.fromRGB(122, 206, 140)),
				base = base, cell = lane * 100 + col, puppet = puppet,
				anim = puppet and Anim.new(kind, if upgraded then "aksi" else "muncul"),
			}
			unitViews[id] = view
			unitAt[view.cell] = view
		end
		setBar(view.bar, hp)
	end
	for id, view in unitViews do
		if not seen[id] then
			view.model:Destroy()
			unitViews[id] = nil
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
				dying[view] = 1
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

local function playEvent(e: any)
	local pos = if e.lane then Views.at(e.lane, e.x) + Vector3.new(0, 2.4, 0) else Vector3.zero
	if e.t == "tembak" then
		local goal = Views.at(e.lane, e.to) + Vector3.new(0, 2.4, 0)
		local shooter = unitAt[e.lane * 100 + e.x]
		local start = pos + Vector3.new(3, 0, 0)
		if shooter and shooter.anim then
			Anim.play(shooter.anim, "aksi")
			local m = Rigs.LIST.Meriam.muzzle
			start = shooter.base.Position + Vector3.new(m[1], m[2], m[3])
			burst(start, 0.8, 3, 0.2, AMBER)
		end
		local seconds = math.clamp((goal - start).Magnitude / 130, 0.05, 0.6)
		local ball = orb(start, 1.1, CREAM)
		TweenService:Create(ball, TweenInfo.new(seconds, Enum.EasingStyle.Linear), { Position = goal }):Play()
		Debris:AddItem(ball, seconds)
	elseif e.t == "gema" then
		burst(pos, 4, 24, 0.45, Color3.fromRGB(120, 200, 214))
	elseif e.t == "ledak" then
		burst(pos, 4, 32, 0.6, AMBER)
		burst(pos + Vector3.new(0, 4, 0), 2, 20, 0.8, CREAM)
	elseif e.t == "bara" then
		local maker = unitAt[e.lane * 100 + e.x]
		if maker and maker.anim then
			Anim.play(maker.anim, "aksi")
		end
		task.delay(0.4, function()
			float(pos + Vector3.new(0, 4, 0), "+" .. e.n)
			burst(pos + Vector3.new(0, 2, 0), 2, 6, 0.4, AMBER)
		end)
	elseif e.t == "mati" then
		-- karakter beranimasi roboh dulu, baru menghilang di dalam kabut
		task.delay(if Rigs.LIST[e.kind] then 0.5 else 0, function()
			burst(pos, 2, if e.kind == "Gurita" then 26 else 8, 0.4, Color3.fromRGB(158, 140, 226))
		end)
	elseif e.t == "hancur" then
		burst(pos, 2, 9, 0.4, Color3.fromRGB(120, 110, 110))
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
	if state.units then
		syncUnits(state.units)
	end
	local died: { [number]: boolean } = {}
	for _, e in state.events do
		if e.t == "mati" then
			died[e.id] = true
		end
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
say("Pilih penjaga di bawah, lalu tekan petak dermaga.")

local unitClock = 0
RunService.RenderStepped:Connect(function(dt)
	placeCamera()
	local now = os.clock()
	for _, view in enemyViews do
		view.pos = view.pos:Lerp(view.goal, 1 - math.exp(-9 * dt))
		view.flinch = math.max(view.flinch - dt * 6, 0)
		local pos = view.pos + Vector3.new(view.flinch * 0.5, 0, 0)
		if view.anim then
			Views.animate(view.puppet, CFrame.new(pos), Anim.step(view.anim, dt))
		else
			local bob = math.sin(now * 3 + view.seed) * 0.35 + 0.35
			view.model:PivotTo(CFrame.new(pos + Vector3.new(0, bob, 0)) * CFrame.Angles(0, math.sin(now * 2 + view.seed) * 0.12, 0))
		end
	end
	for view, left in dying do
		dying[view] = left - dt
		if left <= dt then
			view.model:Destroy()
			dying[view] = nil
		else
			Views.animate(view.puppet, CFrame.new(view.pos), Anim.step(view.anim, dt))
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
		unitClock = 0
	end
end)
