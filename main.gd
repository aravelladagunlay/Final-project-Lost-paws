extends Node2D

const VIEW := Vector2(1280, 720)
const TITLES := ["FORGOTTEN FOREST", "DARK ALLEY", "ABANDONED PLACE", "THE WAY HOME"]
const LEVEL_LABELS := ["LEVEL 1", "LEVEL 2", "LEVEL 3", "FINAL LEVEL"]
const SUBTITLES := [
	"Learn to move, jump, collect items, and meet the rabbit.",
	"Explore dark caves, avoid hazards, and escape the dog.",
	"Solve puzzles, find clues, and unlock the ancient gates.",
	"Face the final challenge and find the path back to the owner"
]
const STORY_PAGES := [
	"One rainy night, a tiny kitten named Kitty slipped out of her cozy home to chase a firefly.",
	"She wandered deeper and deeper into the Forgotten Forest... and soon, she was lost.",
	"To get home, she must cross the forest, the dark alley, and the abandoned place.",
	"Help Kitty find her way back to her owner!"
]
const LEVEL_COLORS := [Color("#8bdc91"), Color("#b99bff"), Color("#f4c66a"), Color("#82d8ff")]
const BACKGROUNDS := ["res://assets/level 1 place.png", "res://assets/level 2 place.png", "res://assets/level 3 place.png", "res://assets/level finale place.png"]
const KITTY := "res://assets/kitten.png"
const DOG_IDLE := "res://assets/Dimbo-idle.png"
const DOG_WALK := "res://assets/Dimbo-walk.png"
const DOG_RUN := "res://assets/Dimbo-run.png"
const DOG_JUMP := "res://assets/Dimbo-jump.png"
const DOG_ATTACK := "res://assets/Dimbo_attack.png"
const RABBIT_IDLE := "res://assets/Hippy-idle (1).png"
const RABBIT_WALK := "res://assets/Hippy-walk.png"
const PIXEL_FONT_PATH := "res://assets/PressStart2P-Regular.ttf"
const CAT_SOUND_PATH := "res://assets/cute cat sound.wav"
const FISH_SOUND_PATH := "res://assets/Fish heal.wav"
const HURT_SOUND_PATH := "res://assets/hurt cat.wav"
const FISH_SPRITE_PATH := "res://assets/Healing Fish.png"
const PLATFORM_SHEET_PATH := "res://assets/platforms.png"
const DOG_BARK_PATH := "res://assets/Dog_Bark.mp3"
const RABBIT_SOUND_PATH := "res://assets/rabbit_squeak.wav"
const ADVENTURE_MUSIC_PATH := "res://assets/adventure music.wav"

var level := 0
var game_started := false
var game_over := false
var player: CharacterBody2D
var kitty_sprite: Sprite2D
var cat_jump_timer := 0.0
var cat_attack_cooldown := 0.0
var cat_attack_anim_time := 0.0
var cat_attack_box: ColorRect
var dog: Node2D
var dog_sprite: Sprite2D
var dog_sleep_tag: Label
var dog_awake := false
var dog_return_target := -1.0
var dog_attack_time := 0.0
var dog_stun_time := 0.0
var dog_jump_velocity := 0.0
var dog_jump_cooldown := 0.0
var moving_platforms: Array[Dictionary] = []
var dog_platforms: Array[Dictionary] = []
var rabbit: Node2D
var rabbit_sprite: Sprite2D
var rabbit_tag: Label
var fish_sprites: Array[Sprite2D] = []
var rune_nodes: Array = []
var rune_sequence := [2, 3, 1]
var rune_step := 0
var rune_clue_label: Label
var rabbit_dir := 1.0
var adventure_complete := false
var celebration_overlay: Control
var celebration_particles: Array[Dictionary] = []
var pixel_font: Font
var audio_root: Node
var music_player: AudioStreamPlayer
var fish_player: AudioStreamPlayer
var bark_player: AudioStreamPlayer
var cat_player: AudioStreamPlayer
var hurt_player: AudioStreamPlayer
var rabbit_player: AudioStreamPlayer
var celebration_player: AudioStreamPlayer
var dog_dir := -1.0
var rabbit_met := false
var collected := 0
var message_time := 0.0
var checkpoint := Vector2(100, 530)
var floor_y := 650.0
var hud: CanvasLayer
var status_label: Label
var message_label: Label
var title_screen: Control
var exit_zone: Area2D
var gate_glow: ColorRect
var gate_open := false
var world_width := 1280.0
var level_camera: Camera2D
var slime_bubbles: Array[ColorRect] = []
var touch_controls: Control
var story_overlay: Control
var story_label: Label
var story_page := 0
var story_chars := 0.0
const RABBIT_LINES := [
	"Hello, little kitten! You look lost.",
	"I am Bunny. I live in this forest, and I know every path here.",
	"The way home is through the gate at the end of the forest.",
	"But first, collect all 4 fish. You will need your strength!",
	"Beware of the dog in the dark alley. Press F to scratch him!",
	"Good luck, Kitty. I will be right here if you need me."
]
var talking := false
var talk_line := 0
var talk_chars := 0.0
var talk_panel: Control
var talk_label: Label
var tts_voice := ""
var meow_timer := 5.0

func _ready() -> void:
	pixel_font = load(PIXEL_FONT_PATH)
	_setup_audio()
	_setup_input()
	_setup_tts()
	get_window().title = "KITTY RUN"
	_build_title()
	_ensure_music_playing()

func _setup_audio() -> void:
	audio_root = Node.new()
	audio_root.name = "AudioPlayers"
	add_child(audio_root)
	music_player = AudioStreamPlayer.new()
	var music_stream = load(ADVENTURE_MUSIC_PATH)
	if music_stream is AudioStreamWAV:
		music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	music_player.stream = music_stream
	music_player.volume_db = -12.0
	audio_root.add_child(music_player)
	fish_player = AudioStreamPlayer.new()
	fish_player.stream = load(FISH_SOUND_PATH)
	fish_player.volume_db = -5.0
	audio_root.add_child(fish_player)
	cat_player = AudioStreamPlayer.new()
	cat_player.stream = _find_sound("cat", CAT_SOUND_PATH)
	cat_player.volume_db = 0.0
	audio_root.add_child(cat_player)
	hurt_player = AudioStreamPlayer.new()
	hurt_player.stream = load(HURT_SOUND_PATH)
	hurt_player.volume_db = -2.0
	audio_root.add_child(hurt_player)
	bark_player = AudioStreamPlayer.new()
	bark_player.stream = _find_sound("bark", DOG_BARK_PATH)
	bark_player.volume_db = 3.0
	audio_root.add_child(bark_player)
	celebration_player = AudioStreamPlayer.new()
	celebration_player.stream = _make_celebration_stream()
	celebration_player.volume_db = 0.0
	audio_root.add_child(celebration_player)
	rabbit_player = AudioStreamPlayer.new()
	rabbit_player.stream = load(RABBIT_SOUND_PATH)
	rabbit_player.volume_db = -5.0
	audio_root.add_child(rabbit_player)

# Find a sound: use the exact file first, otherwise search res://assets by keyword
func _find_sound(keyword: String, fallback: String) -> AudioStream:
	if ResourceLoader.exists(fallback):
		return load(fallback)
	var dir := DirAccess.open("res://assets")
	if dir != null:
		for file_name in dir.get_files():
			var clean := file_name.trim_suffix(".import")
			var lower := clean.to_lower()
			if keyword in lower and "hurt" not in lower and (lower.ends_with(".mp3") or lower.ends_with(".wav") or lower.ends_with(".ogg")):
				var stream = load("res://assets/" + clean)
				if stream != null:
					print("Loaded sound: ", clean)
					return stream
	print("Sound not found for '", keyword, "'")
	return null

# Celebration fanfare built entirely in code (no sound file needed)
func _add_tone(samples: PackedFloat32Array, rate: int, freq: float, start: float, dur: float, vol: float) -> void:
	var offset := int(start * rate)
	var count := int(dur * rate)
	for i in range(count):
		if offset + i >= samples.size():
			break
		var t := float(i) / float(rate)
		var env := minf(1.0, t / 0.01) * exp(-3.0 * t / dur)
		var v := sin(TAU * freq * t) + 0.35 * sin(TAU * freq * 2.0 * t) + 0.15 * sin(TAU * freq * 3.0 * t)
		samples[offset + i] += v * env * vol

func _make_celebration_stream() -> AudioStreamWAV:
	var rate := 22050
	var total := 3.2
	var count := int(total * rate)
	var samples := PackedFloat32Array()
	samples.resize(count)
	# rising fanfare arpeggio
	var arpeggio := [[523.25, 0.0], [659.25, 0.14], [783.99, 0.28], [1046.5, 0.42], [783.99, 0.7], [1046.5, 0.84]]
	for n in arpeggio:
		_add_tone(samples, rate, n[0], n[1], 0.45, 0.4)
	# final happy chord
	for f in [523.25, 659.25, 783.99, 1046.5, 1318.5]:
		_add_tone(samples, rate, f, 1.1, 1.6, 0.28)
	# sparkles
	var sparkles := [2093.0, 2637.0, 3136.0, 2637.0, 3520.0, 4186.0, 3136.0, 3520.0]
	for k in range(sparkles.size()):
		_add_tone(samples, rate, sparkles[k], 1.2 + float(k) * 0.17, 0.25, 0.12)
	var peak := 0.001
	for v in samples:
		peak = maxf(peak, absf(v))
	var fade_len := int(0.15 * rate)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in range(count):
		var fade := 1.0
		var remaining := count - i
		if remaining < fade_len:
			fade = float(remaining) / float(fade_len)
		var value := int(clampf(samples[i] / peak * 0.9 * fade, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, value)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav

func _ensure_music_playing() -> void:
	if music_player != null and music_player.stream != null and not music_player.playing:
		music_player.play()

# Cat meow with a little random pitch so it never sounds the same twice
func _play_meow() -> void:
	cat_player.pitch_scale = randf_range(0.95, 1.2)
	cat_player.play()

# Higher pitch so the dog does not sound too deep (mp3 plays to the end, no cut-off)
func _play_bark() -> void:
	if adventure_complete or game_over or bark_player.playing:
		return
	bark_player.pitch_scale = randf_range(1.12, 1.28)
	bark_player.play()

# Rabbit voice: built-in text-to-speech if the device has an English voice
func _setup_tts() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		var voices := DisplayServer.tts_get_voices_for_language("en")
		if not voices.is_empty():
			tts_voice = voices[0]

# Narrator voice for the intro story (normal pitch)
func _narrate(text: String) -> void:
	if tts_voice == "":
		return
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(text, tts_voice, 90, 1.0, 0.95)

func _rabbit_speak(text: String) -> void:
	if tts_voice == "":
		rabbit_player.pitch_scale = 1.8
		rabbit_player.play()
		return
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(text, tts_voice, 85, 1.8, 1.05)

func _setup_input() -> void:
	_register_action("move_left", [KEY_A, KEY_LEFT])
	_register_action("move_right", [KEY_D, KEY_RIGHT])
	_register_action("jump", [KEY_SPACE, KEY_W, KEY_UP])
	_register_action("interact", [KEY_E])
	_register_action("run", [KEY_SHIFT])
	_register_action("attack", [KEY_F, KEY_J])

func _register_action(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	else:
		InputMap.action_erase_events(action)
	for keycode in keys:
		var event := InputEventKey.new()
		event.physical_keycode = keycode
		InputMap.action_add_event(action, event)

func _build_title() -> void:
	var bg := Sprite2D.new()
	bg.texture = load(BACKGROUNDS[0])
	bg.centered = false
	bg.scale = VIEW / bg.texture.get_size()
	add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.055, 0.12, 0.60)
	shade.size = VIEW
	add_child(shade)

	title_screen = Control.new()
	title_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(title_screen)

	var title := _label("Lost Paws", 48, Color("#fff2c6"))
	title.position = Vector2(120, 105)
	title.size = Vector2(1040, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_screen.add_child(title)

	var sub := _label("THE WAY HOME", 18, Color("#aee8d2"))
	sub.position = Vector2(200, 185)
	sub.size = Vector2(880, 40)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_screen.add_child(sub)

	var story := _label("A tiny kitten is lost! Help the kitty finds way back.", 12, Color.WHITE)
	story.position = Vector2(220, 240)
	story.size = Vector2(840, 70)
	story.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_screen.add_child(story)

	_add_menu_button("PLAY", Vector2(490, 335), _start_game)
	var continue_button := _add_menu_button("CONTINUE", Vector2(490, 405), _continue_game)
	continue_button.disabled = not _has_saved_game()
	_add_menu_button("SETTINGS", Vector2(490, 475), _open_settings)
	_add_menu_button("QUIT", Vector2(490, 545), _quit_game)

	var controls := _label("PC: A / D MOVE  •  SPACE JUMP  •  SHIFT RUN  •  F ATTACK  •  E TALK  •  ESC MENU  |  PHONE: TOUCH", 9, Color("#d7e5ff"))
	controls.position = Vector2(100, 650)
	controls.size = Vector2(1080, 30)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_screen.add_child(controls)


func _add_menu_button(caption: String, pos: Vector2, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = Vector2(300, 56)
	button.add_theme_font_override("font", pixel_font)
	button.add_theme_font_size_override("font_size", 13)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(callback)
	title_screen.add_child(button)
	return button


func _has_saved_game() -> bool:
	var save_data := ConfigFile.new()
	return save_data.load("user://kitty_run_save.cfg") == OK and save_data.has_section_key("progress", "level")


func _save_progress() -> void:
	var save_data := ConfigFile.new()
	save_data.set_value("progress", "level", level)
	save_data.save("user://kitty_run_save.cfg")


func _continue_game() -> void:
	var save_data := ConfigFile.new()
	if save_data.load("user://kitty_run_save.cfg") != OK:
		return
	var saved_level := int(save_data.get_value("progress", "level", 0))
	_begin_game(saved_level)


func _open_settings() -> void:
	var panel := Panel.new()
	panel.position = Vector2(390, 220)
	panel.size = Vector2(500, 300)
	title_screen.add_child(panel)

	var heading := _label("SETTINGS", 20, Color("#fff2c6"))
	heading.position = Vector2(80, 25)
	heading.size = Vector2(340, 40)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(heading)

	var volume_label := _label("MASTER VOLUME", 11, Color.WHITE)
	volume_label.position = Vector2(55, 95)
	volume_label.size = Vector2(180, 30)
	panel.add_child(volume_label)

	var volume := HSlider.new()
	volume.position = Vector2(220, 92)
	volume.size = Vector2(220, 35)
	volume.min_value = 0
	volume.max_value = 100
	volume.value = db_to_linear(AudioServer.get_bus_volume_db(0)) * 100.0
	volume.value_changed.connect(func(value: float):
		AudioServer.set_bus_volume_db(0, linear_to_db(maxf(value / 100.0, 0.001)))
	)
	panel.add_child(volume)

	var fullscreen := CheckButton.new()
	fullscreen.text = "FULLSCREEN"
	fullscreen.position = Vector2(145, 150)
	fullscreen.button_pressed = get_window().mode == Window.MODE_FULLSCREEN
	fullscreen.toggled.connect(func(enabled: bool):
		get_window().mode = Window.MODE_FULLSCREEN if enabled else Window.MODE_WINDOWED
	)
	panel.add_child(fullscreen)

	var close := Button.new()
	close.text = "BACK"
	close.position = Vector2(170, 225)
	close.size = Vector2(160, 45)
	close.add_theme_font_override("font", pixel_font)
	close.add_theme_font_size_override("font_size", 11)
	close.pressed.connect(func(): panel.queue_free())
	panel.add_child(close)


func _quit_game() -> void:
	get_tree().quit()


# PLAY now shows the story first, then starts level 1
func _start_game() -> void:
	_show_story()


func _show_story() -> void:
	if title_screen != null and is_instance_valid(title_screen):
		title_screen.queue_free()
	story_page = 0
	story_chars = 0.0
	story_overlay = Control.new()
	story_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(story_overlay)

	# Forest background
	var bg := TextureRect.new()
	bg.texture = load(BACKGROUNDS[0])
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.size = VIEW
	bg.modulate = Color(0.8, 0.8, 0.85)
	story_overlay.add_child(bg)

	# Story text in the center
	story_label = _label("", 16, Color("#fff2c6"))
	story_label.position = Vector2(160, 320)
	story_label.size = Vector2(960, 150)
	story_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story_overlay.add_child(story_label)

	var skip := _story_button("SKIP", Vector2(420, 600))
	skip.pressed.connect(_finish_story)
	var next := _story_button("NEXT", Vector2(660, 600))
	next.pressed.connect(_story_next)
	_narrate(STORY_PAGES[0])


func _story_button(caption: String, pos: Vector2) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = Vector2(200, 56)
	button.add_theme_font_override("font", pixel_font)
	button.add_theme_font_size_override("font_size", 13)
	button.focus_mode = Control.FOCUS_NONE
	story_overlay.add_child(button)
	return button


func _update_story(delta: float) -> void:
	if story_overlay == null or not is_instance_valid(story_overlay):
		return
	if story_page >= STORY_PAGES.size():
		return
	var full: String = STORY_PAGES[story_page]
	var type_speed := 18.0 if tts_voice != "" else 35.0
	story_chars = minf(story_chars + type_speed * delta, float(full.length()))
	story_label.text = full.substr(0, int(story_chars))


func _story_next() -> void:
	if story_page >= STORY_PAGES.size():
		return
	var full: String = STORY_PAGES[story_page]
	if story_chars < float(full.length()):
		story_chars = float(full.length())
		return
	story_page += 1
	story_chars = 0.0
	if story_page >= STORY_PAGES.size():
		_finish_story()
	else:
		_narrate(STORY_PAGES[story_page])


func _finish_story() -> void:
	if tts_voice != "":
		DisplayServer.tts_stop()
	if story_overlay != null and is_instance_valid(story_overlay):
		story_overlay.queue_free()
	story_overlay = null
	_begin_game(0)


func _return_to_main_menu() -> void:
	music_player.volume_db = -12.0
	if celebration_player != null:
		celebration_player.stop()
	for action in ["move_left", "move_right", "jump", "attack", "run", "interact"]:
		Input.action_release(action)
	game_started = false
	game_over = false
	adventure_complete = false
	player = null
	kitty_sprite = null
	cat_attack_box = null
	dog = null
	dog_sprite = null
	rabbit = null
	rabbit_sprite = null
	celebration_overlay = null
	celebration_particles.clear()
	story_overlay = null
	talking = false
	talk_panel = null
	talk_label = null
	status_label = null
	message_label = null
	level_camera = null
	exit_zone = null
	gate_glow = null
	for child in get_children():
		if child != audio_root:
			child.queue_free()
	hud = null
	touch_controls = null
	_build_title()
	_ensure_music_playing()


func _begin_game(start_level: int) -> void:
	music_player.volume_db = -12.0
	if celebration_player != null:
		celebration_player.stop()
	game_started = true
	game_over = false
	adventure_complete = false
	if celebration_overlay != null and is_instance_valid(celebration_overlay):
		celebration_overlay.queue_free()
	celebration_overlay = null
	celebration_particles.clear()
	if title_screen != null and is_instance_valid(title_screen):
		title_screen.queue_free()
	_ensure_music_playing()
	if hud == null or not is_instance_valid(hud):
		_build_hud()
	_load_level(clampi(start_level, 0, 3))


func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var panel := ColorRect.new()
	panel.color = Color(0.02, 0.04, 0.08, 0.76)
	panel.position = Vector2(22, 18)
	panel.size = Vector2(980, 128)
	hud.add_child(panel)
	status_label = _label("", 11, Color.WHITE)
	status_label.position = Vector2(40, 25)
	status_label.size = Vector2(940, 110)
	hud.add_child(status_label)
	message_label = _label("", 12, Color("#fff0b2"))
	message_label.position = Vector2(175, 585)
	message_label.size = Vector2(930, 48)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(message_label)
	var menu_button := Button.new()
	menu_button.text = "MENU"
	menu_button.position = Vector2(1110, 24)
	menu_button.size = Vector2(130, 44)
	menu_button.focus_mode = Control.FOCUS_NONE
	menu_button.add_theme_font_override("font", pixel_font)
	menu_button.add_theme_font_size_override("font_size", 11)
	menu_button.pressed.connect(_return_to_main_menu)
	hud.add_child(menu_button)
	_build_touch_controls()

func _build_touch_controls() -> void:
	touch_controls = Control.new()
	touch_controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(touch_controls)
	_add_touch_button("◀", Vector2(20, 628), Vector2(58, 58), "move_left", Color("#315b83"))
	_add_touch_button("▶", Vector2(88, 628), Vector2(58, 58), "move_right", Color("#315b83"))
	_add_touch_button("ATK", Vector2(930, 634), Vector2(74, 48), "attack", Color("#e05a6d"))
	_add_touch_button("RUN", Vector2(1012, 634), Vector2(78, 48), "run", Color("#6888c9"))
	_add_touch_button("JUMP", Vector2(1100, 624), Vector2(156, 62), "jump", Color("#d875a6"))
	_add_touch_button("TALK", Vector2(1124, 558), Vector2(132, 48), "interact", Color("#b18b55"))

func _add_touch_button(caption: String, pos: Vector2, button_size: Vector2, action: String, tint: Color) -> void:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = button_size
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_override("font", pixel_font)
	button.add_theme_font_size_override("font_size", 11 if caption.length() > 2 else 18)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(tint.r, tint.g, tint.b, 0.48)
	normal.set_corner_radius_all(12)
	normal.set_border_width_all(1)
	normal.border_color = Color(1, 1, 1, 0.45)
	button.add_theme_stylebox_override("normal", normal)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(tint.r * 0.72, tint.g * 0.72, tint.b * 0.72, 0.78)
	button.add_theme_stylebox_override("pressed", pressed)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	touch_controls.add_child(button)

func _load_level(index: int) -> void:
	level = index
	world_width = 1920.0 if index == 1 else 1280.0
	collected = 0
	rabbit_met = false
	gate_open = false
	game_over = false
	dog_attack_time = 0.0
	dog_stun_time = 0.0
	dog_jump_velocity = 0.0
	dog_jump_cooldown = 0.0
	cat_jump_timer = 0.0
	cat_attack_cooldown = 0.0
	cat_attack_anim_time = 0.0
	cat_attack_box = null
	rabbit = null
	rabbit_sprite = null
	dog = null
	dog_sprite = null
	dog_sleep_tag = null
	dog_awake = false
	dog_return_target = -1.0
	gate_glow = null
	level_camera = null
	fish_sprites.clear()
	slime_bubbles.clear()
	rune_nodes.clear()
	rune_step = 0
	rune_clue_label = null
	_close_talk_panel()
	moving_platforms.clear()
	dog_platforms.clear()
	for child in get_children():
		if child != hud and child != audio_root:
			child.queue_free()
	var bg_texture: Texture2D = load(BACKGROUNDS[level])
	var bg_width := bg_texture.get_width()
	for segment in range(int(ceil(world_width / float(bg_width)))):
		var bg := Sprite2D.new()
		bg.texture = bg_texture
		bg.centered = false
		bg.scale = VIEW / bg_texture.get_size()
		bg.position.x = segment * VIEW.x
		add_child(bg)
	var tint := ColorRect.new()
	tint.size = Vector2(world_width, VIEW.y)
	tint.color = [Color(0.05, 0.09, 0.03, 0.08), Color(0.03, 0.02, 0.1, 0.16), Color(0.12, 0.08, 0.02, 0.10), Color(0.08, 0.08, 0.02, 0.05)][level]
	add_child(tint)
	floor_y = [655.0, 628.0, 644.0, 644.0][level]
	_add_platform(Vector2(world_width / 2.0, floor_y + 55.0), Vector2(world_width, 110))
	_place_jump_platform()
	_place_world_tiles()
	checkpoint = Vector2(300.0, floor_y - 132.0) if level == 1 else Vector2(100.0, floor_y - 22.0)
	_make_player()
	_place_collectibles()
	if level == 0:
		_make_rabbit()
	if level == 1:
		_make_cave_hazards()
	if level == 2:
		_make_switch()
	if level == 1 or level == 2 or level == 3:
		_make_dog()
	_make_exit()
	if level == 1:
		_show_message("The kitten is on the first platform! Press SPACE to jump, F to attack.", 3.0)
		level_camera = Camera2D.new()
		level_camera.position = Vector2(640.0, 360.0)
		level_camera.limit_left = 0
		level_camera.limit_right = int(world_width)
		level_camera.limit_top = 0
		level_camera.limit_bottom = 720
		add_child(level_camera)
		level_camera.make_current()
	_update_hud()
	_save_progress()
	meow_timer = randf_range(6.0, 11.0)
	_play_meow()

func _add_platform(pos: Vector2, size: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = pos
	add_child(body)
	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	body.add_child(collision)
	return body

func _place_jump_platform() -> void:
	if level != 1:
		return
	var cave_x := [300.0, 650.0, 1000.0, 1350.0, 1700.0]
	var cave_y := [floor_y - 80.0, floor_y - 140.0, floor_y - 80.0, floor_y - 140.0, floor_y - 80.0]
	var cave_rows := [498.0, 722.0, 946.0, 498.0, 722.0]
	for i in range(cave_x.size()):
		var move_amp_x := 65.0 if i % 2 == 1 else 0.0
		var move_speed := 1.6 + float(i) * 0.2
		_add_terrain_platform(Vector2(cave_x[i], cave_y[i]), cave_rows[i], move_amp_x, move_speed, float(i) * 1.1)

func _add_terrain_platform(platform_center: Vector2, strip_y: float, move_amp_x: float = 0.0, move_speed: float = 1.8, phase: float = 0.0) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load(PLATFORM_SHEET_PATH)
	sprite.region_enabled = true
	sprite.region_rect = Rect2(240.0, strip_y, 675.0, 150.0)
	sprite.position = platform_center
	sprite.scale = Vector2(0.40, 0.40)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	var col_pos := Vector2(platform_center.x, platform_center.y - 20.0)
	var col_size := Vector2(240.0, 20.0)
	var body := _add_platform(col_pos, col_size)
	var plat_dict := {
		"sprite": sprite,
		"body": body,
		"base_sprite_pos": sprite.position,
		"base_body_pos": body.position,
		"amp_x": move_amp_x,
		"amp_y": 0.0,
		"speed": move_speed,
		"phase": phase,
		"half_w": col_size.x * 0.5,
		"left": col_pos.x - col_size.x * 0.5,
		"right": col_pos.x + col_size.x * 0.5,
		"top": col_pos.y - col_size.y * 0.5
	}
	moving_platforms.append(plat_dict)
	dog_platforms.append(plat_dict)

func _place_world_tiles() -> void:
	if level == 0:
		pass  # tree tile removed
	elif level == 1:
		_add_world_tile(Rect2(160, 610, 240, 120), Vector2(860, floor_y - 30.0), Vector2(0.60, 0.60))
	elif level == 2:
		var tile_pos := Vector2(950, floor_y - 62.0)
		var tile_scale := Vector2(0.65, 0.65)
		var tile := _add_world_tile(Rect2(1065, 800, 125, 200), tile_pos, tile_scale)
		var half_w := 125.0 * tile_scale.x * 0.5
		var top_y := tile_pos.y - (200.0 * tile_scale.y * 0.5)
		var body := _add_platform(Vector2(tile_pos.x, top_y + 8.0), Vector2(half_w * 2.0, 16.0))
		var plat_dict := {
			"sprite": tile,
			"body": body,
			"base_sprite_pos": tile.position,
			"base_body_pos": body.position,
			"amp_x": 0.0,
			"amp_y": 28.0,
			"speed": 1.6,
			"phase": 0.0,
			"left": tile_pos.x - half_w,
			"right": tile_pos.x + half_w,
			"top": top_y
		}
		moving_platforms.append(plat_dict)
		dog_platforms.append(plat_dict)
	else:
		var tile_pos := Vector2(980, floor_y - 106.0)
		var tile_scale := Vector2(0.52, 0.52)
		_add_world_tile(Rect2(1315, 585, 120, 410), tile_pos, tile_scale)
		var half_w := 120.0 * tile_scale.x * 0.5
		var top_y := tile_pos.y - (410.0 * tile_scale.y * 0.5)
		_add_platform(Vector2(tile_pos.x, top_y + 8.0), Vector2(half_w * 2.0, 16.0))
		dog_platforms.append({
			"left": tile_pos.x - half_w,
			"right": tile_pos.x + half_w,
			"top": top_y
		})

func _add_world_tile(region: Rect2, tile_position: Vector2, tile_scale: Vector2) -> Sprite2D:
	var tile := Sprite2D.new()
	tile.texture = load("res://assets/world tile set.png")
	tile.region_enabled = true
	tile.region_rect = region
	tile.position = tile_position
	tile.scale = tile_scale
	tile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(tile)
	return tile

func _update_moving_platforms() -> void:
	var t := Time.get_ticks_msec() * 0.001
	for plat in moving_platforms:
		var sprite := plat["sprite"] as Sprite2D
		var body := plat["body"] as StaticBody2D
		if sprite == null or not is_instance_valid(sprite) or body == null or not is_instance_valid(body):
			continue
		var prev_body_pos: Vector2 = body.position
		var offset := Vector2(
			sin(t * float(plat["speed"]) + float(plat["phase"])) * float(plat["amp_x"]),
			sin(t * float(plat["speed"]) + float(plat["phase"])) * float(plat["amp_y"])
		)
		var base_sprite: Vector2 = plat["base_sprite_pos"]
		var base_body: Vector2 = plat["base_body_pos"]
		sprite.position = base_sprite + offset
		body.position = base_body + offset
		var delta_move := body.position - prev_body_pos
		if plat.has("left") and plat.has("right"):
			plat["left"] = float(plat["left"]) + delta_move.x
			plat["right"] = float(plat["right"]) + delta_move.x
		if plat.has("top"):
			plat["top"] = float(plat["top"]) + delta_move.y
		if player != null and is_instance_valid(player):
			var half_w := float(plat["half_w"]) if plat.has("half_w") else (float(plat["right"]) - float(plat["left"])) * 0.5
			var center_x := body.position.x
			var top_y: float = float(plat["top"]) if plat.has("top") else body.position.y - 10.0
			var on_top := absf(player.position.x - center_x) <= half_w + 22.0 and absf((player.position.y + 22.0) - top_y) <= 12.0
			if on_top:
				player.position += delta_move
		if dog != null and is_instance_valid(dog) and plat.has("left") and plat.has("right") and plat.has("top"):
			var on_dog_plat := dog.position.x >= float(plat["left"]) - 16.0 and dog.position.x <= float(plat["right"]) + 16.0 and absf(dog.position.y - (float(plat["top"]) + 16.0)) <= 10.0 and dog_jump_velocity >= 0.0
			if on_dog_plat:
				dog.position += delta_move

func _get_dog_support_y(x_pos: float, current_y: float) -> float:
	var best_y := floor_y + 12.0
	for plat in dog_platforms:
		var plat_land_y: float = float(plat["top"]) + 16.0
		var within_x := x_pos >= float(plat["left"]) - 12.0 and x_pos <= float(plat["right"]) + 12.0
		if within_x and current_y <= plat_land_y + 20.0 and plat_land_y < best_y:
			best_y = plat_land_y
	return best_y

func _make_player() -> void:
	player = CharacterBody2D.new()
	player.position = checkpoint
	add_child(player)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(44, 44)
	col.shape = shape
	player.add_child(col)
	kitty_sprite = Sprite2D.new()
	kitty_sprite.texture = load(KITTY)
	kitty_sprite.region_enabled = true
	kitty_sprite.region_rect = Rect2(0, 0, 256, 256)
	kitty_sprite.scale = Vector2(1.15, 1.15)
	kitty_sprite.position.y = -9.0
	player.add_child(kitty_sprite)
	cat_attack_box = ColorRect.new()
	cat_attack_box.size = Vector2(54, 26)
	cat_attack_box.position = Vector2(20, -22)
	cat_attack_box.color = Color(1.0, 0.92, 0.55, 0.72)
	cat_attack_box.visible = false
	player.add_child(cat_attack_box)

func _perform_cat_attack() -> void:
	if cat_attack_cooldown > 0.0:
		return
	cat_attack_cooldown = 0.45
	cat_attack_anim_time = 0.18
	_play_meow()
	var facing_left := kitty_sprite.flip_h
	if cat_attack_box != null:
		cat_attack_box.visible = true
		cat_attack_box.position.x = -74.0 if facing_left else 20.0
	if dog != null and is_instance_valid(dog) and dog_awake:
		var dx := dog.position.x - player.position.x
		var dy := absf(dog.position.y - player.position.y)
		var in_front := (facing_left and dx < 20.0 and dx > -140.0) or (not facing_left and dx > -20.0 and dx < 140.0)
		if in_front and dy < 105.0:
			var stun_duration := 2.0 if level == 2 else 1.1
			dog_stun_time = stun_duration
			dog_jump_velocity = -260.0
			dog.position.x = clampf(dog.position.x + (-65.0 if facing_left else 65.0), 18.0, world_width - 20.0)
			if level == 2:
				_show_message("Dog stunned! Go unlock the runes (2 - 3 - 1)!", 2.2)
			else:
				_show_message("Meow! The kitten scratched and stunned the dog!", 1.6)

func _place_collectibles() -> void:
	var spots := [Vector2(270, 620), Vector2(365, 620), Vector2(545, 620), Vector2(690, 620), Vector2(875, 620), Vector2(1030, 620)]
	if level == 1:
		spots = [Vector2(300, floor_y - 123), Vector2(650, floor_y - 183), Vector2(1000, floor_y - 123), Vector2(1700, floor_y - 123)]
	var count := 0
	for p in spots:
		if count >= 4:
			break
		_make_star(p, count)
		count += 1

func _make_cave_hazards() -> void:
	for x in [470.0, 810.0, 1170.0, 1500.0]:
		var hazard := Area2D.new()
		hazard.position = Vector2(x, floor_y - 7.0)
		add_child(hazard)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(48, 14)
		var collision := CollisionShape2D.new()
		collision.shape = shape
		hazard.add_child(collision)
		var slime := ColorRect.new()
		slime.position = Vector2(-30, -6)
		slime.size = Vector2(60, 12)
		slime.color = Color("#a858db")
		hazard.add_child(slime)
		var shine := ColorRect.new()
		shine.position = Vector2(-25, -5)
		shine.size = Vector2(50, 3)
		shine.color = Color("#df9aff")
		hazard.add_child(shine)
		for bubble_data in [[-18.0, -10.0, 6.0], [-2.0, -13.0, 7.0], [15.0, -9.0, 5.0]]:
			var bubble := ColorRect.new()
			bubble.position = Vector2(bubble_data[0], bubble_data[1])
			bubble.size = Vector2(bubble_data[2], bubble_data[2])
			bubble.color = Color("#d78bff")
			bubble.set_meta("base_y", bubble.position.y)
			bubble.set_meta("phase", x * 0.01 + bubble_data[0])
			hazard.add_child(bubble)
			slime_bubbles.append(bubble)
		hazard.body_entered.connect(func(body: Node2D):
			if body == player:
				hurt_player.play()
				player.position = checkpoint
				player.velocity = Vector2.ZERO
				_show_message("Watch out for the sharp cave rocks! Jump over them.", 2.0)
		)

func _make_star(pos: Vector2, idx: int) -> void:
	var area := Area2D.new()
	area.position = pos
	area.add_to_group("pickup")
	add_child(area)
	var shape := CircleShape2D.new()
	shape.radius = 26
	var col := CollisionShape2D.new()
	col.shape = shape
	area.add_child(col)
	var fish := Sprite2D.new()
	fish.texture = load(FISH_SPRITE_PATH)
	fish.region_enabled = true
	fish.region_rect = Rect2((idx % 4) * 384, 0, 384, 512)
	fish.scale = Vector2(0.20, 0.20)
	area.add_child(fish)
	fish_sprites.append(fish)
	area.body_entered.connect(func(body: Node2D):
		if body == player:
			collected += 1
			area.queue_free()
			fish_player.play()
			_play_meow()
			_update_hud()
			_show_message("Fish collected! (%d/4)" % collected, 1.5)
	)

# Bunny is now a standing NPC: it stays in place and only talks when you press E
func _make_rabbit() -> void:
	var npc := Node2D.new()
	npc.position = Vector2(460, floor_y + 12.0)
	add_child(npc)
	rabbit = npc
	rabbit_dir = 1.0
	rabbit_met = false
	var spr := Sprite2D.new()
	spr.texture = load(RABBIT_IDLE)
	spr.region_enabled = true
	spr.region_rect = Rect2(0, 0, 128, 128)
	spr.scale = Vector2(1.15, 1.15)
	spr.position.y = -60.0
	npc.add_child(spr)
	rabbit_sprite = spr
	var tag := Label.new()
	tag.text = "BUNNY"
	tag.position = Vector2(-58, -145)
	tag.add_theme_font_override("font", pixel_font)
	tag.add_theme_font_size_override("font_size", 10)
	tag.add_theme_color_override("font_color", Color("#fff0b2"))
	npc.add_child(tag)
	rabbit_tag = tag
	npc.set_meta("kind", "rabbit")

func _make_switch() -> void:
	rune_clue_label = _label("ANCIENT RUNE ORDER: 2 - 3 - 1", 12, Color("#ffe784"))
	rune_clue_label.position = Vector2(375, 205)
	rune_clue_label.size = Vector2(530, 35)
	rune_clue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(rune_clue_label)
	var rune_x := [420.0, 650.0, 880.0]
	for number in range(1, 4):
		var rune := Area2D.new()
		rune.position = Vector2(rune_x[number - 1], floor_y - 24.0)
		rune.set_meta("rune_number", number)
		add_child(rune)
		var shape := CircleShape2D.new()
		shape.radius = 48
		var collision := CollisionShape2D.new()
		collision.shape = shape
		rune.add_child(collision)
		var stone := ColorRect.new()
		stone.position = Vector2(-42, -82)
		stone.size = Vector2(84, 72)
		stone.color = Color("#292642")
		rune.add_child(stone)
		var rune_label := _label("RUNE\n%d" % number, 12, Color("#aee8d2"))
		rune_label.name = "RuneLabel"
		rune_label.position = Vector2(-38, -75)
		rune_label.size = Vector2(76, 58)
		rune_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rune.add_child(rune_label)
		rune_nodes.append(rune)

func _make_dog() -> void:
	dog = Node2D.new()
	dog.position = Vector2(55, floor_y + 12.0)
	add_child(dog)
	dog_dir = 1.0
	dog_return_target = -1.0
	var spr := Sprite2D.new()
	spr.texture = load(DOG_IDLE)
	spr.region_enabled = true
	spr.region_rect = Rect2(0, 0, 256, 256)
	spr.scale = Vector2(0.55, 0.55)
	spr.position.y = -48.0
	dog.add_child(spr)
	dog_sprite = spr
	var tag := Label.new()
	tag.text = "DOG"
	tag.position = Vector2(-18, -100)
	tag.add_theme_font_override("font", pixel_font)
	tag.add_theme_font_size_override("font_size", 11)
	tag.add_theme_color_override("font_color", Color("#ffd5bc"))
	dog.add_child(tag)
	dog_sleep_tag = _label("Zzz", 12, Color("#c9d8ff"))
	dog_sleep_tag.position = Vector2(-25, -126)
	dog.add_child(dog_sleep_tag)

func _make_exit() -> void:
	exit_zone = Area2D.new()
	exit_zone.position = Vector2(world_width - 65.0, 575)
	add_child(exit_zone)
	var s := RectangleShape2D.new()
	s.size = Vector2(80, 150)
	var c := CollisionShape2D.new()
	c.shape = s
	exit_zone.add_child(c)
	gate_glow = ColorRect.new()
	gate_glow.position = Vector2(-28, -72)
	gate_glow.size = Vector2(56, 128)
	gate_glow.color = Color(LEVEL_COLORS[level].r, LEVEL_COLORS[level].g, LEVEL_COLORS[level].b, 0.28)
	exit_zone.add_child(gate_glow)
	var label := Label.new()
	label.text = "HOME" if level == 3 else "GATE"
	label.position = Vector2(-72, -105)
	label.add_theme_font_override("font", pixel_font)
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color("#fff1bd"))
	exit_zone.add_child(label)
	exit_zone.body_entered.connect(func(body: Node2D):
		if body == player:
			_try_exit()
	)

func _try_exit() -> void:
	if collected < 4:
		_show_message("Find all 4 fish first! (%d/4)" % collected, 2.5)
	elif level == 0 and not rabbit_met:
		_show_message("Press E / TALK near Bunny to ask the way.", 2.5)
	elif level == 2 and not gate_open:
		_show_message("Find 4 fish, then press E on the runes in order 2 - 3 - 1.", 3.0)
	else:
		if level < 3:
			call_deferred("_load_level", level + 1)
		else:
			_show_celebration()

func _show_celebration() -> void:
	if adventure_complete:
		return
	adventure_complete = true
	player.velocity = Vector2.ZERO
	# Victory: the dog goes quiet and stops chasing
	bark_player.stop()
	hurt_player.stop()
	dog_stun_time = 0.0
	dog_attack_time = 0.0
	if dog != null and is_instance_valid(dog):
		dog_awake = false
		_animate_dog(DOG_IDLE, 8, 220)
	# Celebration: lower the music, play the fanfare, then a happy meow
	music_player.volume_db = -22.0
	if celebration_player != null and celebration_player.stream != null:
		celebration_player.play()
	_play_meow()
	get_tree().create_timer(1.2).timeout.connect(func():
		if cat_player != null and is_instance_valid(cat_player):
			_play_meow()
	)
	_show_message("You found your way home. The owner is waiting!  ♥", 999.0)
	status_label.text = "ADVENTURE COMPLETE — THANK YOU FOR PLAYING KITTY RUN!"
	celebration_overlay = Control.new()
	celebration_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(celebration_overlay)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.05, 0.14, 0.65)
	shade.size = VIEW
	celebration_overlay.add_child(shade)
	var confetti_colors := [Color("#ffd166"), Color("#ff758f"), Color("#9bff9e"), Color("#82d8ff"), Color("#d0a2ff")]
	celebration_particles.clear()
	for i in range(42):
		var piece := ColorRect.new()
		piece.size = Vector2(12, 12) if i % 3 != 0 else Vector2(16, 8)
		piece.color = confetti_colors[i % confetti_colors.size()]
		var start_x := float((i * 73) % int(VIEW.x))
		var start_y := float(-((i * 47) % int(VIEW.y)))
		piece.position = Vector2(start_x, start_y)
		celebration_overlay.add_child(piece)
		celebration_particles.append({
			"node": piece,
			"speed_y": 110.0 + float(i % 7) * 28.0,
			"sway_amp": 18.0 + float(i % 5) * 8.0,
			"sway_speed": 2.2 + float(i % 6) * 0.45,
			"phase": float(i) * 0.7,
			"base_x": start_x
		})
	var banner := _label("YOU MADE IT HOME! ★", 34, Color("#fff2a6"))
	banner.position = Vector2(120, 175)
	banner.size = Vector2(1040, 72)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	celebration_overlay.add_child(banner)
	var sub := _label("CELEBRATE! Kitty Run reached home safely and the owner is waiting!", 14, Color("#c7ffcf"))
	sub.position = Vector2(150, 265)
	sub.size = Vector2(980, 56)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	celebration_overlay.add_child(sub)
	var replay := Button.new()
	replay.text = "  PLAY AGAIN  "
	replay.position = Vector2(490, 365)
	replay.size = Vector2(300, 66)
	replay.add_theme_font_override("font", pixel_font)
	replay.add_theme_font_size_override("font_size", 15)
	replay.pressed.connect(func():
		message_label.text = ""
		message_time = 0.0
		_begin_game(0)
	)
	celebration_overlay.add_child(replay)
	var menu := Button.new()
	menu.text = "  MAIN MENU  "
	menu.position = Vector2(490, 450)
	menu.size = Vector2(300, 66)
	menu.add_theme_font_override("font", pixel_font)
	menu.add_theme_font_size_override("font_size", 15)
	menu.pressed.connect(_return_to_main_menu)
	celebration_overlay.add_child(menu)

func _update_celebration(delta: float) -> void:
	if not adventure_complete or celebration_particles.is_empty():
		return
	var t := Time.get_ticks_msec() * 0.001
	for item in celebration_particles:
		var node := item["node"] as ColorRect
		if node == null or not is_instance_valid(node):
			continue
		node.position.y += float(item["speed_y"]) * delta
		if node.position.y > VIEW.y + 20.0:
			node.position.y = -20.0
		node.position.x = float(item["base_x"]) + sin(t * float(item["sway_speed"]) + float(item["phase"])) * float(item["sway_amp"])
		node.rotation = sin(t * 3.5 + float(item["phase"])) * 0.45

func _process(delta: float) -> void:
	_update_story(delta)
	_update_talk(delta)
	if game_started and Input.is_physical_key_pressed(KEY_ESCAPE):
		_return_to_main_menu()
		return
	if not game_started or player == null or game_over:
		return
	if adventure_complete:
		_update_celebration(delta)
		return
	_update_moving_platforms()
	# Automatic meow every few seconds, no key press needed
	if not talking:
		meow_timer -= delta
		if meow_timer <= 0.0:
			_play_meow()
			meow_timer = randf_range(6.0, 11.0)
	if cat_jump_timer > 0.0:
		cat_jump_timer = maxf(cat_jump_timer - delta, 0.0)
	if cat_attack_cooldown > 0.0:
		cat_attack_cooldown = maxf(cat_attack_cooldown - delta, 0.0)
	if cat_attack_anim_time > 0.0:
		cat_attack_anim_time = maxf(cat_attack_anim_time - delta, 0.0)
		if cat_attack_anim_time <= 0.0 and cat_attack_box != null:
			cat_attack_box.visible = false
	if dog_attack_time > 0.0:
		dog_attack_time = maxf(dog_attack_time - delta, 0.0)
		_animate_dog(DOG_ATTACK, 10, 80)
		if dog_attack_time <= 0.0:
			_show_game_over()
		return
	if message_time > 0:
		message_time -= delta
		if message_time <= 0:
			message_label.text = ""
	# Bunny NPC: stays in place, just faces the kitten and idles
	if rabbit != null and is_instance_valid(rabbit):
		rabbit_sprite.flip_h = player.position.x < rabbit.position.x
		rabbit_sprite.region_rect = Rect2((int(Time.get_ticks_msec() / 350) % 4) * 128, 0, 128, 128)
		if rabbit_tag != null:
			var near := player.position.distance_to(rabbit.position) < 150.0
			rabbit_tag.text = "PRESS E / TALK" if (near and not rabbit_met) else "BUNNY"
	var fish_frame := int(Time.get_ticks_msec() / 300) % 4
	for fish_index in range(fish_sprites.size()):
		var fish := fish_sprites[fish_index]
		if is_instance_valid(fish):
			fish.region_rect = Rect2(fish_frame * 384, 0, 384, 512)
			fish.position.y = sin(Time.get_ticks_msec() / 280.0 + float(fish_index)) * 4.0
	for bubble in slime_bubbles:
		if is_instance_valid(bubble):
			var phase := float(bubble.get_meta("phase"))
			bubble.position.y = float(bubble.get_meta("base_y")) + sin(Time.get_ticks_msec() / 180.0 + phase) * 4.0
	if dog != null and is_instance_valid(dog):
		if dog_stun_time > 0.0:
			dog_stun_time = maxf(dog_stun_time - delta, 0.0)
			dog_sprite.modulate = Color("#ffe082") if (int(Time.get_ticks_msec() / 90) % 2 == 0) else Color("#ff9e9e")
		else:
			dog_sprite.modulate = Color.WHITE
		if dog_jump_cooldown > 0.0:
			dog_jump_cooldown = maxf(dog_jump_cooldown - delta, 0.0)
		var dog_ground_y := _get_dog_support_y(dog.position.x, dog.position.y)
		if dog.position.y < dog_ground_y - 0.5 or dog_jump_velocity < 0.0:
			var dog_gravity := 1900.0 if dog_jump_velocity < 0.0 else 2500.0
			dog_jump_velocity += dog_gravity * delta
			var next_y := dog.position.y + dog_jump_velocity * delta
			if dog_jump_velocity >= 0.0 and next_y >= dog_ground_y:
				dog.position.y = dog_ground_y
				dog_jump_velocity = 0.0
			else:
				dog.position.y = next_y
		elif dog.position.y > dog_ground_y + 0.5 and dog_jump_velocity >= 0.0:
			dog.position.y = dog_ground_y
		var distance_to_kitten := player.position.x - dog.position.x
		var can_run_level := level >= 2
		if not dog_awake:
			_animate_dog(DOG_IDLE, 8, 300)
			var wake_x := 480.0 if level == 1 else 240.0
			var vertical_wake_range := 240.0 if level == 1 else 110.0
			if player.position.x > wake_x and abs(distance_to_kitten) < 900.0 and abs(dog.position.y - player.position.y) < vertical_wake_range:
				dog_awake = true
				dog_sprite.texture = load(DOG_RUN if can_run_level else DOG_WALK)
				dog_sleep_tag.visible = false
				_play_bark()
				_show_message("The dog woke up and spotted the kitten! Run!", 3.0)
		elif dog_stun_time <= 0.0:
			if dog_return_target >= 0.0:
				if absf(dog_return_target - dog.position.x) < 12.0:
					dog_return_target = -1.0
				else:
					dog_dir = signf(dog_return_target - dog.position.x)
			elif dog.position.x <= 24.0:
				dog_dir = 1.0
				dog_return_target = world_width - 100.0
			elif dog.position.x >= world_width - 30.0:
				dog_dir = -1.0
				dog_return_target = 80.0
			elif abs(distance_to_kitten) > 4.0:
				dog_dir = signf(distance_to_kitten)
			var speed := 130.0 if level == 2 else (195.0 if level >= 3 else 135.0)
			dog.position.x = clampf(dog.position.x + dog_dir * speed * delta, 18.0, world_width - 20.0)
			dog_sprite.flip_h = dog_dir < 0
			var animation_path: String = DOG_RUN if can_run_level else DOG_WALK
			var animation_frames := 8
			dog_sprite.position.y = -48.0
			var on_dog_ground := absf(dog.position.y - dog_ground_y) <= 3.0 and dog_jump_velocity >= 0.0
			var cat_is_jumping := (not player.is_on_floor() and player.velocity.y < 140.0) or cat_jump_timer > 0.0
			var jump_for_platform := false
			var ahead_x := dog.position.x + dog_dir * 52.0
			if on_dog_ground and dog_jump_cooldown <= 0.0:
				for plat in dog_platforms:
					var plat_left := float(plat["left"])
					var plat_right := float(plat["right"])
					var plat_land_y := float(plat["top"]) + 16.0
					var height_diff := dog.position.y - plat_land_y
					var plat_is_above := height_diff >= 16.0 and height_diff <= 180.0
					var dog_approaching_plat := (dog_dir > 0.0 and dog.position.x <= plat_right + 12.0 and ahead_x >= plat_left - 20.0) or (dog_dir < 0.0 and dog.position.x >= plat_left - 12.0 and ahead_x <= plat_right + 20.0)
					var cat_near_plat := player.position.x >= plat_left - 70.0 and player.position.x <= plat_right + 70.0
					var cat_want_plat := cat_near_plat and (cat_is_jumping or player.position.y <= plat_land_y + 28.0)
					if plat_is_above and dog_approaching_plat and cat_want_plat:
						jump_for_platform = true
						break
			if jump_for_platform:
				dog_jump_velocity = -700.0
				dog_jump_cooldown = 0.85
				_play_bark()
			if dog.position.y < dog_ground_y - 2.0 or dog_jump_velocity < 0.0:
				animation_path = DOG_JUMP
				animation_frames = 10
			_animate_dog(animation_path, animation_frames, 110)
		else:
			_animate_dog(DOG_IDLE, 8, 220)
		if dog_awake and dog_stun_time <= 0.0 and (level == 1 or level == 2 or level == 3) and abs(dog.position.x - player.position.x) < 58 and abs(dog.position.y - player.position.y) < 90:
			_play_bark()
			hurt_player.play()
			player.velocity = Vector2.ZERO
			dog_attack_time = 0.55
	if gate_glow != null and is_instance_valid(gate_glow):
		var glow: Color = LEVEL_COLORS[level] if not gate_open else Color("#9bff9e")
		glow.a = 0.16 + absf(sin(Time.get_ticks_msec() / 420.0)) * 0.18
		gate_glow.color = glow
	player.position.x = clampf(player.position.x, 25.0, world_width - 25.0)
	if level == 1 and player.position.x > 720.0 and checkpoint.x < 600.0:
		checkpoint = Vector2(650.0, floor_y - 200.0)
		_show_message("Checkpoint reached! Keep going through the cave.", 2.0)
	elif level == 1 and player.position.x > 1420.0 and checkpoint.x < 1300.0:
		checkpoint = Vector2(1350.0, floor_y - 200.0)
		_show_message("Checkpoint reached! The gate is close.", 2.0)
	if level_camera != null and is_instance_valid(level_camera):
		level_camera.position.x = clampf(player.position.x, 640.0, world_width - 640.0)
	if player.position.y > 800:
		hurt_player.play()
		_show_game_over("THE KITTEN FELL!", "Careful with the jumps! Try the level again.")
		return
	if Input.is_action_just_pressed("attack"):
		_perform_cat_attack()
	if Input.is_action_just_pressed("interact"):
		_handle_interact()
	_update_hud()

func _physics_process(delta: float) -> void:
	if not game_started or player == null or adventure_complete or game_over or talking or dog_attack_time > 0.0:
		return
	var axis := Input.get_axis("move_left", "move_right")
	var running: bool = Input.is_action_pressed("run") and abs(axis) > 0.1
	player.velocity.x = axis * (430.0 if running else 300.0)
	var gravity := 1900.0 if player.velocity.y < 0.0 else 2500.0
	player.velocity.y += gravity * delta
	if player.is_on_floor() and Input.is_action_just_pressed("jump"):
		player.velocity.y = -700.0
		cat_jump_timer = 0.45
		_play_meow()
	if abs(axis) > 0.1:
		kitty_sprite.flip_h = axis < 0
	if cat_attack_anim_time > 0.0:
		kitty_sprite.modulate = Color("#ffd166")
	elif running:
		kitty_sprite.modulate = Color("#9eeaff")
	else:
		kitty_sprite.modulate = Color.WHITE
	if abs(axis) > 0.1:
		var frame := int(Time.get_ticks_msec() / 140) % 5
		kitty_sprite.region_rect = Rect2(frame * 256, (int(Time.get_ticks_msec() / 700) % 4) * 256, 256, 256)
	else:
		kitty_sprite.region_rect = Rect2(0, 0, 256, 256)
	player.move_and_slide()

func _animate_dog(sheet_path: String, frame_count: int, frame_ms: int) -> void:
	var sheet := load(sheet_path) as Texture2D
	if dog_sprite.texture != sheet:
		dog_sprite.texture = sheet
	var columns := int(sheet.get_width() / 256)
	var frame := int(Time.get_ticks_msec() / frame_ms) % frame_count
	var row := floori(float(frame) / float(columns))
	dog_sprite.region_rect = Rect2((frame % columns) * 256, row * 256, 256, 256)

func _show_game_over(title_text: String = "CAUGHT BY THE DOG!", sub_text: String = "Don't give up! The kitten still needs to find her way home.") -> void:
	if game_over:
		return
	game_over = true
	player.velocity = Vector2.ZERO
	var overlay := ColorRect.new()
	overlay.color = Color(0.05, 0.01, 0.03, 0.78)
	overlay.size = VIEW
	hud.add_child(overlay)
	var title := _label(title_text, 36, Color("#ff8a8a"))
	title.position = Vector2(140, 210)
	title.size = Vector2(1000, 70)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay.add_child(title)
	var sub := _label(sub_text, 14, Color.WHITE)
	sub.position = Vector2(190, 300)
	sub.size = Vector2(900, 48)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay.add_child(sub)
	var retry := Button.new()
	retry.text = "  TRY LEVEL AGAIN  "
	retry.position = Vector2(470, 390)
	retry.size = Vector2(340, 68)
	retry.add_theme_font_override("font", pixel_font)
	retry.add_theme_font_size_override("font_size", 15)
	retry.pressed.connect(func():
		overlay.queue_free()
		_load_level(level)
	)
	overlay.add_child(retry)
	var menu := Button.new()
	menu.text = "  MAIN MENU  "
	menu.position = Vector2(470, 475)
	menu.size = Vector2(340, 68)
	menu.add_theme_font_override("font", pixel_font)
	menu.add_theme_font_size_override("font_size", 15)
	menu.pressed.connect(_return_to_main_menu)
	overlay.add_child(menu)

func _start_rabbit_talk() -> void:
	talking = true
	talk_line = 0
	talk_chars = 0.0
	rabbit_sprite.flip_h = player.position.x < rabbit.position.x
	player.velocity = Vector2.ZERO
	talk_panel = Control.new()
	talk_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	talk_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(talk_panel)
	var box := ColorRect.new()
	box.color = Color(0.02, 0.04, 0.10, 0.88)
	box.position = Vector2(140, 410)
	box.size = Vector2(1000, 150)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	talk_panel.add_child(box)
	var name_tag := _label("BUNNY", 13, Color("#ffd89b"))
	name_tag.position = Vector2(165, 422)
	talk_panel.add_child(name_tag)
	talk_label = _label("", 13, Color.WHITE)
	talk_label.position = Vector2(165, 455)
	talk_label.size = Vector2(950, 80)
	talk_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	talk_panel.add_child(talk_label)
	var hint := _label("PRESS E / TALK", 9, Color("#aee8d2"))
	hint.position = Vector2(900, 535)
	talk_panel.add_child(hint)
	_rabbit_speak(RABBIT_LINES[0])

func _update_talk(delta: float) -> void:
	if not talking or talk_label == null or not is_instance_valid(talk_label):
		return
	var full: String = RABBIT_LINES[talk_line]
	var before := int(talk_chars)
	talk_chars = minf(talk_chars + 30.0 * delta, float(full.length()))
	var after := int(talk_chars)
	talk_label.text = full.substr(0, after)
	# No TTS voice on this device: play a squeaky blip every 2 letters instead
	if tts_voice == "" and after > before and after % 2 == 0:
		if full.substr(after - 1, 1) != " ":
			rabbit_player.pitch_scale = randf_range(1.6, 2.1)
			rabbit_player.play()

func _advance_talk() -> void:
	var full: String = RABBIT_LINES[talk_line]
	if talk_chars < float(full.length()):
		talk_chars = float(full.length())
		return
	talk_line += 1
	talk_chars = 0.0
	if talk_line >= RABBIT_LINES.size():
		_end_talk()
	else:
		_rabbit_speak(RABBIT_LINES[talk_line])

func _close_talk_panel() -> void:
	if talking and tts_voice != "":
		DisplayServer.tts_stop()
	talking = false
	if talk_panel != null and is_instance_valid(talk_panel):
		talk_panel.queue_free()
	talk_panel = null
	talk_label = null

func _end_talk() -> void:
	_close_talk_panel()
	rabbit_met = true
	_show_message("Bunny's advice: collect 4 fish, then go to the gate!", 3.5)
	_update_hud()

func _handle_interact() -> void:
	if talking:
		_advance_talk()
		return
	if level == 0 and rabbit != null and is_instance_valid(rabbit):
		if player.position.distance_to(rabbit.position) < 150.0:
			_start_rabbit_talk()
			return
	if level == 2 and not gate_open:
		for rune in rune_nodes:
			if is_instance_valid(rune) and player.position.distance_to(rune.position) < 95.0:
				var num := int(rune.get_meta("rune_number"))
				if num == rune_sequence[rune_step]:
					rune_step += 1
					_play_meow()
					var lbl := rune.get_node_or_null("RuneLabel") as Label
					if lbl != null:
						lbl.add_theme_color_override("font_color", Color("#9bff9e"))
					if rune_step >= rune_sequence.size():
						gate_open = true
						_show_message("Ancient runes unlocked! The gate is now open!", 3.5)
					else:
						_show_message("Rune %d activated! (%d/%d)" % [num, rune_step, rune_sequence.size()], 2.0)
				else:
					rune_step = 0
					hurt_player.play()
					for r in rune_nodes:
						var l := r.get_node_or_null("RuneLabel") as Label
						if l != null:
							l.add_theme_color_override("font_color", Color("#aee8d2"))
					_show_message("Wrong rune! Sequence reset. Follow order: 2 - 3 - 1.", 2.5)
				_update_hud()
				return

func _update_hud() -> void:
	if status_label == null or adventure_complete:
		return
	var goal_text := ""
	if level == 0:
		goal_text = "GOAL: Collect Fish (%d/4) • Talk to Bunny (%s)" % [collected, "DONE" if rabbit_met else "PRESS E"]
	elif level == 1:
		goal_text = "GOAL: Collect Fish (%d/4) • Escape the Dog (F = Attack)" % collected
	elif level == 2:
		goal_text = "GOAL: Collect Fish (%d/4) • Unlock Runes 2-3-1 (%s)" % [collected, "OPEN" if gate_open else "%d/3" % rune_step]
	else:
		goal_text = "GOAL: Collect Fish (%d/4) • Outrun the Dog (F = Attack)" % collected
	status_label.text = "%s: %s\n%s\n%s" % [
		LEVEL_LABELS[level],
		TITLES[level],
		SUBTITLES[level],
		goal_text
	]

func _show_message(text: String, duration: float) -> void:
	if message_label != null:
		message_label.text = text
		message_time = duration

func _label(text: String, font_size: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.text = text
	if pixel_font != null:
		lbl.add_theme_font_override("font", pixel_font)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	return lbl
