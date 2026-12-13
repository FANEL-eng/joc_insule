extends CharacterBody2D


const SPEED: int = 100

const KNOCKBACKFORCE: int = 100

var health: int = 100
var target = null
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var takedamage_sound: AudioStreamPlayer2D = $takedamage
@onready var health_bar: Node2D = $health_bar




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
	animated_sprite_2d.play("die")
	
	takedamage_sound.pitch_scale = 0.5
	takedamage_sound.play()
	# disable colision 
	$CollisionShape2D.set_deferred("disabled", true)
	
	$Area2D/CollisionShape2D.set_deferred("disabled", true)
	

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		target = body
		
	


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Player" and is_alive:
		target = null
		animated_sprite_2d.play("idle")
