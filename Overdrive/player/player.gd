extends CharacterBody2D

signal crashed
signal gravity_flipped(direction: float)

@export var min_speed := 120.0
@export var max_speed := 520.0
@export var acceleration := 2400.0
@export var friction := 2800.0
@export var jump_height := 96.0
@export var time_to_apex := 0.38
@export var time_to_fall := 0.30
@export_range(0.0, 1.0) var jump_cut := 0.45
@export var coyote_time := 0.1
@export var jump_buffer := 0.12
@export var max_fall_speed := 900.0
@export var crash_speed := 400.0
@export var can_flip_gravity := false
@export var flip_only_on_ground := true
@export var auto_run := false
@export var can_jump := true

var jump_velocity: float
var gravity_up: float
var gravity_down: float
var coyote_timer := 0.0
var buffer_timer := 0.0
var is_crashed := false
var gravity_dir := 1.0
var facing := "right"

@onready var sprite: Node2D = $Sprite

func _ready() -> void:
	add_to_group("player")
	jump_velocity = -2.0 * jump_height / time_to_apex
	gravity_up = 2.0 * jump_height / (time_to_apex * time_to_apex)
	gravity_down = 2.0 * jump_height / (time_to_fall * time_to_fall)

func _physics_process(delta: float) -> void:
	if is_crashed:
		return
	if Volume.is_frozen():
		velocity = Vector2.ZERO
		_update_visuals(0.0)
		return
	if can_flip_gravity and Input.is_action_just_pressed("flip_gravity"):
		if is_on_floor() or not flip_only_on_ground:
			flip_gravity()
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta

	if Input.is_action_just_pressed("jump"):
		buffer_timer = jump_buffer
	else:
		buffer_timer -= delta
	var rising := velocity.y * gravity_dir < 0.0
	var gravity: float = gravity_up if rising else gravity_down
	velocity.y += gravity * gravity_dir * delta
	velocity.y = clampf(velocity.y, -max_fall_speed, max_fall_speed)
	if can_jump and buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = jump_velocity * gravity_dir
		buffer_timer = 0.0
		coyote_timer = 0.0
	if Input.is_action_just_released("jump") and velocity.y * gravity_dir < 0.0:
		velocity.y *= jump_cut
	var top_speed := lerpf(min_speed, max_speed, Volume.ratio())
	var direction := 1.0 if auto_run else Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		velocity.x = move_toward(velocity.x, direction * top_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	var speed_before := absf(velocity.x)
	move_and_slide()
	_update_visuals(direction)
	if is_on_wall() and speed_before >= crash_speed:
		crash()

func flip_gravity() -> void:
	gravity_dir *= -1.0
	up_direction = Vector2(0.0, -gravity_dir)
	coyote_timer = 0.0
	sprite.set("flip_v", gravity_dir < 0.0)
	gravity_flipped.emit(gravity_dir)


func crash() -> void:
	if is_crashed:
		return
	is_crashed = true
	velocity = Vector2.ZERO
	sprite.modulate = Color(1, 0.4, 0.4)
	crashed.emit()
	await get_tree().create_timer(0.6).timeout
	get_tree().reload_current_scene()


func _update_visuals(direction: float) -> void:
	if direction > 0.0:
		facing = "right"
	elif direction < 0.0:
		facing = "left"
	var anim_sprite := sprite as AnimatedSprite2D
	if anim_sprite == null:
		return
	var walking := is_on_floor() and absf(velocity.x) > 10.0
	var anim := "idle_"
	if not is_on_floor():
		anim = "jump_"
	elif walking:
		anim = "walk_"
	anim += facing
	if not anim_sprite.sprite_frames.has_animation(anim):
		return
	if anim_sprite.animation != anim:
		anim_sprite.play(anim)
	anim_sprite.speed_scale = lerpf(0.8, 2.0, Volume.ratio()) if walking else 1.0
	
