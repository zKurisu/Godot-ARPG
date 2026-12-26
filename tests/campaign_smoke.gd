extends Node

const MAPS = [
	"res://Levels/Area01/02.tscn",
	"res://Levels/Area01/01.tscn",
	"res://Levels/Area01/03.tscn",
	"res://Levels/Dungeon01/01.tscn",
	"res://Levels/Dungeon01/02.tscn",
	"res://Levels/Dungeon01/03.tscn",
	"res://Levels/Dungeon01/04.tscn",
]

var failures: Array[String] = []
var checks: int = 0
var level: Node2D
var key_item = preload("res://Items/key_dungeon.tres")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("run")


func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures.append(message)
		push_error(message)


func frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame
	await get_tree().process_frame


func load_level(path: String) -> void:
	if is_instance_valid(level):
		PlayerManager.player.reparent(PlayerManager)
		get_tree().current_scene = self
		level.queue_free()
		await frames(2)
	LevelManager.target_transition = ""
	level = load(path).instantiate()
	get_tree().root.add_child(level)
	get_tree().current_scene = level
	PlayerManager.player.global_position = level.get_node("PlayerSpawn").global_position
	PlayerManager.player.invulnerable = true
	await frames(3)
	LevelManager.level_loaded.emit()
	await frames(3)


func item_count(item: ItemData) -> int:
	var count: int = 0
	for slot in PlayerManager.INVENTORY_DATA.slots:
		if slot and slot.item_data == item:
			count += slot.quantity
	return count


func defeat(group: Node) -> void:
	var attack := HitBox.new()
	attack.damage = 99
	attack.collision_layer = 0
	attack.collision_mask = 0
	add_child(attack)
	for enemy in group.get_children():
		if enemy is Enemy:
			attack.global_position = enemy.global_position + Vector2(0, 10)
			enemy.invulnerable = false
			enemy._take_damage(attack)
	await frames(190)
	attack.queue_free()


func walk(action: String, count: int) -> void:
	Input.action_press(action)
	await frames(count)
	Input.action_release(action)
	await frames(5)


func push_to_plate(statue: PushableStatue, plate: PressurePlate) -> void:
	PlayerManager.player.global_position = statue.global_position + Vector2(0, 22)
	await frames(5)
	Input.action_press("up")
	for i in 650:
		await get_tree().physics_frame
		if plate.is_active:
			break
	Input.action_release("up")
	await frames(5)
	PlayerManager.player.global_position = Vector2(384, 464)
	await frames(8)
	check(plate.is_active, "Statue physically holds " + plate.name)


func check_navigation() -> void:
	for child in level.get_children():
		if child is BarredDoor or child is LockedDoor:
			child.get_node("StaticBody2D/CollisionShape2D").set_deferred("disabled", true)
	await frames(2)
	var shape := CircleShape2D.new()
	shape.radius = 7.0
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = 16
	var space = level.get_world_2d().direct_space_state
	var walkable: Dictionary = {}
	for y in range(2, 71):
		for x in range(2, 95):
			var cell := Vector2i(x, y)
			query.transform = Transform2D(0, Vector2(cell) * 8)
			if space.intersect_shape(query, 1).is_empty():
				walkable[cell] = true
	var start := Vector2i((level.get_node("PlayerSpawn").position / 8).round())
	var reached: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
	var index: int = 0
	while index < queue.size():
		var cell := queue[index]
		index += 1
		for direction in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + direction
			if walkable.has(next) and not reached.has(next):
				reached[next] = true
				queue.append(next)
	for child in level.get_children():
		var target: Vector2
		if child is LevelTransition:
			target = child.position
		elif child is TreatureChest:
			target = child.position + Vector2(0, 32)
		elif child is PressurePlate:
			target = child.position
		elif child is NPC:
			target = child.position + Vector2(0, 24)
		else:
			continue
		var found: bool = false
		for cell in reached:
			if (Vector2(cell) * 8).distance_to(target) <= 16.0:
				found = true
				break
		check(found, level.scene_file_path + " reachable " + child.name)
	for child in level.get_children():
		if child is BarredDoor or child is LockedDoor:
			child.get_node("StaticBody2D/CollisionShape2D").set_deferred("disabled", false)


func run() -> void:
	SaveManager.current_save.persistence = []
	PlayerManager.INVENTORY_DATA.slots.fill(null)
	await frames(40)
	for path in MAPS:
		await load_level(path)
		await check_navigation()
		check(level.get_node("Ground").get_used_cells().size() == 432, path + " ground coverage")
		check(not level.objective_label.text.is_empty(), path + " objective")
		for child in level.get_children():
			if child is LevelTransition:
				var destination: PackedScene = load(child.level)
				var state := destination.get_state()
				var found: bool = false
				for i in state.get_node_count():
					if str(state.get_node_name(i)) == child.target_transition_area:
						found = true
				check(found, path + " transition target " + child.name)
			if child is NPC:
				for item in child.get_node("DialogInteraction").dialog_items:
					if item is DialogText:
						check(not item.text.is_empty() and item.npc_info != null, path + " NPC dialogue")
	await load_level(MAPS[2])
	var chest = level.get_node("OutpostTreasure")
	var before := item_count(chest.item_data)
	chest.player_interact()
	check(not chest.is_open and item_count(chest.item_data) == before, "Outpost chest must require combat")
	await defeat(level.get_node("OutpostGuards"))
	check(level.get_node("OutpostReward").solved and chest.enabled, "Outpost clear unlocks reward")
	chest.player_interact()
	check(chest.is_open and item_count(chest.item_data) == before + 4, "Outpost grants four potions")
	await load_level(MAPS[3])
	check(not level.get_node("EntryGateLogic").solved, "Entry gate starts closed")
	PlayerManager.player.global_position = level.get_node("EntryPlate").global_position
	await frames(65)
	check(level.get_node("EntryGateLogic").solved, "Stepping onto entry plate opens gate")
	PlayerManager.player.global_position = Vector2(400, 400)
	await frames(10)
	check(level.get_node("EntryGate/StaticBody2D/CollisionShape2D").disabled, "Entry gate stays passable after leaving plate")
	await load_level(MAPS[3])
	check(level.get_node("EntryGate/StaticBody2D/CollisionShape2D").disabled, "Entry gate remains open on return")
	await load_level(MAPS[4])
	var door = level.get_node("VaultDoor")
	door.open_door()
	check(not door.is_open, "North door rejects missing key")
	await load_level(MAPS[5])
	check(not level.get_node("KeyGateLogic").solved, "Key gate starts closed")
	await defeat(level.get_node("KeyGuards"))
	check(level.get_node("KeyGuards").enemy_count() == 0, "All guards defeated")
	check(level.get_node("KeyGate/StaticBody2D/CollisionShape2D").disabled, "Guard defeat opens key chamber")
	level.get_node("GuardKeyChest").player_interact()
	check(item_count(key_item) == 1, "Key chest provides key")
	level.get_node("GuardKeyChest").player_interact()
	check(item_count(key_item) == 1, "Key chest cannot duplicate key")
	await load_level(MAPS[5])
	check(level.get_node("GuardKeyChest").is_open, "Key chest persists")
	check(level.get_node("KeyGuards").enemy_count() == 0, "Cleared key chamber stays cleared")
	await load_level(MAPS[4])
	door = level.get_node("VaultDoor")
	door.open_door()
	await frames(45)
	check(door.is_open and item_count(key_item) == 0, "Door consumes one key")
	check(door.get_node("StaticBody2D/CollisionShape2D").disabled, "Unlocked door collision disabled")
	door.open_door()
	await load_level(MAPS[4])
	door = level.get_node("VaultDoor")
	check(door.is_open and door.get_node("StaticBody2D/CollisionShape2D").disabled, "Unlocked door persists without key")
	await load_level(MAPS[6])
	var logic = level.get_node("RelicGateLogic")
	await defeat(level.get_node("VaultGuards"))
	check(not logic.solved, "Combat alone cannot open final gate")
	PlayerManager.player.global_position = Vector2(272, 422)
	await walk("up", 440)
	var statue = level.get_node("WestStatue")
	check(statue.global_position.y < 360, "Player can physically push statue")
	var stopped_at: Vector2 = statue.global_position
	await frames(30)
	check(statue.global_position.distance_to(stopped_at) < 1.0, "Statue stops when player releases movement")
	PlayerManager.player.global_position = level.get_node("ResetPlate").global_position
	await frames(15)
	check(statue.global_position.distance_to(Vector2(272, 400)) < 1.0, "Reset plate restores statue")
	PlayerManager.player.global_position = Vector2(384, 464)
	await push_to_plate(statue, level.get_node("WestPlate"))
	check(level.get_node("WestPlate").is_active and not logic.solved, "One weighted plate is insufficient")
	await push_to_plate(level.get_node("EastStatue"), level.get_node("EastPlate"))
	await frames(65)
	check(logic.solved, "Two weighted plates and defeated guards solve vault")
	check(level.get_node("RelicGate/StaticBody2D/CollisionShape2D").disabled, "Final gate opens")
	level.get_node("WindwardRelicChest").player_interact()
	check(SaveManager.check_persistent_value("windward/relic_recovered"), "Relic chest completes quest")
	check(item_count(load("res://Items/windward_relic.tres")) == 1, "Relic added to inventory")
	await load_level(MAPS[6])
	check(level.get_node("RelicGateLogic").solved, "Final gate remains solved on return")
	check(level.get_node("WindwardRelicChest").is_open, "Final reward persists")
	await load_level(MAPS[0])
	check(level.get_node("NPC/DialogInteraction/Greeting").text.contains("带回来了"), "Lala acknowledges returned relic")
	check(level.get_node("NPC2/DialogInteraction/Greeting").text.contains("你做到了"), "Loren acknowledges returned relic")
	print("CAMPAIGN_SMOKE: ", JSON.stringify({"checks": checks, "failures": failures}))
	get_tree().quit(0 if failures.is_empty() else 1)
