-- Gerakan karakter sebagai fungsi waktu, tanpa API Roblox.
-- Hasil: tabel sendi -> { x, y, z, rx, ry, rz, skala }. Sendi "akar" menggerakkan seluruh badan.
local Anim = {}

export type Pose = { [string]: { number } }
export type Clip = { length: number, loop: boolean, pose: (number) -> Pose }

local TAU = math.pi * 2
local sin, cos, clamp = math.sin, math.cos, math.clamp

local function smooth(t: number, a: number, b: number): number
	local k = clamp((t - a) / (b - a), 0, 1)
	return k * k * (3 - 2 * k)
end
-- naik dari a ke b lalu turun sampai c
local function pulse(t: number, a: number, b: number, c: number): number
	return smooth(t, a, b) * (1 - smooth(t, b, c))
end
-- jatuh dari atas lalu memantul sekali
local function drop(t: number): number
	if t < 0.25 then
		return 7 * (1 - (t / 0.25) ^ 2)
	end
	local k = clamp((t - 0.25) / 0.25, 0, 1)
	return 4 * k * (1 - k) * 0.7
end

local function lanternIdle(t: number): Pose
	local w = t * TAU / 2.4
	local blink = if t > 1.9 and t < 2.05 then 0.15 else 1
	return {
		badan = { 0, sin(w) * 0.12, 0, 0, 0, sin(w) * 0.03 },
		cincin = { 0, 0, 0, 0, 0, sin(w + 1) * 0.22 },
		cahaya = { 0, sin(w * 2) * 0.08, 0, 0, 0, 0, 1 + sin(w * 2) * 0.07 },
		mata = { 0, 0, 0, 0, 0, 0, blink },
	}
end

local function lanternMake(t: number): Pose
	local squat, jump = pulse(t, 0, 0.2, 0.34), pulse(t, 0.26, 0.45, 0.68)
	local y = jump * 1.5
	local pose: Pose = {
		akar = { 0, y, 0, 0, 0, 0 },
		badan = { 0, -squat * 0.6, 0, 0, sin(clamp((t - 0.26) / 0.42, 0, 1) * TAU) * 0.18, 0 },
		cincin = { 0, 0, 0, 0, 0, squat * 0.5 - jump * 0.9 },
		cahaya = { 0, 0, 0, 0, 0, 0, 1 - squat * 0.25 + jump * 0.6 },
	}
	for i = 1, 4 do
		local a = (i - 0.5) * math.pi / 2
		pose["kaki" .. i] = { 0, 0, 0, sin(a) * jump * 0.5, 0, -cos(a) * jump * 0.5 }
	end
	return pose
end

local function crabIdle(t: number): Pose
	local w = t * TAU / 2
	local pose: Pose = {
		badan = { 0, sin(w) * 0.1, 0, 0, 0, 0 },
		cangkang = { 0, 0, 0, sin(w) * 0.03, 0, sin(w + 0.6) * 0.03 },
		mata = { 0, 0, 0, 0, sin(w) * 0.15, sin(w * 2) * 0.08 },
	}
	for i = 1, 2 do
		local s = if i == 1 then -1 else 1
		pose["capit" .. i] = { 0, 0, 0, 0, sin(w + i) * 0.1, 0.06 + sin(w + i * 2) * 0.08 }
		pose["jari" .. i] = { 0, 0, 0, 0, s * math.max(sin(w * 2 + i), 0) * 0.35, 0 }
	end
	return pose
end

local function crabShoot(t: number): Pose
	-- tembakan keluar tepat di awal, jadi hentakan langsung penuh lalu kembali
	local kick = smooth(t, 0, 0.05) * (1 - smooth(t, 0.08, 0.5))
	local pose: Pose = {
		akar = { -kick * 0.5, 0, 0, 0, 0, 0 },
		badan = { 0, -kick * 0.35, 0, 0, 0, kick * 0.1 },
		cangkang = { 0, 0, 0, 0, 0, kick * 0.16 },
		laras = { -kick * 0.85, -kick * 0.25, 0, 0, 0, kick * 0.12 },
		mata = { 0, 0, 0, 0, 0, kick * 0.6 },
	}
	for i = 1, 2 do
		local s = if i == 1 then -1 else 1
		pose["capit" .. i] = { 0, 0, 0, 0, -s * kick * 0.3, kick * 0.55 }
	end
	for i = 1, 6 do
		pose["kaki" .. i] = { kick * 0.3, 0, 0, (if i <= 3 then 1 else -1) * kick * 0.14, 0, 0 }
	end
	return pose
end

-- ujung rambut rumput laut berayun bergantian; k = seberapa terbuka
local function hair(pose: Pose, w: number, k: number)
	for i = 1, 7 do
		local a = 0.8 + (i - 1) * (TAU - 1.6) / 6
		local out = k + sin(w * 2 - i * 0.9) * 0.13
		pose["rambut" .. i] = { 0, 0, 0, -sin(a) * out, 0, cos(a) * out }
	end
end

local function walk(t: number): Pose
	local w = t * TAU / 1.6
	local pose: Pose = {
		akar = { 0, math.abs(cos(w)) * 0.22, 0, sin(w) * 0.07, 0, 0 },
		badan = { 0, 0, 0, 0, sin(w) * 0.1, -0.06 },
		kepala = { 0, 0, 0, -sin(w) * 0.08, -sin(w) * 0.1, 0.08 + sin(w * 2) * 0.05 },
		helai = { 0, 0, 0, sin(w - 0.8) * 0.09, 0, sin(w * 2 - 0.8) * 0.07 },
	}
	for i = 1, 2 do
		local s = if i == 1 then 1 else -1
		pose["kaki" .. i] = { 0, math.max(cos(w) * s, 0) * 0.35, 0, 0, 0, sin(w) * s * 0.5 }
		pose["lengan" .. i] = { 0, 0, 0, 0, 0, -sin(w) * s * 0.4 }
		pose["tangan" .. i] = { 0, 0, 0, 0, 0, 0.15 + math.max(-sin(w) * s, 0) * 0.35 }
	end
	hair(pose, w, 0.1)
	return pose
end

local function hit(t: number): Pose
	-- angkat kedua tangan, lalu hantam
	local up = pulse(t, 0, 0.42, 0.58)
	local down = pulse(t, 0.46, 0.6, 0.95)
	local pose: Pose = {
		akar = { down * 0.5, 0, 0, 0, 0, 0 },
		badan = { 0, 0, 0, 0, 0, up * 0.2 - down * 0.32 },
		kepala = { 0, 0, 0, 0, 0, up * 0.12 + down * 0.2 },
		helai = { 0, 0, 0, 0, 0, -up * 0.18 + down * 0.3 },
	}
	for i = 1, 2 do
		pose["lengan" .. i] = { 0, 0, 0, 0, 0, up * 2.3 + down * 0.7 }
		pose["tangan" .. i] = { 0, 0, 0, 0, 0, up * 0.5 + down * 0.3 }
	end
	hair(pose, t * TAU, 0.1 + up * 0.15 + down * 0.5)
	return pose
end

local function rise(t: number): Pose
	local pose = walk(t)
	local k = smooth(t, 0, 0.75)
	pose.akar = { 0, (k - 1) * 6, 0, 0, 0, (1 - k) * -0.4 }
	return pose
end

local function die(t: number): Pose
	local back, sink = smooth(t, 0, 0.45), smooth(t, 0.4, 0.95)
	local pose: Pose = {
		akar = { -back * 0.8, back * 0.6 - sink * 5, 0, 0, 0, back * 1.35 },
		kepala = { 0, 0, 0, 0, 0, back * 0.4 },
		helai = { 0, 0, 0, 0, 0, -back * 0.5 },
	}
	for i = 1, 2 do
		local s = if i == 1 then -1 else 1
		pose["lengan" .. i] = { 0, 0, 0, -s * back * 0.7, 0, back * 1.5 }
		pose["kaki" .. i] = { 0, 0, 0, 0, 0, back * (0.4 + 0.3 * i) }
	end
	hair(pose, 0, 0.1 + back * 0.6)
	return pose
end

local function landing(idle: (number) -> Pose): (number) -> Pose
	return function(t)
		local pose = idle(0)
		pose.akar = { 0, drop(t), 0, 0, 0, 0 }
		return pose
	end
end

Anim.CLIPS = {
	Tungku = {
		diam = { length = 2.4, loop = true, pose = lanternIdle },
		aksi = { length = 0.75, loop = false, pose = lanternMake },
		muncul = { length = 0.5, loop = false, pose = landing(lanternIdle) },
	},
	Meriam = {
		diam = { length = 2, loop = true, pose = crabIdle },
		aksi = { length = 0.5, loop = false, pose = crabShoot },
		muncul = { length = 0.5, loop = false, pose = landing(crabIdle) },
	},
	Ubur = {
		diam = { length = 1.6, loop = true, pose = walk },
		serang = { length = 1, loop = true, pose = hit },
		muncul = { length = 0.8, loop = false, pose = rise },
		mati = { length = 0.95, loop = false, pose = die },
	},
} :: { [string]: { [string]: Clip } }

local BLEND = 0.12

export type Player = { kind: string, base: string, clip: string, time: number, from: Pose?, fade: number, last: Pose }

function Anim.new(kind: string, clip: string?): Player
	return { kind = kind, base = "diam", clip = clip or "muncul", time = 0, from = nil, fade = 0, last = {} }
end

function Anim.play(p: Player, clip: string)
	p.from, p.fade = p.last, BLEND
	p.clip, p.time = clip, 0
end

-- gerakan berulang yang dipakai saat tidak ada aksi sekali jalan
function Anim.setBase(p: Player, base: string)
	if p.base ~= base then
		p.base = base
		if Anim.CLIPS[p.kind][p.clip].loop then
			Anim.play(p, base)
		end
	end
end

function Anim.step(p: Player, dt: number): Pose
	local clip = Anim.CLIPS[p.kind][p.clip]
	p.time += dt
	if p.time >= clip.length then
		if clip.loop then
			p.time %= clip.length
		elseif p.clip == "mati" then
			p.time = clip.length
		else
			Anim.play(p, p.base)
			clip = Anim.CLIPS[p.kind][p.clip]
		end
	end
	local pose = clip.pose(p.time)
	local from = p.from
	if from then
		p.fade -= dt
		if p.fade <= 0 then
			p.from = nil
		else
			local k = p.fade / BLEND
			local mixed: Pose = {}
			for _, source in { from, pose } do
				for name in source do
					if not mixed[name] then
						local a, b, out = from[name], pose[name], {}
						for i = 1, 7 do
							local rest = if i == 7 then 1 else 0
							out[i] = (if a then a[i] or rest else rest) * k + (if b then b[i] or rest else rest) * (1 - k)
						end
						mixed[name] = out
					end
				end
			end
			pose = mixed
		end
	end
	p.last = pose
	return pose
end

return Anim
