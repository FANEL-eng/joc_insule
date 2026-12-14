extends CanvasLayer

signal shop_closed
const HEART_SIZE: int = 20
var player 
const HEARTS_FULL = preload("res://asets/images/UI/ful_heart.png")
const HEARTS_HALF = preload("res://asets/images/UI/half_heart.png")
const HEARTS_EMPTY = preload("res://asets/images/UI/Empty_heart.png")

@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var hearts_container: BoxContainer = $hearts
@onready var shop_panel: Panel = $Shop_panel

func set_player(p) -> void:
	player = p
	if player:
		player.health_changed.connect(_update_health)
		_update_health(player.health)

func _update_health(new_health: int) -> void:
	var hearts = hearts_container.get_children()
	var max_hearts = len(hearts)
	var ful = int(new_health / HEART_SIZE)
	var half = 1 if (new_health % HEART_SIZE) > 0 else 0
	var empty = max_hearts - (ful + half)
	
	# updateful hearts 
	for i in ful:
		hearts[i].texture = HEARTS_FULL
	if half:
		hearts[ful].texture = HEARTS_HALF
	
	for i in empty:
		hearts[len(hearts) - 1 - i].texture = HEARTS_EMPTY

func fade(to_alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade_overlay, "modulate:a", to_alpha, 2.0)
	await tween.finished


func open_shop() -> void:
	shop_panel.visible = true
	get_tree().paused = true

func _on_buttondamage_pressed() -> void:
	if PlayerStats.coins >= 20:
		PlayerStats.coins -= 20
		PlayerStats.sword_damage += 25

func _on_buttonhits_pressed() -> void:
	if PlayerStats.coins >= 20:
		PlayerStats.coins -= 20
		PlayerStats.sword_uses += 5

func _on_buttonnext_pressed() -> void:
	shop_panel.visible = false
	get_tree().paused = false
	shop_closed.emit()
