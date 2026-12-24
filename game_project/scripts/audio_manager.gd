class_name AudioManager
extends Node

var bgm_player: AudioStreamPlayer
var amb_player: AudioStreamPlayer
var voice_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []

var master_vol: float = 0.85
var bgm_vol: float = 0.65
var sfx_vol: float = 0.85

var _bgm_cache: Dictionary = {}
var _sfx_cache: Dictionary = {}
var _voice_cache: Dictionary = {}
var _current_bgm: String = ""


func _ready() -> void:
	bgm_player = AudioStreamPlayer.new()
	add_child(bgm_player)
	amb_player = AudioStreamPlayer.new()
	add_child(amb_player)
	voice_player = AudioStreamPlayer.new()
	add_child(voice_player)
	for i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx_players.append(p)
	_apply_volumes()


func set_volumes(master: float, bgm: float, sfx: float) -> void:
	master_vol = clampf(master, 0.0, 1.0)
	bgm_vol = clampf(bgm, 0.0, 1.0)
	sfx_vol = clampf(sfx, 0.0, 1.0)
	_apply_volumes()


func _apply_volumes() -> void:
	var m_db := _lin_to_db(master_vol)
	bgm_player.volume_db = m_db + _lin_to_db(bgm_vol)
	amb_player.volume_db = m_db + _lin_to_db(bgm_vol * 0.75)
	var s_db := m_db + _lin_to_db(sfx_vol)
	voice_player.volume_db = s_db + 2.0
	for p in sfx_players:
		p.volume_db = s_db


func _lin_to_db(v: float) -> float:
	if v <= 0.001:
		return -80.0
	return linear_to_db(v)


func play_ambient(filename: String = "AMB_01_UrbanVillage_AC_Hum.wav") -> void:
	var path := "res://resources/audio/ambient/" + filename
	if not ResourceLoader.exists(path):
		return
	var stream := ResourceLoader.load(path)
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	amb_player.stream = stream
	amb_player.play()


func play_bgm(filename: String, loop: bool = true) -> void:
	if _current_bgm == filename and bgm_player.playing:
		return
	_current_bgm = filename
	if not _bgm_cache.has(filename):
		var path := "res://resources/audio/bgm/" + filename
		if not ResourceLoader.exists(path):
			return
		var s = ResourceLoader.load(path)
		if s is AudioStreamWAV and loop:
			s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		_bgm_cache[filename] = s
	bgm_player.stream = _bgm_cache[filename]
	bgm_player.play()


func play_sfx(filename: String, pitch_scale: float = 1.0) -> void:
	if not _sfx_cache.has(filename):
		var path := "res://resources/audio/sfx/" + filename
		if not ResourceLoader.exists(path):
			return
		_sfx_cache[filename] = ResourceLoader.load(path)
	var target: AudioStreamPlayer = sfx_players[0]
	for p in sfx_players:
		if not p.playing:
			target = p
			break
	target.stream = _sfx_cache[filename]
	target.pitch_scale = pitch_scale
	target.play()


func play_voice(rel_path: String) -> void:
	if not _voice_cache.has(rel_path):
		var path := "res://resources/audio/voices/generated_voices/" + rel_path
		if not ResourceLoader.exists(path):
			return
		_voice_cache[rel_path] = ResourceLoader.load(path)
	voice_player.stream = _voice_cache[rel_path]
	voice_player.play()
