extends Area2D

const HEALTH_EFECT: int = 20
@onready var colect_sound: AudioStreamPlayer2D = $"colect sound"
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.heal(HEALTH_EFECT)
		
		visible = false
		collision_shape_2d.set_deferred("disabled", true)
		colect_sound.play()
		
		await colect_sound.finished
		queue_free()
