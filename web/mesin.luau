-- Jembatan antara aturan game (src/shared/Sim.luau) dan halaman web. Satu pemain, tanpa server.
-- Semua angka dan aturan berasal dari Config dan Sim yang juga dipakai Roblox; di sini hanya pemanggilan.
-- alat/web/bangun.mjs menggabungkan berkas ini dengan Config dan Sim menjadi satu naskah.
local Config, Sim = modul.Config, modul.Sim :: any
local ME = 1
local sim: any = nil

local function text(v: any): string
	local t = type(v)
	if t == "number" then
		return if v ~= v or v == math.huge or v == -math.huge then "0" elseif v % 1 == 0 then string.format("%d", v) else string.format("%.3f", v)
	elseif t == "boolean" then
		return if v then "true" else "false"
	elseif t == "string" then
		return '"' .. string.gsub(v, '[%c"\\]', " ") .. '"'
	elseif t == "table" then
		local out = {}
		if #v > 0 or next(v) == nil then
			for _, x in v do
				table.insert(out, text(x))
			end
			return "[" .. table.concat(out, ",") .. "]"
		end
		for k, x in v do
			table.insert(out, '"' .. tostring(k) .. '":' .. text(x))
		end
		return "{" .. table.concat(out, ",") .. "}"
	end
	return "null"
end

local Mesin = {}

function Mesin.mulai(seed: number, map: string?)
	math.randomseed(seed)
	sim = Sim.new(Config)
	sim:addPlayer(ME)
	if map then
		sim:setMap(map)
	end
end

function Mesin.langkah(dt: number)
	sim:step(dt)
end

-- keadaan lengkap; isi u, e, v, h sama urutannya dengan yang dikirim server Roblox ke pemain
function Mesin.keadaan(): string
	local units, enemies = {}, {}
	for _, u in sim.units do
		table.insert(units, { u.id, u.kind, u.lane, u.col, u.level, math.floor(u.hp / u.maxHp * 100), u.armed })
	end
	for _, e in sim.enemies do
		table.insert(enemies, { e.id, e.kind, e.lane, e.x, math.ceil(e.hp / e.maxHp * 100), e.slow > 0, e.biting })
	end
	return text({
		units = units, enemies = enemies, events = sim:takeEvents(), horns = sim.horns,
		wave = sim.wave, waves = #Config.WAVES, phase = sim.phase, timer = math.ceil(sim.timer),
		core = sim.coreHp, coreMax = Config.CORE_HP, bara = sim.players[ME] or 0, sisa = #sim.queue, bintang = sim:stars(),
	})
end

function Mesin.aksi(what: string, lane: number, col: number, kind: string): string
	local ok, message = false, "Tidak bisa"
	if what == "pasang" then
		ok, message = sim:place(ME, kind, lane, col)
	elseif what == "naik" then
		ok, message = sim:upgrade(ME, lane, col)
	elseif what == "bongkar" then
		ok, message = sim:sell(ME, lane, col)
	end
	return text({ ok = ok, pesan = message })
end

-- untuk tombol pada penjaga yang sedang dipilih
function Mesin.info(lane: number, col: number): string
	local u = sim.grid[lane * 100 + col]
	if not u then
		return "null"
	end
	local def = Config.UNITS[u.kind]
	return text({
		kind = u.kind, name = def.name, level = u.level, max = Config.MAX_LEVEL, once = def.once == true,
		up = if def.once or u.level >= Config.MAX_LEVEL then 0 else sim:upgradeCost(u),
		sell = math.floor(u.spent * Config.SELL_RATE * u.hp / u.maxHp),
	})
end

function Mesin.daftar(): string
	local list = {}
	for _, kind in Config.UNIT_ORDER do
		local d = Config.UNITS[kind]
		table.insert(list, { kind = kind, name = d.name, cost = d.cost, info = d.info, unlock = d.unlock, range = d.range, light = d.light })
	end
	local foes = {}
	for kind, d in Config.ENEMIES do
		table.insert(foes, { kind = kind, name = d.name })
	end
	return text({ penjaga = list, musuh = foes, gelombang = #Config.WAVES, terompet = Config.STAR_HORNS })
end

return Mesin
