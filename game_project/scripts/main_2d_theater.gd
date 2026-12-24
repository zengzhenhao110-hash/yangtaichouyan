extends Node2D

# ---------------------------------------------------------------------------
# 《阳台论道：这根烟有点狂》 第 1 关：电影级 2.5D 动态剧场版
# ---------------------------------------------------------------------------

var data_mgr: GameData
var audio_mgr: AudioManager

# 镜头与 2.5D 三层视差
var camera: Camera2D
var cam_base_pos := Vector2(640.0, 360.0)
var target_cam_zoom := 1.0
var cam_shake := 0.0
var mouse_norm := Vector2.ZERO # -1..1

var layer_bg: Node2D
var layer_npc: Node2D
var layer_hands: Node2D
var layer_fx: Node2D

var bg_parallax_pivot: Node2D
var bg_anim_pivot: Node2D

# 背景层元素
var bg_sprite: Sprite2D
var door_warm_glow: Sprite2D
var door_shadow_poly: Polygon2D
var door_alert_glow: Sprite2D
var night_fogs: Array[Dictionary] = []

# 窗外手搓土火箭
var rocket_root: Node2D
var rocket_flame: Polygon2D
var rocket_smoke: CPUParticles2D
var rocket_launched := false
var rocket_launching := false
var rocket_vel_y := 0.0

# 中景阿强（视差层 + 动画层 + 双层立绘 Crossfade）
var aq_parallax_pivot: Node2D
var aq_anim_pivot: Node2D
var aqiang_sprite_prev: Sprite2D
var aqiang_sprite_main: Sprite2D
var aqiang_warm_glow: Sprite2D
var aqiang_cpu_smoke: CPUParticles2D
var aqiang_base_pos := Vector2(585.0, 445.0)
var aq_state := "idle" # idle / speak / doubt / cough / shock / cpu_burn
var aq_state_timer := 0.0
var aq_fade_tween: Tween
var aq_act_tween: Tween
var aq_bounce_scale := Vector2.ONE

var tex_aq_idle: Texture2D
var tex_aq_doubt: Texture2D
var tex_aq_shock: Texture2D
var tex_aq_cpu: Texture2D

# 前景双手与贴图（视差层 + 动画层完全解耦）
var rh_parallax_pivot: Node2D
var rh_anim_pivot: Node2D
var right_hand_sprite: Sprite2D
var right_idle_pos := Vector2(1060.0, 560.0)
var ember_anchor: Node2D
var ember_glow: Sprite2D
var finger_warm_glow: Sprite2D
var cig_smoke_particles: CPUParticles2D
var ash_bar_visual: ColorRect
var healthy_lollipop: Node2D

var lh_parallax_pivot: Node2D
var lh_anim_pivot: Node2D
var left_hand_sprite: Sprite2D
var left_hidden_pos := Vector2(-160.0, 880.0)
var zippo_flame_anchor: Node2D
var zippo_flame_glow: Sprite2D
var watch_star_anchor: Node2D
var water_spout_anchor: Node2D
var water_particles: CPUParticles2D

var tex_rh_hold: Texture2D
var tex_rh_flick: Texture2D
var tex_lh_zippo: Texture2D
var tex_lh_water: Texture2D
var tex_ring: Texture2D
var tex_wisp: Texture2D
var tex_glow_soft: Texture2D

var hand_state := "idle" # idle / lighting / inhaling / exhaling / flicking / stealth
var hand_tween: Tween
var hit_stop_timer := 0.0

# 2D 飞行特效与互动气泡
var doubt_bubbles: Array[Dictionary] = []
var flying_rings: Array[Dictionary] = []
var falling_ash_bits: Array[Dictionary] = []
var door_smoke_blobs: Array[Dictionary] = []
var ac_water_drop: Dictionary = {"active": false, "warn": 0.0, "pos": Vector2.ZERO, "node": null, "line": null}

# 游戏进度与核心数值
var in_main_menu := true
var tutorial_active := false
var tutorial_step := 1
var cheatsheet_visible := true

var match_elapsed := 0.0
var act_index := 1
const ACT_GOALS := [800, 1800, 3000]
var cig_lit := false
var cig_burn := 0.0
var cig_duration := 115.0

var brag_score := 0
var suspicion := 6.0
var suspicion_freeze_timer := 0.0

var aura := 2
var max_aura := 6
var smoke_ring_charges := 1

var is_inhaling := false
var inhale_t := 0.0
var lmb_pressed_valid := false
var lmb_was_down := false
var _test_force_inhale := false
var inhale_bar_tween: Tween
var lighting_glow_level := 0.0
var display_brag_val := 0.0
var display_suspicion_val := 6.0
var ash_mm := 0.0
var ash_drop_limit := 23.0
var perfect_flicks := 0
var ash_drops := 0
var next_bubble_time := 8.0
var next_drip_time := 32.0
var next_door_time := 64.0
var door_crisis_active := false
var door_crisis_timer := 0.0
var door_crisis_count := 0

# 连招与《小丑牌》结算
var hand_cards: Array[Dictionary] = []
var last_faction := ""
var prev_last_faction := ""
var combo_streak := 0
var sigma_timer := 0.0
var no_suspicion_turns := 0

# 天赋
var active_talents: Array[String] = []
var talent_watch_glint := false
var talent_iron_lung := false
var talent_wind_palm := false
var talent_social_aura := false
var talent_abstract_king := false

# 质询特写与弹窗
var quiz_50_done := false
var quiz_80_done := false
var quiz_active := false
var quiz_timer := 0.0
var quiz_ring_hits := 0
var talent_modal_active := false
var game_over := false
var ending_countdown := -1.0
var healthy_mode := false

# UI 节点
var ui_layer: CanvasLayer
var root_ctrl: Control
var hud_root: Control
var float_layer: Control
var vignette_rect: ColorRect
var warm_flash_rect: ColorRect
var sigma_border: Panel
var sigma_style: StyleBoxFlat
var speed_lines_ctrl: Control

var lbl_act: Label
var lbl_combo: Label
var lbl_brag: Label
var bar_brag: ProgressBar
var lbl_suspicion: Label
var bar_suspicion: ProgressBar
var lbl_aura: Label
var lbl_alert: Label

var bubble_panel: PanelContainer
var lbl_bubble: Label
var bubble_timer := 0.0

var tutorial_panel: PanelContainer
var lbl_tutorial: Label
var cheatsheet_panel: PanelContainer
var cheatsheet_mini_panel: PanelContainer

var balatro_panel: PanelContainer
var balatro_lbl: Label
var balatro_sticker: Label

var inhale_bar_root: Control
var inhale_track: Control
var inhale_progress_fill: ColorRect
var inhale_cursor: ColorRect
const INHALE_BAR_W := 206.0
const INHALE_CURSOR_W := 6.0

var cards_hbox: HBoxContainer
var main_menu_overlay: ColorRect
var modal_overlay: ColorRect
var howto_panel: PanelContainer
var quiz_panel: PanelContainer
var quiz_lbl_q: Label
var quiz_lbl_time: Label
var talent_panel: PanelContainer
var talent_btns: Array[Button] = []
var talent_choices: Array[Dictionary] = []
var settings_panel: PanelContainer
var result_panel: PanelContainer
var result_lbl: RichTextLabel
var result_stamp: Label

var _self_test_mode := false
var _capture_mode := false
var _capture_timer := 0.0

const NIGHT_TINT := Color(0.86, 0.89, 0.96, 1.0)
const DOUBT_LINES := [
	"月薪三千还装？",
	"这房咱俩合租的吧？",
	"昨晚还找我借50呢！",
	"外卖不都凑满减吗？",
	"真有这实力早搬走了",
	"我怎么不太信呢？",
]


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	for a in OS.get_cmdline_args():
		args.append(a)
	if "--self-test" in args:
		_self_test_mode = true
	if "--capture-preview" in args:
		_capture_mode = true

	data_mgr = GameData.new()
	data_mgr.load_all()

	audio_mgr = AudioManager.new()
	add_child(audio_mgr)

	_load_textures()
	_build_2d_stage()
	_build_ui()
	_draw_initial_hand()
	_refresh_ui()

	if _self_test_mode:
		_run_self_test_and_capture()
	elif _capture_mode:
		_setup_clean_preview()
	else:
		audio_mgr.play_ambient("AMB_01_UrbanVillage_AC_Hum.wav")
		audio_mgr.play_bgm("BGM_01_ChillNight_LoFi.wav", true)
		_enter_main_menu()


# ---------------------------------------------------------------------------
# 1. 加载 2D 高清资源 & 搭建三层视差舞台
# ---------------------------------------------------------------------------
func _load_textures() -> void:
	tex_aq_idle = ResourceLoader.load("res://resources/upgrade_lv1/AQiang_01_Idle_Smile.png") as Texture2D
	tex_aq_doubt = ResourceLoader.load("res://resources/upgrade_lv1/AQiang_02_Doubt_Squint.png") as Texture2D
	tex_aq_shock = ResourceLoader.load("res://resources/upgrade_lv1/AQiang_03_Shock_Awe.png") as Texture2D
	tex_aq_cpu = ResourceLoader.load("res://resources/upgrade_lv1/AQiang_04_CPU_Burned.png") as Texture2D

	tex_rh_hold = ResourceLoader.load("res://resources/upgrade_lv1/FP_RightHand_HoldCig.png") as Texture2D
	tex_rh_flick = ResourceLoader.load("res://resources/upgrade_lv1/FP_RightHand_FlickAsh.png") as Texture2D
	tex_lh_zippo = ResourceLoader.load("res://resources/upgrade_lv1/FP_LeftHand_Zippo_Watch.png") as Texture2D
	tex_lh_water = ResourceLoader.load("res://resources/upgrade_lv1/FP_LeftHand_WateringCan.png") as Texture2D

	tex_ring = ResourceLoader.load("res://resources/upgrade_lv1/FX_Smoke_Ring.png") as Texture2D
	tex_wisp = ResourceLoader.load("res://resources/upgrade_lv1/FX_Smoke_Wisp.png") as Texture2D
	tex_glow_soft = _make_radial_glow_tex()


func _make_radial_glow_tex() -> GradientTexture2D:
	var gt := GradientTexture2D.new()
	gt.width = 256
	gt.height = 256
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	g.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	gt.gradient = g
	return gt


func _make_add_mat() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m


func _build_2d_stage() -> void:
	camera = Camera2D.new()
	camera.position = cam_base_pos
	camera.enabled = true
	add_child(camera)

	# Layer 1: 远景/背景层（外层视差 + 内层动画）
	layer_bg = Node2D.new()
	layer_bg.z_index = 0
	add_child(layer_bg)

	bg_parallax_pivot = Node2D.new()
	layer_bg.add_child(bg_parallax_pivot)
	bg_anim_pivot = Node2D.new()
	bg_parallax_pivot.add_child(bg_anim_pivot)

	bg_sprite = Sprite2D.new()
	bg_sprite.texture = ResourceLoader.load("res://resources/art/scenes/scene01_urban_village.jpeg") as Texture2D
	bg_sprite.position = Vector2(640.0, 360.0)
	var bg_sc := (1280.0 / 2688.0) * 1.10
	bg_sprite.scale = Vector2(bg_sc, bg_sc)
	bg_anim_pivot.add_child(bg_sprite)

	# 左门暖黄摇曳灯光
	door_warm_glow = Sprite2D.new()
	door_warm_glow.texture = tex_glow_soft
	door_warm_glow.material = _make_add_mat()
	door_warm_glow.position = Vector2(210.0, 355.0)
	door_warm_glow.scale = Vector2(1.9, 2.7)
	door_warm_glow.modulate = Color(1.0, 0.68, 0.25, 0.28)
	bg_anim_pivot.add_child(door_warm_glow)

	# 左门查岗黑影剪影 + 红光
	door_shadow_poly = Polygon2D.new()
	door_shadow_poly.polygon = PackedVector2Array([
		Vector2(-34, -135), Vector2(34, -135), Vector2(46, -40), Vector2(56, 175), Vector2(-52, 175), Vector2(-42, -40)
	])
	door_shadow_poly.color = Color(0.03, 0.03, 0.05, 0.92)
	door_shadow_poly.position = Vector2(165.0, 420.0)
	door_shadow_poly.visible = false
	bg_anim_pivot.add_child(door_shadow_poly)

	door_alert_glow = Sprite2D.new()
	door_alert_glow.texture = tex_glow_soft
	door_alert_glow.material = _make_add_mat()
	door_alert_glow.position = Vector2(195.0, 360.0)
	door_alert_glow.scale = Vector2(2.0, 2.8)
	door_alert_glow.modulate = Color(1.0, 0.20, 0.15, 0.0)
	bg_anim_pivot.add_child(door_alert_glow)

	# 窗外流动夜雾
	for i in range(4):
		var fog := Sprite2D.new()
		fog.texture = tex_wisp
		fog.position = Vector2(760.0 + i * 130.0, 210.0 + (i % 2) * 140.0)
		fog.scale = Vector2(1.6, 1.1)
		fog.modulate = Color(0.32, 0.56, 0.78, 0.14)
		bg_anim_pivot.add_child(fog)
		night_fogs.append({"node": fog, "speed": 14.0 + i * 4.0, "base_y": fog.position.y})

	# 窗外手搓土火箭（藏于右侧楼缝）
	_build_2d_rocket()

	# Layer 2: 中景人物层（阿强：外层视差 + 内层动画 + 双层立绘淡入）
	layer_npc = Node2D.new()
	layer_npc.z_index = 10
	add_child(layer_npc)

	aq_parallax_pivot = Node2D.new()
	layer_npc.add_child(aq_parallax_pivot)

	aq_anim_pivot = Node2D.new()
	aq_anim_pivot.position = aqiang_base_pos
	aq_parallax_pivot.add_child(aq_anim_pivot)

	aqiang_sprite_prev = Sprite2D.new()
	aqiang_sprite_prev.texture = tex_aq_idle
	aqiang_sprite_prev.scale = Vector2(0.49, 0.49)
	aqiang_sprite_prev.modulate = NIGHT_TINT
	aqiang_sprite_prev.visible = false
	aqiang_sprite_prev.z_index = -1
	aq_anim_pivot.add_child(aqiang_sprite_prev)

	aqiang_sprite_main = Sprite2D.new()
	aqiang_sprite_main.texture = tex_aq_idle
	aqiang_sprite_main.scale = Vector2(0.49, 0.49)
	aqiang_sprite_main.modulate = NIGHT_TINT
	aq_anim_pivot.add_child(aqiang_sprite_main)

	aqiang_warm_glow = Sprite2D.new()
	aqiang_warm_glow.texture = tex_glow_soft
	aqiang_warm_glow.material = _make_add_mat()
	aqiang_warm_glow.position = Vector2(28.0, -70.0)
	aqiang_warm_glow.scale = Vector2(1.55, 1.85)
	aqiang_warm_glow.modulate = Color(1.0, 0.55, 0.18, 0.0)
	aq_anim_pivot.add_child(aqiang_warm_glow)

	aqiang_cpu_smoke = CPUParticles2D.new()
	aqiang_cpu_smoke.position = Vector2(0.0, -235.0)
	aqiang_cpu_smoke.texture = tex_wisp
	aqiang_cpu_smoke.amount = 16
	aqiang_cpu_smoke.lifetime = 1.4
	aqiang_cpu_smoke.direction = Vector2(0, -1)
	aqiang_cpu_smoke.spread = 28.0
	aqiang_cpu_smoke.gravity = Vector2(12, -28)
	aqiang_cpu_smoke.initial_velocity_min = 32.0
	aqiang_cpu_smoke.initial_velocity_max = 65.0
	aqiang_cpu_smoke.scale_amount_min = 0.18
	aqiang_cpu_smoke.scale_amount_max = 0.42
	aqiang_cpu_smoke.color = Color(0.88, 0.92, 0.98, 0.45)
	aqiang_cpu_smoke.emitting = false
	aq_anim_pivot.add_child(aqiang_cpu_smoke)

	# Layer 3: 特效层（气泡/烟圈/碎灰/水滴）
	layer_fx = Node2D.new()
	layer_fx.z_index = 20
	add_child(layer_fx)

	# 空调水滴节点
	var drop_poly := Polygon2D.new()
	drop_poly.polygon = PackedVector2Array([Vector2(0, -12), Vector2(8, 2), Vector2(0, 12), Vector2(-8, 2)])
	drop_poly.color = Color(0.45, 0.90, 1.0, 0.95)
	drop_poly.visible = false
	layer_fx.add_child(drop_poly)
	var drop_line := Line2D.new()
	drop_line.width = 2.0
	drop_line.default_color = Color(0.45, 0.88, 1.0, 0.45)
	drop_line.visible = false
	layer_fx.add_child(drop_line)
	ac_water_drop["node"] = drop_poly
	ac_water_drop["line"] = drop_line

	# Layer 4: 前景双手层（外层视差 + 内层动画完全解耦）
	layer_hands = Node2D.new()
	layer_hands.z_index = 30
	add_child(layer_hands)

	# 左手（Zippo + 金表 / 浇花壶）
	lh_parallax_pivot = Node2D.new()
	layer_hands.add_child(lh_parallax_pivot)

	lh_anim_pivot = Node2D.new()
	lh_anim_pivot.position = left_hidden_pos
	lh_anim_pivot.scale = Vector2(0.50, 0.50)
	lh_parallax_pivot.add_child(lh_anim_pivot)

	left_hand_sprite = Sprite2D.new()
	left_hand_sprite.texture = tex_lh_zippo
	left_hand_sprite.modulate = NIGHT_TINT
	lh_anim_pivot.add_child(left_hand_sprite)

	zippo_flame_anchor = Node2D.new()
	zippo_flame_anchor.position = Vector2(95.0, -269.0)
	zippo_flame_anchor.visible = false
	lh_anim_pivot.add_child(zippo_flame_anchor)

	zippo_flame_glow = Sprite2D.new()
	zippo_flame_glow.texture = tex_glow_soft
	zippo_flame_glow.material = _make_add_mat()
	zippo_flame_glow.scale = Vector2(1.4, 1.4)
	zippo_flame_glow.modulate = Color(1.0, 0.62, 0.16, 0.90)
	zippo_flame_anchor.add_child(zippo_flame_glow)

	watch_star_anchor = Node2D.new()
	watch_star_anchor.position = Vector2(-150.0, 155.0)
	watch_star_anchor.visible = false
	lh_anim_pivot.add_child(watch_star_anchor)
	var star := Polygon2D.new()
	star.polygon = PackedVector2Array([
		Vector2(0, -48), Vector2(10, -10), Vector2(48, 0), Vector2(10, 10),
		Vector2(0, 48), Vector2(-10, 10), Vector2(-48, 0), Vector2(-10, -10)
	])
	star.color = Color(1.0, 0.92, 0.45, 0.95)
	star.material = _make_add_mat()
	watch_star_anchor.add_child(star)

	water_spout_anchor = Node2D.new()
	water_spout_anchor.position = Vector2(360.0, -50.0)
	lh_anim_pivot.add_child(water_spout_anchor)

	water_particles = CPUParticles2D.new()
	water_particles.amount = 32
	water_particles.lifetime = 0.55
	water_particles.direction = Vector2(0.8, 0.6)
	water_particles.spread = 16.0
	water_particles.gravity = Vector2(0, 620)
	water_particles.initial_velocity_min = 240.0
	water_particles.initial_velocity_max = 380.0
	water_particles.scale_amount_min = 5.0
	water_particles.scale_amount_max = 10.0
	water_particles.color = Color(0.55, 0.88, 1.0, 0.80)
	water_particles.emitting = false
	water_spout_anchor.add_child(water_particles)

	# 右手（夹烟 / 弹灰）
	rh_parallax_pivot = Node2D.new()
	layer_hands.add_child(rh_parallax_pivot)

	rh_anim_pivot = Node2D.new()
	rh_anim_pivot.position = right_idle_pos
	rh_anim_pivot.scale = Vector2(0.50, 0.50)
	rh_parallax_pivot.add_child(rh_anim_pivot)

	right_hand_sprite = Sprite2D.new()
	right_hand_sprite.texture = tex_rh_hold
	right_hand_sprite.modulate = NIGHT_TINT
	rh_anim_pivot.add_child(right_hand_sprite)

	# 精准烟头火星锚点 (对应 1152x864 原图火星像素 298,442 -> 相对中心 -278, +10)
	ember_anchor = Node2D.new()
	ember_anchor.position = Vector2(-278.0, 10.0)
	rh_anim_pivot.add_child(ember_anchor)

	ember_glow = Sprite2D.new()
	ember_glow.texture = tex_glow_soft
	ember_glow.material = _make_add_mat()
	ember_glow.scale = Vector2(0.45, 0.45)
	ember_glow.modulate = Color(1.0, 0.36, 0.08, 0.0)
	ember_anchor.add_child(ember_glow)

	finger_warm_glow = Sprite2D.new()
	finger_warm_glow.texture = tex_glow_soft
	finger_warm_glow.material = _make_add_mat()
	finger_warm_glow.position = Vector2(165.0, 12.0)
	finger_warm_glow.scale = Vector2(1.4, 1.2)
	finger_warm_glow.modulate = Color(1.0, 0.50, 0.14, 0.0)
	ember_anchor.add_child(finger_warm_glow)

	ash_bar_visual = ColorRect.new()
	ash_bar_visual.position = Vector2(-10.0, -5.0)
	ash_bar_visual.size = Vector2(0.0, 10.0)
	ash_bar_visual.color = Color(0.75, 0.75, 0.78, 0.88)
	ash_bar_visual.visible = false
	ember_anchor.add_child(ash_bar_visual)

	cig_smoke_particles = CPUParticles2D.new()
	cig_smoke_particles.texture = tex_wisp
	cig_smoke_particles.amount = 14
	cig_smoke_particles.lifetime = 1.9
	cig_smoke_particles.direction = Vector2(0.0, -1.0)
	cig_smoke_particles.spread = 20.0
	cig_smoke_particles.gravity = Vector2(18.0, -35.0)
	cig_smoke_particles.initial_velocity_min = 42.0
	cig_smoke_particles.initial_velocity_max = 82.0
	cig_smoke_particles.angular_velocity_min = -45.0
	cig_smoke_particles.angular_velocity_max = 45.0
	cig_smoke_particles.scale_amount_min = 0.22
	cig_smoke_particles.scale_amount_max = 0.58
	cig_smoke_particles.color = Color(0.86, 0.92, 0.98, 0.36)
	cig_smoke_particles.emitting = false
	ember_anchor.add_child(cig_smoke_particles)

	healthy_lollipop = Node2D.new()
	healthy_lollipop.visible = false
	var candy := Polygon2D.new()
	var pts: Array[Vector2] = []
	for k in range(16):
		var a := (TAU * k) / 16.0
		pts.append(Vector2(cos(a) * 26.0, sin(a) * 26.0))
	candy.polygon = PackedVector2Array(pts)
	candy.color = Color(1.0, 0.38, 0.58, 1.0)
	healthy_lollipop.add_child(candy)
	ember_anchor.add_child(healthy_lollipop)


func _build_2d_rocket() -> void:
	rocket_root = Node2D.new()
	rocket_root.position = Vector2(775.0, 620.0)
	rocket_root.visible = false
	bg_anim_pivot.add_child(rocket_root)

	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([Vector2(0, -64), Vector2(15, -24), Vector2(15, 38), Vector2(-15, 38), Vector2(-15, -24)])
	body.color = Color(0.88, 0.86, 0.80)
	rocket_root.add_child(body)

	var cone := Polygon2D.new()
	cone.polygon = PackedVector2Array([Vector2(0, -76), Vector2(15, -24), Vector2(-15, -24)])
	cone.color = Color(0.95, 0.26, 0.22)
	rocket_root.add_child(cone)

	# 透明胶带捆绑条
	for yy in [-8.0, 14.0]:
		var tape := ColorRect.new()
		tape.position = Vector2(-16.0, yy)
		tape.size = Vector2(32.0, 8.0)
		tape.color = Color(0.85, 0.94, 1.0, 0.55)
		rocket_root.add_child(tape)

	rocket_flame = Polygon2D.new()
	rocket_flame.polygon = PackedVector2Array([Vector2(-12, 38), Vector2(12, 38), Vector2(0, 118)])
	rocket_flame.color = Color(1.0, 0.62, 0.14, 0.96)
	rocket_flame.material = _make_add_mat()
	rocket_root.add_child(rocket_flame)

	rocket_smoke = CPUParticles2D.new()
	rocket_smoke.position = Vector2(0, 48)
	rocket_smoke.texture = tex_wisp
	rocket_smoke.amount = 36
	rocket_smoke.lifetime = 1.2
	rocket_smoke.direction = Vector2(0, 1)
	rocket_smoke.spread = 32.0
	rocket_smoke.initial_velocity_min = 90.0
	rocket_smoke.initial_velocity_max = 180.0
	rocket_smoke.scale_amount_min = 0.25
	rocket_smoke.scale_amount_max = 0.72
	rocket_smoke.color = Color(1.0, 0.85, 0.68, 0.55)
	rocket_root.add_child(rocket_smoke)


# ---------------------------------------------------------------------------
# 2. UI：主菜单 + 图文玩法 + 5步教学 + 左侧小抄 + 《小丑牌》跳分条 + 印章结算
# ---------------------------------------------------------------------------
func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 10
	add_child(ui_layer)

	root_ctrl = Control.new()
	root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var theme := Theme.new()
	var font_res := ResourceLoader.load("res://resources/fonts/Deng.ttf") as Font
	if font_res:
		theme.default_font = font_res
	theme.default_font_size = 15
	root_ctrl.theme = theme
	ui_layer.add_child(root_ctrl)

	# 深吸暖红暗角
	vignette_rect = ColorRect.new()
	vignette_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette_rect.color = Color(0.55, 0.10, 0.04, 0.0)
	vignette_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(vignette_rect)

	# 点火暖闪
	warm_flash_rect = ColorRect.new()
	warm_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	warm_flash_rect.color = Color(1.0, 0.62, 0.20, 0.0)
	warm_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(warm_flash_rect)

	# 雷霆嘉豪紫金电光边框
	sigma_border = Panel.new()
	sigma_border.set_anchors_preset(Control.PRESET_FULL_RECT)
	sigma_style = StyleBoxFlat.new()
	sigma_style.bg_color = Color(0, 0, 0, 0)
	sigma_style.border_color = Color(0.85, 0.35, 1.0, 0.0)
	sigma_style.set_border_width_all(8)
	sigma_border.add_theme_stylebox_override("panel", sigma_style)
	sigma_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(sigma_border)

	# 漫画速度线（《逆转裁判》质询特写用）
	speed_lines_ctrl = Control.new()
	speed_lines_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	speed_lines_ctrl.visible = false
	speed_lines_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speed_lines_ctrl.draw.connect(_draw_speed_lines)
	root_ctrl.add_child(speed_lines_ctrl)

	hud_root = Control.new()
	hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(hud_root)

	float_layer = Control.new()
	float_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	float_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(float_layer)

	# 顶栏 HUD（非按钮节点全部 MOUSE_FILTER_IGNORE，防止误吃鼠标长按事件）
	var top_bar := PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 14
	top_bar.offset_top = 8
	top_bar.offset_right = -14
	top_bar.offset_bottom = 72
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.06, 0.11, 0.84), Color(0.32, 0.56, 0.82, 0.65), 8, 8))
	hud_root.add_child(top_bar)

	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 12)
	th.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(th)

	var v1 := VBoxContainer.new()
	v1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	th.add_child(v1)
	lbl_act = Label.new()
	lbl_act.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v1.add_child(lbl_act)
	lbl_combo = Label.new()
	lbl_combo.add_theme_color_override("font_color", Color(1.0, 0.84, 0.28))
	lbl_combo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v1.add_child(lbl_combo)

	var v2 := VBoxContainer.new()
	v2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	th.add_child(v2)
	lbl_brag = Label.new()
	lbl_brag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v2.add_child(lbl_brag)
	bar_brag = ProgressBar.new()
	bar_brag.custom_minimum_size = Vector2(160, 16)
	bar_brag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var brag_bg := StyleBoxFlat.new()
	brag_bg.bg_color = Color(0.08, 0.10, 0.16, 0.92)
	brag_bg.set_corner_radius_all(4)
	var brag_fg := StyleBoxFlat.new()
	brag_fg.bg_color = Color(1.0, 0.82, 0.18, 1.0)
	brag_fg.set_corner_radius_all(4)
	bar_brag.add_theme_stylebox_override("background", brag_bg)
	bar_brag.add_theme_stylebox_override("fill", brag_fg)
	bar_brag.add_theme_color_override("font_color", Color(0.08, 0.05, 0.02))
	v2.add_child(bar_brag)

	var v3 := VBoxContainer.new()
	v3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	th.add_child(v3)
	lbl_suspicion = Label.new()
	lbl_suspicion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v3.add_child(lbl_suspicion)
	bar_suspicion = ProgressBar.new()
	bar_suspicion.max_value = 100
	bar_suspicion.custom_minimum_size = Vector2(150, 16)
	bar_suspicion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var susp_bg := StyleBoxFlat.new()
	susp_bg.bg_color = Color(0.10, 0.06, 0.08, 0.92)
	susp_bg.set_corner_radius_all(4)
	var susp_fg := StyleBoxFlat.new()
	susp_fg.bg_color = Color(1.0, 0.24, 0.24, 1.0)
	susp_fg.set_corner_radius_all(4)
	bar_suspicion.add_theme_stylebox_override("background", susp_bg)
	bar_suspicion.add_theme_stylebox_override("fill", susp_fg)
	bar_suspicion.add_theme_color_override("font_color", Color(1.0, 0.96, 0.96))
	v3.add_child(bar_suspicion)

	var v4 := HBoxContainer.new()
	v4.add_theme_constant_override("separation", 8)
	v4.mouse_filter = Control.MOUSE_FILTER_IGNORE
	th.add_child(v4)
	lbl_aura = Label.new()
	lbl_aura.add_theme_color_override("font_color", Color(0.45, 0.92, 1.0))
	lbl_aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v4.add_child(lbl_aura)

	var btn_help := Button.new()
	btn_help.text = "? 玩法"
	btn_help.focus_mode = Control.FOCUS_NONE
	btn_help.add_theme_stylebox_override("normal", _make_box_style(Color(0.08, 0.16, 0.24, 0.92), Color(1.0, 0.82, 0.25, 0.92), 6, 6))
	btn_help.add_theme_color_override("font_color", Color(1.0, 0.92, 0.55))
	btn_help.pressed.connect(func():
		if is_inhaling:
			_release_inhale(true)
		howto_panel.visible = true
		modal_overlay.visible = true
	)
	v4.add_child(btn_help)

	var btn_set := Button.new()
	btn_set.text = "设置"
	btn_set.focus_mode = Control.FOCUS_NONE
	btn_set.pressed.connect(func():
		if is_inhaling:
			_release_inhale(true)
		settings_panel.visible = true
		modal_overlay.visible = true
	)
	v4.add_child(btn_set)

	# 顶部 5 步教学条
	tutorial_panel = PanelContainer.new()
	tutorial_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	tutorial_panel.offset_left = 155
	tutorial_panel.offset_right = -155
	tutorial_panel.offset_top = 76
	tutorial_panel.offset_bottom = 120
	tutorial_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tutorial_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.14, 0.10, 0.03, 0.92), Color(1.0, 0.82, 0.22, 0.98), 8, 8))
	hud_root.add_child(tutorial_panel)
	var tut_hb := HBoxContainer.new()
	tut_hb.add_theme_constant_override("separation", 12)
	tut_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tutorial_panel.add_child(tut_hb)
	lbl_tutorial = Label.new()
	lbl_tutorial.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_tutorial.add_theme_color_override("font_color", Color(1.0, 0.94, 0.65))
	lbl_tutorial.add_theme_font_size_override("font_size", 16)
	lbl_tutorial.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tut_hb.add_child(lbl_tutorial)
	var btn_skip := Button.new()
	btn_skip.text = "跳过教学"
	btn_skip.focus_mode = Control.FOCUS_NONE
	btn_skip.pressed.connect(_finish_tutorial)
	tut_hb.add_child(btn_skip)

	lbl_alert = Label.new()
	lbl_alert.set_anchors_preset(Control.PRESET_TOP_WIDE)
	lbl_alert.offset_top = 124
	lbl_alert.offset_bottom = 150
	lbl_alert.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_alert.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl_alert.add_theme_color_override("font_color", Color(1.0, 0.35, 0.30))
	lbl_alert.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	lbl_alert.add_theme_constant_override("outline_size", 4)
	lbl_alert.add_theme_font_size_override("font_size", 18)
	hud_root.add_child(lbl_alert)

	# 阿强台词气泡（右上偏中，绝不挡脸）
	bubble_panel = PanelContainer.new()
	bubble_panel.position = Vector2(730, 148)
	bubble_panel.custom_minimum_size = Vector2(360, 44)
	bubble_panel.visible = false
	bubble_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.09, 0.14, 0.88), Color(0.45, 0.78, 1.0, 0.80), 8, 8))
	hud_root.add_child(bubble_panel)
	lbl_bubble = Label.new()
	lbl_bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_bubble.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_panel.add_child(lbl_bubble)

	# 《小丑牌》式跳分乘算条
	balatro_panel = PanelContainer.new()
	balatro_panel.position = Vector2(340, 160)
	balatro_panel.custom_minimum_size = Vector2(600, 46)
	balatro_panel.visible = false
	balatro_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	balatro_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.08, 0.04, 0.14, 0.92), Color(1.0, 0.78, 0.22, 0.95), 10, 8))
	hud_root.add_child(balatro_panel)
	balatro_lbl = Label.new()
	balatro_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	balatro_lbl.add_theme_font_size_override("font_size", 22)
	balatro_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45))
	balatro_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	balatro_panel.add_child(balatro_lbl)

	balatro_sticker = Label.new()
	balatro_sticker.position = Vector2(880, 145)
	balatro_sticker.rotation_degrees = -12.0
	balatro_sticker.visible = false
	balatro_sticker.add_theme_font_size_override("font_size", 32)
	balatro_sticker.add_theme_color_override("font_color", Color(1.0, 0.35, 0.28))
	balatro_sticker.add_theme_color_override("font_outline_color", Color(1.0, 0.95, 0.75))
	balatro_sticker.add_theme_constant_override("outline_size", 5)
	balatro_sticker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(balatro_sticker)

	# 左侧【操作键位小抄】（MOUSE_FILTER_IGNORE 防止挡左键深吸）
	cheatsheet_panel = PanelContainer.new()
	cheatsheet_panel.position = Vector2(14, 175)
	cheatsheet_panel.custom_minimum_size = Vector2(215, 208)
	cheatsheet_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cheatsheet_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.06, 0.10, 0.84), Color(0.45, 0.65, 0.90, 0.72), 8, 10))
	hud_root.add_child(cheatsheet_panel)
	var cs_lbl := Label.new()
	cs_lbl.text = (
		"【操作键位小抄】(H收起)\n"
		+ "• F 键：掏Zippo点烟\n"
		+ "• 左键 / W按住：深吸(金区松)\n"
		+ "• 1~4 / 点击：出牌吹牛\n"
		+ "• 空格：帅气弹烟灰\n"
		+ "• 右键：吐烟圈打爆气泡\n"
		+ "• 划鼠标：躲滴水/扇残烟\n"
		+ "• 晃鼠标：2.5D视差瞄准"
	)
	cs_lbl.add_theme_font_size_override("font_size", 13)
	cs_lbl.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	cs_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cheatsheet_panel.add_child(cs_lbl)

	cheatsheet_mini_panel = PanelContainer.new()
	cheatsheet_mini_panel.position = Vector2(14, 175)
	cheatsheet_mini_panel.visible = false
	cheatsheet_mini_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cheatsheet_mini_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.06, 0.10, 0.78), Color(0.45, 0.65, 0.90, 0.65), 6, 6))
	hud_root.add_child(cheatsheet_mini_panel)
	var mini_lbl := Label.new()
	mini_lbl.text = "[H] 展开操作小抄"
	mini_lbl.add_theme_font_size_override("font_size", 12)
	mini_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cheatsheet_mini_panel.add_child(mini_lbl)

	# 黄金醇香深吸节奏条（纯 Control 绝对定位，移至右下角持烟手上方，绝不横在阿强脖子上！）
	inhale_bar_root = Control.new()
	inhale_bar_root.position = Vector2(885.0, 355.0)
	inhale_bar_root.size = Vector2(230.0, 48.0)
	inhale_bar_root.visible = false
	inhale_bar_root.modulate.a = 0.0
	inhale_bar_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(inhale_bar_root)

	var ib_bg := Panel.new()
	ib_bg.size = Vector2(230.0, 48.0)
	ib_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ib_bg.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.06, 0.11, 0.90), Color(1.0, 0.85, 0.25, 0.92), 8, 4))
	inhale_bar_root.add_child(ib_bg)

	var ilbl := Label.new()
	ilbl.text = "黄金醇香节奏 (金色区松手!)"
	ilbl.position = Vector2(12.0, 4.0)
	ilbl.add_theme_font_size_override("font_size", 12)
	ilbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.42))
	ilbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inhale_bar_root.add_child(ilbl)

	inhale_track = Control.new()
	inhale_track.position = Vector2(12.0, 25.0)
	inhale_track.size = Vector2(INHALE_BAR_W, 14.0)
	inhale_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inhale_bar_root.add_child(inhale_track)

	var zone_g := ColorRect.new()
	zone_g.position = Vector2(0.0, 0.0)
	zone_g.size = Vector2(INHALE_BAR_W * 0.55, 14.0)
	zone_g.color = Color(0.16, 0.45, 0.26, 0.62)
	zone_g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inhale_track.add_child(zone_g)

	var zone_gold := ColorRect.new()
	zone_gold.position = Vector2(INHALE_BAR_W * 0.55, 0.0)
	zone_gold.size = Vector2(INHALE_BAR_W * 0.30, 14.0)
	zone_gold.color = Color(0.95, 0.76, 0.14, 0.72)
	zone_gold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inhale_track.add_child(zone_gold)

	var zone_red := ColorRect.new()
	zone_red.position = Vector2(INHALE_BAR_W * 0.85, 0.0)
	zone_red.size = Vector2(INHALE_BAR_W * 0.15, 14.0)
	zone_red.color = Color(0.85, 0.20, 0.18, 0.68)
	zone_red.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inhale_track.add_child(zone_red)

	inhale_progress_fill = ColorRect.new()
	inhale_progress_fill.position = Vector2(0.0, 0.0)
	inhale_progress_fill.size = Vector2(0.0, 14.0)
	inhale_progress_fill.color = Color(0.32, 0.95, 0.52, 0.95)
	inhale_progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inhale_track.add_child(inhale_progress_fill)

	inhale_cursor = ColorRect.new()
	inhale_cursor.position = Vector2(0.0, -3.0)
	inhale_cursor.size = Vector2(INHALE_CURSOR_W, 20.0)
	inhale_cursor.color = Color(1.0, 1.0, 1.0, 1.0)
	inhale_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inhale_track.add_child(inhale_cursor)

	# 底部 4 张卡牌（紧凑偏左下方，右侧留出 520px 宽敞空间绝不压右手与烟头！）
	cards_hbox = HBoxContainer.new()
	cards_hbox.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	cards_hbox.offset_left = 48
	cards_hbox.offset_right = -520
	cards_hbox.offset_top = -126
	cards_hbox.offset_bottom = -8
	cards_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	cards_hbox.add_theme_constant_override("separation", 10)
	cards_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(cards_hbox)

	# 主菜单
	main_menu_overlay = ColorRect.new()
	main_menu_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_menu_overlay.color = Color(0.02, 0.04, 0.08, 0.40)
	root_ctrl.add_child(main_menu_overlay)

	var mm_box := PanelContainer.new()
	mm_box.set_anchors_preset(Control.PRESET_CENTER)
	mm_box.offset_left = -270
	mm_box.offset_right = 270
	mm_box.offset_top = -195
	mm_box.offset_bottom = 195
	mm_box.add_theme_stylebox_override("panel", _make_box_style(Color(0.05, 0.08, 0.13, 0.92), Color(1.0, 0.78, 0.25, 0.92), 14, 22))
	main_menu_overlay.add_child(mm_box)

	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 14)
	mm_box.add_child(mv)

	var m_title := Label.new()
	m_title.text = "阳台论道：这根烟有点狂"
	m_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m_title.add_theme_font_size_override("font_size", 30)
	m_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.30))
	mv.add_child(m_title)

	var m_sub := Label.new()
	m_sub.text = "第 1 关：城中村握手楼阳台 · 2.5D 动态剧场"
	m_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m_sub.add_theme_color_override("font_color", Color(0.68, 0.86, 1.0))
	mv.add_child(m_sub)

	var b_start := Button.new()
	b_start.text = "开始吹牛"
	b_start.focus_mode = Control.FOCUS_NONE
	b_start.custom_minimum_size = Vector2(360, 54)
	b_start.add_theme_font_size_override("font_size", 20)
	b_start.pressed.connect(_start_game_from_menu)
	mv.add_child(b_start)

	var b_how := Button.new()
	b_how.text = "怎么玩（玩法介绍）"
	b_how.focus_mode = Control.FOCUS_NONE
	b_how.custom_minimum_size = Vector2(360, 48)
	b_how.add_theme_font_size_override("font_size", 18)
	b_how.pressed.connect(func(): howto_panel.visible = true; modal_overlay.visible = true)
	mv.add_child(b_how)

	var b_mset := Button.new()
	b_mset.text = "设置"
	b_mset.focus_mode = Control.FOCUS_NONE
	b_mset.custom_minimum_size = Vector2(360, 46)
	b_mset.add_theme_font_size_override("font_size", 17)
	b_mset.pressed.connect(func(): settings_panel.visible = true; modal_overlay.visible = true)
	mv.add_child(b_mset)

	modal_overlay = ColorRect.new()
	modal_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_overlay.color = Color(0, 0, 0, 0.62)
	modal_overlay.visible = false
	root_ctrl.add_child(modal_overlay)
	_build_modals()


func _build_modals() -> void:
	howto_panel = PanelContainer.new()
	howto_panel.set_anchors_preset(Control.PRESET_CENTER)
	howto_panel.offset_left = -390
	howto_panel.offset_right = 390
	howto_panel.offset_top = -255
	howto_panel.offset_bottom = 255
	howto_panel.visible = false
	howto_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.05, 0.08, 0.13, 0.97), Color(0.42, 0.80, 1.0, 0.92), 14, 18))
	modal_overlay.add_child(howto_panel)
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 10)
	howto_panel.add_child(hv)
	var h_t := Label.new()
	h_t.text = "【怎么玩 · 5 条大白话说明】"
	h_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h_t.add_theme_font_size_override("font_size", 22)
	h_t.add_theme_color_override("font_color", Color(1.0, 0.85, 0.30))
	hv.add_child(h_t)

	var howto_items := [
		["1", Color(1.0, 0.82, 0.24), "怎么赢", "连过三幕吹牛大戏（800 / 1800 / 3000 逼格），第 3 幕达标点燃窗外手搓土火箭升空即通关！"],
		["2", Color(1.0, 0.38, 0.38), "怎么输", "阿强怀疑度涨到 100% 就会当场露馅社死！红区弹灰失手或查岗残烟没扇散都会涨怀疑度。"],
		["3", Color(0.35, 0.90, 1.0), "点烟与深吸", "按 [F] 掏 Zippo 点烟；按住 [左键] 移到嘴边深吸，金色区松手喷白烟赚 +2 气场与 +1 烟圈！"],
		["4", Color(0.78, 0.50, 1.0), "出牌/弹灰/打气泡", "点底牌(或 1~4 键)触发连招跳分；按 [空格] 弹灰炫金表暴击；鼠标指着红色怀疑气泡按 [右键] 吐烟圈打爆！"],
		["5", Color(0.36, 0.95, 0.56), "躲两大危机", "左门黑影查岗自动举浇花壶，4 秒内左右划鼠标扇散 4 团残烟！空调滴水落向右手时移开鼠标或按空格躲避！"],
	]
	for item in howto_items:
		var card_row := PanelContainer.new()
		card_row.add_theme_stylebox_override("panel", _make_box_style(Color(0.08, 0.12, 0.19, 0.90), item[1], 8, 8))
		hv.add_child(card_row)
		var r_hb := HBoxContainer.new()
		r_hb.add_theme_constant_override("separation", 12)
		card_row.add_child(r_hb)
		var badge := Label.new()
		badge.text = " %s " % item[0]
		badge.add_theme_font_size_override("font_size", 20)
		badge.add_theme_color_override("font_color", item[1])
		r_hb.add_child(badge)
		var r_vb := VBoxContainer.new()
		r_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r_vb.add_theme_constant_override("separation", 2)
		r_hb.add_child(r_vb)
		var r_title := Label.new()
		r_title.text = item[2]
		r_title.add_theme_font_size_override("font_size", 15)
		r_title.add_theme_color_override("font_color", item[1])
		r_vb.add_child(r_title)
		var r_desc := Label.new()
		r_desc.text = item[3]
		r_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_desc.add_theme_font_size_override("font_size", 14)
		r_desc.add_theme_color_override("font_color", Color(0.93, 0.96, 1.0))
		r_vb.add_child(r_desc)

	var b_hok := Button.new()
	b_hok.text = "明白了，返回"
	b_hok.focus_mode = Control.FOCUS_NONE
	b_hok.custom_minimum_size = Vector2(220, 42)
	b_hok.pressed.connect(func(): howto_panel.visible = false; if not quiz_active and not talent_modal_active and not game_over and not settings_panel.visible: modal_overlay.visible = false)
	hv.add_child(b_hok)

	# 《逆转裁判》灵魂质询弹窗
	quiz_panel = PanelContainer.new()
	quiz_panel.set_anchors_preset(Control.PRESET_CENTER)
	quiz_panel.offset_left = -300
	quiz_panel.offset_right = 300
	quiz_panel.offset_top = -175
	quiz_panel.offset_bottom = 175
	quiz_panel.visible = false
	quiz_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.08, 0.09, 0.16, 0.95), Color(1.0, 0.45, 0.18, 0.96), 12, 16))
	modal_overlay.add_child(quiz_panel)
	var qv := VBoxContainer.new()
	qv.add_theme_constant_override("separation", 10)
	quiz_panel.add_child(qv)
	quiz_lbl_time = Label.new()
	quiz_lbl_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quiz_lbl_time.add_theme_color_override("font_color", Color(1.0, 0.36, 0.30))
	quiz_lbl_time.add_theme_font_size_override("font_size", 20)
	qv.add_child(quiz_lbl_time)
	quiz_lbl_q = Label.new()
	quiz_lbl_q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quiz_lbl_q.add_theme_font_size_override("font_size", 17)
	qv.add_child(quiz_lbl_q)

	for pair in [
		[0, "“不知道，我的身材很曼妙”（直接干烧阿强 CPU！）"],
		[1, "“体验底层生活罢了，懂吗？”（稳住怀疑）"],
		[2, "“大人的事少打听”（硬扯过去）"],
	]:
		var qb := Button.new()
		qb.text = pair[1]
		qb.focus_mode = Control.FOCUS_NONE
		var cidx: int = pair[0]
		qb.pressed.connect(func(): _resolve_quiz(cidx))
		qv.add_child(qb)

	# 肉鸽天赋三选一
	talent_panel = PanelContainer.new()
	talent_panel.set_anchors_preset(Control.PRESET_CENTER)
	talent_panel.offset_left = -310
	talent_panel.offset_right = 310
	talent_panel.offset_top = -165
	talent_panel.offset_bottom = 165
	talent_panel.visible = false
	talent_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.07, 0.11, 0.17, 0.95), Color(0.35, 0.80, 1.0, 0.9)))
	modal_overlay.add_child(talent_panel)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 10)
	talent_panel.add_child(tv)
	var tt := Label.new()
	tt.text = "本幕达标！选一个【续烟吹牛天赋】进入下一幕："
	tt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tt.add_theme_font_size_override("font_size", 18)
	tv.add_child(tt)
	for i in range(3):
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(560, 62)
		var idx := i
		b.pressed.connect(func(): _pick_talent(idx))
		tv.add_child(b)
		talent_btns.append(b)

	# 设置面板
	settings_panel = PanelContainer.new()
	settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	settings_panel.offset_left = -230
	settings_panel.offset_right = 230
	settings_panel.offset_top = -155
	settings_panel.offset_bottom = 155
	settings_panel.visible = false
	settings_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.07, 0.09, 0.13, 0.96), Color(0.5, 0.7, 0.9, 0.8)))
	modal_overlay.add_child(settings_panel)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 10)
	settings_panel.add_child(sv)
	var st := Label.new()
	st.text = "游戏设置"
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sv.add_child(st)
	var l_bgm := Label.new()
	l_bgm.text = "背景音乐音量"
	sv.add_child(l_bgm)
	var s_bgm := HSlider.new()
	s_bgm.max_value = 1.0
	s_bgm.step = 0.05
	s_bgm.value = audio_mgr.bgm_vol
	s_bgm.value_changed.connect(func(v): audio_mgr.set_volumes(audio_mgr.master_vol, v, audio_mgr.sfx_vol))
	sv.add_child(s_bgm)
	var l_sfx := Label.new()
	l_sfx.text = "音效与配音音量"
	sv.add_child(l_sfx)
	var s_sfx := HSlider.new()
	s_sfx.max_value = 1.0
	s_sfx.step = 0.05
	s_sfx.value = audio_mgr.sfx_vol
	s_sfx.value_changed.connect(func(v): audio_mgr.set_volumes(audio_mgr.master_vol, audio_mgr.bgm_vol, v))
	sv.add_child(s_sfx)
	var chk := CheckButton.new()
	chk.text = "电子养生模式（香烟换棒棒糖）"
	chk.focus_mode = Control.FOCUS_NONE
	chk.toggled.connect(_toggle_healthy_mode)
	sv.add_child(chk)
	var b_cl := Button.new()
	b_cl.text = "返回"
	b_cl.focus_mode = Control.FOCUS_NONE
	b_cl.pressed.connect(func(): settings_panel.visible = false; if not quiz_active and not talent_modal_active and not game_over and not howto_panel.visible: modal_overlay.visible = false)
	sv.add_child(b_cl)

	# 【从夯到拉】印章结算海报
	result_panel = PanelContainer.new()
	result_panel.set_anchors_preset(Control.PRESET_CENTER)
	result_panel.offset_left = -300
	result_panel.offset_right = 300
	result_panel.offset_top = -195
	result_panel.offset_bottom = 195
	result_panel.visible = false
	result_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.08, 0.13, 0.97), Color(1.0, 0.80, 0.25, 0.95), 14, 18))
	modal_overlay.add_child(result_panel)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 12)
	result_panel.add_child(rv)
	result_lbl = RichTextLabel.new()
	result_lbl.bbcode_enabled = true
	result_lbl.custom_minimum_size = Vector2(540, 260)
	rv.add_child(result_lbl)
	var b_re := Button.new()
	b_re.text = "再来一局"
	b_re.focus_mode = Control.FOCUS_NONE
	b_re.custom_minimum_size = Vector2(220, 46)
	b_re.pressed.connect(func(): Engine.time_scale = 1.0; get_tree().reload_current_scene())
	rv.add_child(b_re)

	result_stamp = Label.new()
	result_stamp.text = "夯爆了！"
	result_stamp.position = Vector2(420, 35)
	result_stamp.rotation_degrees = -16.0
	result_stamp.add_theme_font_size_override("font_size", 42)
	result_stamp.add_theme_color_override("font_color", Color(1.0, 0.22, 0.20, 0.92))
	result_stamp.add_theme_color_override("font_outline_color", Color(1.0, 0.90, 0.72))
	result_stamp.add_theme_constant_override("outline_size", 5)
	result_panel.add_child(result_stamp)


func _draw_speed_lines() -> void:
	var c := Vector2(640.0, 360.0)
	for i in range(48):
		var a := (TAU * i) / 48.0 + sin(match_elapsed * 22.0 + i) * 0.03
		var r1 := 240.0 + (i % 3) * 45.0
		var r2 := 860.0
		var p1 := c + Vector2(cos(a), sin(a)) * r1
		var p2 := c + Vector2(cos(a), sin(a)) * r2
		speed_lines_ctrl.draw_line(p1, p2, Color(1.0, 1.0, 1.0, 0.35), 2.5)


func _make_box_style(bg: Color, border: Color, radius: int = 10, margin: int = 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(margin)
	return s


func _enter_main_menu() -> void:
	in_main_menu = true
	main_menu_overlay.visible = true
	hud_root.visible = false
	layer_hands.visible = false


func _start_game_from_menu() -> void:
	in_main_menu = false
	main_menu_overlay.visible = false
	hud_root.visible = true
	layer_hands.visible = true
	tutorial_active = true
	tutorial_step = 1
	tutorial_panel.visible = true
	_show_npc_bubble("哥，今天加班累不累？先按 F 掏出 Zippo 点烟吧！", "idle", "Char01_AQiang/AQ_01_开场捧哏.mp3")
	_refresh_ui()


func _finish_tutorial() -> void:
	tutorial_active = false
	tutorial_panel.visible = false
	next_bubble_time = match_elapsed + 6.0
	next_drip_time = match_elapsed + 26.0
	next_door_time = match_elapsed + 44.0
	_spawn_float_text("教学完成，正式开吹！注意打爆阿强头顶的怀疑气泡和左门查岗！", Color(1.0, 0.85, 0.25), 26)


func _spawn_float_text(txt: String, col: Color, fsize: int = 26) -> void:
	var lbl := Label.new()
	lbl.text = txt
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.size = Vector2(760, 50)
	lbl.position = Vector2(260, 215)
	lbl.pivot_offset = Vector2(380, 25)
	lbl.scale = Vector2(0.6, 0.6)
	lbl.add_theme_font_size_override("font_size", fsize)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.01, 0.01, 0.02, 0.96))
	lbl.add_theme_constant_override("outline_size", 5)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	float_layer.add_child(lbl)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "scale", Vector2(1.06, 1.06), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "position:y", 150.0, 1.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.45).set_delay(0.8)
	tw.chain().tween_callback(lbl.queue_free)


# ---------------------------------------------------------------------------
# 3. 输入处理与防误触
# ---------------------------------------------------------------------------
func _is_cursor_over_ui(pos: Vector2) -> bool:
	if cards_hbox and cards_hbox.get_global_rect().grow(18).has_point(pos):
		return true
	if cheatsheet_visible and cheatsheet_panel and cheatsheet_panel.get_global_rect().has_point(pos):
		return true
	if not cheatsheet_visible and cheatsheet_mini_panel and cheatsheet_mini_panel.get_global_rect().has_point(pos):
		return true
	if pos.y < 126.0:
		return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if in_main_menu or game_over or (modal_overlay.visible and not quiz_active):
		return

	if event is InputEventMouseMotion:
		var vp := get_viewport().get_visible_rect().size
		mouse_norm.x = clampf((event.position.x / maxf(1.0, vp.x)) * 2.0 - 1.0, -1.0, 1.0)
		mouse_norm.y = clampf((event.position.y / maxf(1.0, vp.y)) * 2.0 - 1.0, -1.0, 1.0)
		# 查岗期间鼠标划过残烟将其扇散
		if door_crisis_active:
			for i in range(door_smoke_blobs.size() - 1, -1, -1):
				var blob: Dictionary = door_smoke_blobs[i]
				var sp: Sprite2D = blob["node"]
				if sp.global_position.distance_to(event.position) < 95.0:
					blob["hp"] -= 1
					sp.modulate.a *= 0.65
					if blob["hp"] <= 0:
						sp.queue_free()
						door_smoke_blobs.remove_at(i)
						audio_mgr.play_sfx("SFX_Smoke_Exhale_Whoosh.wav", 1.35)
						if door_smoke_blobs.is_empty():
							_finish_door_crisis(true)

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:
			_ignite_cigarette()
		elif event.keycode == KEY_SPACE:
			if ac_water_drop["active"]:
				_dodge_ac_drip_by_flick()
			else:
				_flick_ash()
		elif event.keycode == KEY_H:
			cheatsheet_visible = not cheatsheet_visible
			cheatsheet_panel.visible = cheatsheet_visible
			cheatsheet_mini_panel.visible = not cheatsheet_visible
		elif not quiz_active:
			if event.keycode == KEY_1:
				_play_card(0)
			elif event.keycode == KEY_2:
				_play_card(1)
			elif event.keycode == KEY_3:
				_play_card(2)
			elif event.keycode == KEY_4:
				_play_card(3)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			_exhale_smoke_ring(event.position)


func _poll_inhale_input(delta: float) -> void:
	var can_inhale := cig_lit and not game_over and not in_main_menu and not quiz_active and not modal_overlay.visible and not door_crisis_active and hand_state != "lighting" and hand_state != "flicking" and hand_state != "stealth"
	var lmb_now := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if lmb_now and not lmb_was_down:
		lmb_pressed_valid = not _is_cursor_over_ui(get_viewport().get_mouse_position())
	elif not lmb_now:
		lmb_pressed_valid = false
	lmb_was_down = lmb_now

	var want_inhale := can_inhale and (lmb_pressed_valid or Input.is_key_pressed(KEY_W) or _test_force_inhale)
	if want_inhale and not is_inhaling:
		_begin_inhale()
	elif not want_inhale and is_inhaling:
		_release_inhale(not can_inhale)

	if is_inhaling:
		var spd := 0.45 if talent_iron_lung else 0.556
		inhale_t = clampf(inhale_t + spd * delta, 0.0, 1.05)
		if tutorial_active and inhale_t >= 0.96:
			inhale_t = 0.72
			_test_force_inhale = false
			lmb_pressed_valid = false
			_release_inhale(false)
		elif inhale_t >= 1.02 and not tutorial_active:
			lmb_pressed_valid = false
			_trigger_cough_overload()


# ---------------------------------------------------------------------------
# 4. 主循环：三层视差 + 呼吸演技 + 气泡/烟圈/碎灰/危机
# ---------------------------------------------------------------------------
func _process(delta: float) -> void:
	if _self_test_mode:
		match_elapsed += delta
		_poll_inhale_input(delta)
		_update_stage_visuals(delta)
		_refresh_ui(delta)
		return

	if _capture_mode:
		_capture_timer += delta
		match_elapsed += delta
		_update_stage_visuals(delta)
		_refresh_ui(delta)
		if _capture_timer > 1.2:
			_capture_mode = false
			var img := get_viewport().get_texture().get_image()
			img.save_png("d:/AI/yangtaichouyan/preview_2d_theater_v1.png")
			print("CAPTURE_2D_THEATER_SAVED")
			get_tree().quit()
		return

	if hit_stop_timer > 0.0:
		hit_stop_timer -= delta
		return

	if in_main_menu:
		match_elapsed += delta
		mouse_norm = Vector2(sin(match_elapsed * 0.45) * 0.45, cos(match_elapsed * 0.35) * 0.3)
		_update_stage_visuals(delta)
		return

	if game_over or (modal_overlay.visible and not quiz_active):
		return

	if quiz_active:
		quiz_timer -= delta
		quiz_lbl_time.text = "灵魂质询倒计时：%.1fs（点选项或右键连吐 2 口烟圈打断！）" % maxf(0.0, quiz_timer)
		speed_lines_ctrl.queue_redraw()
		_update_stage_visuals(delta)
		if quiz_timer <= 0.0:
			_resolve_quiz(2)
		return

	if ending_countdown > 0.0:
		ending_countdown -= delta
		_update_stage_visuals(delta)
		if ending_countdown <= 0.0:
			_finish_game()
			return

	match_elapsed += delta

	if bubble_timer > 0.0:
		bubble_timer -= delta
		if bubble_timer <= 0.0:
			bubble_panel.visible = false

	if sigma_timer > 0.0:
		sigma_timer -= delta
		var p := 0.5 + 0.5 * sin(match_elapsed * 12.0)
		sigma_style.border_color = Color(0.84, 0.32, 1.0, 0.80).lerp(Color(1.0, 0.82, 0.24, 0.96), p)
		if sigma_timer <= 0.0:
			sigma_style.border_color.a = 0.0
			if not door_crisis_active:
				audio_mgr.play_bgm("BGM_01_ChillNight_LoFi.wav", true)
	else:
		sigma_style.border_color.a = 0.0

	if suspicion_freeze_timer > 0.0:
		suspicion_freeze_timer -= delta

	# 正式局机制（教学期间暂停）
	if not tutorial_active:
		if not quiz_50_done and suspicion >= 50.0:
			quiz_50_done = true
			_start_quiz()
			return
		elif not quiz_80_done and suspicion >= 80.0:
			quiz_80_done = true
			_start_quiz()
			return

		if cig_lit and match_elapsed >= next_bubble_time and doubt_bubbles.size() < 3:
			_spawn_doubt_bubble()
			next_bubble_time = match_elapsed + randf_range(7.0, 11.0)

		if cig_lit and not ac_water_drop["active"] and match_elapsed >= next_drip_time:
			_start_ac_drip()
			next_drip_time = match_elapsed + 32.0

		if cig_lit and not door_crisis_active and match_elapsed >= next_door_time and door_crisis_count < 2:
			_start_door_crisis()
			next_door_time = match_elapsed + 85.0

	if ac_water_drop["active"]:
		if ac_water_drop["warn"] > 0.0:
			ac_water_drop["warn"] -= delta
		else:
			ac_water_drop["pos"].y += 380.0 * delta
			var dp: Polygon2D = ac_water_drop["node"]
			dp.position = ac_water_drop["pos"]
			var dl: Line2D = ac_water_drop["line"]
			dl.points = PackedVector2Array([Vector2(ac_water_drop["pos"].x, 120.0), ac_water_drop["pos"]])
			var ember_world := ember_anchor.global_position
			if ac_water_drop["pos"].y >= ember_world.y - 18.0:
				var hit_cig: bool = absf(ac_water_drop["pos"].x - ember_world.x) < 95.0
				_end_ac_drip(hit_cig)

	if door_crisis_active:
		door_crisis_timer -= delta
		door_shadow_poly.position.x = lerpf(door_shadow_poly.position.x, 225.0, minf(1.0, delta * 1.6))
		door_alert_glow.modulate.a = 0.25 + 0.25 * absf(sin(match_elapsed * 9.0))
		lbl_alert.text = "🚨 左门查岗！快左右划动鼠标扇散全部 %d 团残烟！(%.1fs)" % [door_smoke_blobs.size(), maxf(0.0, door_crisis_timer)]
		if door_crisis_timer <= 0.0:
			_finish_door_crisis(false)

	_poll_inhale_input(delta)

	if cig_lit:
		var burn_rate := (1.0 / cig_duration) * (2.4 if is_inhaling else 0.68)
		cig_burn = minf(0.25 if tutorial_active else 1.0, cig_burn + burn_rate * delta)
		ash_mm += (0.55 if is_inhaling else 0.16) * (0.85 if talent_wind_palm else 1.0) * delta
		if tutorial_active:
			ash_mm = minf(ash_mm, 15.0)
		elif ash_mm >= ash_drop_limit:
			_trigger_ash_drop()

		if suspicion_freeze_timer <= 0.0 and not tutorial_active:
			suspicion = minf(100.0, suspicion + 0.32 * delta)
		if suspicion >= 100.0:
			_finish_game()

		if cig_burn >= 1.0:
			_advance_act_or_end()

	_update_stage_visuals(delta)
	_refresh_ui(delta)


func _update_stage_visuals(dt: float) -> void:
	# 1. 外层 ParallaxPivot 只负责 2.5D 鼠标视差，彻底与内层动作解耦
	bg_parallax_pivot.position = bg_parallax_pivot.position.lerp(Vector2(-mouse_norm.x * 22.0, -mouse_norm.y * 12.0), minf(1.0, dt * 8.0))
	aq_parallax_pivot.position = aq_parallax_pivot.position.lerp(Vector2(-mouse_norm.x * 38.0, -mouse_norm.y * 16.0), minf(1.0, dt * 8.0))
	lh_parallax_pivot.position = lh_parallax_pivot.position.lerp(Vector2(-mouse_norm.x * 60.0, -mouse_norm.y * 24.0), minf(1.0, dt * 8.0))
	rh_parallax_pivot.position = rh_parallax_pivot.position.lerp(Vector2(-mouse_norm.x * 60.0, -mouse_norm.y * 24.0), minf(1.0, dt * 8.0))

	# 2. 镜头 Zoom & 震屏
	var z := lerpf(camera.zoom.x, target_cam_zoom, minf(1.0, dt * 10.0))
	camera.zoom = Vector2(z, z)
	if cam_shake > 0.2:
		cam_shake = maxf(0.0, cam_shake - dt * 28.0)
	else:
		cam_shake = 0.0
	camera.offset = Vector2(randf_range(-cam_shake, cam_shake), randf_range(-cam_shake, cam_shake))

	# 3. 门光摇曳 & 窗外夜雾漂移
	door_warm_glow.modulate.a = 0.22 + 0.07 * sin(match_elapsed * 3.1)
	if zippo_flame_anchor.visible:
		var flk := 1.0 + 0.12 * sin(match_elapsed * 28.0)
		zippo_flame_glow.scale = Vector2(1.4 * flk, 1.45 * flk)
	for f in night_fogs:
		var sp: Sprite2D = f["node"]
		sp.position.x += float(f["speed"]) * dt
		sp.position.y = float(f["base_y"]) + sin(match_elapsed * 0.9 + sp.position.x * 0.01) * 10.0
		if sp.position.x > 1360.0:
			sp.position.x = 700.0

	# 4. 阿强内层 AnimPivot 呼吸与弹性演技
	if aq_state_timer > 0.0:
		aq_state_timer -= dt
		if aq_state_timer <= 0.0 and not quiz_active:
			_set_aqiang_state("idle")

	var breath := sin(match_elapsed * 2.1)
	var base_sc := 1.12 if quiz_active else 1.0
	var target_pos := aqiang_base_pos + Vector2(0.0, breath * 3.0)
	var target_rot := breath * 0.9
	var target_sc := Vector2(base_sc * (1.0 - breath * 0.008), base_sc * (1.0 + breath * 0.012)) * aq_bounce_scale
	match aq_state:
		"speak":
			target_pos.y -= absf(sin(match_elapsed * 10.0)) * 7.0
			target_rot = sin(match_elapsed * 8.0) * 2.0
		"cough":
			target_pos.x += 18.0
			target_rot = 7.5 + sin(match_elapsed * 24.0) * 4.5
		"cpu_burn":
			target_rot = sin(match_elapsed * 6.5) * 6.5
			target_pos.x += sin(match_elapsed * 11.0) * 5.0
		"shock":
			target_sc *= 1.04
			target_pos.y -= 8.0
	aq_anim_pivot.position = aq_anim_pivot.position.lerp(target_pos, minf(1.0, dt * 11.0))
	aq_anim_pivot.rotation_degrees = lerpf(aq_anim_pivot.rotation_degrees, target_rot, minf(1.0, dt * 11.0))
	aq_anim_pivot.scale = aq_anim_pivot.scale.lerp(target_sc, minf(1.0, dt * 12.0))

	# 5. 右手 AnimPivot：连续 inhale_t 实时联动深吸全过程，待机则柔和呼吸
	if is_inhaling:
		var t_clamped := clampf(inhale_t, 0.0, 1.0)
		var st := ease(t_clamped, -1.4)
		# 二次贝塞尔弧线：待机位 -> 弧顶 -> 嘴边
		var p0 := right_idle_pos
		var p1 := Vector2(935.0, 435.0)
		var p2 := Vector2(745.0, 495.0)
		var arc_pos := p0.lerp(p1, st).lerp(p1.lerp(p2, st), st)
		var tremor := Vector2(sin(match_elapsed * 28.0), cos(match_elapsed * 31.0)) * (t_clamped * 2.2)
		rh_anim_pivot.position = rh_anim_pivot.position.lerp(arc_pos + tremor, minf(1.0, dt * 18.0))
		var sc_val := lerpf(0.50, 0.62, st)
		rh_anim_pivot.scale = rh_anim_pivot.scale.lerp(Vector2(sc_val, sc_val), minf(1.0, dt * 18.0))
		rh_anim_pivot.rotation_degrees = lerpf(rh_anim_pivot.rotation_degrees, lerpf(0.0, -16.0, st), minf(1.0, dt * 18.0))
		target_cam_zoom = lerpf(1.0, 1.10, st)
	elif hand_state == "idle":
		var h_sway := right_idle_pos + Vector2(sin(match_elapsed * 1.6) * 5.0, cos(match_elapsed * 2.0) * 6.0)
		rh_anim_pivot.position = rh_anim_pivot.position.lerp(h_sway, minf(1.0, dt * 8.0))
		rh_anim_pivot.rotation_degrees = lerpf(rh_anim_pivot.rotation_degrees, sin(match_elapsed * 1.4) * 1.4, minf(1.0, dt * 8.0))
		rh_anim_pivot.scale = rh_anim_pivot.scale.lerp(Vector2(0.50, 0.50), minf(1.0, dt * 8.0))

	# 烟头火星/手指暖光/阿强暖光随 inhale_t & lighting_glow_level 平滑变亮
	var inh_fac := clampf(inhale_t, 0.0, 1.0) if is_inhaling else 0.0
	var ember_a := 0.0
	if cig_lit and not healthy_mode:
		ember_a = clampf(0.36 + 0.12 * sin(match_elapsed * 7.5) + inh_fac * 0.62 + lighting_glow_level * 0.55, 0.0, 1.0)
	ember_glow.modulate.a = lerpf(ember_glow.modulate.a, ember_a, minf(1.0, dt * 14.0))
	ember_glow.scale = Vector2.ONE * lerpf(0.45, 0.85, maxf(inh_fac, lighting_glow_level))
	var warm_a := clampf((0.12 if cig_lit else 0.0) + inh_fac * 0.52 + lighting_glow_level * 0.55, 0.0, 0.72)
	finger_warm_glow.modulate.a = lerpf(finger_warm_glow.modulate.a, warm_a, minf(1.0, dt * 12.0))
	aqiang_warm_glow.modulate.a = lerpf(aqiang_warm_glow.modulate.a, clampf(inh_fac * 0.42 + lighting_glow_level * 0.48, 0.0, 0.52), minf(1.0, dt * 10.0))
	vignette_rect.color.a = lerpf(vignette_rect.color.a, inh_fac * 0.30, minf(1.0, dt * 10.0))
	warm_flash_rect.color.a = maxf(0.0, warm_flash_rect.color.a - dt * 1.4)

	cig_smoke_particles.emitting = cig_lit and not healthy_mode and hand_state != "stealth"
	if cig_lit and not healthy_mode and ash_mm > 2.5:
		ash_bar_visual.visible = true
		ash_bar_visual.size.x = clampf(ash_mm * 3.2, 6.0, 56.0)
		ash_bar_visual.position.x = -ash_bar_visual.size.x
		ash_bar_visual.color = Color(0.95, 0.55, 0.35, 0.90) if ash_mm >= 14.0 else Color(0.75, 0.75, 0.78, 0.85)
	else:
		ash_bar_visual.visible = false

	# 6. 红色拆台弹幕气泡严格限制在安全区 Y ∈ [210, 460]，绝不挡黄色教学框！
	for i in range(doubt_bubbles.size() - 1, -1, -1):
		var b: Dictionary = doubt_bubbles[i]
		var pn: PanelContainer = b["node"]
		pn.position.x = float(b["base_x"]) + sin(match_elapsed * 2.5 + float(b["phase"])) * 20.0
		if bool(b.get("is_tut", false)):
			# 教学第 5 步测试气泡在安全区中部 Y=255..335 轻柔上下浮动，等待打爆
			pn.position.y = clampf(295.0 + sin(match_elapsed * 1.8) * 35.0, 215.0, 450.0)
		else:
			if pn.position.y > 214.0:
				pn.position.y = clampf(pn.position.y - float(b["vy"]) * dt, 212.0, 460.0)
			else:
				# 到达安全区顶线 212px 时闪烁倒计时 1.5s，不越界
				b["stay_t"] = float(b.get("stay_t", 0.0)) + dt
				pn.modulate.a = 0.55 + 0.45 * absf(sin(match_elapsed * 14.0))
				if float(b["stay_t"]) >= 1.5:
					pn.queue_free()
					doubt_bubbles.remove_at(i)
					if not tutorial_active:
						suspicion = minf(100.0, suspicion + 12.0)
						_spawn_float_text("没及时打爆怀疑气泡！+12% 怀疑度", Color(1.0, 0.35, 0.35), 22)

	# 7. 飞行烟圈检测（打爆气泡或糊阿强脸）
	for i in range(flying_rings.size() - 1, -1, -1):
		var d: Dictionary = flying_rings[i]
		var sp: Sprite2D = d["node"]
		d["t"] += dt
		sp.position += d["vel"] * dt
		sp.scale += Vector2.ONE * dt * 0.42
		sp.rotation += dt * 3.0
		sp.modulate.a = clampf(1.0 - float(d["t"]) / 1.3, 0.0, 0.9)

		var popped := false
		for j in range(doubt_bubbles.size() - 1, -1, -1):
			var b: Dictionary = doubt_bubbles[j]
			var pn: PanelContainer = b["node"]
			var center := pn.position + pn.size * 0.5
			if sp.position.distance_to(center) < 78.0:
				_pop_doubt_bubble(j, center)
				popped = true
				break
		if popped:
			sp.queue_free()
			flying_rings.remove_at(i)
			continue

		if not d["hit_aq"] and sp.position.distance_to(aq_anim_pivot.global_position + Vector2(0, -85)) < 88.0:
			d["hit_aq"] = true
			suspicion = maxf(0.0, suspicion - 15.0)
			suspicion_freeze_timer = 5.0
			_set_aqiang_state("cough", 2.0)
			if quiz_active:
				quiz_ring_hits += 1
				if quiz_ring_hits >= 2:
					quiz_active = false
					quiz_panel.visible = false
					modal_overlay.visible = false
					speed_lines_ctrl.visible = false
					target_cam_zoom = 1.0
					_spawn_float_text("连吐两口烟圈物理打断质询！", Color(0.75, 0.55, 1.0), 28)
			else:
				_spawn_float_text("烟圈糊脸！阿强呛咳 (-15%怀疑 冻结5s)", Color(0.75, 0.55, 1.0), 24)
			_show_npc_bubble("咳咳咳……哥你这烟圈直接往我脸上呼啊！", "cough", "")
			sp.queue_free()
			flying_rings.remove_at(i)
			continue

		if float(d["t"]) >= 1.3:
			sp.queue_free()
			flying_rings.remove_at(i)

	# 8. 重力下落的烟灰碎屑与火星
	for i in range(falling_ash_bits.size() - 1, -1, -1):
		var a: Dictionary = falling_ash_bits[i]
		var r: ColorRect = a["node"]
		a["vel"].y += 980.0 * dt
		r.position += a["vel"] * dt
		r.rotation += 6.0 * dt
		if r.position.y > 760.0:
			r.queue_free()
			falling_ash_bits.remove_at(i)

	# 9. 土火箭升空
	if rocket_launching:
		rocket_vel_y += 520.0 * dt
		rocket_root.position.y -= rocket_vel_y * dt
		rocket_root.position.x += sin(match_elapsed * 22.0) * 2.5
		rocket_flame.scale.y = 0.85 + 0.35 * sin(match_elapsed * 38.0)
		cam_shake = maxf(cam_shake, 8.0)
		if rocket_root.position.y < -220.0:
			rocket_launching = false


# ---------------------------------------------------------------------------
# 5. 五套丝滑 Tween 手部动作 + 气泡爆破
# ---------------------------------------------------------------------------
func _reset_hand_tween() -> void:
	if hand_tween and hand_tween.is_valid():
		hand_tween.kill()
	hand_tween = create_tween()


func _ignite_cigarette() -> void:
	if cig_lit or game_over or hand_state == "lighting":
		return
	cig_lit = true
	cig_burn = 0.0
	ash_mm = 0.0
	hand_state = "lighting"
	lighting_glow_level = 0.0

	left_hand_sprite.texture = tex_lh_zippo
	zippo_flame_anchor.visible = false
	watch_star_anchor.visible = false
	water_particles.emitting = false
	audio_mgr.play_sfx("SFX_Zippo_Open_Ding.wav")

	_reset_hand_tween()
	# 1. 左手举 Zippo 弧线划入 0.35s，右手同步平滑凑近火苗
	hand_tween.set_parallel(true)
	hand_tween.tween_property(lh_anim_pivot, "position", Vector2(475.0, 565.0), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hand_tween.tween_property(lh_anim_pivot, "rotation_degrees", 4.0, 0.35).set_trans(Tween.TRANS_SINE)
	hand_tween.tween_property(rh_anim_pivot, "position", Vector2(661.0, 425.0), 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	hand_tween.tween_property(rh_anim_pivot, "rotation_degrees", -6.0, 0.35).set_trans(Tween.TRANS_SINE)

	# 2. 贴近火苗停顿 0.60s，暖光由暗渐红平滑点亮
	hand_tween.chain().set_parallel(false)
	hand_tween.tween_callback(func():
		zippo_flame_anchor.visible = true
		audio_mgr.play_sfx("SFX_Lighter_Spark_Flame.wav")
		audio_mgr.play_voice("Char00_Player/P_01_吹牛开场.mp3")
	)
	hand_tween.tween_property(self, "lighting_glow_level", 1.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	hand_tween.tween_interval(0.25)

	# 3. 双手平滑分开归位 0.45s（总计约 1.4s 一气呵成）
	hand_tween.tween_callback(func():
		zippo_flame_anchor.visible = false
	)
	hand_tween.chain().set_parallel(true)
	hand_tween.tween_property(self, "lighting_glow_level", 0.0, 0.40)
	hand_tween.tween_property(lh_anim_pivot, "position", left_hidden_pos, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	hand_tween.tween_property(lh_anim_pivot, "rotation_degrees", 0.0, 0.45)
	hand_tween.tween_property(rh_anim_pivot, "position", right_idle_pos, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	hand_tween.tween_property(rh_anim_pivot, "rotation_degrees", 0.0, 0.45)
	hand_tween.chain().set_parallel(false)
	hand_tween.tween_callback(func(): hand_state = "idle")

	if tutorial_active and tutorial_step == 1:
		tutorial_step = 2
		_spawn_float_text("✓ 第 1/5 步完成！已点着第一支烟！", Color(0.35, 1.0, 0.55), 24)
	_rebuild_card_buttons()


func _show_inhale_bar(show: bool) -> void:
	if inhale_bar_tween and inhale_bar_tween.is_valid():
		inhale_bar_tween.kill()
	inhale_bar_tween = create_tween()
	if show:
		inhale_bar_root.visible = true
		inhale_bar_tween.tween_property(inhale_bar_root, "modulate:a", 1.0, 0.12)
	else:
		inhale_bar_tween.tween_property(inhale_bar_root, "modulate:a", 0.0, 0.30)
		inhale_bar_tween.tween_callback(func(): inhale_bar_root.visible = false)


func _begin_inhale() -> void:
	if not cig_lit or game_over or hand_state == "stealth":
		return
	if hand_tween and hand_tween.is_valid():
		hand_tween.kill()
	is_inhaling = true
	hand_state = "inhaling"
	inhale_t = 0.0
	_show_inhale_bar(true)
	audio_mgr.play_sfx("SFX_Cigarette_Inhale_Crackle.wav")


func _release_inhale(silent_cancel := false) -> void:
	if not is_inhaling:
		return
	var final_t := inhale_t
	is_inhaling = false
	target_cam_zoom = 1.0
	_show_inhale_bar(false)

	if silent_cancel:
		hand_state = "idle"
		return

	hand_state = "exhaling"
	audio_mgr.play_sfx("SFX_Smoke_Exhale_Whoosh.wav")
	_spawn_exhale_plume_2d()

	# 顺滑甩腕回弹曲线（TRANS_BACK + EASE_OUT）
	_reset_hand_tween()
	hand_tween.set_parallel(true)
	hand_tween.tween_property(rh_anim_pivot, "position", right_idle_pos, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hand_tween.tween_property(rh_anim_pivot, "scale", Vector2(0.50, 0.50), 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hand_tween.tween_property(rh_anim_pivot, "rotation_degrees", 0.0, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hand_tween.chain().set_parallel(false)
	hand_tween.tween_callback(func(): hand_state = "idle")

	if final_t >= 0.55 and final_t <= 0.85:
		aura = mini(max_aura, aura + 2)
		smoke_ring_charges = mini(3, smoke_ring_charges + 1)
		_spawn_float_text("黄金醇香节奏！+2 气场 & +1 烟圈！", Color(1.0, 0.85, 0.25), 26)
		_refresh_hand_cards()
	elif final_t >= 0.22:
		aura = mini(max_aura, aura + 1)
		_refresh_hand_cards()
	if tutorial_active and tutorial_step == 2:
		if final_t >= 0.50 and final_t <= 0.90:
			aura = maxi(aura, 2)
			tutorial_step = 3
			_spawn_float_text("✓ 第 2/5 步完成！已攒够气场！", Color(0.35, 1.0, 0.55), 24)
			_rebuild_card_buttons()
		else:
			_spawn_float_text("再按稳一点，等白杠进金色区再松手！", Color(1.0, 0.80, 0.28), 22)


func _spawn_exhale_plume_2d() -> void:
	# 错峰连续喷出 4 团大小渐变、向前翻滚扩散的立体白烟
	for i in range(4):
		var sp := Sprite2D.new()
		sp.texture = tex_wisp
		sp.position = Vector2(640.0 + randf_range(-40.0, 40.0), 535.0 + randf_range(-16.0, 16.0))
		sp.scale = Vector2(0.22 + i * 0.06, 0.22 + i * 0.06)
		sp.rotation = randf_range(-0.6, 0.6)
		sp.modulate = Color(0.92, 0.95, 1.0, 0.0)
		layer_fx.add_child(sp)
		var delay := i * 0.08
		var tw := create_tween()
		tw.tween_interval(delay)
		tw.chain().set_parallel(true)
		tw.tween_property(sp, "modulate:a", 0.58 - i * 0.06, 0.14)
		tw.tween_property(sp, "position", sp.position + Vector2(randf_range(-150.0, 150.0), randf_range(-250.0, -140.0)), 1.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(sp, "scale", Vector2(1.25 + i * 0.18, 1.25 + i * 0.18), 1.15).set_trans(Tween.TRANS_CUBIC)
		tw.tween_property(sp, "rotation", sp.rotation + randf_range(-1.4, 1.4), 1.15)
		tw.tween_property(sp, "modulate:a", 0.0, 0.65).set_delay(0.50)
		tw.chain().set_parallel(false)
		tw.tween_callback(sp.queue_free)


func _flick_ash() -> void:
	if not cig_lit or game_over or (ash_mm < 2.0 and not (tutorial_active and tutorial_step == 4)):
		return
	if is_inhaling:
		_release_inhale(true)
	var in_red_zone := ash_mm >= 14.0
	hand_state = "flicking"
	ash_mm = 0.0

	_reset_hand_tween()
	# 先向上蓄力 0.08s -> 干脆下甩切换弹灰图并抛洒火星碎屑 -> 平滑回弹
	hand_tween.tween_property(rh_anim_pivot, "position", right_idle_pos + Vector2(20.0, -18.0), 0.08).set_trans(Tween.TRANS_SINE)
	hand_tween.tween_callback(func():
		right_hand_sprite.texture = tex_rh_flick
		_spawn_ash_sparks_2d()
	)
	hand_tween.tween_property(rh_anim_pivot, "position", right_idle_pos + Vector2(-18.0, 28.0), 0.09).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	hand_tween.parallel().tween_property(rh_anim_pivot, "rotation_degrees", -18.0, 0.09)
	hand_tween.tween_interval(0.22)
	hand_tween.tween_callback(func(): right_hand_sprite.texture = tex_rh_hold)
	hand_tween.tween_property(rh_anim_pivot, "position", right_idle_pos, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hand_tween.parallel().tween_property(rh_anim_pivot, "rotation_degrees", 0.0, 0.22)
	hand_tween.tween_callback(func(): hand_state = "idle")

	if in_red_zone or (tutorial_active and tutorial_step == 4):
		perfect_flicks += 1
		var mult := 1.5 + (0.5 if talent_watch_glint else 0.0)
		var bonus := int(180 * mult)
		_add_brag(bonus)
		suspicion = maxf(0.0, suspicion - 8.0)
		hit_stop_timer = 0.12
		audio_mgr.play_sfx("SFX_Ash_Flick_Perfect.wav")
		_spawn_float_text("无形装逼暴击 x%.1f！+%d 逼格！" % [mult, bonus], Color(1.0, 0.86, 0.24), 30)
		_trigger_watch_flex_2d()
	else:
		audio_mgr.play_sfx("SFX_Ash_Flick_Perfect.wav", 0.88)
		_add_brag(60)
		_spawn_float_text("帅气弹灰 +60 逼格", Color(0.85, 0.92, 1.0), 22)

	if tutorial_active and tutorial_step == 4:
		smoke_ring_charges = maxi(smoke_ring_charges, 1)
		tutorial_step = 5
		_spawn_doubt_bubble(true)
		_spawn_float_text("✓ 第 4/5 步完成！快右键打爆阿强头顶的怀疑气泡！", Color(0.35, 1.0, 0.55), 24)


func _spawn_ash_sparks_2d() -> void:
	var origin := ember_anchor.global_position
	for i in range(14):
		var r := ColorRect.new()
		r.size = Vector2(randf_range(4.0, 8.0), randf_range(4.0, 8.0))
		r.position = origin + Vector2(randf_range(-12.0, 12.0), randf_range(-8.0, 8.0))
		r.color = Color(1.0, 0.48, 0.15) if i < 5 else Color(0.70, 0.70, 0.74)
		layer_fx.add_child(r)
		falling_ash_bits.append({"node": r, "vel": Vector2(randf_range(-90.0, 60.0), randf_range(-130.0, -25.0))})


func _trigger_watch_flex_2d() -> void:
	left_hand_sprite.texture = tex_lh_zippo
	zippo_flame_anchor.visible = false
	watch_star_anchor.visible = true
	var t := create_tween()
	t.tween_property(lh_anim_pivot, "position", Vector2(280.0, 560.0), 0.18).set_trans(Tween.TRANS_BACK)
	t.parallel().tween_property(watch_star_anchor, "rotation_degrees", 180.0, 0.70)
	t.tween_interval(0.55)
	t.tween_property(lh_anim_pivot, "position", left_hidden_pos, 0.25)
	t.tween_callback(func(): watch_star_anchor.visible = false)


func _exhale_smoke_ring(target_pos: Vector2) -> void:
	if not cig_lit or (smoke_ring_charges <= 0 and aura < 2) or game_over:
		return
	if smoke_ring_charges > 0:
		smoke_ring_charges -= 1
	else:
		aura -= 2
	audio_mgr.play_sfx("SFX_Smoke_Exhale_Whoosh.wav", 0.85)

	var start_pos := Vector2(640.0, 680.0)
	var dir := (target_pos - start_pos).normalized()
	var sp := Sprite2D.new()
	sp.texture = tex_ring
	sp.position = start_pos
	sp.scale = Vector2(0.18, 0.18)
	sp.modulate = Color(0.92, 0.96, 1.0, 0.88)
	layer_fx.add_child(sp)
	flying_rings.append({"node": sp, "vel": dir * 760.0, "t": 0.0, "hit_aq": false})
	_rebuild_card_buttons()


func _spawn_doubt_bubble(is_tutorial := false) -> void:
	# 教学前 4 步绝不生成怀疑气泡
	if tutorial_active and tutorial_step < 5 and not is_tutorial:
		return
	var pn := PanelContainer.new()
	var bx := randf_range(430.0, 670.0)
	var by := randf_range(360.0, 440.0)
	if is_tutorial:
		bx = 520.0
		by = 305.0
	pn.position = Vector2(bx, by)
	pn.add_theme_stylebox_override("panel", _make_box_style(Color(0.32, 0.06, 0.08, 0.92), Color(1.0, 0.32, 0.32, 0.95), 14, 8))
	pn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(pn)
	var lb := Label.new()
	lb.text = "💬 " + (DOUBT_LINES[0] if is_tutorial else DOUBT_LINES[randi() % DOUBT_LINES.size()])
	lb.add_theme_font_size_override("font_size", 15)
	lb.add_theme_color_override("font_color", Color(1.0, 0.88, 0.88))
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pn.add_child(lb)
	doubt_bubbles.append({"node": pn, "vy": 26.0, "base_x": bx, "phase": randf() * 6.28, "is_tut": is_tutorial, "stay_t": 0.0})


func _pop_doubt_bubble(idx: int, pos: Vector2) -> void:
	var b: Dictionary = doubt_bubbles[idx]
	var pn: PanelContainer = b["node"]
	pn.queue_free()
	doubt_bubbles.remove_at(idx)

	suspicion = maxf(0.0, suspicion - 10.0)
	aura = mini(max_aura, aura + 1)
	_set_aqiang_state("cough", 1.8)
	audio_mgr.play_sfx("SFX_Card_Play_Combo.wav", 1.35)
	_spawn_float_text("打爆怀疑气泡！-10%怀疑 & +1气场！", Color(0.55, 0.95, 1.0), 25)
	_rebuild_card_buttons()

	# 爆裂粒子
	for i in range(6):
		var sp := Sprite2D.new()
		sp.texture = tex_wisp
		sp.position = pos
		sp.scale = Vector2(0.18, 0.18)
		sp.modulate = Color(1.0, 0.55, 0.55, 0.85)
		layer_fx.add_child(sp)
		var tw := create_tween()
		tw.set_parallel(true)
		tw.tween_property(sp, "position", pos + Vector2(randf_range(-90, 90), randf_range(-90, 90)), 0.45)
		tw.tween_property(sp, "modulate:a", 0.0, 0.45)
		tw.chain().tween_callback(sp.queue_free)

	if tutorial_active and tutorial_step == 5:
		_finish_tutorial()


func _start_ac_drip() -> void:
	ac_water_drop["active"] = true
	ac_water_drop["warn"] = 1.2
	ac_water_drop["pos"] = Vector2(ember_anchor.global_position.x, 140.0)
	var dp: Polygon2D = ac_water_drop["node"]
	var dl: Line2D = ac_water_drop["line"]
	dp.position = ac_water_drop["pos"]
	dp.visible = true
	dl.points = PackedVector2Array([Vector2(ac_water_drop["pos"].x, 120.0), Vector2(ac_water_drop["pos"].x, 560.0)])
	dl.visible = true
	lbl_alert.text = "⚠️ 空调滴水落向烟头！快晃鼠标移开或按 [空格] 抖手躲开！"


func _dodge_ac_drip_by_flick() -> void:
	_end_ac_drip(false)
	_spawn_float_text("帅气抖手躲过空调滴水！", Color(0.45, 0.92, 1.0), 24)


func _end_ac_drip(hit_cig: bool) -> void:
	ac_water_drop["active"] = false
	(ac_water_drop["node"] as Polygon2D).visible = false
	(ac_water_drop["line"] as Line2D).visible = false
	if not door_crisis_active:
		lbl_alert.text = ""
	if hit_cig and cig_lit:
		cig_lit = false
		_release_inhale(true)
		target_cam_zoom = 1.0
		hand_state = "idle"
		audio_mgr.play_sfx("SFX_WateringCan_Pour.wav", 1.5)
		_spawn_float_text("滋啦！空调水把烟浇灭了！按 [F] 重新点火！", Color(0.45, 0.85, 1.0), 26)
		_rebuild_card_buttons()


func _start_door_crisis() -> void:
	door_crisis_active = true
	door_crisis_count += 1
	door_crisis_timer = 4.2
	_release_inhale(true)
	hand_state = "stealth"
	target_cam_zoom = 1.0

	door_shadow_poly.visible = true
	door_shadow_poly.position = Vector2(140.0, 420.0)
	audio_mgr.play_sfx("SFX_Door_Handle_Stealth_Alert.wav")
	audio_mgr.play_bgm("BGM_03_Tension_Crisis_Heartbeat.wav", true)

	# 右手火速藏出底部，左手切浇花壶
	left_hand_sprite.texture = tex_lh_water
	zippo_flame_anchor.visible = false
	watch_star_anchor.visible = false
	water_particles.emitting = true
	_reset_hand_tween()
	hand_tween.set_parallel(true)
	hand_tween.tween_property(rh_anim_pivot, "position", Vector2(1140.0, 960.0), 0.18)
	hand_tween.tween_property(lh_anim_pivot, "position", Vector2(310.0, 565.0), 0.22).set_trans(Tween.TRANS_BACK)

	# 生成 4 团残烟供鼠标划动扇散
	for i in range(4):
		var sp := Sprite2D.new()
		sp.texture = tex_wisp
		sp.position = Vector2(320.0 + i * 195.0, 260.0 + (i % 2) * 140.0)
		sp.scale = Vector2(0.85, 0.85)
		sp.modulate = Color(0.88, 0.92, 0.98, 0.78)
		layer_fx.add_child(sp)
		door_smoke_blobs.append({"node": sp, "hp": 1})


func _finish_door_crisis(ok: bool) -> void:
	door_crisis_active = false
	door_shadow_poly.visible = false
	door_alert_glow.modulate.a = 0.0
	water_particles.emitting = false
	lbl_alert.text = ""
	for b in door_smoke_blobs:
		(b["node"] as Sprite2D).queue_free()
	door_smoke_blobs.clear()

	_reset_hand_tween()
	hand_tween.set_parallel(true)
	hand_tween.tween_property(lh_anim_pivot, "position", left_hidden_pos, 0.28)
	hand_tween.tween_property(rh_anim_pivot, "position", right_idle_pos, 0.28)
	hand_tween.chain().set_parallel(false)
	hand_tween.tween_callback(func(): hand_state = "idle")

	if ok:
		_add_brag(250)
		_spawn_float_text("+250 逼格！扇散残烟完美躲过查岗！", Color(0.35, 1.0, 0.55), 28)
	else:
		brag_score = maxi(0, brag_score - 400)
		suspicion = minf(100.0, suspicion + 20.0)
		cam_shake = 12.0
		audio_mgr.play_sfx("SFX_Ash_Drop_Fail.wav")
		_spawn_float_text("-400 逼格！残烟没扇散被抓包！", Color(1.0, 0.30, 0.30), 28)

	if sigma_timer > 0.0:
		audio_mgr.play_bgm("BGM_02_Sigma_LeiTingJiaHao_Phonk.wav", true)
	else:
		audio_mgr.play_bgm("BGM_01_ChillNight_LoFi.wav", true)


func _trigger_ash_drop() -> void:
	ash_mm = 0.0
	ash_drops += 1
	brag_score = maxi(0, brag_score - 200)
	suspicion = minf(100.0, suspicion + 12.0)
	cam_shake = 10.0
	audio_mgr.play_sfx("SFX_Ash_Drop_Fail.wav")
	audio_mgr.play_voice("Char00_Player/P_06_掉灰社死.mp3")
	_spawn_float_text("-200 逼格！烟灰掉裤裆社死！", Color(1.0, 0.32, 0.32), 28)


func _trigger_cough_overload() -> void:
	_release_inhale(true)
	target_cam_zoom = 1.0
	hand_state = "idle"
	_trigger_ash_drop()


# ---------------------------------------------------------------------------
# 6. 卡牌、《小丑牌》跳分结算、质询与三幕收尾
# ---------------------------------------------------------------------------
func _draw_initial_hand() -> void:
	hand_cards.clear()
	for id in ["A01", "R07", "T03", "J01"]:
		var c := data_mgr.get_card_by_id(id)
		if not c.is_empty():
			hand_cards.append(c)
	_rebuild_card_buttons()


func _refresh_hand_cards() -> void:
	hand_cards.clear()
	var pool := data_mgr.cards.duplicate()
	pool.shuffle()
	for c in pool:
		if hand_cards.size() >= 4:
			break
		if not hand_cards.has(c):
			hand_cards.append(c)
	_rebuild_card_buttons()


func _rebuild_card_buttons() -> void:
	if cards_hbox == null:
		return
	for ch in cards_hbox.get_children():
		ch.queue_free()
	for i in range(hand_cards.size()):
		var c := hand_cards[i]
		var f := str(c.get("faction", "tech"))
		var col: Color = GameData.FACTION_COLORS.get(f, Color.WHITE)
		var cost := maxi(0, int(c.get("cost", 1)) - (1 if talent_abstract_king and f == "abstract" else 0))
		var can_play := cig_lit and aura >= cost

		var slot := Control.new()
		slot.custom_minimum_size = Vector2(168, 116)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cards_hbox.add_child(slot)

		var b := Button.new()
		b.position = Vector2(0, 0 if can_play else 12)
		b.size = Vector2(168, 102)
		b.focus_mode = Control.FOCUS_NONE
		var border_col := col.lightened(0.20) if can_play else Color(0.28, 0.30, 0.34, 0.55)
		var bg_col := Color(0.06, 0.10, 0.16, 0.92) if can_play else Color(0.03, 0.04, 0.06, 0.68)
		var st_norm := _make_box_style(bg_col, border_col, 8, 6)
		if can_play:
			st_norm.set_border_width_all(3)
		b.add_theme_stylebox_override("normal", st_norm)
		var st_hov := _make_box_style(Color(0.12, 0.18, 0.28, 0.98), col.lightened(0.45), 8, 6)
		st_hov.set_border_width_all(3)
		b.add_theme_stylebox_override("hover", st_hov)

		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.offset_left = 7
		vb.offset_right = -7
		vb.offset_top = 5
		vb.offset_bottom = -5
		vb.add_theme_constant_override("separation", 3)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(vb)

		var hdr := HBoxContainer.new()
		hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(hdr)
		var l_key := Label.new()
		l_key.text = "[%d] %s" % [i + 1, GameData.FACTION_NAMES.get(f, f)]
		l_key.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_key.add_theme_color_override("font_color", col.lightened(0.22) if can_play else Color(0.50, 0.53, 0.58))
		l_key.add_theme_font_size_override("font_size", 12)
		l_key.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr.add_child(l_key)

		var l_cost := Label.new()
		l_cost.text = ("耗气:%d" % cost) if can_play else ("先按F点烟" if not cig_lit else "气场不足")
		l_cost.add_theme_color_override("font_color", Color(0.50, 0.94, 1.0) if can_play else Color(1.0, 0.36, 0.36))
		l_cost.add_theme_font_size_override("font_size", 11)
		l_cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hdr.add_child(l_cost)

		var l_nm := Label.new()
		l_nm.text = str(c.get("name", ""))
		l_nm.clip_text = true
		l_nm.add_theme_font_size_override("font_size", 14)
		l_nm.add_theme_color_override("font_color", Color(1, 1, 1) if can_play else Color(0.62, 0.65, 0.70))
		l_nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(l_nm)

		var l_eff := Label.new()
		l_eff.text = "+%d逼格 | %s" % [int(c.get("brag", 100)), str(c.get("effect", ""))]
		l_eff.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l_eff.max_lines_visible = 2
		l_eff.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l_eff.add_theme_font_size_override("font_size", 11)
		l_eff.add_theme_color_override("font_color", Color(0.84, 0.89, 0.95) if can_play else Color(0.52, 0.55, 0.60))
		l_eff.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(l_eff)

		var idx := i
		b.pressed.connect(func(): _play_card(idx))
		slot.add_child(b)


func _play_card(idx: int) -> void:
	if idx < 0 or idx >= hand_cards.size() or not cig_lit or game_over or quiz_active:
		return
	var c := hand_cards[idx]
	var f := str(c.get("faction", "tech"))
	var cost := maxi(0, int(c.get("cost", 1)) - (1 if talent_abstract_king and f == "abstract" else 0))
	if aura < cost:
		_spawn_float_text("气场不足！左键按住深吸一口再出牌！", Color(1.0, 0.45, 0.35), 24)
		return
	aura -= cost

	var cid := str(c.get("id", ""))
	var base_brag := float(c.get("brag", 100))
	var susp_delta := maxf(10.0, float(c.get("suspicion", 10)) + 6.0)

	var ash_mult := 1.0 + clampf(ash_mm / 20.0, 0.0, 1.0) * 1.5
	var matched := (cid == "A01") or (last_faction == "A01" and prev_last_faction != "") or (f == last_faction)
	combo_streak = (combo_streak + 1) if matched else 1
	prev_last_faction = last_faction
	last_faction = "A01" if cid == "A01" else f

	var combo_mult := 1.0 + minf(3, combo_streak - 1) * 0.25
	if cid == "R07":
		base_brag *= 1.8
	if cid == "A03":
		suspicion = 0.0
		susp_delta = 0.0
		_set_aqiang_state("cpu_burn", 3.2)
		_show_npc_bubble("啥？身材曼妙和这有啥关系？我 CPU 烧了……", "cpu_burn", "Char01_AQiang/AQ_04_CPU干烧.mp3")
	if cid == "A05" or cid == "T10" or combo_streak >= 3:
		_activate_sigma_mode()
	if sigma_timer > 0.0:
		combo_mult *= 1.5

	var total_brag := int(round(base_brag * ash_mult * combo_mult))
	_show_balatro_jump(int(base_brag), ash_mult, combo_mult, total_brag, str(c.get("name", "")))
	_add_brag(total_brag)

	if suspicion_freeze_timer <= 0.0 and no_suspicion_turns <= 0 and cid != "A03" and not tutorial_active:
		if talent_social_aura:
			susp_delta *= 0.8
		suspicion = clampf(suspicion + susp_delta, 0.0, 100.0)

	audio_mgr.play_sfx("SFX_Card_Play_Combo.wav", 1.0 + minf(3, combo_streak - 1) * 0.12)
	if f == "tech":
		audio_mgr.play_voice("Char00_Player/P_02_科技风口.mp3")
	elif f == "jianghu":
		audio_mgr.play_voice("Char00_Player/P_03_沧桑金句.mp3")
	cam_shake = 7.0 if total_brag >= 400 else 3.5

	if tutorial_active and tutorial_step == 3:
		ash_mm = maxf(ash_mm, 9.0)
		tutorial_step = 4
		_spawn_float_text("✓ 第 3/5 步完成！成功吹出第一句牛！", Color(0.35, 1.0, 0.55), 24)

	hand_cards.remove_at(idx)
	if hand_cards.is_empty():
		_refresh_hand_cards()
	else:
		_rebuild_card_buttons()


func _show_balatro_jump(base_b: int, ash_m: float, combo_m: float, total_b: int, card_name: String) -> void:
	balatro_panel.visible = true
	balatro_panel.scale = Vector2(0.82, 0.82)
	balatro_sticker.visible = total_b >= 220
	balatro_sticker.text = "夯！" if total_b >= 500 else ("降维打击！" if total_b >= 300 else "装到了！")
	cam_shake = maxf(cam_shake, 8.5 if total_b >= 400 else 5.0)
	var tw := create_tween()
	tw.tween_property(balatro_panel, "scale", Vector2(1.08, 1.08), 0.12).set_trans(Tween.TRANS_BACK)
	tw.parallel().tween_method(func(val: float):
		balatro_lbl.text = "【%s】 基础 %d × 悬灰 %.1fx × 连招 %.2fx = +%d 逼格！" % [card_name, base_b, ash_m, combo_m, int(round(val))]
	, 0.0, float(total_b), 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(balatro_panel, "scale", Vector2(1.0, 1.0), 0.08)
	tw.tween_interval(1.30)
	tw.tween_callback(func():
		balatro_panel.visible = false
		balatro_sticker.visible = false
	)


func _add_brag(amount: int) -> void:
	brag_score += amount
	var goal: int = ACT_GOALS[act_index - 1]
	if brag_score >= goal:
		_advance_act_or_end()


func _advance_act_or_end() -> void:
	if ending_countdown > 0.0 or game_over:
		return
	if act_index < 3:
		audio_mgr.play_sfx("SFX_Victory_Fanfare_HangBao.wav")
		_spawn_float_text("第 %d 幕达标！选一个续烟天赋进入下一幕！" % act_index, Color(1.0, 0.85, 0.25), 30)
		_open_talent_choice()
	elif act_index == 3 and not rocket_launched:
		rocket_launched = true
		rocket_launching = true
		rocket_root.visible = true
		rocket_vel_y = 60.0
		cam_shake = 12.0
		audio_mgr.play_sfx("SFX_Victory_Fanfare_HangBao.wav")
		_set_aqiang_state("shock", 4.0)
		_show_npc_bubble("卧槽！！窗外真飞起一根胶带手搓土火箭？！哥我服了！", "shock", "Char01_AQiang/AQ_02_被吹服.mp3")
		_spawn_float_text("第 3 幕收官！窗外土火箭点火升空！", Color(1.0, 0.82, 0.22), 32)
		ending_countdown = 2.8


func _open_talent_choice() -> void:
	cig_lit = false
	_release_inhale(true)
	target_cam_zoom = 1.0
	hand_state = "idle"
	talent_modal_active = true
	var pool := GameData.TALENTS.duplicate()
	pool.shuffle()
	talent_choices = [pool[0], pool[1], pool[2]]
	for i in range(3):
		var t: Dictionary = talent_choices[i]
		talent_btns[i].text = "【%s】\n%s" % [str(t["name"]), str(t["desc"])]
	talent_panel.visible = true
	modal_overlay.visible = true


func _pick_talent(idx: int) -> void:
	var tid := str(talent_choices[idx]["id"])
	active_talents.append(tid)
	match tid:
		"watch_glint": talent_watch_glint = true
		"iron_lung":
			talent_iron_lung = true
			max_aura += 2
		"wind_palm":
			talent_wind_palm = true
			ash_drop_limit = 25.0
		"social_aura": talent_social_aura = true
		"abstract_king": talent_abstract_king = true

	talent_modal_active = false
	talent_panel.visible = false
	modal_overlay.visible = false
	act_index = mini(3, act_index + 1)
	cig_burn = 0.0
	ash_mm = 0.0
	aura = mini(max_aura, aura + 2)
	_show_npc_bubble("进入第 %d 幕！按 F 键用 Zippo 点燃下一支烟！" % act_index, "idle", "")
	_rebuild_card_buttons()


func _activate_sigma_mode() -> void:
	if sigma_timer <= 0.0:
		audio_mgr.play_voice("Char00_Player/P_05_爆气形态.mp3")
		audio_mgr.play_bgm("BGM_02_Sigma_LeiTingJiaHao_Phonk.wav", true)
		_spawn_float_text("随橙想——【雷霆嘉豪】爆气降临！", Color(0.92, 0.45, 1.0), 32)
	sigma_timer = 15.0


func _start_quiz() -> void:
	quiz_active = true
	quiz_ring_hits = 0
	_release_inhale(true)
	target_cam_zoom = 1.18
	speed_lines_ctrl.visible = true
	var q := data_mgr.get_quiz_level_1()
	quiz_lbl_q.text = "阿强推眼镜拍案打断你：\n“%s”" % str(q.get("question", ""))
	quiz_timer = 5.0
	quiz_panel.visible = true
	modal_overlay.visible = true
	_set_aqiang_state("doubt", 5.0)
	audio_mgr.play_voice("Char01_AQiang/AQ_03_轻度怀疑.mp3")


func _resolve_quiz(choice: int) -> void:
	quiz_active = false
	quiz_panel.visible = false
	modal_overlay.visible = false
	speed_lines_ctrl.visible = false
	target_cam_zoom = 1.0
	if choice == 0:
		suspicion = 0.0
		_add_brag(320)
		_set_aqiang_state("cpu_burn", 3.2)
		audio_mgr.play_voice("Char00_Player/P_04_已读乱回.mp3")
		_show_npc_bubble("啥？身材曼妙和这有啥关系？我 CPU 烧了……", "cpu_burn", "Char01_AQiang/AQ_04_CPU干烧.mp3")
	elif choice == 1:
		suspicion = maxf(0.0, suspicion - 15.0)
		_add_brag(180)
		_show_npc_bubble("原来如此！大佬体验生活呢，是我浅薄了！", "idle", "Char01_AQiang/AQ_02_被吹服.mp3")
	else:
		suspicion = minf(100.0, suspicion + 24.0)
		audio_mgr.play_bgm("BGM_04_Comedy_Drop_Sting.wav", false)
		_show_npc_bubble("哥你别硬扯了，越描越黑啊……", "doubt", "")


func _finish_game() -> void:
	game_over = true
	_release_inhale(true)
	target_cam_zoom = 1.0
	var tier := "拉完了"
	var stamp := "拉完了"
	var col := "#99aabb"
	if suspicion >= 100.0 and not rocket_launched:
		tier = "拉完了（怀疑度爆表社死）"
		stamp = "社死！"
		col = "#ff5555"
	elif brag_score >= 3400:
		tier = "夯爆了（阳台传奇）"
		stamp = "夯爆了！"
		col = "#ffcc33"
	elif brag_score >= 3000:
		tier = "顶级（火箭冲天）"
		stamp = "顶级！"
		col = "#ff8833"
	elif brag_score >= 1800:
		tier = "人上人（小有格调）"
		stamp = "人上人"
		col = "#55ccff"
	elif brag_score >= 800:
		tier = "NPC（勉强混个脸熟）"
		stamp = "NPC"
		col = "#aaddaa"

	result_stamp.text = stamp
	result_lbl.text = (
		"[center][font_size=24][color=%s]【从夯到拉】本局评级：%s[/color][/font_size][/center]\n\n" % [col, tier]
		+ "• 最终吹牛逼格：[b]%d[/b] / 3000\n" % brag_score
		+ "• 帅气暴击弹灰：[b]%d[/b] 次\n" % perfect_flicks
		+ "• 掉灰社死次数：[b]%d[/b] 次\n" % ash_drops
		+ "• 窗外手搓土火箭：[b]%s[/b]\n" % ("已轰鸣升空！" if rocket_launched else "未达第 3 幕目标")
	)
	result_panel.visible = true
	modal_overlay.visible = true


func _crossfade_aqiang_texture(new_tex: Texture2D) -> void:
	if new_tex == null or aqiang_sprite_main.texture == new_tex:
		return
	aqiang_sprite_prev.texture = aqiang_sprite_main.texture
	aqiang_sprite_prev.visible = true
	aqiang_sprite_prev.modulate = NIGHT_TINT
	aqiang_sprite_main.texture = new_tex
	aqiang_sprite_main.modulate = Color(NIGHT_TINT.r, NIGHT_TINT.g, NIGHT_TINT.b, 0.0)
	if aq_fade_tween and aq_fade_tween.is_valid():
		aq_fade_tween.kill()
	aq_fade_tween = create_tween()
	aq_fade_tween.set_parallel(true)
	aq_fade_tween.tween_property(aqiang_sprite_main, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_SINE)
	aq_fade_tween.tween_property(aqiang_sprite_prev, "modulate:a", 0.0, 0.20).set_trans(Tween.TRANS_SINE)
	aq_fade_tween.chain().set_parallel(false)
	aq_fade_tween.tween_callback(func(): aqiang_sprite_prev.visible = false)


func _set_aqiang_state(st: String, hold_sec: float = 0.0) -> void:
	aq_state = st
	aq_state_timer = hold_sec
	aqiang_cpu_smoke.emitting = (st == "cpu_burn")
	var target_tex := tex_aq_doubt if suspicion >= 50.0 else tex_aq_idle
	match st:
		"doubt":
			target_tex = tex_aq_doubt
		"shock":
			target_tex = tex_aq_shock
		"cpu_burn":
			target_tex = tex_aq_cpu
	_crossfade_aqiang_texture(target_tex)

	if aq_act_tween and aq_act_tween.is_valid():
		aq_act_tween.kill()
	aq_act_tween = create_tween()
	if st == "shock" or st == "doubt":
		# 先压缩再猛放大后仰的弹性演出
		aq_act_tween.tween_property(self, "aq_bounce_scale", Vector2(1.06, 0.94), 0.07).set_trans(Tween.TRANS_SINE)
		aq_act_tween.tween_property(self, "aq_bounce_scale", Vector2(1.12, 1.10), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		aq_act_tween.tween_property(self, "aq_bounce_scale", Vector2.ONE, 0.24)
	elif st == "speak":
		aq_act_tween.tween_property(self, "aq_bounce_scale", Vector2(1.03, 0.98), 0.08)
		aq_act_tween.tween_property(self, "aq_bounce_scale", Vector2.ONE, 0.14)
	elif st == "cough":
		aq_act_tween.tween_property(self, "aq_bounce_scale", Vector2(0.95, 1.06), 0.10)
		aq_act_tween.tween_property(self, "aq_bounce_scale", Vector2.ONE, 0.22)
	else:
		aq_act_tween.tween_property(self, "aq_bounce_scale", Vector2.ONE, 0.18)


func _show_npc_bubble(txt: String, st_name: String, voice_path: String) -> void:
	lbl_bubble.text = "阿强：" + txt
	bubble_panel.visible = true
	bubble_timer = 4.5
	if st_name != "":
		_set_aqiang_state(st_name, 2.4)
	if voice_path != "":
		audio_mgr.play_voice(voice_path)


func _toggle_healthy_mode(on: bool) -> void:
	healthy_mode = on
	healthy_lollipop.visible = on


func _refresh_ui(dt: float = 0.016) -> void:
	var act_names := ["第 1 幕：职场往事", "第 2 幕：隐世富豪", "第 3 幕：手搓火箭"]
	var goal: int = ACT_GOALS[act_index - 1]
	lbl_act.text = "%s (%d/3支) %s" % [act_names[act_index - 1], act_index, ("(已燃)" if cig_lit else "(按F点火)")]
	lbl_combo.text = "连招：%d | 悬灰：%.0fmm%s" % [combo_streak, ash_mm, (" | 雷霆嘉豪爆气!" if sigma_timer > 0.0 else "")]
	lbl_brag.text = "本幕逼格：%d / %d" % [brag_score, goal]
	bar_brag.max_value = goal
	display_brag_val = lerpf(display_brag_val, float(mini(brag_score, goal)), minf(1.0, dt * 8.0))
	bar_brag.value = display_brag_val
	var frz := " (冻结%.1fs)" % suspicion_freeze_timer if suspicion_freeze_timer > 0.0 else ""
	lbl_suspicion.text = "怀疑度：%d%%%s" % [int(suspicion), frz]
	display_suspicion_val = lerpf(display_suspicion_val, suspicion, minf(1.0, dt * 8.0))
	bar_suspicion.value = display_suspicion_val
	lbl_aura.text = "气场:%d | 烟圈:%d" % [aura, smoke_ring_charges]

	tutorial_panel.visible = tutorial_active
	if tutorial_active:
		var steps_txt := [
			"【教学 1/5】按 [F 键] 掏出 Zippo 点燃你的第一支烟",
			"【教学 2/5】按住 [鼠标左键 / W键] 深吸一口，等节奏条进金色区松手攒气场！",
			"【教学 3/5】点击底部发光卡牌（或按键盘 1~4 键）吹出第一句牛！",
			"【教学 4/5】按 [空格键] 帅气弹掉烟灰拿暴击！",
			"【教学 5/5】把鼠标移向阿强身旁飘出的红色“怀疑气泡”，按 [鼠标右键] 吐烟圈打爆它！",
		]
		lbl_tutorial.text = steps_txt[clampi(tutorial_step - 1, 0, 4)]

	if inhale_bar_root.visible:
		var t_c := clampf(inhale_t, 0.0, 1.0)
		inhale_cursor.position.x = lerpf(0.0, INHALE_BAR_W - INHALE_CURSOR_W, t_c)
		inhale_progress_fill.size.x = lerpf(0.0, INHALE_BAR_W, t_c)
		if t_c >= 0.85:
			inhale_progress_fill.color = Color(1.0, 0.28, 0.24, 0.96)
		elif t_c >= 0.55:
			inhale_progress_fill.color = Color(1.0, 0.88, 0.22, 0.98)
		else:
			inhale_progress_fill.color = Color(0.32, 0.95, 0.52, 0.95)


# ---------------------------------------------------------------------------
# 7. 自动化自检 & 实机截图 (preview_2d_theater_v1.png)
# ---------------------------------------------------------------------------
func _setup_clean_preview() -> void:
	in_main_menu = false
	main_menu_overlay.visible = false
	hud_root.visible = true
	layer_hands.visible = true
	for ch in float_layer.get_children():
		ch.queue_free()
	for b in doubt_bubbles:
		(b["node"] as PanelContainer).queue_free()
	doubt_bubbles.clear()
	tutorial_active = true
	tutorial_step = 3
	cig_lit = true
	aura = 1
	brag_score = 460
	display_brag_val = 460.0
	suspicion = 24.0
	display_suspicion_val = 24.0
	ash_mm = 11.0
	_show_npc_bubble("哥，今天加班累不累？展开说说！", "idle", "")
	_draw_initial_hand()
	_refresh_ui(1.0)


func _run_self_test_and_capture() -> void:
	in_main_menu = false
	main_menu_overlay.visible = false
	hud_root.visible = true
	layer_hands.visible = true
	tutorial_active = true
	tutorial_step = 1
	aura = 2
	brag_score = 460
	display_brag_val = 460.0
	ash_mm = 10.0

	assert(tex_aq_idle != null and tex_aq_doubt != null and tex_aq_shock != null and tex_aq_cpu != null)
	assert(tex_rh_hold != null and tex_rh_flick != null and tex_lh_zippo != null and tex_lh_water != null)
	assert(tex_ring != null and tex_wisp != null and bg_sprite.texture != null)
	print("SELF_TEST_2D_TEXTURES_OK")

	# 1. F 点火
	await get_tree().process_frame
	var lh0 := lh_anim_pivot.position
	_ignite_cigarette()
	for _k in range(300):
		await get_tree().process_frame
		if zippo_flame_anchor.visible:
			break
	var f_ok := lh_anim_pivot.position.distance_to(lh0) > 100.0 and zippo_flame_anchor.visible
	print("SELF_TEST_2D_F:", f_ok, " delta=", lh_anim_pivot.position.distance_to(lh0), " flame=", zippo_flame_anchor.visible)
	await get_tree().create_timer(1.1).timeout

	# 2. 实时轮询深吸：测试进度条游标/彩色填充条、右手缩放与 Camera2D 联动 + 松手 0.3s 淡出隐藏
	_test_force_inhale = true
	await get_tree().create_timer(0.95).timeout
	var inh_ok := is_inhaling and inhale_t > 0.45 and inhale_cursor.position.x > 85.0 and inhale_progress_fill.size.x > 85.0 and rh_anim_pivot.scale.x > 0.54 and camera.zoom.x > 1.03
	print("SELF_TEST_2D_INHALE:", inh_ok, " t=", inhale_t, " cur_x=", inhale_cursor.position.x, " fill_w=", inhale_progress_fill.size.x, " rh_sc=", rh_anim_pivot.scale.x, " zoom=", camera.zoom.x)
	_test_force_inhale = false
	await get_tree().create_timer(0.50).timeout
	var hide_ok := not inhale_bar_root.visible
	print("SELF_TEST_2D_INHALE_HIDE:", hide_ok)

	# 3. 空格弹灰 + 炫金表
	ash_mm = 15.0
	_flick_ash()
	await get_tree().create_timer(0.18).timeout
	var flk_ok := falling_ash_bits.size() > 0
	print("SELF_TEST_2D_FLICK:", flk_ok, " bits=", falling_ash_bits.size())
	await get_tree().create_timer(0.9).timeout

	# 4. 怀疑气泡安全区校验 (Y ∈ [210, 460]) + 右键烟圈打爆
	_spawn_doubt_bubble(true)
	var b_pn: PanelContainer = doubt_bubbles[0]["node"]
	var bub_y_ok := b_pn.position.y >= 210.0 and b_pn.position.y <= 460.0
	var target_b: Vector2 = b_pn.position + Vector2(60, 18)
	_exhale_smoke_ring(target_b)
	await get_tree().create_timer(0.15).timeout
	var rng_ok := flying_rings.size() > 0 and bub_y_ok
	print("SELF_TEST_2D_RING:", rng_ok, " bub_y=", b_pn.position.y)
	await get_tree().create_timer(0.6).timeout

	# 5. 重置干净展示帧并截屏（教学第 3 步无怀疑气泡挡教学框，亮金色/亮红色顶条清晰）
	_setup_clean_preview()
	await get_tree().create_timer(0.45).timeout

	var img := get_viewport().get_texture().get_image()
	img.save_png("d:/AI/yangtaichouyan/preview_2d_theater_v1.png")
	print("CAPTURE_2D_THEATER_SAVED")
	assert(f_ok and inh_ok and hide_ok and flk_ok and rng_ok)
	print("SELF_TEST_2D_ALL_PASS")
	get_tree().quit()
