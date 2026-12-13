class_name BeatClock
extends Node

signal beat(beat_in_bar: int)

@export var min_bpm := 60.0
@export var max_bpm := 150.0
@export var beats_per_bar := 3
@export var tick: AudioStreamPlayer
@export var music: AudioStreamPlayer
@export var music_bpm := 0.0
@export var music_first_beat := 0.0

var bpm := 90.0
var beat_position := 0.0
var beat_count := 0
var loops := 0
var last_pos := 0.0

func _ready() -> void:
	if music and music.stream and "loop" in music.stream:
		music.stream.set("loop", true)

func _process(delta: float) -> void:
	bpm = lerpf(min_bpm, max_bpm, Volume.ratio())
	if music and music.stream and music_bpm > 0.0:
		music.pitch_scale = bpm / music_bpm
		if not music.playing:
			music.play()
			loops = 0
			last_pos = 0.0
		var pos := music.get_playback_position() + AudioServer.get_time_since_last_mix() * music.pitch_scale
		if pos < last_pos - 1.0:
			loops += 1
		var advancing := not is_equal_approx(pos, last_pos)
		last_pos = pos
		if advancing:
			var song_time := loops * music.stream.get_length() + pos - music_first_beat
			beat_position = maxf(beat_position, song_time * music_bpm / 60.0)
		else:
			beat_position += minf(delta, 0.1) * bpm / 60.0
	else:
		beat_position += minf(delta, 0.1) * bpm / 60.0
	while beat_count < floori(beat_position):
		beat_count += 1
		if tick:
			tick.pitch_scale = 1.4 if beat_in_bar() == 1 else 1.0
			tick.play()
		beat.emit(beat_in_bar())

func beat_in_bar() -> int:
	return posmod(beat_count - 1, beats_per_bar) + 1

func beat_length() -> float:
	return 60.0 / bpm

func offset_from_beat() -> float:
	return (beat_position - roundf(beat_position)) *beat_length()

func nearest_beat() -> int:
	return roundi(beat_position)
	
func time_since_beat() -> float:
	return (beat_position - beat_count) * beat_length()
