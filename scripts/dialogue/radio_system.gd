class_name RadioSystem
extends Node
## Plays subtitled dialogue in order: manager radio messages and telephone calls.
## Lines can be plain strings (spoken by the default speaker) or {speaker, text} dictionaries.
## Silence between conversations is the default; nothing plays unless speak() is called.

signal line_started(speaker: String, text: String)
signal line_ended

const CHANNEL_RADIO := &"radio"
const CHANNEL_PHONE := &"phone"
const SECONDS_PER_CHARACTER := 0.045
const MINIMUM_LINE_SECONDS := 1.8
const PAUSE_BETWEEN_LINES := 0.35

## Multiplies dialogue speed. Tests raise it; the game keeps 1.0.
var speed_scale: float = 1.0

var _queue: Array = []
var _running: bool = false
var _chirp: AudioStreamPlayer


func _ready() -> void:
	_chirp = AudioStreamPlayer.new()
	_chirp.name = "Chirp"
	_chirp.stream = ProceduralAudio.get_stream(&"radio_chirp")
	_chirp.volume_db = -10.0
	add_child(_chirp)


func is_busy() -> bool:
	return _running or not _queue.is_empty()


func speak(lines: Array, default_speaker: String = "MANAGER", channel: StringName = CHANNEL_RADIO,
		on_done: Callable = Callable()) -> void:
	if lines.is_empty():
		if on_done.is_valid():
			on_done.call()
		return
	_queue.append({"lines": lines, "speaker": default_speaker, "channel": channel, "done": on_done})
	if not _running:
		_run()


func _run() -> void:
	_running = true
	while not _queue.is_empty():
		var job: Dictionary = _queue.pop_front()
		var is_radio: bool = job["channel"] == CHANNEL_RADIO
		if is_radio:
			_chirp.play()
		for entry in job["lines"]:
			var speaker: String = job["speaker"]
			var text: String
			if entry is Dictionary:
				speaker = String(entry.get("speaker", speaker))
				text = String(entry["text"])
			else:
				text = String(entry)
			line_started.emit(speaker, text)
			await get_tree().create_timer(_duration(text)).timeout
			line_ended.emit()
			await get_tree().create_timer(PAUSE_BETWEEN_LINES / speed_scale).timeout
		if is_radio:
			_chirp.play()
		var done: Callable = job["done"]
		if done.is_valid():
			done.call()
	_running = false


func _duration(text: String) -> float:
	return maxf(MINIMUM_LINE_SECONDS, float(text.length()) * SECONDS_PER_CHARACTER) / speed_scale
