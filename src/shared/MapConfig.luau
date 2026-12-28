local MapConfig = {}

MapConfig.ThrowLineZ = 0
MapConfig.FieldHalfWidth = 37.5
MapConfig.FieldDirection = Vector3.new(0, 0, -1)
MapConfig.FieldEndDistance = 9100
MapConfig.FloorY = 0
MapConfig.LobbyY = 8

MapConfig.ProjectileCollisionGroup = "Projectiles"

function MapConfig.DistanceToZ(x: number)
	return MapConfig.ThrowLineZ - x
end

function MapConfig.ZToDistance(x: number)
	return MapConfig.ThrowLineZ - x
end

MapConfig.TotalRise = 10400 / 7
MapConfig.RisePerStud = MapConfig.TotalRise / MapConfig.FieldEndDistance

function MapConfig.GroundHeight(zToDistance: number)
	if zToDistance <= 0 then return MapConfig.FloorY end
	return MapConfig.FloorY + zToDistance * MapConfig.RisePerStud
end

function MapConfig.GroundY(p: number)
	return MapConfig.GroundHeight(MapConfig.ZToDistance(p))
end

MapConfig.SlopeDirection = (MapConfig.FieldDirection + Vector3.new(0, MapConfig.RisePerStud, 0)).Unit

return MapConfig