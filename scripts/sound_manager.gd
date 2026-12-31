extends Node

# ==============================================================================
# CONTROLADOR DE SONIDO XD para q no se me olvide esta mrd
# ==============================================================================

@export var master_sfx_volume_db: float = -36.0
@export var master_music_volume_db: float = -14.0

@export var custom_guitar_notes: Array[AudioStream] = []
@export var custom_bow_shoot: AudioStream = null
@export var custom_sword_slash: AudioStream = null
@export var custom_hit: AudioStream = null
@export var custom_enemy_death: AudioStream = null
@export var custom_player_hurt: AudioStream = null
@export var normal_music: AudioStream = null

# ==============================================================================
# MÚSICA DEL JEFE: "The Ar-CANgel"
# Flujo: intro → loop infinito → ending (al morir el jefe)
# ==============================================================================
signal boss_music_ending_started

var _boss_music_intro: AudioStream = null
var _boss_music_loop: AudioStream = null
var _boss_music_ending: AudioStream = null

# Estado interno de la música del jefe
# 0=inactivo, 1=intro, 2=loop, 3=ending
var _boss_music_state: int = 0
var _is_boss_loop_active: bool = false

# Dos players para el loop — se alternan para encadenar sin gap
var _music_player: AudioStreamPlayer = null   # intro / ending
var _loop_player_a: AudioStreamPlayer = null
var _loop_player_b: AudioStreamPlayer = null
var _loop_active_player: AudioStreamPlayer = null  # el que está tocando ahora
var _loop_next_player: AudioStreamPlayer = null    # el que arranca en el siguiente ciclo

# Duración exacta del loop en segundos (se calcula al cargar)
var _loop_duration: float = 0.0
var _loop_schedule_timer: float = -1.0  # tiempo restante para disparar el siguiente ciclo

var _cached_guitar_notes: Array[AudioStreamWAV] = []
var _cached_bow_sound: AudioStreamWAV = null
var _cached_sword_sound: AudioStreamWAV = null
var _cached_hit_sound: AudioStreamWAV = null
var _cached_death_sound: AudioStreamWAV = null
var _cached_hurt_sound: AudioStreamWAV = null
var _cached_laser_sound: AudioStreamWAV = null
var _cached_upgrade_sound: AudioStreamWAV = null
var _cached_victory_sound: AudioStreamWAV = null
var _cached_boss_voice: AudioStreamWAV = null
var _cached_gore_splat: AudioStreamWAV = null
var _cached_gib_explosion: AudioStreamWAV = null

var _players: Array[AudioStreamPlayer] = []
const MAX_PLAYERS = 8
var _player_index: int = 0
var _hit_cooldown: float = 0.0
var _splat_cooldown: float = 0.0

var _synth_queue: Array[String] = []
var _synth_index: int = 0

func _ready() -> void:
	for i in range(MAX_PLAYERS):
		var p = AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

	# Player principal para intro y ending
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.volume_db = master_music_volume_db
	_music_player.finished.connect(_on_music_finished)
	add_child(_music_player)

	# Dos players para el loop seamless por software
	_loop_player_a = AudioStreamPlayer.new()
	_loop_player_a.name = "LoopPlayerA"
	_loop_player_a.volume_db = master_music_volume_db
	add_child(_loop_player_a)

	_loop_player_b = AudioStreamPlayer.new()
	_loop_player_b.name = "LoopPlayerB"
	_loop_player_b.volume_db = master_music_volume_db
	add_child(_loop_player_b)

	# Cargar las 3 partes
	_boss_music_intro  = _try_load_audio("res://audio/Intro_music_boss1")
	_boss_music_loop   = _try_load_audio("res://audio/loop_boss1")
	_boss_music_ending = _try_load_audio("res://audio/end_music_boss1")

	# Calcular duración exacta del loop (16 compases exactos a 145.0 BPM = 317792 muestras a 48kHz)
	if _boss_music_loop is AudioStreamWAV:
		_boss_music_loop.loop_mode = AudioStreamWAV.LOOP_DISABLED
		if _boss_music_loop.mix_rate == 48000 and _boss_music_loop.get_length() > 6.62:
			_loop_duration = 317792.0 / 48000.0
		else:
			_loop_duration = _get_wav_audio_duration(_boss_music_loop)
	elif _boss_music_loop:
		_loop_duration = _boss_music_loop.get_length()

	_synth_queue = ["guitar_220", "guitar_261", "guitar_293", "guitar_329", "guitar_392", "guitar_440", "bow", "slash", "hit", "death", "hurt", "laser", "upgrade", "victory", "boss_voice", "gore_splat", "gib_explosion"]
	_synth_index = 0

func _prepare_boss_loop() -> void:
	pass  # Ya no se usa — el loop lo gestionamos con dos players por software

func _try_load_audio(base_path: String) -> AudioStream:
	for ext in ["wav", "ogg", "mp3"]:
		var p = base_path + "." + ext
		if ResourceLoader.exists(p):
			return load(p)
	return null

# Calcula la duración real del audio ignorando el silencio final del WAV
func _get_wav_audio_duration(wav: AudioStreamWAV) -> float:
	var data = wav.data
	var total_frames: int
	var bytes_per_sample: int
	if wav.format == AudioStreamWAV.FORMAT_16_BITS:
		bytes_per_sample = 2
	elif wav.format == AudioStreamWAV.FORMAT_8_BITS:
		bytes_per_sample = 1
	else:
		# 24-bit IMA ADPCM u otro — usar longitud total
		return wav.get_length()
	var ch = 2 if wav.stereo else 1
	var bytes_per_frame = ch * bytes_per_sample
	total_frames = data.size() / bytes_per_frame

	# Buscar el último frame no-silencioso desde el final
	var threshold = 50  # valor absoluto mínimo para considerar señal
	var last_active = total_frames - 1
	for i in range(total_frames - 1, max(0, total_frames - 48000), -1):
		var bp = i * bytes_per_frame
		var val_l: int = 0
		var val_r: int = 0
		if wav.format == AudioStreamWAV.FORMAT_16_BITS:
			val_l = abs(data.decode_s16(bp))
			val_r = abs(data.decode_s16(bp + bytes_per_sample)) if ch == 2 else 0
		else:
			val_l = abs(int(data[bp]) - 128)
			val_r = abs(int(data[bp + 1]) - 128) if ch == 2 else 0
		if val_l > threshold or val_r > threshold:
			last_active = i
			break

	return float(last_active + 1) / float(wav.mix_rate)

func _on_music_finished() -> void:
	# Intro terminó → arrancar el primer ciclo del loop
	if _boss_music_state == 1 and _boss_music_loop:
		_start_loop_cycle()

func _start_loop_cycle() -> void:
	_boss_music_state = 2
	# Configurar el player activo
	_loop_active_player = _loop_player_a
	_loop_next_player   = _loop_player_b
	_loop_active_player.stream = _boss_music_loop
	_loop_active_player.volume_db = master_music_volume_db
	_loop_active_player.play()
	# Programar el siguiente ciclo para que arranque exactamente cuando termina este
	_loop_schedule_timer = _loop_duration

func _process(delta: float) -> void:
	if _hit_cooldown > 0.0:
		_hit_cooldown -= delta
	if _splat_cooldown > 0.0:
		_splat_cooldown -= delta

	if _synth_index < _synth_queue.size():
		_synthesize_next()
		_synth_index += 1

	# Gestión del loop seamless por software
	if _boss_music_state == 2 and _loop_schedule_timer > 0.0:
		_loop_schedule_timer -= delta
		if _loop_schedule_timer <= 0.0:
			if _is_boss_loop_active:
				# Disparar el siguiente ciclo y alternar players
				var tmp = _loop_active_player
				_loop_active_player = _loop_next_player
				_loop_next_player   = tmp
				_loop_active_player.stream = _boss_music_loop
				_loop_active_player.volume_db = master_music_volume_db
				_loop_active_player.play()
				_loop_schedule_timer += _loop_duration
			else:
				# Jefe derrotado — transicionar exactamente al final del compás actual
				_start_boss_ending()

func _start_boss_ending() -> void:
	if _boss_music_state == 3:
		return
	_boss_music_state = 3
	_loop_schedule_timer = -1.0
	if is_instance_valid(_loop_player_a): _loop_player_a.stop()
	if is_instance_valid(_loop_player_b): _loop_player_b.stop()
	if _boss_music_ending and is_instance_valid(_music_player):
		_music_player.stream = _boss_music_ending
		_music_player.volume_db = master_music_volume_db
		_music_player.play()
	boss_music_ending_started.emit()

func _on_loop_finished_for_ending() -> void:
	_start_boss_ending()

func _synthesize_next() -> void:
	var id = _synth_queue[_synth_index]
	match id:
		"guitar_220": _cached_guitar_notes.append(_synthesize_guitar_pluck(220.0))
		"guitar_261": _cached_guitar_notes.append(_synthesize_guitar_pluck(261.63))
		"guitar_293": _cached_guitar_notes.append(_synthesize_guitar_pluck(293.66))
		"guitar_329": _cached_guitar_notes.append(_synthesize_guitar_pluck(329.63))
		"guitar_392": _cached_guitar_notes.append(_synthesize_guitar_pluck(392.0))
		"guitar_440": _cached_guitar_notes.append(_synthesize_guitar_pluck(440.0))
		"bow":        _cached_bow_sound   = _synthesize_bow()
		"slash":      _cached_sword_sound = _synthesize_slash()
		"hit":        _cached_hit_sound   = _synthesize_hit()
		"death":      _cached_death_sound = _synthesize_death()
		"hurt":       _cached_hurt_sound  = _synthesize_hurt()
		"laser":      _cached_laser_sound = _synthesize_laser()
		"upgrade":    _cached_upgrade_sound = _synthesize_upgrade()
		"victory":    _cached_victory_sound = _synthesize_victory()
		"boss_voice":    _cached_boss_voice    = _synthesize_boss_voice()
		"gore_splat":    _cached_gore_splat    = _synthesize_gore_splat()
		"gib_explosion": _cached_gib_explosion = _synthesize_gib_explosion()

func _play_stream(stream: AudioStream, volume_db: float = -36.0, pitch_scale: float = 1.0) -> void:
	if not stream or _players.is_empty():
		return
	var player = _players[_player_index]
	_player_index = (_player_index + 1) % MAX_PLAYERS
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch_scale
	player.play()

# ==============================================================================
# DISPARADORES PÚBLICOS
# ==============================================================================

func play_guitar_note() -> void:
	if not custom_guitar_notes.is_empty():
		_play_stream(custom_guitar_notes.pick_random(), master_sfx_volume_db, randf_range(0.95, 1.05))
	elif not _cached_guitar_notes.is_empty():
		_play_stream(_cached_guitar_notes.pick_random(), master_sfx_volume_db, randf_range(0.95, 1.08))

func play_bow_shoot() -> void:
	if custom_bow_shoot:
		_play_stream(custom_bow_shoot, master_sfx_volume_db - 4.0, randf_range(0.9, 1.1))
	elif _cached_bow_sound:
		_play_stream(_cached_bow_sound, master_sfx_volume_db - 4.0, randf_range(0.9, 1.1))

func play_sword_slash() -> void:
	if custom_sword_slash:
		_play_stream(custom_sword_slash, master_sfx_volume_db - 2.0, randf_range(0.95, 1.05))
	elif _cached_sword_sound:
		_play_stream(_cached_sword_sound, master_sfx_volume_db - 2.0, randf_range(0.95, 1.1))

func play_hit() -> void:
	if _hit_cooldown > 0.0:
		return
	_hit_cooldown = 0.14
	if custom_hit:
		_play_stream(custom_hit, master_sfx_volume_db - 6.0, randf_range(0.9, 1.1))
	elif _cached_hit_sound:
		_play_stream(_cached_hit_sound, master_sfx_volume_db - 6.0, randf_range(0.9, 1.2))

func play_enemy_death() -> void:
	if custom_enemy_death:
		_play_stream(custom_enemy_death, master_sfx_volume_db - 2.0)
	elif _cached_death_sound:
		_play_stream(_cached_death_sound, master_sfx_volume_db - 2.0, randf_range(0.9, 1.1))

func play_player_hurt() -> void:
	if custom_player_hurt:
		_play_stream(custom_player_hurt, master_sfx_volume_db + 2.0)
	elif _cached_hurt_sound:
		_play_stream(_cached_hurt_sound, master_sfx_volume_db + 2.0)

func play_laser() -> void:
	if _cached_laser_sound:
		_play_stream(_cached_laser_sound, master_sfx_volume_db - 3.0, randf_range(0.95, 1.05))

func play_upgrade() -> void:
	if _cached_upgrade_sound:
		_play_stream(_cached_upgrade_sound, master_sfx_volume_db + 1.0)

func play_victory() -> void:
	if _cached_victory_sound:
		_play_stream(_cached_victory_sound, master_sfx_volume_db + 2.0)

func play_boss_voice() -> void:
	if not _cached_boss_voice:
		_cached_boss_voice = _synthesize_boss_voice()
	_play_stream(_cached_boss_voice, master_sfx_volume_db + 8.0, randf_range(0.92, 1.08))

func play_gore_splat() -> void:
	if _splat_cooldown > 0.0:
		return
	_splat_cooldown = 0.08
	if not _cached_gore_splat:
		_cached_gore_splat = _synthesize_gore_splat()
	_play_stream(_cached_gore_splat, master_sfx_volume_db + 4.0, randf_range(0.88, 1.15))

func play_gib_explosion() -> void:
	if not _cached_gib_explosion:
		_cached_gib_explosion = _synthesize_gib_explosion()
	_play_stream(_cached_gib_explosion, master_sfx_volume_db + 8.0, randf_range(0.92, 1.05))

# ==============================================================================
# REPRODUCTOR DE MÚSICA
# ==============================================================================

func play_boss_music() -> void:
	if not is_instance_valid(_music_player):
		return
	if not _boss_music_intro:
		push_warning("SoundManager: No se encontró Intro_music_boss1. Verificar audio/")
		return
	# Desconectar loop del menú para que no interfiera
	if _music_player.finished.is_connected(_on_menu_music_finished):
		_music_player.finished.disconnect(_on_menu_music_finished)
	if is_instance_valid(_loop_player_a): _loop_player_a.stop()
	if is_instance_valid(_loop_player_b): _loop_player_b.stop()
	_boss_music_state = 1
	_is_boss_loop_active = true
	_loop_schedule_timer = -1.0
	_music_player.stream = _boss_music_intro
	_music_player.volume_db = master_music_volume_db
	_music_player.play()

func release_boss_music_loop() -> void:
	_is_boss_loop_active = false
	if _boss_music_state == 1:
		_start_boss_ending()
	# Si estamos en loop, _process detectará _is_boss_loop_active=false
	# y conectará _on_loop_finished_for_ending al terminar el ciclo actual

func get_boss_music_loop_remaining_time() -> float:
	if _boss_music_state == 2:
		return max(0.05, _loop_schedule_timer) if _loop_schedule_timer > 0.0 else 1.5
	elif _boss_music_state == 1:
		if is_instance_valid(_music_player) and _music_player.stream:
			return max(0.5, _music_player.stream.get_length() - _music_player.get_playback_position())
	return 1.5

func get_boss_music_state() -> int:
	return _boss_music_state

func is_music_playing() -> bool:
	return (is_instance_valid(_music_player) and _music_player.playing) or \
		(is_instance_valid(_loop_player_a) and _loop_player_a.playing) or \
		(is_instance_valid(_loop_player_b) and _loop_player_b.playing)

func fade_out_music(duration: float = 2.0) -> void:
	for p in [_music_player, _loop_player_a, _loop_player_b]:
		if is_instance_valid(p) and p.playing:
			var tw = p.create_tween()
			tw.tween_property(p, "volume_db", -80.0, duration)\
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_callback(func():
				p.stop()
				p.volume_db = master_music_volume_db
			)
	_loop_schedule_timer = -1.0
	_is_boss_loop_active = false

# Canción de la partida: busca en audio/ un archivo con "dungeon" en el nombre
func play_dungeon_music() -> bool:
	if not is_instance_valid(_music_player): return false
	for file in DirAccess.get_files_at("res://audio"):
		var path = "res://audio/" + file.trim_suffix(".import").trim_suffix(".remap")
		if not "dungeon" in path.to_lower() or not ResourceLoader.exists(path):
			continue
		var stream = load(path) as AudioStream
		if stream == null: continue
		normal_music = stream
		_boss_music_state = 0
		_is_boss_loop_active = false
		_music_player.stream = stream
		_music_player.volume_db = master_music_volume_db
		_music_player.play()
		if not _music_player.finished.is_connected(_on_menu_music_finished):
			_music_player.finished.connect(_on_menu_music_finished)
		return true
	return false

func play_normal_music() -> void:
	if normal_music and is_instance_valid(_music_player):
		_boss_music_state = 0
		_music_player.stream = normal_music
		_music_player.volume_db = master_music_volume_db
		_music_player.play()

var _fade_tween: Tween = null

# Busca audio/Ambient_1 (wav, ogg o mp3) y la hace aparecer poco a poco, en bucle
func play_ambient(fade_in: float = 3.0) -> bool:
	if not is_instance_valid(_music_player): return false
	for file in DirAccess.get_files_at("res://audio"):
		var path = "res://audio/" + file.trim_suffix(".import").trim_suffix(".remap")
		if not path.get_file().get_basename().to_lower() == "ambient_1" or not ResourceLoader.exists(path):
			continue
		var stream = load(path) as AudioStream
		if stream == null: continue
		if _fade_tween: _fade_tween.kill()
		_boss_music_state = 0
		_is_boss_loop_active = false
		normal_music = stream
		_music_player.stream = stream
		_music_player.volume_db = -60.0
		_music_player.play()
		if not _music_player.finished.is_connected(_on_menu_music_finished):
			_music_player.finished.connect(_on_menu_music_finished)
		_fade_tween = create_tween()
		_fade_tween.tween_property(_music_player, "volume_db", master_music_volume_db, fade_in)
		return true
	return false

func play_menu_music() -> void:
	if not is_instance_valid(_music_player): return
	if _fade_tween: _fade_tween.kill()
	var stream = load("res://audio/Music menu.wav") as AudioStream
	if stream == null:
		push_error("SoundManager: no se encontró 'res://audio/Music menu.wav'")
		return
	_boss_music_state = 0
	_is_boss_loop_active = false
	_music_player.stream = stream
	_music_player.volume_db = master_music_volume_db
	_music_player.play()
	# Reconectar finished para loop manual del menú
	if not _music_player.finished.is_connected(_on_menu_music_finished):
		_music_player.finished.connect(_on_menu_music_finished)

func _on_menu_music_finished() -> void:
	# Solo reiniciar si seguimos en música de menú (estado 0 = no es jefe)
	if _boss_music_state == 0 and is_instance_valid(_music_player) and _music_player.stream != null:
		_music_player.play()

func stop_music() -> void:
	_is_boss_loop_active = false
	_boss_music_state = 0
	_loop_schedule_timer = -1.0
	if is_instance_valid(_music_player): _music_player.stop()
	if is_instance_valid(_loop_player_a): _loop_player_a.stop()
	if is_instance_valid(_loop_player_b): _loop_player_b.stop()

# ==============================================================================
# SÍNTESIS CON BAJA AMPLITUD (ONDA SUAVE SIN DISTORSIÓN)
# ==============================================================================

func _synthesize_guitar_pluck(frequency: float) -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.3
	var samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t = float(i) / rate
		var wave = sin(TAU * frequency * t) * 0.7 + sin(TAU * frequency * 2.0 * t) * 0.2
		var env = exp(-t * 12.0)
		data[i] = int(clamp((wave * env) * 16.0 + 128.0, 0.0, 255.0))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav



func _synthesize_bow() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.14
	var samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t = float(i) / rate
		var freq = lerp(500.0, 200.0, t / duration)
		var wave = sin(TAU * freq * t)
		var env = (1.0 - (t / duration)) * exp(-t * 10.0)
		data[i] = int(clamp((wave * env) * 14.0 + 128.0, 0.0, 255.0))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav



func _synthesize_slash() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.15
	var samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t = float(i) / rate
		var noise = randf_range(-0.4, 0.4)
		var env = sin((t / duration) * PI) * exp(-t * 8.0)
		data[i] = int(clamp((noise * env) * 14.0 + 128.0, 0.0, 255.0))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav



func _synthesize_hit() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.06
	var samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t = float(i) / rate
		var wave = sin(TAU * 140.0 * t)
		var env = 1.0 - (t / duration)
		data[i] = int(clamp((wave * env) * 12.0 + 128.0, 0.0, 255.0))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav



func _synthesize_death() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.22
	var samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t = float(i) / rate
		var freq = lerp(300.0, 70.0, t / duration)
		var wave = sin(TAU * freq * t)
		var env = 1.0 - (t / duration)
		data[i] = int(clamp((wave * env) * 14.0 + 128.0, 0.0, 255.0))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav



func _synthesize_hurt() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.18
	var samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t = float(i) / rate
		var freq = lerp(150.0, 60.0, t / duration)
		var wave = sin(TAU * freq * t)
		var env = exp(-t * 10.0)
		data[i] = int(clamp((wave * env) * 15.0 + 128.0, 0.0, 255.0))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav



func _synthesize_laser() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.26
	var samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t = float(i) / rate
		var freq = lerp(880.0, 180.0, t / duration)
		var wave = sin(TAU * freq * t) * 0.7 + sin(TAU * freq * 0.5 * t) * 0.3
		var env = exp(-t * 8.0)
		data[i] = int(clamp((wave * env) * 15.0 + 128.0, 0.0, 255.0))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav



func _synthesize_upgrade() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.32
	var samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t = float(i) / rate
		var freq = 523.25 if t < 0.1 else (659.25 if t < 0.2 else 783.99)
		var wave = sin(TAU * freq * t)
		var env = 1.0 - (t / duration)
		data[i] = int(clamp((wave * env) * 16.0 + 128.0, 0.0, 255.0))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav



func _synthesize_victory() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.55
	var samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t = float(i) / rate
		var freq = 440.0 if t < 0.12 else (554.37 if t < 0.25 else (659.25 if t < 0.38 else 880.0))
		var wave = sin(TAU * freq * t) * 0.8 + sin(TAU * freq * 2.0 * t) * 0.2
		var env = 1.0 - (t / duration) * 0.7
		data[i] = int(clamp((wave * env) * 16.0 + 128.0, 0.0, 255.0))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav


func _synthesize_boss_voice() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.05
	var samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t = float(i) / rate
		# Onda grave profunda con timbre arcade característico de Undertale
		var freq = 98.0
		var square = 1.0 if sin(TAU * freq * t) > 0.0 else -1.0
		var wave = square * 0.7 + sin(TAU * freq * 0.5 * t) * 0.3
		var env = exp(-t * 26.0)
		data[i] = int(clamp((wave * env) * 22.0 + 128.0, 0.0, 255.0))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

func _synthesize_gore_splat() -> AudioStreamWAV:
	var rate = 11025
	var duration = 0.12
	var samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t = float(i) / rate
		var bass = sin(TAU * lerp(160.0, 40.0, t / duration) * t) * 0.7
		var noise = randf_range(-1.0, 1.0) * exp(-t * 30.0) * 0.6
		var squish = sin(TAU * lerp(350.0, 80.0, t / duration) * t) * exp(-t * 20.0) * 0.4
		var env = exp(-t * 16.0)
		var wave = (bass + noise + squish) * env
		data[i] = int(clamp(wave * 26.0 + 128.0, 0.0, 255.0))
	var s_wav = AudioStreamWAV.new()
	s_wav.format = AudioStreamWAV.FORMAT_8_BITS
	s_wav.mix_rate = rate
	s_wav.data = data
	return s_wav

func _synthesize_gib_explosion() -> AudioStreamWAV:
	var rate = 11025
	var duration = 0.28
	var samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(samples)
	for i in range(samples):
		var t = float(i) / rate
		var sub_bass = sin(TAU * lerp(90.0, 25.0, t / duration) * t) * 0.9
		var crunch_noise = randf_range(-1.0, 1.0) * (exp(-t * 12.0) * 0.8)
		var rip_wave = sin(TAU * lerp(450.0, 50.0, t / duration) * t) * (exp(-t * 18.0) * 0.5)
		var env = 1.0 - (t / duration)
		var wave = (sub_bass + crunch_noise + rip_wave) * env
		data[i] = int(clamp(wave * 30.0 + 128.0, 0.0, 255.0))
	var e_wav = AudioStreamWAV.new()
	e_wav.format = AudioStreamWAV.FORMAT_8_BITS
	e_wav.mix_rate = rate
	e_wav.data = data
	return e_wav
