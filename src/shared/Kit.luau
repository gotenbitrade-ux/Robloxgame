-- Alat bersama untuk menyusun bentuk dari balok, silinder, dan bola.
local Kit = {}

Kit.CELL_X, Kit.CELL_Z = 8, 9
Kit.LANES, Kit.COLS = 5, 9

-- posisi dunia dari jalur + petak (x boleh pecahan)
function Kit.at(lane: number, x: number): Vector3
	return Vector3.new((x - 1) * Kit.CELL_X, 1, (lane - (Kit.LANES + 1) / 2) * Kit.CELL_Z)
end

function Kit.part(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	if shape then
		p.Shape = shape
	end
	p.Parent = parent
	return p
end

function Kit.solid(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Kit.part(parent, size, cf, color, material)
	p.CanCollide = true
	return p
end

-- silinder tegak
function Kit.drum(parent: Instance, h: number, d: number, pos: Vector3, color: Color3, material: Enum.Material?): Part
	return Kit.part(parent, Vector3.new(h, d, d), CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2), color, material, Enum.PartType.Cylinder)
end

function Kit.ball(parent: Instance, d: number, pos: Vector3, color: Color3, material: Enum.Material?): Part
	return Kit.part(parent, Vector3.new(d, d, d), CFrame.new(pos), color, material, Enum.PartType.Ball)
end

-- bola lonjong
function Kit.egg(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Kit.part(parent, size, cf, color, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

-- posisi dan arah untuk batang dari a ke c (sumbu X mengikuti batang), beserta panjangnya
function Kit.span(a: Vector3, c: Vector3): (CFrame, number)
	local d = c - a
	return CFrame.new((a + c) / 2) * CFrame.Angles(0, math.atan2(-d.Z, d.X), math.asin(math.clamp(d.Y / d.Magnitude, -1, 1))), d.Magnitude
end

function Kit.beam(parent: Instance, a: Vector3, c: Vector3, thick: number, color: Color3, material: Enum.Material?): Part
	local cf, len = Kit.span(a, c)
	return Kit.part(parent, Vector3.new(len, thick, thick), cf, color, material, Enum.PartType.Cylinder)
end

-- true untuk benda padat yang punya versi mesh detail (lihat alat/pahat). Cahaya, kabut, dan sinar tetap bawaan Roblox.
function Kit.carved(p: BasePart): boolean
	if p.Material == Enum.Material.Neon or (p.Parent and p.Parent.Name == "Sinar") or p.Name == "Akar" then
		return false
	end
	return p.Transparency < 0.05 or (p.Material == Enum.Material.Glass and p.Transparency > 0.1 and p.Transparency < 0.15)
end

function Kit.glow(parent: BasePart, range: number, brightness: number, color: Color3)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = brightness
	light.Parent = parent
end

-- acak yang selalu sama untuk angka awal yang sama
function Kit.random(seed: number): (number, number) -> number
	return function(a: number, b: number): number
		seed = (seed * 16807) % 2147483647
		return a + seed / 2147483647 * (b - a)
	end
end

return Kit
