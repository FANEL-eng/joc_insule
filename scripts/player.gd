extends CharacterBody2D

signal health_changed(new_health: int)
signal died

const SPEED = 800.0
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var swingsword: AudioStreamPlayer2D = $swingsword
@onready var hitbox: Area2D = $hitbox
@onready var take_damage_sound: AudioStreamPlayer2D = $take_damage
@onready var damage_cooldown: Timer = $DamageCooldown

var alive : bool = true
var last_direction: Vector2 = Vector2.RIGHT
var is_atacking : bool = false
var hitbox_offset: Vector2
var max_health:int 
@export var health: int 
var strenght: int = 50


func _ready()-> void:
	hitbox_offset = hitbox.position
	
	health = PlayerStats.health
	max_health = PlayerStats.max_health
	

func _physics_process(_delta: float) -> void:
	# opreste hitbox pana un atac este pornit
	hitbox.monitoring = false

	if alive:
		if Input.is_action_just_pressed("atack") and not is_atacking:
			atack()

		# Skip movement if attacking
		if is_atacking:
			velocity = Vector2.ZERO
			return

		proces_mowement()
		process_animation()
		move_and_slide()

func proces_mowement()->void:
	var direction := Input.get_vector("left","right","up","down")
	
	if direction != Vector2.ZERO:
		velocity = direction * SPEED
		last_direction = direction
		update_hitbox_offset()
	else:
		velocity= Vector2.ZERO
	

func process_animation() -> void:
	if is_atacking:
		return 

	if velocity != Vector2.ZERO:
		play_animation("run", last_direction)
	else:
		play_animation("idle" ,last_direction)



func play_animation(prefix:String, dir:Vector2) -> void:
	if dir.x != 0:
		animated_sprite_2d.flip_h = dir.x < 0
		animated_sprite_2d.play(prefix+"_right")
	elif dir.y<0:
		animated_sprite_2d.play(prefix+"_up")
	elif dir.y>0:
		animated_sprite_2d.play(prefix+"_down")

func atack() -> void:
	if PlayerStats.sword_uses <= 0:
		return
		
	PlayerStats.sword_uses -= 1
	is_atacking = true
	hitbox.monitoring = true
	swingsword.play()
	play_animation("atack", last_direction)

	


func _on_animated_sprite_2d_animation_finished() -> void:
	if is_atacking:
		is_atacking = false
	if PlayerStats.sword_uses <= 0 and alive:
		die()

func update_hitbox_offset() -> void:
	var x := hitbox_offset.x
	var y := hitbox_offset.y
	
	match last_direction:
		Vector2.LEFT:
			hitbox.position = Vector2(-x,y)
		Vector2.RIGHT:
			hitbox.position = Vector2(x,y)
		Vector2.UP:
			hitbox.position = Vector2(y,-x)
		Vector2.DOWN:
			hitbox.position = Vector2(-y,x)


func _on_hitbox_body_entered(body: Node2D) -> void:
	if is_atacking and body.name.begins_with("slime"):
		body.take_damage(PlayerStats.sword_damage, position)
	

func heal(amount: int) -> void:
	health += amount
	if health >= max_health:
		health = max_health  
	PlayerStats.health = health
	emit_signal("health_changed", health)

func take_damage(amounth: int) -> void:
	if alive:
		if damage_cooldown.time_left > 0:
			return
		take_damage_sound.play()
		health -= amounth
		PlayerStats.health = health
		emit_signal("health_changed", health)
		if health <= 0:
			die()
		
		# player invincibil 0.5 secunde
		damage_cooldown.start()

func die() -> void:
	animated_sprite_2d.play("death")
	alive = false
	await animated_sprite_2d.animation_finished
	died.emit()
