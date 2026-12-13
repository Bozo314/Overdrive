extends Node2D

@export var mirror_y := 360.0
@export var flip_time := 0.2
@export var flip_once := true
@export var only_when_on_screen := true
@export var used_tint := Color(0.7, 0.7, 0.7)
@export var crush_x := 44.0
@export var crush_y := 54.0

var has_flipped := false
var notifier: VisibleOnScreenNotifier2D
var player: Node2D

func _ready() -> void:
	notifier = _find_or_make_notifier()
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")
	if player and player.has_signal("gravity_flipped"):
		player.connect("gravity_flipped", _on_player_flipped)

func _on_player_flipped(_direction: float) -> void:
	if flip_once and has_flipped:
		return
	if only_when_on_screen and not notifier.is_on_screen():
		return
	has_flipped = true

	var target_y := mirror_y * 2.0 - position.y
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "position:y", target_y, flip_time)
	tween.tween_callback(_check_crush)
	if flip_once:
		tween.tween_callback(_lock_look)


func _lock_look() -> void:
	if has_node("ReservedLook") and has_node("LockedLook"):
		$ReservedLook.hide()
		$LockedLook.show()
	else:
		modulate = used_tint

func _check_crush() -> void:
	if player == null or not player.has_method("crash"):
		return
	var dx := absf(player.global_position.x - global_position.x)
	var dy := absf(player.global_position.y - global_position.y)
	if dx < crush_x and dy < crush_y:
		player.crash()

func _find_or_make_notifier() -> VisibleOnScreenNotifier2D:
	for child in get_children():
		if child is VisibleOnScreenNotifier2D:
			return child
	var e := VisibleOnScreenNotifier2D.new()
	add_child(e)
	return e
