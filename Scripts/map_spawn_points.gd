class_name MapSpawnPoints
extends RefCounted

const FIXED_HEALING_TILE_POSITIONS: Array[Vector2i] = [
	Vector2i(-17, -6),
	Vector2i(132, 25),
]

const SAFE_TILE_POSITIONS: Array[Vector2i] = [
	Vector2i(-33, -4),
	Vector2i(-17, -6),
	Vector2i(14, -8),
	Vector2i(52, -7),
	Vector2i(69, -5),
	Vector2i(8, 6),
	Vector2i(8, 14),
	Vector2i(36, 5),
	Vector2i(24, 21),
	Vector2i(44, 13),
	Vector2i(100, 5),
	Vector2i(52, 21),
	Vector2i(36, 29),
	Vector2i(8, 29),
	Vector2i(127, 5),
	Vector2i(56, 28),
	Vector2i(98, 25),
	Vector2i(32, 37),
	Vector2i(4, 45),
	Vector2i(46, 61),
	Vector2i(10, 69),
	Vector2i(102, 69),
	Vector2i(136, 41),
	Vector2i(66, 40),
	Vector2i(72, 40),
	Vector2i(80, 40),
	Vector2i(66, 43),
	Vector2i(19, 45),
	Vector2i(6, 53),
	Vector2i(132, 25),
	Vector2i(46, 52),
	Vector2i(52, 52),
	Vector2i(60, 52),
	Vector2i(68, 52),
	Vector2i(76, 52),
	Vector2i(46, 56),
	Vector2i(136, 60),
	Vector2i(10, 64),
	Vector2i(76, 32),
	Vector2i(132, 18),
	Vector2i(98, 46),
	Vector2i(108, 48),
	Vector2i(76, 20),
	Vector2i(108, 12),
]

static func tile_to_global(tilemap: TileMap, tile_pos: Vector2i) -> Vector2:
	var local_position := tilemap.map_to_local(tile_pos)
	return tilemap.to_global(local_position)

static func build_allowed_rows(tile_positions: Array[Vector2i]) -> Array:
	var allowed_rows: Array = []
	for tile_pos in tile_positions:
		allowed_rows.append([tile_pos, [""]])
	return allowed_rows

static func get_healing_tile_positions() -> Array[Vector2i]:
	return FIXED_HEALING_TILE_POSITIONS.duplicate()
