extends Node2D

@onready var hud: CanvasLayer = $HUD

var level: int = 1
var current_level_root: Node = null

func _ready() -> void:
	hud.shop_closed.connect(_on_shop_closed)
	current_level_root = get_node("LevelRoot")
	_load_level(level)

# level management 

func _load_level(level_number: int) -> void:
	if current_level_root:
		current_level_root.queue_free()
	# schimba level
	
	var level_path = "res://scene/levels/level_%s.tscn" % level_number 
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)

func _setup_level(level_root: Node) -> void:
	# conecteaza player
	var player = level_root.get_node("Player")
	$HUD.set_player(player)
	player.died.connect(on_player_died)
	
	var exit = level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)

# semnale 
func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		var enemies_node = current_level_root.get_node_or_null("enemies")
		
		if enemies_node and enemies_node.get_child_count() == 0:
			print("inamici morti")
			body.heal(20)
			hud.open_shop()
		else:
			print("pe aici nu se trece")

func _on_shop_closed() -> void:
	level += 1
	call_deferred("_load_level", level)

func on_player_died() -> void:
	# pauza pentru putin timp dupa ce mor 
	await get_tree().create_timer(1.0).timeout
	await hud.fade(1.0)
	level = 1
	PlayerStats.reset()
	_load_level(level)
	
	await hud.fade(0.0)

func _process(_delta: float) -> void:
	var sword_label = hud.get_node_or_null("objective")
	if sword_label:
		sword_label.text = "Lovituri: " + str(PlayerStats.sword_uses) + " | Coins: " + str(PlayerStats.coins) + " | Dmg: " + str(PlayerStats.sword_damage)
