-- Aturan permainan murni, tanpa API Roblox, supaya bisa diuji otomatis.
local Sim = {}
Sim.__index = Sim

export type Unit = {
	id: number, kind: string, lane: number, col: number, owner: any,
	hp: number, maxHp: number, level: number, timer: number, spent: number,
	armed: boolean, -- ranjau sudah siap, atau kerang sedang mengunyah
	shot: number, -- tembakan ke berapa dalam satu rentetan
}
export type Enemy = {
	id: number, kind: string, lane: number, x: number,
	hp: number, maxHp: number, slow: number, switched: boolean, timer: number,
	bare: boolean, -- besinya sudah dicabut Siput Magnet
	biting: boolean, -- sedang menyerang penjaga (untuk animasi)
}

function Sim.new(config: any, seed: number?)
	local self = setmetatable({}, Sim)
	self.config = config
	self.rng = Random and Random.new(seed or os.time()) or nil
	self.players = {} :: { [any]: number }
	self.units = {} :: { [number]: Unit }
	self.grid = {} :: { [number]: Unit }
	self.shells = {} :: { [number]: Unit } -- Kubah Mutiara; berbagi petak dengan penjaga di self.grid
	self.enemies = {} :: { [number]: Enemy }
	self.queue = {} :: { string }
	self.events = {} :: { any }
	self.nextId = 1
	self.unitVersion = 0
	self.sentVersion = -1
	self.coreHp = config.CORE_HP
	self.horns = {} :: { boolean } -- true = masih bisa ditiup
	for lane = 1, config.LANES do
		self.horns[lane] = true
	end
	self.lobs = {} :: { { lane: number, x: number, time: number, damage: number, radius: number } } -- batu Penyu yang masih di udara
	self.sweeps = {} :: { { lane: number, x: number, hit: { [number]: boolean } } }
	self.toughness = 1 -- pengali nyawa musuh, lihat setMap
	self.map = ""
	self.wave = 0
	self.phase = "prep" -- prep | wave | win | lose
	self.timer = config.FIRST_PREP
	self.drip = config.DRIP.every
	self.spawnTimer = 0
	return self
end

type SimT = typeof(Sim.new({} :: any))

local function key(lane: number, col: number): number
	return lane * 100 + col
end

function Sim._int(self: SimT, a: number, b: number): number
	if self.rng then
		return self.rng:NextInteger(a, b)
	end
	return math.random(a, b)
end

function Sim._emit(self: SimT, event: any)
	table.insert(self.events, event)
end

function Sim._id(self: SimT): number
	self.nextId += 1
	return self.nextId
end

function Sim.takeEvents(self: SimT): { any }
	local out = self.events
	self.events = {}
	return out
end

function Sim.addPlayer(self: SimT, pid: any)
	if self.players[pid] == nil then
		-- pemain yang datang terlambat dapat modal lebih
		self.players[pid] = self.config.START_BARA + self.wave * 50
	end
end

-- peta yang lebih jauh musuhnya lebih tebal
function Sim.setMap(self: SimT, id: string)
	self.toughness = self.config.MAP_HP[id] or 1
	self.map = id
end

-- 0 sampai 3 bintang untuk pertandingan ini
function Sim.stars(self: SimT): number
	if self.phase ~= "win" then
		return 0
	end
	local used = 0
	for _, ready in self.horns do
		if not ready then
			used += 1
		end
	end
	if self.coreHp < self.config.CORE_HP then
		return 1
	end
	return if used <= self.config.STAR_HORNS then 3 else 2
end

function Sim.removePlayer(self: SimT, pid: any)
	self.players[pid] = nil
end

function Sim.playerCount(self: SimT): number
	local n = 0
	for _ in self.players do
		n += 1
	end
	return n
end

function Sim.isOver(self: SimT): boolean
	return self.phase == "win" or self.phase == "lose"
end

function Sim.power(self: SimT, unit: Unit): number
	return 1 + (unit.level - 1) * self.config.LEVEL_BONUS
end

function Sim.upgradeCost(self: SimT, unit: Unit): number
	return self.config.UNITS[unit.kind].cost * unit.level
end

function Sim._validCell(self: SimT, lane: any, col: any): boolean
	return type(lane) == "number" and type(col) == "number"
		and lane % 1 == 0 and col % 1 == 0
		and lane >= 1 and lane <= self.config.LANES
		and col >= 1 and col <= self.config.COLS
end

function Sim.place(self: SimT, pid: any, kind: any, lane: any, col: any): (boolean, string)
	local money = self.players[pid]
	local def = type(kind) == "string" and self.config.UNITS[kind] or nil
	if self:isOver() or not money or not def or not self:_validCell(lane, col) then
		return false, "Tidak bisa di sini"
	end
	local cell = key(lane, col)
	local inside, shell = self.grid[cell], self.shells[cell]
	if def.shell then
		if shell and shell.hp >= shell.maxHp then
			return false, "Sudah ada kubah di sini"
		end
		if inside and self.config.UNITS[inside.kind].ground then
			return false, "Karang Duri tidak bisa diberi kubah"
		end
	elseif inside then
		return false, "Petak sudah terisi"
	elseif shell and def.ground then
		return false, "Karang Duri tidak bisa diberi kubah"
	end
	if money < def.cost then
		return false, "Bara belum cukup"
	end
	self.players[pid] = money - def.cost
	if def.shell and shell then -- kubah yang rusak menjadi utuh lagi
		shell.hp = shell.maxHp
		self.unitVersion += 1
		return true, "Kubah utuh lagi"
	end
	local unit: Unit = {
		id = self:_id(), kind = kind, lane = lane, col = col, owner = pid,
		hp = def.hp, maxHp = def.hp, level = 1,
		timer = def.fuse or (def.every and def.every * 0.6) or 0, spent = def.cost, armed = false, shot = 0,
	}
	self.units[unit.id] = unit
	if def.shell then
		self.shells[cell] = unit
	else
		self.grid[cell] = unit
	end
	self.unitVersion += 1
	return true, "Terpasang"
end

function Sim.upgrade(self: SimT, pid: any, lane: any, col: any): (boolean, string)
	local money = self.players[pid]
	if self:isOver() or not money or not self:_validCell(lane, col) then
		return false, "Tidak bisa"
	end
	local unit = self:at(lane, col)
	if not unit then
		return false, "Pilih penjaga dulu"
	end
	if self.config.UNITS[unit.kind].once then
		return false, "Penjaga sekali pakai tidak bisa dinaikkan"
	end
	if unit.level >= self.config.MAX_LEVEL then
		return false, "Sudah level tertinggi"
	end
	local cost = self:upgradeCost(unit)
	if money < cost then
		return false, "Butuh " .. cost .. " Bara"
	end
	self.players[pid] = money - cost
	unit.level += 1
	unit.spent += cost
	unit.maxHp = self.config.UNITS[unit.kind].hp * self:power(unit)
	unit.hp = unit.maxHp
	self.unitVersion += 1
	return true, "Naik ke level " .. unit.level
end

-- yang dinaikkan atau dibongkar lebih dulu adalah penjaga di dalam kubah
function Sim.at(self: SimT, lane: number, col: number): Unit?
	return self.grid[key(lane, col)] or self.shells[key(lane, col)]
end

function Sim._removeUnit(self: SimT, unit: Unit)
	self.units[unit.id] = nil
	if self.config.UNITS[unit.kind].shell then
		self.shells[key(unit.lane, unit.col)] = nil
	else
		self.grid[key(unit.lane, unit.col)] = nil
	end
	self.unitVersion += 1
end

function Sim.sell(self: SimT, pid: any, lane: any, col: any): (boolean, string)
	local money = self.players[pid]
	if self:isOver() or not money or not self:_validCell(lane, col) then
		return false, "Tidak bisa"
	end
	local unit = self:at(lane, col)
	if not unit then
		return false, "Pilih penjaga dulu"
	end
	if unit.owner ~= pid and self.players[unit.owner] ~= nil then
		return false, "Ini milik pemain lain"
	end
	if unit.kind == "KembangApi" or unit.kind == "Obor" then
		return false, "Sumbunya sudah menyala"
	end
	-- penjaga yang rusak dihargai lebih rendah
	local refund = math.floor(unit.spent * self.config.SELL_RATE * unit.hp / unit.maxHp)
	self.players[pid] = money + refund
	self:_removeUnit(unit)
	return true, "Dibongkar, +" .. refund .. " Bara"
end

function Sim._spawn(self: SimT, kind: string, lane: number, x: number)
	local def = self.config.ENEMIES[kind]
	local extra = math.max(self:playerCount() - 1, 0) * self.config.EXTRA_PLAYER_HP
	local hp = def.hp * (1 + extra) * self.toughness
	local id = self:_id()
	self.enemies[id] = {
		id = id, kind = kind, lane = lane, x = x, hp = hp, maxHp = hp,
		slow = 0, switched = false, timer = def.summonEvery or 0,
		biting = false, bare = false,
	}
end

-- cahaya Ikan Sungut terkuat yang mengenai musuh ini; 0 = tidak tersinari
function Sim._lit(self: SimT, enemy: Enemy): number
	local best = 0
	for _, unit in self.units do
		if unit.kind == "Sungut" then
			local def = self.config.UNITS.Sungut
			if math.abs(unit.lane - enemy.lane) <= 1 and math.abs(enemy.x - unit.col) <= def.light then
				best = math.max(best, def.weaken * self:power(unit))
			end
		end
	end
	return best
end

function Sim._hurt(self: SimT, enemy: Enemy, damage: number)
	if enemy.hp <= 0 then
		return
	end
	enemy.hp -= damage * (1 + self:_lit(enemy))
	if enemy.hp <= 0 then
		self.enemies[enemy.id] = nil
		local reward = self.config.ENEMIES[enemy.kind].reward
		for pid, money in self.players do
			self.players[pid] = money + reward
		end
		self:_emit({ t = "mati", lane = enemy.lane, x = enemy.x, kind = enemy.kind, id = enemy.id })
	end
end

function Sim._startWave(self: SimT)
	self.wave += 1
	self.phase = "wave"
	self.spawnTimer = 1
	local wave = self.config.WAVES[self.wave]
	local queue: { string } = {}
	for _, kind in { "Ubur", "Belut", "Kepiting" } do
		for _ = 1, wave[kind] or 0 do
			table.insert(queue, kind)
		end
	end
	for kind, counts in self.config.MAP_FOES[self.map] or {} do
		for _ = 1, counts[self.wave] or 0 do
			table.insert(queue, kind)
		end
	end
	for i = #queue, 2, -1 do
		local j = self:_int(1, i)
		queue[i], queue[j] = queue[j], queue[i]
	end
	-- bos muncul di tengah gelombang
	for _ = 1, wave.Gurita or 0 do
		table.insert(queue, math.floor(#queue / 2) + 1, "Gurita")
	end
	self.queue = queue
	self:_emit({ t = "gelombang", n = self.wave })
end

function Sim._stepUnit(self: SimT, unit: Unit, dt: number)
	local def = self.config.UNITS[unit.kind]
	local power = self:power(unit)
	unit.timer -= dt
	if unit.timer > 0 then
		return
	end
	if unit.kind == "Tungku" then
		unit.timer += def.every
		local amount = math.floor(def.income * power)
		local receiver = self.players[unit.owner]
		if receiver then
			self.players[unit.owner] = receiver + amount
			self:_emit({ t = "bara", lane = unit.lane, x = unit.col, n = amount })
		end
	elseif unit.kind == "Landak" then
		unit.timer = 0
		if not unit.armed then
			unit.armed = true
			self.unitVersion += 1
		end
		local hits: { Enemy } = {}
		local set = false
		for _, enemy in self.enemies do
			local far = math.abs(enemy.x - unit.col)
			if enemy.lane == unit.lane and far <= def.radius then
				table.insert(hits, enemy)
				set = set or far <= def.trigger
			end
		end
		if set then
			self:_removeUnit(unit)
			self:_emit({ t = "ranjau", lane = unit.lane, x = unit.col, id = unit.id })
			for _, enemy in hits do
				self:_hurt(enemy, def.damage)
			end
		end
	elseif unit.kind == "Meriam" or unit.kind == "KudaLaut" or unit.kind == "Cumi" then
		local target: Enemy? = nil
		for _, enemy in self.enemies do
			if enemy.lane == unit.lane and enemy.x >= unit.col - 0.3 and enemy.x <= unit.col + def.range + 0.5 then
				if not target or enemy.x < target.x then
					target = enemy
				end
			end
		end
		if target then
			unit.shot = unit.shot % (def.shots or 1) + 1
			unit.timer = if unit.shot < (def.shots or 1) then def.gap else def.every
			self:_emit({ t = if def.slow then "beku" else "tembak", lane = unit.lane, x = unit.col, to = target.x, n = unit.shot })
			if def.slow then
				target.slow = math.max(target.slow, def.slow)
			end
			self:_hurt(target, def.damage * power)
		else
			unit.timer, unit.shot = 0, 0
		end
	elseif unit.kind == "Teritip" then
		local nearest: { [number]: Enemy } = {}
		for _, enemy in self.enemies do
			if math.abs(enemy.lane - unit.lane) <= def.spread and enemy.x >= unit.col - 0.3 and enemy.x <= unit.col + def.range + 0.5 then
				local best = nearest[enemy.lane]
				if not best or enemy.x < best.x then
					nearest[enemy.lane] = enemy
				end
			end
		end
		if next(nearest) == nil then
			unit.timer = 0
			return
		end
		unit.timer = def.every
		local path = {}
		for lane, enemy in nearest do
			table.insert(path, { lane, enemy.x })
		end
		self:_emit({ t = "semprot", lane = unit.lane, x = unit.col, path = path })
		for _, enemy in nearest do
			self:_hurt(enemy, def.damage * power)
		end
	elseif unit.kind == "Kerang" then
		if unit.armed then -- selesai mengunyah
			unit.armed = false
			self.unitVersion += 1
		end
		unit.timer = 0
		local prey: Enemy? = nil
		for _, enemy in self.enemies do
			if enemy.lane == unit.lane and enemy.x >= unit.col - 0.3 and enemy.x <= unit.col + def.range + 0.3 then
				if not prey or enemy.x < prey.x then
					prey = enemy
				end
			end
		end
		if prey then
			unit.armed = true
			unit.timer = def.chew / power
			self.unitVersion += 1
			local foe = self.config.ENEMIES[prey.kind]
			local whole = foe.boss ~= true
			self:_emit({ t = "lahap", lane = unit.lane, x = unit.col, to = prey.x, id = prey.id, utuh = whole })
			if whole then
				self.enemies[prey.id] = nil
				for pid, money in self.players do
					self.players[pid] = money + foe.reward
				end
			else
				self:_hurt(prey, def.damage * power)
			end
		end
	elseif unit.kind == "Duri" then
		local hits: { Enemy } = {}
		local giant: Enemy? = nil
		for _, enemy in self.enemies do
			if enemy.lane == unit.lane and math.abs(enemy.x - unit.col) <= def.radius then
				table.insert(hits, enemy)
				if self.config.ENEMIES[enemy.kind].boss then
					giant = enemy
				end
			end
		end
		if #hits == 0 then
			unit.timer = 0
			return
		end
		unit.timer = def.every
		self:_emit({ t = "tusuk", lane = unit.lane, x = unit.col })
		for _, enemy in hits do
			self:_hurt(enemy, (if enemy == giant then def.crush else def.damage) * power)
		end
		if giant then -- bos menginjak hancur karangnya
			self:_removeUnit(unit)
			self:_emit({ t = "hancur", lane = unit.lane, x = unit.col })
		end
	elseif unit.kind == "Penyu" then
		local target: Enemy? = nil
		for _, enemy in self.enemies do
			if enemy.lane == unit.lane and enemy.x >= unit.col + def.near and enemy.x <= unit.col + def.range + 0.5 then
				if not target or enemy.x < target.x then
					target = enemy
				end
			end
		end
		if not target then
			unit.timer = 0
			return
		end
		unit.timer = def.every
		-- membidik tempat musuh nanti berada saat batunya jatuh
		local foe = self.config.ENEMIES[target.kind]
		local walk = if target.biting then 0 else foe.speed * (if target.slow > 0 then 0.5 else 1) * def.flight
		local spot = target.x - walk
		table.insert(self.lobs, { lane = unit.lane, x = spot, time = def.flight, damage = def.damage * power, radius = def.radius })
		self:_emit({ t = "lontar", lane = unit.lane, x = unit.col, to = spot })
	elseif unit.kind == "Obor" then
		self:_removeUnit(unit)
		self:_emit({ t = "bakar", lane = unit.lane, x = unit.col })
		for _, enemy in table.clone(self.enemies) do
			if enemy.lane == unit.lane then
				self:_hurt(enemy, def.damage)
			end
		end
	elseif unit.kind == "Magnet" then
		local target: Enemy? = nil
		for _, enemy in self.enemies do
			local near = math.abs(enemy.lane - unit.lane) <= 1 and enemy.x >= unit.col - 1 and enemy.x <= unit.col + def.reach
			if near and not enemy.bare and self.config.ENEMIES[enemy.kind].metal then
				if not target or enemy.x < target.x then
					target = enemy
				end
			end
		end
		if not target then
			unit.timer = 0
			return
		end
		unit.timer = def.every / power
		target.bare = true
		self:_emit({ t = "cabut", lane = unit.lane, x = unit.col, dari = target.lane, to = target.x })
		self:_hurt(target, target.maxHp * def.strip)
	elseif unit.kind == "Setrum" then
		-- sasaran pertama di jalurnya sendiri, lalu melompat ke musuh terdekat yang belum tersambar
		local target: Enemy? = nil
		for _, enemy in self.enemies do
			if enemy.lane == unit.lane and enemy.x >= unit.col - 0.3 and enemy.x <= unit.col + def.range + 0.5 then
				if not target or enemy.x < target.x then
					target = enemy
				end
			end
		end
		if not target then
			unit.timer = 0
			return
		end
		unit.timer = def.every
		local chain: { Enemy }, struck: { [number]: boolean } = { target }, { [target.id] = true }
		for _ = 1, def.jumps do
			local last, best, near = chain[#chain], nil :: Enemy?, def.jump
			for _, enemy in self.enemies do
				local far = math.sqrt((enemy.x - last.x) ^ 2 + (enemy.lane - last.lane) ^ 2)
				if not struck[enemy.id] and far <= near then
					best, near = enemy, far
				end
			end
			if not best then
				break
			end
			struck[best.id] = true
			table.insert(chain, best)
		end
		local path = {}
		for _, enemy in chain do
			table.insert(path, { enemy.lane, enemy.x })
		end
		self:_emit({ t = "sambar", lane = unit.lane, x = unit.col, path = path })
		local damage = def.damage * power
		for _, enemy in chain do
			self:_hurt(enemy, damage)
			damage *= def.fade
		end
	elseif unit.kind == "Genderang" or unit.kind == "KembangApi" then
		local hits: { Enemy } = {}
		for _, enemy in self.enemies do
			if math.abs(enemy.lane - unit.lane) <= 1 and math.abs(enemy.x - unit.col) <= def.radius then
				table.insert(hits, enemy)
			end
		end
		if unit.kind == "KembangApi" then
			self:_removeUnit(unit)
			self:_emit({ t = "ledak", lane = unit.lane, x = unit.col })
		elseif #hits == 0 then
			unit.timer = 0
			return
		else
			unit.timer = def.every
			self:_emit({ t = "gema", lane = unit.lane, x = unit.col })
		end
		for _, enemy in hits do
			if def.slow then
				enemy.slow = def.slow
			end
			self:_hurt(enemy, def.damage * power)
		end
	end
end

function Sim._stepEnemy(self: SimT, enemy: Enemy, dt: number)
	local def = self.config.ENEMIES[enemy.kind]
	enemy.slow = math.max(enemy.slow - dt, 0)
	if def.summonEvery then
		enemy.timer -= dt
		if enemy.timer <= 0 then
			enemy.timer += def.summonEvery
			local lane = enemy.lane + (if self:_int(0, 1) == 0 then -1 else 1)
			if lane >= 1 and lane <= self.config.LANES then
				self:_spawn("Ubur", lane, math.min(enemy.x + 0.5, self.config.SPAWN_X))
			end
		end
	end
	if def.switchAt and not enemy.switched and enemy.x <= def.switchAt then
		enemy.switched = true
		local step = if self:_int(0, 1) == 0 then -1 else 1
		if enemy.lane + step < 1 or enemy.lane + step > self.config.LANES then
			step = -step
		end
		enemy.lane += step
	end
	-- cari penghalang tepat di depan; Hantu yang tersinari tidak bisa menembus batu
	local phases = if def.phases and self:_lit(enemy) == 0 then def.phases else nil
	local blocker: Unit? = nil
	for col = self.config.COLS, 1, -1 do
		local unit = self.shells[key(enemy.lane, col)] or self.grid[key(enemy.lane, col)]
		if unit and unit.kind ~= phases and not self.config.UNITS[unit.kind].ground and enemy.x >= col - 0.3 and enemy.x <= col + 0.6 then
			blocker = unit
			break
		end
	end
	local rate = if enemy.slow > 0 then 0.5 else 1
	enemy.biting = blocker ~= nil
	if blocker then
		blocker.hp -= def.attack * (if enemy.bare then self.config.UNITS.Magnet.dull else 1) * rate * dt
		if blocker.hp <= 0 then
			self:_removeUnit(blocker)
			self:_emit({ t = "hancur", lane = blocker.lane, x = blocker.col })
		end
		return
	end
	enemy.x -= def.speed * rate * dt
	if enemy.x <= self.config.GOAL_X and self.horns[enemy.lane] then
		self.horns[enemy.lane] = false
		table.insert(self.sweeps, { lane = enemy.lane, x = 0, hit = {} })
		self:_emit({ t = "tiup", lane = enemy.lane, x = 0 })
	end
	if enemy.x <= self.config.GOAL_X then
		for _, sweep in self.sweeps do
			if sweep.lane == enemy.lane and not sweep.hit[enemy.id] then
				return -- gelombang suara sedang menuju musuh ini
			end
		end
		self.enemies[enemy.id] = nil
		self.coreHp = math.max(self.coreHp - def.core, 0)
		self:_emit({ t = "kena", lane = enemy.lane, x = enemy.x })
	end
end

-- gelombang suara terompet berjalan dari pangkal ke ujung jalur
function Sim._stepSweeps(self: SimT, dt: number)
	for i = #self.sweeps, 1, -1 do
		local sweep = self.sweeps[i]
		sweep.x += self.config.HORN.speed * dt
		for _, enemy in table.clone(self.enemies) do
			if enemy.lane == sweep.lane and enemy.x <= sweep.x and not sweep.hit[enemy.id] then
				sweep.hit[enemy.id] = true
				self:_hurt(enemy, self.config.HORN.damage)
			end
		end
		if sweep.x > self.config.SPAWN_X + 0.5 then
			table.remove(self.sweeps, i)
		end
	end
end

function Sim.step(self: SimT, dt: number)
	if self:isOver() then
		return
	end
	self.drip -= dt
	if self.drip <= 0 then
		self.drip += self.config.DRIP.every
		for pid, money in self.players do
			self.players[pid] = money + self.config.DRIP.amount
		end
	end

	if self.phase == "prep" then
		self.timer -= dt
		if self.timer <= 0 then
			self:_startWave()
		end
	else
		self.spawnTimer -= dt
		if self.spawnTimer <= 0 and #self.queue > 0 then
			self.spawnTimer += self.config.WAVES[self.wave].gap
			local kind = table.remove(self.queue, 1) :: string
			self:_spawn(kind, self:_int(1, self.config.LANES), self.config.SPAWN_X)
		end
	end

	-- salin dulu: daftar bisa berubah saat ada yang mati atau dipanggil
	for _, unit in table.clone(self.units) do
		if self.units[unit.id] then
			self:_stepUnit(unit, dt)
		end
	end
	for _, enemy in table.clone(self.enemies) do
		if self.enemies[enemy.id] then
			self:_stepEnemy(enemy, dt)
		end
	end

	self:_stepSweeps(dt)
	for i = #self.lobs, 1, -1 do
		local lob = self.lobs[i]
		lob.time -= dt
		if lob.time <= 0 then
			table.remove(self.lobs, i)
			for _, enemy in table.clone(self.enemies) do
				if enemy.lane == lob.lane and math.abs(enemy.x - lob.x) <= lob.radius then
					self:_hurt(enemy, lob.damage)
				end
			end
		end
	end

	if self.coreHp <= 0 then
		self.phase = "lose"
		self:_emit({ t = "kalah" })
	elseif self.phase == "wave" and #self.queue == 0 and next(self.enemies) == nil then
		if self.wave >= #self.config.WAVES then
			self.phase = "win"
			self:_emit({ t = "menang" })
		else
			self.phase = "prep"
			self.timer = self.config.PREP
		end
	end
end

return Sim
