-- Uji aturan + bot sederhana. Jalankan: luau tests/balance.luau
local Config = require("../src/shared/Config")
local Sim = require("../src/shared/Sim") :: any

local function check(ok, what) if not ok then error("GAGAL: " .. what, 2) end end

do
	local s = Sim.new(Config)
	s:addPlayer("a"); s:addPlayer("b")
	check(s:place("a", "Tungku", 1, 1), "pasang")
	check(s.players.a == 150, "biaya")
	check(not s:place("b", "Tungku", 1, 1), "petak terisi")
	check(not s:sell("b", 1, 1), "bongkar milik orang")
	check(not s:place("a", "Meriam", 1.5, 2), "petak pecahan")
	check(not s:place("a", "Meriam", 0/0, 2), "NaN")
	check(not s:place("a", "Meriam", "1", 2), "teks")
	check(not s:place("a", {}, 1, 2), "jenis salah")
	check(not s:place("a", "Meriam", 6, 2), "di luar dermaga")
	check(s:upgrade("a", 1, 1), "naik"); check(s.players.a == 100, "biaya naik")
	check(s:sell("a", 1, 1), "bongkar"); check(s.players.a == 150, "uang kembali")
	check(not s:place("c", "Tungku", 1, 1), "bukan pemain")
	s.players.a = 10; check(not s:place("a", "Meriam", 2, 2), "uang kurang")
end

-- satu musuh di jalur 1, tanpa gelombang lain
local function duel(kind, x)
	local s = Sim.new(Config); s:addPlayer("a"); s.players.a = 1000
	s.phase, s.wave, s.queue, s.spawnTimer = "wave", 1, { "Ubur" }, 1e9
	s:_spawn(kind, 1, x)
	local _, e = next(s.enemies)
	return s, e
end
local function wait(s, seconds) for _ = 1, seconds * 10 do s:step(0.1) end end
do -- Landak Laut
	local s, e = duel("Kepiting", 9)
	check(s:place("a", "Landak", 1, 3), "pasang ranjau"); local mine = s.grid[103]
	check(not mine.armed, "ranjau belum siap"); check(not s:upgrade("a", 1, 3), "ranjau tidak bisa naik level")
	wait(s, 10.2); check(mine.armed, "ranjau siap"); check(s.grid[103] == mine and s.enemies[e.id], "belum meledak")
	wait(s, 25); check(s.grid[103] == nil and not s.enemies[e.id], "ranjau meledak dan musuh kalah")
	local s2, e2 = duel("Ubur", 3.6)
	s2:place("a", "Landak", 1, 3); wait(s2, 6)
	check(s2.grid[103] == nil and s2.enemies[e2.id], "ranjau yang belum siap bisa dimakan")
end
do -- Terompet Kabut
	local s, e = duel("Kepiting", 1)
	s:_spawn("Ubur", 1, 8); s:_spawn("Ubur", 2, 8)
	wait(s, 6); check(not s.horns[1] and s.horns[2], "terompet jalur 1 terpakai")
	check(s.coreHp == Config.CORE_HP and not s.enemies[e.id], "mercusuar selamat")
	local left = 0; for _, o in s.enemies do left += 1; check(o.lane == 2, "hanya jalur 1 yang disapu") end
	check(left == 1, "jalur lain tidak kena")
	s:_spawn("Ubur", 1, 0.6); wait(s, 2); check(s.coreHp < Config.CORE_HP, "terompet hanya sekali")
	local b, boss = duel("Gurita", 0.6)
	wait(b, 4); check(b.coreHp < Config.CORE_HP and not b.enemies[boss.id], "bos tetap bisa menembus")
end

-- jarak tembak, sambaran berantai, hantu, dan bintang
do
	local far, foe = duel("Ubur", 9)
	far:place("a", "Meriam", 1, 2); wait(far, 1.5)
	check(foe.hp == foe.maxHp, "meriam tidak boleh menembak sampai ujung")
	foe.x = 5; wait(far, 1.5); check(foe.hp < foe.maxHp, "meriam menembak dalam jaraknya")
	local z, first = duel("Ubur", 4)
	z:_spawn("Ubur", 2, 4.5); z:_spawn("Ubur", 3, 5); z:_spawn("Ubur", 5, 9)
	z:place("a", "Setrum", 1, 2); wait(z, 1.4)
	local hurt = 0
	for _, e in z.enemies do if e.hp < e.maxHp then hurt += 1 end end
	check(first.hp < first.maxHp and hurt == 3, "sambaran mengenai tiga musuh, bukan " .. hurt)
	local g, ghost = duel("Hantu", 5)
	g:place("a", "Jangkar", 1, 4); g:place("a", "Tungku", 1, 2); wait(g, 10.5)
	check(ghost.x < 3 and ghost.x > 2 and ghost.biting, "hantu tembus batu, tertahan penjaga lain")
	local i, cold = duel("Kepiting", 5)
	i:place("a", "Cumi", 1, 2); wait(i, 1.2); check(cold.slow > 2 and cold.hp < cold.maxHp, "cumi memperlambat")
	local k, prey = duel("Kepiting", 3)
	k:place("a", "Kerang", 1, 2); local clam = k.grid[102]
	k:_spawn("Ubur", 1, 3.2); wait(k, 0.5)
	check(not k.enemies[prey.id] and clam.armed and next(k.enemies) ~= nil, "kerang menelan satu saja")
	wait(k, 16.5); check(next(k.enemies) == nil, "selesai mengunyah lalu menelan lagi")
	local g2, king = duel("Gurita", 3); g2:place("a", "Kerang", 1, 2); wait(g2, 0.5)
	check(g2.enemies[king.id] and king.hp < king.maxHp, "bos tidak bisa ditelan")
	local d = duel("Kepiting", 5); d:place("a", "KudaLaut", 1, 2); wait(d, 1.2)
	local n = 0; for _, e in d:takeEvents() do if e.t == "tembak" then n += 1 end end
	check(n == 2, "kuda laut menembak dua kali, bukan " .. n)
	local l, lamp = duel("Hantu", 5)
	l:place("a", "Jangkar", 1, 4); l:place("a", "Sungut", 2, 3); wait(l, 8)
	check(lamp.biting and lamp.x > 4, "hantu tersinari tertahan batu")
	local before = lamp.hp; l:_hurt(lamp, 10); check(math.abs(before - lamp.hp - 13) < 0.01, "luka bertambah 30%")
	local r, foot = duel("Kepiting", 4.2)
	r:place("a", "Duri", 1, 4); wait(r, 4)
	check(foot.hp < foot.maxHp and foot.x < 3.6 and r.grid[104] ~= nil, "karang duri melukai tanpa menahan dan tidak dimakan")
	local g3, stomp = duel("Gurita", 4.2); g3:place("a", "Duri", 1, 4); wait(g3, 1)
	check(g3.grid[104] == nil and stomp.hp < stomp.maxHp, "bos menghancurkan karang duri")
	local p1, rock = duel("Kepiting", 7)
	p1:place("a", "Penyu", 1, 1); wait(p1, 1.9); local intact = rock.hp == rock.maxHp
	wait(p1, 1.2); check(intact and rock.hp < rock.maxHp, "batu penyu jatuh setelah melayang")
	local o, burn = duel("Ubur", 9); o:_spawn("Ubur", 1, 3); o:_spawn("Ubur", 2, 5)
	o:place("a", "Obor", 1, 1); wait(o, 1.2)
	local alive = 0; for _, e in o.enemies do alive += 1; check(e.lane == 2, "jalur lain tidak terbakar") end
	check(alive == 1 and o.grid[101] == nil and burn.hp <= 0, "lobster membakar satu jalur lalu habis")
	local mg, crab = duel("Kepiting", 4); mg:_spawn("Ubur", 1, 4)
	mg:place("a", "Magnet", 2, 2); wait(mg, 4.6)
	check(crab.bare and math.abs(crab.hp - crab.maxHp * 0.55) < 1, "siput mencabut besi")
	for _, e in mg.enemies do if e.kind == "Ubur" then check(not e.bare and e.hp == e.maxHp, "tanpa besi tidak kena") end end
	local five = duel("Ubur", 4); for l = 2, 5 do five:_spawn("Ubur", l, 4) end
	five:_spawn("Ubur", 3, 9)
	five:place("a", "Teritip", 3, 2); wait(five, 1.2)
	local hurt = 0; for _, e in five.enemies do if e.hp < e.maxHp then hurt += 1; check(e.x < 5, "teritip hanya 3 petak") end end
	check(hurt == 5, "teritip mengenai lima jalur")
	local ku = duel("Kepiting", 4.4)
	check(ku:place("a", "Tungku", 1, 4) and ku:place("a", "Mutiara", 1, 4), "kubah di atas penjaga")
	check(not ku:place("a", "Mutiara", 1, 4), "kubah utuh tidak bisa ditumpuk")
	local lamp, shell = ku.grid[104], ku.shells[104]
	wait(ku, 5); check(lamp.hp == lamp.maxHp and shell.hp < shell.maxHp, "kubah digigit lebih dulu")
	check(ku:place("a", "Mutiara", 1, 4) and shell.hp == shell.maxHp, "kubah diperbaiki")
	wait(ku, 23); check(ku.shells[104] == nil and ku.grid[104] == lamp and lamp.hp < lamp.maxHp, "kubah pecah, penjaga di dalam lalu digigit")
	local kk = duel("Ubur", 9); kk:place("a", "Mutiara", 1, 2); check(kk:place("a", "Tungku", 1, 2), "penjaga masuk ke kubah kosong")
	check(kk:sell("a", 1, 2) and kk.grid[102] == nil and kk.shells[102] ~= nil, "penjaga dibongkar lebih dulu"); check(kk:sell("a", 1, 2) and kk.shells[102] == nil, "lalu kubahnya")
	check(kk:place("a", "Duri", 1, 5) and not kk:place("a", "Mutiara", 1, 5), "duri tanpa kubah")
	local w = Sim.new(Config); check(w:stars() == 0, "belum menang")
	w.phase = "win"; check(w:stars() == 3, "tiga bintang"); w.horns[1] = false; w.horns[2] = false; check(w:stars() == 2, "dua"); w.coreHp = 90; check(w:stars() == 1, "satu")
end

local function run(seed, bot, players, map)
	math.randomseed(seed)
	local s = Sim.new(Config)
	for p = 1, players do s:addPlayer(p) end
	if map then s:setMap(map) end
	local t, think = 0, 0
	while not s:isOver() and t < 3000 do
		s:step(0.1); t += 0.1; think += 0.1
		if think >= 1 then think = 0; for p = 1, players do bot(s, p) end end
	end
	check(s:isOver(), "ronde tidak selesai")
	return s.phase, s.wave, s.coreHp, t, s:stars()
end

local function at(s, l, c) return s.grid[l * 100 + c] end
local function smart(s, p)
	local n = 0
	for _, u in s.units do if u.kind == "Tungku" then n += 1 end end
	local threat, near = {}, nil
	for _, e in s.enemies do threat[e.lane] = (threat[e.lane] or 0) + e.hp; if not near or e.x < near.x then near = e end end
	if near and near.x < 3 and s.players[p] >= 150 then
		if s:place(p, "KembangApi", near.lane, math.clamp(math.floor(near.x), 1, 9)) then return end
	end
	local best, score = nil, -1
	for l = 1, 5 do
		local guns = 0
		for c = 1, 9 do local u = at(s, l, c); if u and u.kind == "Meriam" then guns += u.level end end
		local v = (threat[l] or 0) / (1 + guns * 2)
		if threat[l] and guns == 0 then v += 1000 end
		if v > score then best, score = l, v end
	end
	if score >= 1000 then for c = 3, 5 do if s:place(p, "Meriam", best, c) then return end end return end
	if n < 8 then for c = 1, 2 do for l = 1, 5 do if s:place(p, "Tungku", l, c) then return end end end return end
	for c = 3, 5 do for l = 1, 5 do if not at(s, l, c) then s:place(p, "Meriam", l, c) return end end end
	for l = 1, 5 do if not at(s, l, 7) then s:place(p, "Jangkar", l, 7) return end end
	for _, l in { 2, 4, 3 } do if not at(s, l, 6) then s:place(p, "Genderang", l, 6) return end end
	for l = 1, 5 do for c = 3, 5 do local u = at(s, l, c); if u and u.level < 3 then s:upgrade(p, l, c) return end end end
end
local function idle() end
local function casual(s, p) -- hanya meriam acak, jarang bertindak
	if math.random() < 0.25 then s:place(p, "Meriam", math.random(1, 5), math.random(1, 6)) end
end

for _, case in { { "cerdas", smart, 1 }, { "cerdas x3", smart, 3 }, { "asal", casual, 1 }, { "diam", idle, 1 } } do
	local wins, waves, hp, time = 0, 0, 0, 0
	for seed = 1, 40 do
		local phase, wave, core, t = run(seed, case[2], case[3])
		if phase == "win" then wins += 1 end
		waves += wave; hp += core; time += t
	end
	print(string.format("%-10s menang %2d/40  gelombang rata2 %.1f  sisa HP %.0f  durasi %.1f menit", case[1], wins, waves / 40, hp / 40, time / 40 / 60))
	if case[1] == "diam" then check(wins == 0, "diam tidak boleh menang") end
	if case[1] == "cerdas" then check(wins > 0, "game harus bisa dimenangkan") end
end

local function medium(s, p) -- rencana yang benar, tetapi hanya bertindak kira-kira tiap 4 detik
	if math.random() < 0.25 then smart(s, p) end
end
for _, map in { "Teras", "Kapal", "Gua", "Kota", "Beku", "Dermaga" } do
	local out = {}
	for _, case in { { "cerdas", smart }, { "sedang", medium }, { "asal", casual } } do
		local wins, hp, star = 0, 0, { 0, 0, 0 }
		for seed = 1, 40 do
			local phase, _, core, _, stars = run(seed, case[2], 1, map)
			if phase == "win" then wins += 1 end
			hp += core; if phase == "win" then star[stars] += 1 end
		end
		table.insert(out, string.format("%s %2d/40 (HP %3.0f, bintang %s)", case[1], wins, hp / 40, table.concat(star, "/")))
		if case[1] == "cerdas" then check(wins >= 30, map .. " harus bisa dimenangkan pemain yang rapi") end
	end
	print(string.format("%-8s x%.1f  %s", map, Config.MAP_HP[map], table.concat(out, "  ")))
end
print("OK")
