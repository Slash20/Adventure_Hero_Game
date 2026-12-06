extends CharacterBody2D

enum { 
	MOVE,
	ATTACK
}

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

var gold = 0
var health = 100
var state = MOVE
var attack_cooldown = false

@onready var anim = $AnimatedSprite2D

func _physics_process(delta: float) -> void:
	match state:
		MOVE:
			move_state()
		ATTACK:
			attack_state()
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if health <= 0:
		health = 0
		anim.play("Death")
		await anim.animation_finished
		queue_free()
		get_tree().change_scene_to_file("res://menu.tscn")
		
	if Input.is_action_just_pressed("Attack") and attack_cooldown == false: 
		state = ATTACK

	move_and_slide()


func move_state():
	var direction := Input.get_axis("Left", "Right")
	if direction:
		velocity.x = direction * SPEED
		if velocity.y == 0:
			anim.play("Run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if velocity.y == 0:
			anim.play("Idle")
	if direction == -1:
		$AnimatedSprite2D.flip_h = true
		
	elif direction == 1:
		$AnimatedSprite2D.flip_h = false


func attack_state():
	velocity.x = 0
	anim.play("Attack")
	await anim.animation_finished
	attack_freeze()
	state = MOVE
	
func attack_freeze():
	attack_cooldown = true
	await get_tree().create_timer(0.3).timeout
	attack_cooldown = false
	
