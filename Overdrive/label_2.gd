extends Label

@export var beat_clock: BeatClock
@export var player: Node2D

func _process(_delta: float) -> void:
	var counts := ["1", "2", "3"]
	var e := beat_clock.beat_in_bar()
	counts[e - 1] = "[%s]" % counts[e - 1]
	var next_key: int = (player.next_index + 1) % 10
	var hint := "POSTER!" if next_key == 0 else str(next_key)
	text = "%s        next: %s" % ["  ".join(counts), hint]
	
