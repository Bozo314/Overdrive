extends AudioStreamPlayer

const TRACKS := {
	"menu": "res://music/can_be_so_beautiful.ogg",
	"hiphop": "res://music/try_me.ogg",
	"edm": "res://music/technological_messup.ogg",
	"rock": "res://music/unchained_destiny.ogg"}

var current := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	volume_db = -4.0

func play_track(e: String) -> void:
	if e == current and playing:
		return
	current = e
	if not TRACKS.has(e):
		stop()
		return
	var track: AudioStream = load(TRACKS[e])
	if "loop" in track:
		track.set("loop", true)
	stream = track
	play()
	
