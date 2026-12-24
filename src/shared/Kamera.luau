-- Hitungan kamera memutar, tanpa API Roblox. Sudut dalam derajat.
-- yaw 0 = dari samping dermaga, -90 = dari arah mercusuar (depan musuh), 90 = dari arah laut (belakang musuh).
local Kamera = {}

Kamera.FOV = 45
Kamera.MIN_PITCH, Kamera.MAX_PITCH = 8, 85
Kamera.MIN_ZOOM, Kamera.MAX_ZOOM = 0.35, 1.6
Kamera.SPIN = 14 -- derajat per detik

Kamera.VIEWS = {
	-- dari belakang penjaga menghadap laut
	penjaga = { yaw = -90, pitch = 21, focus = { 27, 0, 0 }, distance = 68, fov = 60, wide = 1.25 },
	atas = { yaw = 0, pitch = 57, focus = { 28, 0, 6 } },
	putar = { yaw = 0, pitch = 30, focus = { 28, 0, 0 }, spin = true },
	-- mengikuti musuh terdepan; focus dipakai bila belum ada musuh
	depan = { yaw = -90, pitch = 20, focus = { 60, 4, 0 }, follow = true, distance = 27 },
	belakang = { yaw = 90, pitch = 24, focus = { 60, 4, 0 }, follow = true, distance = 30 },
} :: { [string]: any }

-- jarak supaya seluruh dermaga muat di layar
function Kamera.fit(aspect: number): number
	local tan = math.tan(math.rad(Kamera.FOV / 2))
	return math.max(62 / tan / 1.75, 54 / (tan * aspect))
end

function Kamera.eye(yaw: number, pitch: number, distance: number): (number, number, number)
	local y, p = math.rad(yaw), math.rad(pitch)
	return math.sin(y) * math.cos(p) * distance, math.sin(p) * distance, math.cos(y) * math.cos(p) * distance
end

-- selisih sudut terpendek dari a ke b
function Kamera.turn(a: number, b: number): number
	return (b - a + 180) % 360 - 180
end

-- true bila mercusuar berada di antara kamera dan titik yang dilihat
function Kamera.blocked(ex: number, ez: number, fx: number, fz: number, tx: number, tz: number): boolean
	local dx, dz = fx - ex, fz - ez
	local len = dx * dx + dz * dz
	if len < 1 then
		return false
	end
	local k = math.clamp(((tx - ex) * dx + (tz - ez) * dz) / len, 0, 1)
	local px, pz = ex + dx * k - tx, ez + dz * k - tz
	return px * px + pz * pz < 81
end

return Kamera
