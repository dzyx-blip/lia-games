class_name Level
extends Node2D
## Membangun level dari data JSON: platform, koleksi, NPC, checkpoint, gerbang, puzzle, pintu keluar.

signal exit_requested(next_level: String)

var data: Dictionary = {}
var width := 3000.0
var death_y := 900.0
var pal: Dictionary = {}
var puzzle: PuzzleController = null


func build(level_data: Dictionary) -> void:
	data = level_data
	var bounds: Dictionary = data.get("bounds", {})
	width = float(bounds.get("width", 3000))
	death_y = float(bounds.get("death_y", 900))
	pal = Background.palette(str(data.get("background", "meadow")))
	var level_id := str(data.get("id", ""))

	var decor := Decor.new()
	decor.z_index = -1
	decor.modulate = Color(str(pal.get("tint", "ffffff")))
	add_child(decor)
	decor.build(data.get("platforms", []), level_id.hash())
	for p in data.get("platforms", []):
		_add_platform(p)
	for g in data.get("gates", []):
		var gate := Gate.new()
		gate.setup(g)
		add_child(gate)
	for c in data.get("checkpoints", []):
		var cp := Checkpoint.new()
		cp.setup(c, level_id)
		add_child(cp)
	for n in data.get("npcs", []):
		var npc := NPC.new()
		npc.setup(n)
		add_child(npc)
	_add_puzzle(data.get("puzzle", {}))
	if data.has("exit"):
		var ex := ExitDoor.new()
		ex.setup(data["exit"])
		ex.activated.connect(func(next: String) -> void: exit_requested.emit(next))
		add_child(ex)
	for c in data.get("collectibles", []):
		if GameState.is_collected(str(c.get("uid", ""))):
			continue
		var col := Collectible.new()
		col.setup(c)
		add_child(col)


func _add_platform(p: Dictionary) -> void:
	var kind := str(p.get("kind", "ground"))
	var size := Vector2(float(p.get("w", 100)), float(p.get("h", 24)))
	var top_left := Vector2(float(p.get("x", 0)), float(p.get("y", 0)))
	var body: PhysicsBody2D
	if kind == "moving":
		var mp := MovingPlatform.new()
		mp.setup(top_left + size / 2.0, Vector2(float(p.get("dx", 0)), float(p.get("dy", 0))), float(p.get("speed", 90)))
		body = mp
	else:
		var sb := StaticBody2D.new()
		sb.position = top_left + size / 2.0
		body = sb
	body.collision_layer = 1
	body.collision_mask = 0
	var cs := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = size
	cs.shape = rs
	if kind != "ground":
		cs.one_way_collision = true
		cs.one_way_collision_margin = 8.0
	body.add_child(cs)
	var vis := PlatformVisual.new()
	vis.size = size
	vis.kind = kind
	vis.pal = pal
	vis.modulate = Color(str(pal.get("tint", "ffffff")))
	vis.position = -size / 2.0
	body.add_child(vis)
	add_child(body)


func _add_puzzle(pd: Dictionary) -> void:
	if pd.is_empty():
		return
	var nodes: Array = []
	for s in pd.get("switches", []):
		var sw := PuzzleSwitch.new()
		sw.setup(s)
		add_child(sw)
		nodes.append(sw)
	puzzle = PuzzleController.new()
	add_child(puzzle)
	puzzle.setup(pd, nodes)
