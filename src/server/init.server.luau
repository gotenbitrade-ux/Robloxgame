-- Server memegang semua keputusan; klien hanya mengirim permintaan.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Sim = require(Shared.Sim)
local Views = require(Shared.Views)
local Peta = require(Shared.Peta) :: any

local TICK = 0.1
local RESULT_TIME = 10
local ACTION_GAP = 0.08

workspace.Terrain:FillBlock(CFrame.new(30, -14, 0), Vector3.new(1000, 24, 1000), Enum.Material.Water)
Views.world(Config.MAP).Parent = workspace

-- suasana sesuai peta
do
	local Lighting = game:GetService("Lighting")
	local look = Peta.LIST[Config.MAP]
	for name, value in look.light do
		(Lighting :: any)[name] = value
	end
	-- matahari Teras harus rendah di atas laut (+X), di belakang musuh
	if Config.MAP == "Teras" and Lighting:GetSunDirection().X < 0 then
		Lighting.ClockTime = 24 - Lighting.ClockTime
	end
	local function add(class: string, props: any, parent: Instance)
		local o = Instance.new(class) :: any
		for name, value in props do
			o[name] = value
		end
		o.Parent = parent
	end
	if look.air then
		add("Atmosphere", look.air, Lighting)
	end
	if look.clouds then
		add("Clouds", look.clouds, workspace.Terrain)
	end
	if look.water then
		workspace.Terrain.WaterColor = look.water
	end
end

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local stateEvent = Instance.new("RemoteEvent")
stateEvent.Name = "State"
stateEvent.Parent = remotes
local actionEvent = Instance.new("RemoteEvent")
actionEvent.Name = "Action"
actionEvent.Parent = remotes
remotes.Parent = ReplicatedStorage

-- Rekor pemain. Di game yang belum dipublikasikan DataStore bisa gagal, jadi selalu dibungkus pcall.
local gotStore, store = pcall(function()
	return DataStoreService:GetDataStore("RekorGelombang_v1")
end)

local sim = Sim.new(Config)
local lastAction: { [Player]: number } = {}
local ready: { [Player]: boolean } = {}

local function saveBest(player: Player, wave: number)
	local stats = player:FindFirstChild("leaderstats")
	local best = stats and stats:FindFirstChild("Rekor")
	if not best or not best:IsA("IntValue") or wave <= best.Value then
		return
	end
	best.Value = wave
	if gotStore then
		task.spawn(function()
			local ok, err = pcall(function()
				store:UpdateAsync("p" .. player.UserId, function(old)
					return math.max(tonumber(old) or 0, wave)
				end)
			end)
			if not ok then
				warn("Rekor gagal disimpan:", err)
			end
		end)
	end
end

local function onJoin(player: Player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local best = Instance.new("IntValue")
	best.Name = "Rekor"
	best.Parent = stats
	stats.Parent = player
	sim:addPlayer(player)
	if gotStore then
		local ok, value = pcall(function()
			return store:GetAsync("p" .. player.UserId)
		end)
		if ok and type(value) == "number" then
			best.Value = math.max(best.Value, value)
		end
	end
end

Players.PlayerAdded:Connect(onJoin)
for _, player in Players:GetPlayers() do
	task.spawn(onJoin, player)
end
Players.PlayerRemoving:Connect(function(player)
	sim:removePlayer(player)
	lastAction[player] = nil
	ready[player] = nil
end)

actionEvent.OnServerEvent:Connect(function(player, action, lane, col, kind)
	if action == "siap" then
		ready[player] = true
		return
	end
	local now = os.clock()
	if now - (lastAction[player] or 0) < ACTION_GAP then
		return
	end
	lastAction[player] = now
	local ok, message = false, "Tidak bisa"
	if action == "pasang" then
		ok, message = sim:place(player, kind, lane, col)
	elseif action == "naik" then
		ok, message = sim:upgrade(player, lane, col)
	elseif action == "bongkar" then
		ok, message = sim:sell(player, lane, col)
	else
		return
	end
	stateEvent:FireClient(player, "pesan", ok, message)
end)

local function packUnits()
	local out = {}
	for _, u in sim.units do
		table.insert(out, { u.id, u.kind, u.lane, u.col, u.level, math.floor(u.hp / u.maxHp * 100), u.armed })
	end
	return out
end

local function packEnemies()
	local out = {}
	for _, e in sim.enemies do
		table.insert(out, { e.id, e.kind, e.lane, math.floor(e.x * 100) / 100, math.ceil(e.hp / e.maxHp * 100), e.slow > 0, e.biting })
	end
	return out
end

local unitAge = 0
local function broadcast()
	unitAge += TICK
	-- daftar penjaga lebih besar, jadi cukup dikirim dua kali per detik
	local units = nil
	if unitAge >= 0.5 or sim.unitVersion ~= sim.sentVersion then
		unitAge = 0
		sim.sentVersion = sim.unitVersion
		units = packUnits()
	end
	local enemies = packEnemies()
	local events = sim:takeEvents()
	for player in ready do
		stateEvent:FireClient(player, "keadaan", {
			wave = sim.wave,
			waves = #Config.WAVES,
			phase = sim.phase,
			timer = math.ceil(sim.timer),
			core = sim.coreHp,
			bara = sim.players[player] or 0,
			units = units,
			horns = sim.horns,
			enemies = enemies,
			events = events,
		})
	end
end

local function restart()
	sim = Sim.new(Config)
	for _, player in Players:GetPlayers() do
		sim:addPlayer(player)
	end
end

local clock, resultTimer = 0, 0
RunService.Heartbeat:Connect(function(dt)
	clock = math.min(clock + dt, 0.5)
	while clock >= TICK do
		clock -= TICK
		if sim:isOver() then
			if resultTimer == 0 then
				local cleared = if sim.phase == "win" then sim.wave else sim.wave - 1
				for _, player in Players:GetPlayers() do
					saveBest(player, cleared)
				end
			end
			resultTimer += TICK
			if resultTimer >= RESULT_TIME then
				resultTimer = 0
				restart()
			end
		elseif sim:playerCount() > 0 then
			sim:step(TICK)
		end
		broadcast()
	end
end)
