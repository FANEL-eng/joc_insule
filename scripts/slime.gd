extends CharacterBody2D

const DROP_CHANGE: float = 0.3

const SPEED: int = 100

const KNOCKBACKFORCE: int = 100

@export var strenght : int = 30
@export var health: int = 100
@export var coin_reward: int = 10
var target = null
var target_in_range: bool = false

var health_pickup_scene = preload("res://scene/health_pickup.tscn")

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var takedamage_sound: AudioStreamPlayer2D = $takedamage
@onready var health_bar: Node2D = $health_bar
@onready var attack_timer: Timer = $AttackTimer




var is_alive: bool = true

func _physics_process(delta: float) -> void:
	if target and is_alive:
		_atack(delta)
	



func _atack(delta: float) -> void:
	
	var direction = (target.position - position).normalized()
	position += direction * SPEED * delta 
	animated_sprite_2d.play("atack")
	# knockback

func take_damage(damage: int, atacked_position: Vector2) -> void:
	health -= damage
	health_bar.update_health(health)
	if health<=0:
		_die()
	else:
		takedamage_sound.play()
		# knockback
		var knockback_direction = (position - atacked_position).normalized()
		var target_position = position + knockback_direction * KNOCKBACKFORCE
		
		var tween = create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(self, "position", target_position, 0.5)

func _die()-> void:
	is_alive = false
	PlayerStats.coins += coin_reward
	animated_sprite_2d.play("die")
	
	takedamage_sound.pitch_scale = 0.5
	takedamage_sound.play()
	# disable colision 
	$CollisionShape2D.set_deferred("disabled", true)
	$hitbox/CollisionShape2D.set_deferred("disabled", true)
	$Area2D/CollisionShape2D.set_deferred("disabled", true)
	
	# drop health pickup
	if randf() <= DROP_CHANGE:
		drop_item()
	
	await animated_sprite_2d.animation_finished
	queue_free()
	

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		target = body
		
	


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Player" and is_alive:
		target = null
		animated_sprite_2d.play("idle")


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		target_in_range = true
		body.take_damage(strenght)
		attack_timer.start()

func _on_hitbox_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		target_in_range = false
		attack_timer.stop()


func _on_attack_timer_timeout() -> void:
	if target and target_in_range:
		target.take_damage(strenght)


func drop_item() -> void:
	var drop = health_pickup_scene.instantiate()
	drop.position = position
	var level_root = get_parent().get_parent()
	var items_node = level_root.get_node("items")
	items_node.call_deferred("add_child", drop)
