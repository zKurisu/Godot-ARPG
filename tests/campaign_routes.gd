extends Node

var failures: Array[String] = []
var checks: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("run")

func check(value: bool, text: String) -> void:
	checks += 1
	if not value:
		failures.append(text)
		push_error(text)

func frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame
	await get_tree().process_frame

func run() -> void:
	await frames(40)
	get_tree().current_scene = null
	SaveManager.current_save.persistence = []
	await LevelManager.load_new_level("res://Levels/Area01/02.tscn", "", Vector2.ZERO)
	PlayerManager.player.invulnerable = true
	var route = ["ToCrossroads", "ToOutpost", "ToCrossroads", "ToDungeon", "ToAtrium", "ToGuardroom", "ToAtrium", "ToVault", "ToAtrium", "ToAntechamber", "ToCrossroads", "ToCamp"]
	for exit_name in route:
		var level = get_tree().current_scene
		if level.has_node("EntryGateLogic"):
			level.get_node("EntryPlate")._on_body_entered(PlayerManager.player)
			await frames(70)
		if exit_name == "ToVault":
			PlayerManager.INVENTORY_DATA.add_item(load("res://Items/key_dungeon.tres"))
			level.get_node("VaultDoor").open_door()
			await frames(40)
		var transition = level.get_node(exit_name)
		var expected_path: String = transition.level
		var target: String = transition.target_transition_area
		var direction: Vector2 = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN][transition.side]
		var action: String = ["left", "right", "up", "down"][transition.side]
		PlayerManager.player.global_position = transition.global_position - direction * 40
		await frames(5)
		Input.action_press(action)
		var switched: bool = false
		for i in 450:
			await get_tree().physics_frame
			if get_tree().current_scene != level:
				switched = true
				break
		Input.action_release(action)
		await frames(170)
		check(switched, "Walking reaches exit " + exit_name)
		if not switched:
			break
		var next = get_tree().current_scene
		check(next.scene_file_path == expected_path, "Correct destination for " + exit_name)
		var arrival = next.get_node(target)
		check(PlayerManager.player.global_position.distance_to(arrival.global_position) < 45, "Arrival spawn for " + exit_name)
		check(not get_tree().paused, "Unpaused after " + exit_name)
	SaveManager.add_persistent_value("windward/vault")
	SaveManager.add_persistent_value("windward/relic_recovered")
	PlayerManager.INVENTORY_DATA.add_item(load("res://Items/windward_relic.tres"))
	PlayerManager.player.global_position = Vector2(368, 432)
	SaveManager.save_game()
	SaveManager.current_save.persistence = []
	PlayerManager.INVENTORY_DATA.slots.fill(null)
	SaveManager.load_game()
	await SaveManager.game_loaded
	check(SaveManager.check_persistent_value("windward/relic_recovered"), "Save/load keeps quest state")
	check(get_tree().current_scene.get_node("NPC/DialogInteraction/Greeting").text.contains("带回来了"), "Save/load restores epilogue")
	check(PlayerManager.player.global_position.distance_to(Vector2(368, 432)) < 1, "Save/load restores position")
	print("CAMPAIGN_ROUTES: ", JSON.stringify({"checks": checks, "failures": failures}))
	get_tree().quit(0 if failures.is_empty() else 1)
