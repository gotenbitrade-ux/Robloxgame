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
local Mesh = require(Shared.Mesh) :: any

local TICK = 0.1
local RESULT_TIME = 10
local ACTION_GAP = 0.08

---------------------------------------------------------------- peta
local Lighting = game:GetService("Lighting")
-- nilai awal supaya suasana peta lama tidak terbawa
local PLAIN_LIGHT = {
	ClockTime = 14, Brightness = 2, ExposureCompensation = 0, GlobalShadows = true,
	Ambient = Color3.fromRGB(140, 134, 160), OutdoorAmbient = Color3.fromRGB(150, 145, 175),
	ColorShift_Top = Color3.new(), FogColor = Color3.fromRGB(128, 115, 153), FogStart = 160, FogEnd = 560,
}
local mapId = ""
local mapModel: Model? = nil
local moodParts: { Instance } = {}

local function setMap(id: string)
	if id == mapId then
		return
	end
	mapId = id
	local look = Peta.LIST[id]
	if mapModel then
		mapModel:Destroy()
	end
	for _, o in moodParts do
		o:Destroy()
	end
	table.clear(moodParts)

	workspace.Terrain:FillBlock(CFrame.new(30, if look.floor then -12 else -14, 0), Vector3.new(1000, 24, 1000), look.floor or Enum.Material.Water)
	workspace.Terrain.WaterColor = look.water or Color3.fromRGB(44, 110, 130)
	for name, value in PLAIN_LIGHT do
		local wanted = look.light[name];
		(Lighting :: any)[name] = if wanted ~= nil then wanted else value
	end
	if look.sunrise and Lighting:GetSunDirection().X < 0 then
		Lighting.ClockTime = 24 - Lighting.ClockTime
	end
	local function add(class: string, props: any, parent: Instance)
		if props then
			local o = Instance.new(class) :: any
			for name, value in props do
				o[name] = value
			end
			o.Parent = parent
			table.insert(moodParts, o)
		end
	end
	add("Atmosphere", look.air, Lighting)
	add("Clouds", look.clouds, workspace.Terrain)

	local model = Views.world(id) :: Model
	model.Parent = workspace
	mapModel = model
	-- mesh detail menyusul begitu asetnya selesai dimuat
	task.spawn(function()
		if Mesh.load(id) and mapModel == model then
			Mesh.dress(model, id)
		end
		Mesh.load(Peta.next(id)) -- siapkan peta berikutnya
	end)
end
task.spawn(Mesh.load, "karakter")
setMap(Config.MAP)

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
sim:setMap(mapId)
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

-- bintang terbaik tiap peta: atribut "Bintang_<peta>" pada pemain, terbaca juga oleh kliennya
local gotStars, starStore = pcall(function()
	return DataStoreService:GetDataStore("Bintang_v1")
end)
local function starsOf(player: Player, map: string): number
	return tonumber(player:GetAttribute("Bintang_" .. map)) or 0
end
local function saveStars(player: Player, map: string, stars: number)
	if stars <= starsOf(player, map) then
		return
	end
	player:SetAttribute("Bintang_" .. map, stars)
	if gotStars then
		task.spawn(function()
			local ok, err = pcall(function()
				starStore:UpdateAsync("p" .. player.UserId, function(old)
					local all = if type(old) == "table" then old else {}
					all[map] = math.max(tonumber(all[map]) or 0, stars)
					return all
				end)
			end)
			if not ok then
				warn("Bintang gagal disimpan:", err)
			end
		end)
	end
end
local function loadStars(player: Player)
	if not gotStars then
		return
	end
	local ok, all = pcall(function()
		return starStore:GetAsync("p" .. player.UserId)
	end)
	if ok and type(all) == "table" then
		for _, map in Peta.ORDER do
			local n = tonumber(all[map]) or 0
			if n > starsOf(player, map) then
				player:SetAttribute("Bintang_" .. map, n)
			end
		end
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
	task.spawn(loadStars, player)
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
		local def = if type(kind) == "string" then Config.UNITS[kind] else nil
		if def and def.unlock and starsOf(player, def.unlock) < 1 then
			message = "Menangkan " .. Peta.LIST[def.unlock].name .. " untuk membuka " .. def.name
		else
			ok, message = sim:place(player, kind, lane, col)
		end
	elseif action == "naik" then
		ok, message = sim:upgrade(player, lane, col)
	elseif action == "peta" then
		-- hanya sebelum gelombang pertama dan selagi papan kosong; lane berisi nama peta
		if type(lane) ~= "string" or not Peta.LIST[lane] then
			return
		elseif sim.wave > 0 or next(sim.units) ~= nil then
			message = "Map hanya bisa diganti sebelum memasang penjaga"
		else
			setMap(lane)
			sim:setMap(lane)
			sim.timer = math.max(sim.timer, 15)
			ok, message = true, "Map: " .. Peta.LIST[lane].name
		end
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
			stars = sim:stars(),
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
	if sim.phase == "win" then
		setMap(Peta.next(mapId))
	end
	sim = Sim.new(Config)
	sim:setMap(mapId)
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
					if sim.phase == "win" then
						saveStars(player, mapId, sim:stars())
					end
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
