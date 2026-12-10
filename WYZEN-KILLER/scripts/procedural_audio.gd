extends Node
class_name WyzenProceduralAudio

var player: AudioStreamPlayer
var playback: AudioStreamGeneratorPlayback
var phase := 0.0
var beat_phase := 0.0
var melody_step := 0
var effect_frequency := 0.0
var effect_frames := 0
var sample_rate := 22050.0
var enabled := true

const NOTES := [220.0, 261.63, 329.63, 293.66, 392.0, 329.63, 261.63, 196.0]

func _ready() -> void:
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = int(sample_rate)
	generator.buffer_length = 0.35
	player = AudioStreamPlayer.new()
	player.stream = generator
	player.volume_db = -12.0
	add_child(player)
	player.play()
	playback = player.get_stream_playback() as AudioStreamGeneratorPlayback

func play_effect(kind: String) -> void:
	match kind:
		"shot": effect_frequency = 620.0
		"hit": effect_frequency = 180.0
		"explosion": effect_frequency = 75.0
		"pickup": effect_frequency = 880.0
		"boss": effect_frequency = 110.0
		_: effect_frequency = 440.0
	effect_frames = int(sample_rate * (0.10 if kind == "shot" else 0.22))

func set_enabled(value: bool) -> void:
	enabled = value
	if player:
		player.volume_db = -12.0 if enabled else -80.0

func _process(delta: float) -> void:
	if playback == null or not enabled:
		return
	var available := playback.get_frames_available()
	for i in range(available):
		beat_phase += 1.0 / sample_rate
		if beat_phase >= 0.24:
			beat_phase = 0.0
			melody_step = (melody_step + 1) % NOTES.size()
		var note: float = float(NOTES[melody_step])
		var melody := sin(phase * TAU) * 0.025
		var bass := sin(phase * TAU * 0.5) * 0.012
		phase = fposmod(phase + note / sample_rate, 1.0)
		var sample := melody + bass
		if effect_frames > 0:
			var progress := float(effect_frames) / (sample_rate * 0.22)
			sample += sin(float(i) * TAU * effect_frequency / sample_rate) * 0.11 * progress
			effect_frames -= 1
		playback.push_frame(Vector2(sample, sample))
