extends Node2D

const PATTERNS := {
	"level_1": [[KEY_Q], [KEY_T], [KEY_Y], [KEY_U], [KEY_O], [KEY_P], [KEY_G]],
	"level_2": [[KEY_H, KEY_QUOTELEFT], [KEY_Z, KEY_BACKSLASH], [KEY_X, KEY_BRACKETRIGHT], [KEY_C, KEY_COMMA], [KEY_B, KEY_DELETE], [KEY_N, KEY_CAPSLOCK], [KEY_M, KEY_ENTER]]}

@export var beat_clock: BeatClock
@export var prompt_scene: PackedScene
@export_enum("level_1", "level_2") var pattern := "level_1"
@export var fans_per_hit := 1
@export var beats_between := 2
@export var lead_beats := 2
@export var total_waves := 21
@export var hit_window := 0.18
@export var spawn_x := 1080.0
@export var lanes: Array[float] = [270.0, 450.0]
@export var lane_x_offsets: Array[float] = [0.0, 0.0]
@export var prompt_scale := 1.0

var waves_spawned := 0
var active: Array[Prompt] = []
var done := false

func _ready() -> void:
	beat_clock.beat.connect(_on_beat)

func _on_beat(_beat_in_bar: int) -> void:
	if waves_spawned >= total_waves:
		return
	if beat_clock.beat_count % beats_between != 0:
		return
	var waves: Array = PATTERNS[pattern]
	var wave: Array = waves[waves_spawned % waves.size()]
	waves_spawned += 1
	for e in wave.size():
		var lane_y: float = lanes[e] if wave.size() > 1 else (lanes[0] + lanes[-1]) / 2.0
		var prompt := prompt_scene.instantiate() as Prompt
		add_child(prompt)
		var lane_x: float = lane_x_offsets[e] if wave.size() > 1 and e < lane_x_offsets.size() else 0.0
		prompt.scale = Vector2.ONE * prompt_scale
		prompt.position = Vector2(spawn_x + lane_x, lane_y)
		prompt.setup(wave[e], beat_clock.beat_count + lead_beats)
		active.append(prompt)

func _process(_delta: float) -> void:
	for prompt in active.duplicate():
		var beats_left: float = prompt.target_beat - beat_clock.beat_position
		prompt.set_ring(beats_left / lead_beats)
		if beats_left * beat_clock.beat_length() < -hit_window:
			_resolve(prompt, false)
	if not done and waves_spawned >= total_waves and active.is_empty():
		done = true
		get_tree().current_scene.finish()

func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	for prompt in active:
		if prompt.keycode == key.keycode:
			var off := absf((beat_clock.beat_position - prompt.target_beat) * beat_clock.beat_length())
			_resolve(prompt, off <= hit_window)
			get_viewport().set_input_as_handled()
			return

func _resolve(prompt: Prompt, hit: bool) -> void:
	active.erase(prompt)
	if hit:
		GameState.add_fans(fans_per_hit)
	prompt.pop(hit)
	
