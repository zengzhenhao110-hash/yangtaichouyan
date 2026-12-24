extends Node3D

# ---------------------------------------------------------------------------
# 《阳台论道：这根烟有点狂》 第 1 关：第 4 版（Godot 节点层级真动画 + 主菜单 + 5步教学 + 防遮挡）
# ---------------------------------------------------------------------------

var data_mgr: GameData
var audio_mgr: AudioManager

# 3D 场景与镜头
var world_env: WorldEnvironment
var camera: Camera3D
var base_cam_pos := Vector3(0.06, 1.32, 0.32)
var cam_yaw_deg := 0.0
var cam_pitch_deg := -2.0
var target_yaw_deg := 0.0
var target_pitch_deg := -2.0
var base_fov := 62.0
var target_fov := 62.0
var cam_shake_strength := 0.0

# 第一人称双手节点层级（直接驱动，100% 可靠大幅度动画）
var fp_hands_root: Node3D
var left_pivot: Node3D
var left_base_pos := Vector3(-0.18, -0.14, -0.28)
var left_hidden_pos := Vector3(-0.28, -0.58, -0.32)
var zippo_root: Node3D
var zippo_lid: Node3D
var zippo_flame: Node3D
var zippo_light: OmniLight3D
var watering_can: Node3D
var water_particles: GPUParticles3D

var right_pivot: Node3D
var right_base_pos := Vector3(0.18, -0.14, -0.28)
var cig_root: Node3D
var cig_paper: Node3D
var ember_tip: Node3D
var ash_tip: Node3D
var ember_base_pos := Vector3.ZERO
var ash_base_pos := Vector3.ZERO
var cig_paper_base_pos := Vector3.ZERO
var ember_light: OmniLight3D
var cig_smoke_particles: GPUParticles3D
var healthy_lollipop: Node3D

var hand_state := "idle" # idle / lighting / inhaling / exhaling / flicking / ring / stealth
var hand_tween: Tween

# 3D 阿强关节层级（直接驱动，保留 NPC_3D_Slot 替换位）
var npc_anchor: Node3D
var npc_3d_slot: Node3D
var aqiang_root: Node3D
var aq_torso: Node3D
var aq_head: Node3D
var aq_arm_l: Node3D
var aq_arm_r: Node3D
var aq_state := "idle_sip"
var aq_state_timer := 0.0
var aqiang_cpu_smoke: GPUParticles3D

# 3D 奇观与危机物体
var rocket_node: Node3D
var rocket_flame_light: OmniLight3D
var rocket_smoke: GPUParticles3D
var rocket_launched := false
var rocket_launching := false
var rocket_vel_y := 0.0
var drone_node: Node3D
var drone_active := false
var window_spectacle_node: Node3D

var ac_drip_drop: MeshInstance3D
var ac_drip_warn_timer := 0.0
var ac_drip_falling := false
var next_drip_time := 35.0

var door_shadow_node: MeshInstance3D
var door_crisis_active := false
var door_crisis_timer := 0.0
var next_door_time := 68.0
var door_crisis_count := 0

var flying_ash_chunks: Array[Dictionary] = []
var flying_rings_3d: Array[Dictionary] = []

const ASHTRAY_POS := Vector3(0.88, 1.04, -1.22)
const AQIANG_HEAD_POS := Vector3(0.18, 1.54, -2.55)

var tex_wisp: Texture2D
var tex_ring: Texture2D

# 主菜单 & 教学状态
var in_main_menu := true
var tutorial_active := false
var tutorial_step := 1
var cheatsheet_visible := true

# 三幕式吹牛进度
var match_elapsed := 0.0
var act_index := 1
const ACT_GOALS := [800, 1800, 3000]
var cig_lit := false
var cig_burn := 0.0
var cig_duration := 115.0

var brag_score := 0
var suspicion := 8.0
var suspicion_freeze_timer := 0.0

var aura := 2
var max_aura := 6
var smoke_ring_charges := 1

var is_inhaling := false
var inhale_progress := 0.0
var ash_mm := 0.0
var ash_drop_limit := 23.0
var perfect_flicks := 0
var ash_drops := 0

# 卡牌与连招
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

# 弹窗与结束
var quiz_50_done := false
var quiz_80_done := false
var quiz_active := false
var quiz_timer := 0.0
var talent_modal_active := false
var game_over := false
var ending_countdown := -1.0
var healthy_mode := false

# UI 节点
var ui_layer: CanvasLayer
var root_ctrl: Control
var hud_root: Control
var float_layer: Control

var lbl_act: Label
var lbl_brag: Label
var bar_brag: ProgressBar
var lbl_suspicion: Label
var bar_suspicion: ProgressBar
var lbl_aura: Label
var lbl_combo: Label
var lbl_alert: Label
var lbl_bubble: Label
var bubble_panel: PanelContainer
var bubble_timer := 0.0
var sigma_border: Panel
var sigma_style: StyleBoxFlat

var tutorial_panel: PanelContainer
var lbl_tutorial: Label
var cheatsheet_panel: PanelContainer
var cheatsheet_mini_panel: PanelContainer
var lbl_cheatsheet: Label

var reticle_dot: ColorRect
var aim_hint_panel: PanelContainer
var lbl_aim_hint: Label
var inhale_bar_bg: ColorRect
var inhale_bar_fill: ColorRect
var inhale_bar_gold: ColorRect
var inhale_gold_label: Label

var cards_hbox: HBoxContainer

var main_menu_overlay: ColorRect
var howto_panel: PanelContainer
var modal_overlay: ColorRect
var quiz_panel: PanelContainer
var quiz_lbl_q: Label
var quiz_lbl_time: Label
var talent_panel: PanelContainer
var talent_btns: Array[Button] = []
var talent_choices: Array[Dictionary] = []
var settings_panel: PanelContainer
var result_panel: PanelContainer
var result_lbl: RichTextLabel

var _capture_mode := false
var _capture_timer := 0.0
var _self_test_mode := false


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	for a in OS.get_cmdline_args():
		args.append(a)
	if "--capture-preview" in args:
		_capture_mode = true
	if "--self-test" in args:
		_self_test_mode = true

	data_mgr = GameData.new()
	data_mgr.load_all()

	audio_mgr = AudioManager.new()
	add_child(audio_mgr)

	tex_wisp = ResourceLoader.load("res://resources/upgrade_lv1/FX_Smoke_Wisp.png") as Texture2D
	tex_ring = ResourceLoader.load("res://resources/upgrade_lv1/FX_Smoke_Ring.png") as Texture2D

	_build_3d_world()
	_build_fp_hands_hierarchy()
	_build_aqiang_hierarchy()
	_build_spectacles_and_crises()
	_build_ui()

	_draw_initial_hand()
	_refresh_ui()

	if _self_test_mode:
		_run_self_test_and_capture()
	elif _capture_mode:
		in_main_menu = false
		main_menu_overlay.visible = false
		hud_root.visible = true
		fp_hands_root.visible = true
		tutorial_active = true
		tutorial_step = 3
		cig_lit = true
		aura = 1
		brag_score = 460
		ash_mm = 11.0
		_show_npc_bubble("哥，今天加班累不累？展开说说！", "idle_sip", "")
		_rebuild_card_buttons()
		_refresh_ui()
	else:
		audio_mgr.play_ambient("AMB_01_UrbanVillage_AC_Hum.wav")
		audio_mgr.play_bgm("BGM_01_ChillNight_LoFi.wav", true)
		_enter_main_menu()


# ---------------------------------------------------------------------------
# 1. 3D 场景与低曝光冷暖灯光
# ---------------------------------------------------------------------------
func _build_3d_world() -> void:
	var scene_res := ResourceLoader.load("res://resources/models/Scene01_UrbanVillage.glb") as PackedScene
	if scene_res:
		var inst: Node = scene_res.instantiate()
		inst.name = "Scene01_UrbanVillage"
		add_child(inst)
		_tame_scene_materials(inst)

	world_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.012, 0.026, 0.048, 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.08, 0.15, 0.25, 1.0)
	env.ambient_light_energy = 0.24
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.88
	env.glow_enabled = true
	env.glow_intensity = 0.40
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 1.70
	env.fog_enabled = true
	env.fog_light_color = Color(0.02, 0.06, 0.11, 1.0)
	env.fog_density = 0.020
	world_env.environment = env
	add_child(world_env)

	var door_light := OmniLight3D.new()
	door_light.light_color = Color(1.0, 0.58, 0.22)
	door_light.light_energy = 1.10
	door_light.omni_range = 5.5
	door_light.shadow_enabled = true
	door_light.position = Vector3(-1.35, 1.72, -1.25)
	add_child(door_light)

	var moon_light := DirectionalLight3D.new()
	moon_light.light_color = Color(0.35, 0.60, 0.94)
	moon_light.light_energy = 0.28
	moon_light.rotation_degrees = Vector3(-38.0, -55.0, 0.0)
	moon_light.shadow_enabled = true
	add_child(moon_light)

	var neon_glow := OmniLight3D.new()
	neon_glow.light_color = Color(0.16, 0.72, 0.88)
	neon_glow.light_energy = 0.70
	neon_glow.omni_range = 8.5
	neon_glow.position = Vector3(2.5, 1.3, -3.8)
	add_child(neon_glow)

	camera = Camera3D.new()
	camera.name = "PlayerCamera"
	camera.fov = base_fov
	camera.near = 0.02
	camera.position = base_cam_pos
	camera.rotation_degrees = Vector3(cam_pitch_deg, cam_yaw_deg, 0.0)
	add_child(camera)
	camera.current = true


func _tame_scene_materials(node: Node) -> void:
	if node is Light3D:
		var lt := node as Light3D
		if "DeepCyanGlow" in lt.name or lt.global_position.y < 1.25:
			lt.light_energy = minf(lt.light_energy, 0.12)
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		for si in range(mi.get_surface_override_material_count()):
			var mat := mi.get_active_material(si)
			if mat is StandardMaterial3D:
				var sm := mat.duplicate() as StandardMaterial3D
				var mname := sm.resource_name
				if "Window" in mname or sm.emission_enabled:
					sm.emission_energy_multiplier = 0.55
				if "Interior" in mname or "Wall" in mname:
					sm.albedo_color = sm.albedo_color * 0.48
				mi.set_surface_override_material(si, sm)
	for ch in node.get_children():
		_tame_scene_materials(ch)


func _enforce_matte_skin(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		for si in range(mi.get_surface_override_material_count()):
			var mat := mi.get_active_material(si)
			if mat is StandardMaterial3D:
				var sm := mat as StandardMaterial3D
				if "Skin" in sm.resource_name:
					var dup := sm.duplicate() as StandardMaterial3D
					dup.roughness = 0.84
					dup.metallic_specular = 0.12
					dup.metallic = 0.0
					dup.clearcoat_enabled = false
					mi.set_surface_override_material(si, dup)
				elif "Shirt" in sm.resource_name or "Pants" in sm.resource_name or "Sleeve" in sm.resource_name:
					var dup_c := sm.duplicate() as StandardMaterial3D
					dup_c.roughness = maxf(dup_c.roughness, 0.88)
					dup_c.metallic_specular = minf(dup_c.metallic_specular, 0.12)
					mi.set_surface_override_material(si, dup_c)
	for ch in node.get_children():
		_enforce_matte_skin(ch)


# ---------------------------------------------------------------------------
# 2. 第一人称双手独立节点层级（LeftHandPivot / RightHandPivot）
# ---------------------------------------------------------------------------
func _build_fp_hands_hierarchy() -> void:
	var res := ResourceLoader.load("res://resources/models/FP_Rigged_Hands.glb") as PackedScene
	if res == null:
		return
	fp_hands_root = res.instantiate() as Node3D
	fp_hands_root.name = "FP_Rigged_Hands"
	camera.add_child(fp_hands_root)
	_enforce_matte_skin(fp_hands_root)

	left_pivot = fp_hands_root.find_child("LeftHandPivot", true, false) as Node3D
	right_pivot = fp_hands_root.find_child("RightHandPivot", true, false) as Node3D
	zippo_root = fp_hands_root.find_child("ZippoRoot", true, false) as Node3D
	zippo_lid = fp_hands_root.find_child("ZippoLid", true, false) as Node3D
	zippo_flame = fp_hands_root.find_child("ZippoFlame", true, false) as Node3D
	watering_can = fp_hands_root.find_child("WateringCan", true, false) as Node3D
	cig_root = fp_hands_root.find_child("CigaretteRoot", true, false) as Node3D
	cig_paper = fp_hands_root.find_child("CigPaper", true, false) as Node3D
	ember_tip = fp_hands_root.find_child("EmberTip", true, false) as Node3D
	ash_tip = fp_hands_root.find_child("AshTip", true, false) as Node3D

	if left_pivot:
		left_base_pos = left_pivot.position
		left_hidden_pos = left_base_pos + Vector3(-0.12, -0.45, -0.04)
		left_pivot.position = left_hidden_pos
	if right_pivot:
		right_base_pos = right_pivot.position
	if cig_paper:
		cig_paper_base_pos = cig_paper.position
	if ember_tip:
		ember_base_pos = ember_tip.position
	if ash_tip:
		ash_base_pos = ash_tip.position

	# 柔和暖白手部微弱补光，突出五指轮廓与袖口但不油腻
	var hand_fill := OmniLight3D.new()
	hand_fill.light_color = Color(1.0, 0.94, 0.86)
	hand_fill.light_energy = 0.32
	hand_fill.omni_range = 0.95
	hand_fill.position = Vector3(0.18, 0.22, -0.15)
	camera.add_child(hand_fill)
	if zippo_flame:
		zippo_flame.visible = false
	if watering_can:
		watering_can.visible = false
		var spout_tip := watering_can.find_child("CanSpoutTip", true, false) as Node3D
		water_particles = _make_water_particles()
		if spout_tip:
			spout_tip.add_child(water_particles)
		else:
			watering_can.add_child(water_particles)
		water_particles.emitting = false

	if zippo_root:
		zippo_light = OmniLight3D.new()
		zippo_light.light_color = Color(1.0, 0.62, 0.18)
		zippo_light.light_energy = 0.0
		zippo_light.omni_range = 1.6
		zippo_root.add_child(zippo_light)

	if ember_tip:
		ember_light = OmniLight3D.new()
		ember_light.light_color = Color(1.0, 0.38, 0.10)
		ember_light.light_energy = 0.0
		ember_light.omni_range = 1.1
		ember_tip.add_child(ember_light)

		cig_smoke_particles = _make_smoke_particles(14, 1.6, 0.06, 0.15)
		cig_smoke_particles.emitting = false
		ember_tip.add_child(cig_smoke_particles)

	if cig_root:
		healthy_lollipop = Node3D.new()
		healthy_lollipop.visible = false
		var candy := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.014
		sm.height = 0.028
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = Color(1.0, 0.35, 0.55)
		sm.material = cmat
		candy.mesh = sm
		healthy_lollipop.add_child(candy)
		cig_root.add_child(healthy_lollipop)


# ---------------------------------------------------------------------------
# 3. 3D 阿强关节层级（支持独立躯干、头部、双臂端杯动作 + 替换位）
# ---------------------------------------------------------------------------
func _build_aqiang_hierarchy() -> void:
	npc_anchor = Node3D.new()
	npc_anchor.name = "NPC_Anchor"
	npc_anchor.position = Vector3(0.18, 0.0, -2.55)
	add_child(npc_anchor)

	npc_3d_slot = Node3D.new()
	npc_3d_slot.name = "NPC_3D_Slot"
	npc_anchor.add_child(npc_3d_slot)

	var res := ResourceLoader.load("res://resources/models/NPC_AQiang_3D.glb") as PackedScene
	if res:
		aqiang_root = res.instantiate() as Node3D
		aqiang_root.name = "NPC_AQiang_3D"
		npc_3d_slot.add_child(aqiang_root)
		_enforce_matte_skin(aqiang_root)
		aq_torso = aqiang_root.find_child("AQ_TorsoPivot", true, false) as Node3D
		aq_head = aqiang_root.find_child("AQ_HeadPivot", true, false) as Node3D
		aq_arm_l = aqiang_root.find_child("AQ_LeftArmPivot", true, false) as Node3D
		aq_arm_r = aqiang_root.find_child("AQ_RightArmPivot", true, false) as Node3D

	aqiang_cpu_smoke = _make_smoke_particles(18, 1.4, 0.14, 0.34)
	aqiang_cpu_smoke.position = Vector3(0.0, 1.74, 0.0)
	aqiang_cpu_smoke.emitting = false
	npc_anchor.add_child(aqiang_cpu_smoke)

	# 阿强正前方斜上方柔和暖白面光
	var key_light := OmniLight3D.new()
	key_light.light_color = Color(1.0, 0.95, 0.87)
	key_light.light_energy = 1.55
	key_light.omni_range = 4.2
	key_light.position = Vector3(-0.22, 2.24, 0.96)
	npc_anchor.add_child(key_light)


func _set_aqiang_state(st: String, hold_sec: float = 0.0) -> void:
	aq_state = st
	aq_state_timer = hold_sec
	if aqiang_cpu_smoke:
		aqiang_cpu_smoke.emitting = (st == "cpu_burn")


# ---------------------------------------------------------------------------
# 4. 奇观与危机物体
# ---------------------------------------------------------------------------
func _build_spectacles_and_crises() -> void:
	rocket_node = Node3D.new()
	rocket_node.position = Vector3(2.35, 0.25, -3.65)
	rocket_node.visible = false
	add_child(rocket_node)
	var r_res := ResourceLoader.load("res://resources/models/Prop_HomemadeRocket.glb") as PackedScene
	if r_res:
		var rm: Node = r_res.instantiate()
		rm.scale = Vector3(0.95, 0.95, 0.95)
		rocket_node.add_child(rm)
	rocket_flame_light = OmniLight3D.new()
	rocket_flame_light.light_color = Color(1.0, 0.52, 0.12)
	rocket_flame_light.light_energy = 16.0
	rocket_flame_light.omni_range = 16.0
	rocket_node.add_child(rocket_flame_light)
	rocket_smoke = _make_smoke_particles(80, 1.8, 0.45, 1.1)
	rocket_smoke.position = Vector3(0.0, -0.2, 0.0)
	rocket_node.add_child(rocket_smoke)

	drone_node = Node3D.new()
	drone_node.position = Vector3(2.4, 2.1, -6.5)
	drone_node.visible = false
	add_child(drone_node)
	var d_body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.42, 0.10, 0.28)
	d_body.mesh = bm
	drone_node.add_child(d_body)
	var banner := MeshInstance3D.new()
	var ban_m := BoxMesh.new()
	ban_m.size = Vector3(0.04, 0.36, 1.45)
	var ban_mat := StandardMaterial3D.new()
	ban_mat.albedo_color = Color(1.0, 0.22, 0.22)
	ban_mat.emission_enabled = true
	ban_mat.emission = Color(1.0, 0.42, 0.15)
	ban_mat.emission_energy_multiplier = 1.6
	ban_m.material = ban_mat
	banner.mesh = ban_m
	banner.position = Vector3(0.0, -0.35, 0.0)
	drone_node.add_child(banner)

	window_spectacle_node = Node3D.new()
	window_spectacle_node.visible = false
	add_child(window_spectacle_node)
	for i in range(5):
		var wm := MeshInstance3D.new()
		var qm := BoxMesh.new()
		qm.size = Vector3(0.05, 0.35, 0.35)
		var wmat := StandardMaterial3D.new()
		wmat.albedo_color = Color(1.0, 0.85, 0.32)
		wmat.emission_enabled = true
		wmat.emission = Color(1.0, 0.78, 0.24)
		wmat.emission_energy_multiplier = 2.0
		qm.material = wmat
		wm.mesh = qm
		wm.position = Vector3(4.18, 1.35 + (i % 2) * 0.55, -2.0 - i * 0.65)
		window_spectacle_node.add_child(wm)

	ac_drip_drop = MeshInstance3D.new()
	var dm := SphereMesh.new()
	dm.radius = 0.045
	dm.height = 0.09
	var dmat := StandardMaterial3D.new()
	dmat.albedo_color = Color(0.35, 0.85, 1.0)
	dmat.emission_enabled = true
	dmat.emission = Color(0.25, 0.78, 1.0)
	dmat.emission_energy_multiplier = 2.5
	dm.material = dmat
	ac_drip_drop.mesh = dm
	ac_drip_drop.visible = false
	add_child(ac_drip_drop)

	door_shadow_node = MeshInstance3D.new()
	var shm := CapsuleMesh.new()
	shm.radius = 0.24
	shm.height = 1.65
	var shmat := StandardMaterial3D.new()
	shmat.albedo_color = Color(0.02, 0.02, 0.03)
	shm.material = shmat
	door_shadow_node.mesh = shm
	door_shadow_node.position = Vector3(-1.15, 0.88, -2.4)
	door_shadow_node.visible = false
	add_child(door_shadow_node)


# ---------------------------------------------------------------------------
# 5. UI：主菜单 + 图文玩法介绍 + 5 步教学 + 左侧操作小抄 + 防遮挡排版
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

	sigma_border = Panel.new()
	sigma_border.set_anchors_preset(Control.PRESET_FULL_RECT)
	sigma_style = StyleBoxFlat.new()
	sigma_style.bg_color = Color(0, 0, 0, 0)
	sigma_style.border_color = Color(0.85, 0.35, 1.0, 0.0)
	sigma_style.set_border_width_all(7)
	sigma_border.add_theme_stylebox_override("panel", sigma_style)
	sigma_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(sigma_border)

	hud_root = Control.new()
	hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(hud_root)

	float_layer = Control.new()
	float_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	float_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(float_layer)

	var top_bar := PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 14
	top_bar.offset_top = 8
	top_bar.offset_right = -14
	top_bar.offset_bottom = 68
	top_bar.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.06, 0.11, 0.78), Color(0.32, 0.56, 0.82, 0.55), 8, 8))
	hud_root.add_child(top_bar)

	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 12)
	top_bar.add_child(th)

	var v1 := VBoxContainer.new()
	v1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(v1)
	lbl_act = Label.new()
	v1.add_child(lbl_act)
	lbl_combo = Label.new()
	lbl_combo.add_theme_color_override("font_color", Color(1.0, 0.84, 0.28))
	v1.add_child(lbl_combo)

	var v2 := VBoxContainer.new()
	v2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(v2)
	lbl_brag = Label.new()
	v2.add_child(lbl_brag)
	bar_brag = ProgressBar.new()
	bar_brag.custom_minimum_size = Vector2(160, 12)
	v2.add_child(bar_brag)

	var v3 := VBoxContainer.new()
	v3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(v3)
	lbl_suspicion = Label.new()
	v3.add_child(lbl_suspicion)
	bar_suspicion = ProgressBar.new()
	bar_suspicion.max_value = 100
	bar_suspicion.custom_minimum_size = Vector2(150, 12)
	v3.add_child(bar_suspicion)

	var v4 := HBoxContainer.new()
	v4.add_theme_constant_override("separation", 8)
	th.add_child(v4)
	lbl_aura = Label.new()
	lbl_aura.add_theme_color_override("font_color", Color(0.45, 0.92, 1.0))
	v4.add_child(lbl_aura)

	var btn_help := Button.new()
	btn_help.text = "? 玩法说明"
	btn_help.focus_mode = Control.FOCUS_NONE
	btn_help.add_theme_stylebox_override("normal", _make_box_style(Color(0.08, 0.16, 0.24, 0.92), Color(1.0, 0.82, 0.25, 0.90), 6, 6))
	btn_help.add_theme_color_override("font_color", Color(1.0, 0.92, 0.55))
	btn_help.pressed.connect(func():
		if is_inhaling:
			_set_inhale(false)
		howto_panel.visible = true
		modal_overlay.visible = true
	)
	v4.add_child(btn_help)

	var btn_set := Button.new()
	btn_set.text = "设置"
	btn_set.focus_mode = Control.FOCUS_NONE
	btn_set.pressed.connect(func():
		if is_inhaling:
			_set_inhale(false)
		settings_panel.visible = true
		modal_overlay.visible = true
	)
	v4.add_child(btn_set)

	tutorial_panel = PanelContainer.new()
	tutorial_panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	tutorial_panel.offset_left = 175
	tutorial_panel.offset_right = -175
	tutorial_panel.offset_top = 74
	tutorial_panel.offset_bottom = 118
	tutorial_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.14, 0.10, 0.03, 0.92), Color(1.0, 0.82, 0.22, 0.98), 8, 8))
	hud_root.add_child(tutorial_panel)
	var tut_hb := HBoxContainer.new()
	tut_hb.add_theme_constant_override("separation", 12)
	tutorial_panel.add_child(tut_hb)
	lbl_tutorial = Label.new()
	lbl_tutorial.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_tutorial.add_theme_color_override("font_color", Color(1.0, 0.94, 0.65))
	lbl_tutorial.add_theme_font_size_override("font_size", 16)
	tut_hb.add_child(lbl_tutorial)
	var btn_skip := Button.new()
	btn_skip.text = "跳过教学"
	btn_skip.focus_mode = Control.FOCUS_NONE
	btn_skip.pressed.connect(_finish_tutorial)
	tut_hb.add_child(btn_skip)

	lbl_alert = Label.new()
	lbl_alert.set_anchors_preset(Control.PRESET_TOP_WIDE)
	lbl_alert.offset_top = 122
	lbl_alert.offset_bottom = 148
	lbl_alert.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_alert.add_theme_color_override("font_color", Color(1.0, 0.35, 0.30))
	lbl_alert.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	lbl_alert.add_theme_constant_override("outline_size", 4)
	lbl_alert.add_theme_font_size_override("font_size", 17)
	hud_root.add_child(lbl_alert)

	bubble_panel = PanelContainer.new()
	bubble_panel.position = Vector2(695, 138)
	bubble_panel.custom_minimum_size = Vector2(340, 42)
	bubble_panel.visible = false
	bubble_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.09, 0.14, 0.86), Color(0.45, 0.78, 1.0, 0.78), 8, 8))
	hud_root.add_child(bubble_panel)
	lbl_bubble = Label.new()
	lbl_bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_bubble.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_panel.add_child(lbl_bubble)

	cheatsheet_panel = PanelContainer.new()
	cheatsheet_panel.position = Vector2(14, 180)
	cheatsheet_panel.custom_minimum_size = Vector2(205, 206)
	cheatsheet_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.06, 0.10, 0.84), Color(0.45, 0.65, 0.90, 0.72), 8, 10))
	hud_root.add_child(cheatsheet_panel)
	lbl_cheatsheet = Label.new()
	lbl_cheatsheet.text = (
		"【操作键位小抄】(H收起)\n"
		+ "• F 键：掏Zippo点烟\n"
		+ "• 左键按住：深吸(金区松)\n"
		+ "• 1~4 / 点击：出牌吹牛\n"
		+ "• 空格：瞄烟灰缸弹灰\n"
		+ "• 右键：瞄阿强吐烟圈\n"
		+ "• E 键：看左门藏烟浇花\n"
		+ "• 晃鼠标：转头/躲滴水"
	)
	lbl_cheatsheet.add_theme_font_size_override("font_size", 13)
	lbl_cheatsheet.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	lbl_cheatsheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cheatsheet_panel.add_child(lbl_cheatsheet)

	cheatsheet_mini_panel = PanelContainer.new()
	cheatsheet_mini_panel.position = Vector2(14, 180)
	cheatsheet_mini_panel.visible = false
	cheatsheet_mini_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.06, 0.10, 0.78), Color(0.45, 0.65, 0.90, 0.65), 6, 6))
	hud_root.add_child(cheatsheet_mini_panel)
	var mini_lbl := Label.new()
	mini_lbl.text = "[H] 展开操作小抄"
	mini_lbl.add_theme_font_size_override("font_size", 12)
	mini_lbl.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
	mini_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cheatsheet_mini_panel.add_child(mini_lbl)

	reticle_dot = ColorRect.new()
	reticle_dot.size = Vector2(6, 6)
	reticle_dot.position = Vector2(637, 357)
	reticle_dot.color = Color(1, 1, 1, 0.75)
	reticle_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(reticle_dot)

	aim_hint_panel = PanelContainer.new()
	aim_hint_panel.position = Vector2(695, 192)
	aim_hint_panel.custom_minimum_size = Vector2(300, 30)
	aim_hint_panel.visible = false
	aim_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aim_hint_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.04, 0.06, 0.10, 0.88), Color(1.0, 0.85, 0.25, 0.88), 6, 5))
	hud_root.add_child(aim_hint_panel)
	lbl_aim_hint = Label.new()
	lbl_aim_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_aim_hint.add_theme_color_override("font_color", Color(1.0, 0.92, 0.48))
	lbl_aim_hint.add_theme_font_size_override("font_size", 14)
	lbl_aim_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aim_hint_panel.add_child(lbl_aim_hint)

	inhale_bar_bg = ColorRect.new()
	inhale_bar_bg.position = Vector2(658, 315)
	inhale_bar_bg.size = Vector2(10, 90)
	inhale_bar_bg.color = Color(0.08, 0.10, 0.14, 0.82)
	inhale_bar_bg.visible = false
	inhale_bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(inhale_bar_bg)
	inhale_bar_gold = ColorRect.new()
	inhale_bar_gold.position = Vector2(0, 16)
	inhale_bar_gold.size = Vector2(10, 24)
	inhale_bar_gold.color = Color(1.0, 0.82, 0.22, 0.92)
	inhale_bar_gold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inhale_bar_bg.add_child(inhale_bar_gold)
	inhale_bar_fill = ColorRect.new()
	inhale_bar_fill.position = Vector2(2, 90)
	inhale_bar_fill.size = Vector2(6, 0)
	inhale_bar_fill.color = Color(0.35, 0.92, 1.0, 0.95)
	inhale_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inhale_bar_bg.add_child(inhale_bar_fill)
	inhale_gold_label = Label.new()
	inhale_gold_label.text = "金色区松手!"
	inhale_gold_label.position = Vector2(16, 16)
	inhale_gold_label.add_theme_font_size_override("font_size", 12)
	inhale_gold_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.28))
	inhale_gold_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	inhale_gold_label.add_theme_constant_override("outline_size", 3)
	inhale_gold_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inhale_bar_bg.add_child(inhale_gold_label)

	cards_hbox = HBoxContainer.new()
	cards_hbox.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	cards_hbox.offset_left = 96
	cards_hbox.offset_right = -468
	cards_hbox.offset_top = -126
	cards_hbox.offset_bottom = -8
	cards_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	cards_hbox.add_theme_constant_override("separation", 10)
	cards_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(cards_hbox)

	# 主菜单
	main_menu_overlay = ColorRect.new()
	main_menu_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_menu_overlay.color = Color(0.02, 0.04, 0.08, 0.42)
	root_ctrl.add_child(main_menu_overlay)

	var mm_box := PanelContainer.new()
	mm_box.set_anchors_preset(Control.PRESET_CENTER)
	mm_box.offset_left = -270
	mm_box.offset_right = 270
	mm_box.offset_top = -195
	mm_box.offset_bottom = 195
	mm_box.add_theme_stylebox_override("panel", _make_box_style(Color(0.05, 0.08, 0.13, 0.92), Color(1.0, 0.78, 0.25, 0.90), 14, 22))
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
	m_sub.text = "第 1 关：城中村握手楼阳台 · 真 3D 互动吹牛"
	m_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m_sub.add_theme_color_override("font_color", Color(0.68, 0.86, 1.0))
	mv.add_child(m_sub)

	var b_start := Button.new()
	b_start.text = "开始吹牛"
	b_start.custom_minimum_size = Vector2(360, 54)
	b_start.add_theme_font_size_override("font_size", 20)
	b_start.pressed.connect(_start_game_from_menu)
	mv.add_child(b_start)

	var b_how := Button.new()
	b_how.text = "怎么玩（玩法介绍）"
	b_how.custom_minimum_size = Vector2(360, 48)
	b_how.add_theme_font_size_override("font_size", 18)
	b_how.pressed.connect(func(): howto_panel.visible = true; modal_overlay.visible = true)
	mv.add_child(b_how)

	var b_mset := Button.new()
	b_mset.text = "设置"
	b_mset.custom_minimum_size = Vector2(360, 46)
	b_mset.add_theme_font_size_override("font_size", 17)
	b_mset.pressed.connect(func(): settings_panel.visible = true; modal_overlay.visible = true)
	mv.add_child(b_mset)

	modal_overlay = ColorRect.new()
	modal_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_overlay.color = Color(0, 0, 0, 0.65)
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
	h_t.text = "【怎么玩 · 5 条大白话图文指南】"
	h_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h_t.add_theme_font_size_override("font_size", 22)
	h_t.add_theme_color_override("font_color", Color(1.0, 0.85, 0.30))
	hv.add_child(h_t)

	var howto_items := [
		["1", Color(1.0, 0.82, 0.24), "怎么赢", "连过三幕吹牛大戏（800 / 1800 / 3000 逼格），第 3 幕达标点燃窗外手搓土火箭升空即通关！"],
		["2", Color(1.0, 0.38, 0.38), "怎么输", "阿强怀疑度涨到 100% 就会当场露馅社死！悬灰太长掉裤裆或查岗被抓都会暴涨怀疑度。"],
		["3", Color(0.35, 0.90, 1.0), "点烟攒气场", "按 [F] 掏 Zippo 点烟；按住 [鼠标左键] 把烟递到嘴边深吸，进度条进金色区松手攒 +2 气场并拿烟圈！"],
		["4", Color(0.78, 0.50, 1.0), "出牌与控场", "点底部亮边卡片（或按 1~4 键）出牌；准星瞄右下烟灰缸按 [空格] 弹灰暴击；瞄阿强按 [右键] 吐烟圈冻结怀疑度！"],
		["5", Color(0.36, 0.95, 0.56), "躲两大危机", "头顶空调滴水时晃鼠标躲开；左侧拉门出现黑影时转头看左门按 [E] 举浇花壶伪装！"],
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

	quiz_panel = PanelContainer.new()
	quiz_panel.set_anchors_preset(Control.PRESET_CENTER)
	quiz_panel.offset_left = -280
	quiz_panel.offset_right = 280
	quiz_panel.offset_top = -165
	quiz_panel.offset_bottom = 165
	quiz_panel.visible = false
	quiz_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.08, 0.10, 0.16, 0.95), Color(1.0, 0.58, 0.20, 0.95)))
	modal_overlay.add_child(quiz_panel)
	var qv := VBoxContainer.new()
	qv.add_theme_constant_override("separation", 10)
	quiz_panel.add_child(qv)
	quiz_lbl_time = Label.new()
	quiz_lbl_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quiz_lbl_time.add_theme_color_override("font_color", Color(1.0, 0.40, 0.32))
	quiz_lbl_time.add_theme_font_size_override("font_size", 20)
	qv.add_child(quiz_lbl_time)
	quiz_lbl_q = Label.new()
	quiz_lbl_q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quiz_lbl_q.add_theme_font_size_override("font_size", 17)
	qv.add_child(quiz_lbl_q)

	var b1 := Button.new()
	b1.text = "“不知道，我的身材很曼妙”（干烧阿强 CPU！）"
	b1.pressed.connect(func(): _resolve_quiz(0))
	qv.add_child(b1)
	var b2 := Button.new()
	b2.text = "“体验底层生活罢了，懂吗？”（稳住怀疑）"
	b2.pressed.connect(func(): _resolve_quiz(1))
	qv.add_child(b2)
	var b3 := Button.new()
	b3.text = "“大人的事少打听”（硬扯过去）"
	b3.pressed.connect(func(): _resolve_quiz(2))
	qv.add_child(b3)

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
		b.custom_minimum_size = Vector2(560, 62)
		var idx := i
		b.pressed.connect(func(): _pick_talent(idx))
		tv.add_child(b)
		talent_btns.append(b)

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
	chk.toggled.connect(_toggle_healthy_mode)
	sv.add_child(chk)
	var b_cl := Button.new()
	b_cl.text = "返回"
	b_cl.pressed.connect(func(): settings_panel.visible = false; if not quiz_active and not talent_modal_active and not game_over and not howto_panel.visible: modal_overlay.visible = false)
	sv.add_child(b_cl)

	result_panel = PanelContainer.new()
	result_panel.set_anchors_preset(Control.PRESET_CENTER)
	result_panel.offset_left = -280
	result_panel.offset_right = 280
	result_panel.offset_top = -185
	result_panel.offset_bottom = 185
	result_panel.visible = false
	result_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.06, 0.08, 0.13, 0.97), Color(1.0, 0.80, 0.25, 0.95)))
	modal_overlay.add_child(result_panel)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 12)
	result_panel.add_child(rv)
	result_lbl = RichTextLabel.new()
	result_lbl.bbcode_enabled = true
	result_lbl.custom_minimum_size = Vector2(520, 260)
	rv.add_child(result_lbl)
	var b_re := Button.new()
	b_re.text = "再来一局"
	b_re.custom_minimum_size = Vector2(200, 46)
	b_re.pressed.connect(func(): Engine.time_scale = 1.0; get_tree().reload_current_scene())
	rv.add_child(b_re)


func _enter_main_menu() -> void:
	in_main_menu = true
	main_menu_overlay.visible = true
	hud_root.visible = false
	if fp_hands_root:
		fp_hands_root.visible = false


func _start_game_from_menu() -> void:
	in_main_menu = false
	main_menu_overlay.visible = false
	hud_root.visible = true
	if fp_hands_root:
		fp_hands_root.visible = true
	tutorial_active = true
	tutorial_step = 1
	tutorial_panel.visible = true
	_show_npc_bubble("哥，今天加班累不累？先按 F 掏出 Zippo 点烟吧！", "idle_sip", "Char01_AQiang/AQ_01_开场捧哏.mp3")
	_refresh_ui()


func _finish_tutorial() -> void:
	tutorial_active = false
	tutorial_panel.visible = false
	next_drip_time = match_elapsed + 28.0
	next_door_time = match_elapsed + 45.0
	_spawn_float_text("教学完成，正式开吹！注意头顶空调滴水和左门黑影查岗！", Color(1.0, 0.85, 0.25), 26)


func _make_box_style(bg: Color, border: Color, radius: int = 10, margin: int = 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(margin)
	return s


func _spawn_float_text(txt: String, col: Color, fsize: int = 28) -> void:
	var lbl := Label.new()
	lbl.text = txt
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.size = Vector2(760, 50)
	lbl.position = Vector2(260, 175)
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
	tw.tween_property(lbl, "position:y", 115.0, 1.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.45).set_delay(0.8)
	tw.chain().tween_callback(lbl.queue_free)


# ---------------------------------------------------------------------------
# 6. 输入处理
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
	if in_main_menu or game_over or modal_overlay.visible:
		return

	if event is InputEventMouseMotion:
		var vp_size := get_viewport().get_visible_rect().size
		var nx := clampf((event.position.x / maxf(1.0, vp_size.x)) * 2.0 - 1.0, -1.0, 1.0)
		var ny := clampf((event.position.y / maxf(1.0, vp_size.y)) * 2.0 - 1.0, -1.0, 1.0)
		if cards_hbox and cards_hbox.get_global_rect().grow(18).has_point(event.position):
			ny = minf(ny, 0.25)
		target_yaw_deg = -nx * 44.0
		target_pitch_deg = -ny * 22.0 - 2.0

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:
			_ignite_cigarette()
		elif event.keycode == KEY_SPACE:
			_flick_ash()
		elif event.keycode == KEY_E:
			_try_door_stealth_water()
		elif event.keycode == KEY_H:
			cheatsheet_visible = not cheatsheet_visible
			cheatsheet_panel.visible = cheatsheet_visible
			cheatsheet_mini_panel.visible = not cheatsheet_visible
		elif event.keycode == KEY_1:
			_play_card(0)
		elif event.keycode == KEY_2:
			_play_card(1)
		elif event.keycode == KEY_3:
			_play_card(2)
		elif event.keycode == KEY_4:
			_play_card(3)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not quiz_active:
			if event.pressed and _is_cursor_over_ui(event.position):
				return
			_set_inhale(event.pressed)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			_exhale_smoke_ring()


func _process(delta: float) -> void:
	if _self_test_mode:
		_update_3d_frame(delta)
		return

	if _capture_mode:
		_capture_timer += delta
		_update_3d_frame(delta)
		if _capture_timer > 1.45:
			_capture_mode = false
			var img := get_viewport().get_texture().get_image()
			img.save_png("d:/AI/yangtaichouyan/preview_v4_optimized.png")
			print("CAPTURE_PREVIEW_V4_SAVED")
			get_tree().quit()
		return

	if in_main_menu:
		match_elapsed += delta
		target_yaw_deg = sin(match_elapsed * 0.35) * 8.0
		target_pitch_deg = -2.0 + cos(match_elapsed * 0.28) * 2.0
		_update_3d_frame(delta)
		return

	if game_over or modal_overlay.visible:
		return

	if ending_countdown > 0.0:
		ending_countdown -= delta
		if ending_countdown <= 0.0:
			_finish_game()
			return

	var real_dt := delta / maxf(0.1, Engine.time_scale)
	match_elapsed += real_dt

	if bubble_timer > 0.0:
		bubble_timer -= real_dt
		if bubble_timer <= 0.0:
			bubble_panel.visible = false

	if sigma_timer > 0.0:
		sigma_timer -= real_dt
		var p := 0.5 + 0.5 * sin(match_elapsed * 11.0)
		sigma_style.border_color = Color(0.84, 0.32, 1.0, 0.78).lerp(Color(1.0, 0.82, 0.24, 0.95), p)
		if sigma_timer <= 0.0:
			sigma_style.border_color.a = 0.0
			if not door_crisis_active:
				audio_mgr.play_bgm("BGM_01_ChillNight_LoFi.wav", true)
	else:
		sigma_style.border_color.a = 0.0

	if suspicion_freeze_timer > 0.0:
		suspicion_freeze_timer -= real_dt

	if not tutorial_active:
		if not quiz_active and not door_crisis_active:
			if not quiz_50_done and suspicion >= 50.0:
				quiz_50_done = true
				_start_quiz()
			elif not quiz_80_done and suspicion >= 80.0:
				quiz_80_done = true
				_start_quiz()

		if cig_lit and match_elapsed >= next_drip_time and ac_drip_warn_timer <= 0.0 and not ac_drip_falling:
			ac_drip_warn_timer = 2.2
			ac_drip_drop.position = Vector3(0.22, 2.25, -0.45)
			ac_drip_drop.visible = true
			lbl_alert.text = "⚠️ 头顶空调要滴水了！快晃鼠标把烟挪开！"
			next_drip_time = match_elapsed + 36.0

		if ac_drip_warn_timer > 0.0:
			ac_drip_warn_timer -= real_dt
			if ac_drip_warn_timer <= 0.0:
				ac_drip_falling = true
		if ac_drip_falling:
			ac_drip_drop.position.y -= 3.6 * real_dt
			if ac_drip_drop.position.y <= 1.15:
				ac_drip_falling = false
				ac_drip_drop.visible = false
				lbl_alert.text = ""
				if absf(cam_yaw_deg) < 16.0 and cig_lit:
					cig_lit = false
					is_inhaling = false
					hand_state = "idle"
					audio_mgr.play_sfx("SFX_WateringCan_Pour.wav", 1.6)
					_spawn_float_text("滋啦！空调水把烟浇灭了！按 F 重新点火！", Color(0.45, 0.85, 1.0), 28)

		if cig_lit and not door_crisis_active and match_elapsed >= next_door_time and door_crisis_count < 2:
			door_crisis_active = true
			door_crisis_count += 1
			door_crisis_timer = 4.5
			next_door_time = match_elapsed + 105.0
			door_shadow_node.visible = true
			door_shadow_node.position = Vector3(-1.15, 0.88, -2.5)
			audio_mgr.play_sfx("SFX_Door_Handle_Stealth_Alert.wav")
			audio_mgr.play_bgm("BGM_03_Tension_Crisis_Heartbeat.wav", true)

		if door_crisis_active:
			door_crisis_timer -= real_dt
			door_shadow_node.position.z = lerpf(door_shadow_node.position.z, -1.35, minf(1.0, real_dt * 1.4))
			lbl_alert.text = "🚨 左侧拉门有人影过来查岗！快把视角转左边按 [E] 藏烟浇花！(%.1fs)" % maxf(0.0, door_crisis_timer)
			if door_crisis_timer <= 0.0:
				_finish_door_crisis(false)

	if cig_lit:
		var burn_rate := (1.0 / cig_duration) * (2.4 if is_inhaling else 0.68)
		cig_burn = minf(0.25 if tutorial_active else 1.0, cig_burn + burn_rate * real_dt)
		ash_mm += (0.55 if is_inhaling else 0.16) * (0.85 if talent_wind_palm else 1.0) * real_dt
		if tutorial_active:
			ash_mm = minf(ash_mm, 14.0)
		elif ash_mm >= ash_drop_limit:
			_trigger_ash_drop()

		if is_inhaling:
			inhale_progress += (0.55 if talent_iron_lung else 0.72) * real_dt
			if tutorial_active and inhale_progress >= 0.96:
				inhale_progress = 0.72
				_set_inhale(false)
			elif inhale_progress >= 1.05 and not tutorial_active:
				_trigger_cough_overload()

		if suspicion_freeze_timer <= 0.0 and not tutorial_active:
			suspicion = minf(100.0, suspicion + 0.30 * real_dt)
		if suspicion >= 100.0:
			_finish_game()

		if cig_burn >= 1.0:
			_advance_act_or_end()

	_update_3d_frame(real_dt)
	_refresh_ui()


func _update_3d_frame(dt: float) -> void:
	cam_yaw_deg = lerpf(cam_yaw_deg, target_yaw_deg, minf(1.0, dt * 10.0))
	cam_pitch_deg = lerpf(cam_pitch_deg, target_pitch_deg, minf(1.0, dt * 10.0))
	if cam_shake_strength > 0.001:
		cam_shake_strength = maxf(0.0, cam_shake_strength - dt * 0.06)
	else:
		cam_shake_strength = 0.0
	camera.position = base_cam_pos + Vector3((randf() - 0.5) * cam_shake_strength, (randf() - 0.5) * cam_shake_strength, 0.0)
	camera.rotation_degrees = Vector3(cam_pitch_deg, cam_yaw_deg, 0.0)
	camera.fov = lerpf(camera.fov, target_fov, minf(1.0, dt * 9.0))

	# 第一人称双手动画：仅在 idle 时做呼吸，动作播放期间绝不覆盖！
	if hand_state == "idle" and right_pivot and left_pivot:
		var sway_pos := right_base_pos + Vector3(sin(match_elapsed * 1.6) * 0.004, cos(match_elapsed * 2.1) * 0.005, 0.0)
		right_pivot.position = right_pivot.position.lerp(sway_pos, minf(1.0, dt * 8.0))
		right_pivot.rotation_degrees = right_pivot.rotation_degrees.lerp(Vector3(sin(match_elapsed * 1.4) * 1.5, 0.0, 0.0), minf(1.0, dt * 8.0))
		left_pivot.position = left_pivot.position.lerp(left_hidden_pos, minf(1.0, dt * 8.0))
	elif hand_state == "inhaling" and right_pivot:
		var mouth_pos := Vector3(0.01, -0.07, -0.21)
		var mouth_rot := Vector3(16.0, 40.0, 22.0)
		right_pivot.position = right_pivot.position.lerp(mouth_pos, minf(1.0, dt * 11.0))
		right_pivot.rotation_degrees = right_pivot.rotation_degrees.lerp(mouth_rot, minf(1.0, dt * 11.0))

	# 动态缩短烟身 & 同步推进烟头/烟灰
	var len_scale := maxf(0.25, 1.0 - cig_burn * 0.75)
	if cig_paper:
		cig_paper.scale.z = len_scale
	if ember_tip:
		ember_tip.position = cig_paper_base_pos.lerp(ember_base_pos, len_scale)
	if ash_tip:
		ash_tip.position = cig_paper_base_pos.lerp(ash_base_pos, len_scale)
		ash_tip.visible = cig_lit and ash_mm > 1.0
		ash_tip.scale = Vector3(1.0, 1.0, clampf(0.3 + ash_mm / 8.0, 0.3, 3.0))

	if ember_light:
		var target_e := (2.2 if is_inhaling else 0.30) if cig_lit else 0.0
		ember_light.light_energy = lerpf(ember_light.light_energy, target_e, minf(1.0, dt * 10.0))
	if cig_smoke_particles:
		cig_smoke_particles.emitting = cig_lit and hand_state != "stealth"

	# 3D 阿强关节动画（呼吸/喝水/怀疑推眼镜/咳嗽扇烟/震惊举手/CPU干烧）
	if aq_state_timer > 0.0:
		aq_state_timer -= dt
		if aq_state_timer <= 0.0 and not quiz_active:
			_set_aqiang_state("idle_sip")

	if aq_torso and aq_head and aq_arm_l and aq_arm_r:
		var k := minf(1.0, dt * 10.0)
		match aq_state:
			"idle_sip":
				aq_torso.rotation_degrees = aq_torso.rotation_degrees.lerp(Vector3(sin(match_elapsed * 1.5) * 2.0, 0.0, sin(match_elapsed * 0.9) * 1.5), k)
				aq_head.rotation_degrees = aq_head.rotation_degrees.lerp(Vector3(sin(match_elapsed * 1.2) * 3.0, 0.0, 0.0), k)
				aq_arm_l.rotation_degrees = aq_arm_l.rotation_degrees.lerp(Vector3.ZERO, k)
				var sip_wave := maxf(0.0, sin(match_elapsed * 0.85))
				aq_arm_r.rotation_degrees = aq_arm_r.rotation_degrees.lerp(Vector3(-38.0 * sip_wave, 0.0, 12.0 * sip_wave), k)
			"doubt_push_glasses":
				aq_torso.rotation_degrees = aq_torso.rotation_degrees.lerp(Vector3(4.0, 8.0, 0.0), k)
				aq_head.rotation_degrees = aq_head.rotation_degrees.lerp(Vector3(-4.0, 12.0, 10.0), k)
				aq_arm_l.rotation_degrees = aq_arm_l.rotation_degrees.lerp(Vector3(-85.0, 22.0, -18.0), k)
				aq_arm_r.rotation_degrees = aq_arm_r.rotation_degrees.lerp(Vector3.ZERO, k)
			"cough_wave":
				aq_torso.rotation_degrees = aq_torso.rotation_degrees.lerp(Vector3(-15.0, 0.0, 0.0), k)
				aq_head.rotation_degrees = aq_head.rotation_degrees.lerp(Vector3(-18.0, sin(match_elapsed * 18.0) * 12.0, -8.0), k)
				aq_arm_l.rotation_degrees = aq_arm_l.rotation_degrees.lerp(Vector3(-85.0, 15.0, sin(match_elapsed * 22.0) * 32.0), k)
				aq_arm_r.rotation_degrees = aq_arm_r.rotation_degrees.lerp(Vector3(-25.0, 0.0, 0.0), k)
			"shock_awe":
				aq_torso.rotation_degrees = aq_torso.rotation_degrees.lerp(Vector3(-16.0, 0.0, 0.0), k)
				aq_head.rotation_degrees = aq_head.rotation_degrees.lerp(Vector3(-16.0, 0.0, 0.0), k)
				aq_arm_l.rotation_degrees = aq_arm_l.rotation_degrees.lerp(Vector3(-125.0, 0.0, -28.0), k)
				aq_arm_r.rotation_degrees = aq_arm_r.rotation_degrees.lerp(Vector3(-125.0, 0.0, 28.0), k)
			"cpu_burn":
				aq_torso.rotation_degrees = aq_torso.rotation_degrees.lerp(Vector3(0.0, 0.0, sin(match_elapsed * 3.5) * 8.0), k)
				aq_head.rotation_degrees = aq_head.rotation_degrees.lerp(Vector3(6.0, sin(match_elapsed * 3.5) * 14.0, sin(match_elapsed * 4.2) * 14.0), k)
				aq_arm_l.rotation_degrees = aq_arm_l.rotation_degrees.lerp(Vector3(-28.0, 0.0, -26.0), k)
				aq_arm_r.rotation_degrees = aq_arm_r.rotation_degrees.lerp(Vector3(-28.0, 0.0, 26.0), k)

	# 3D 飞行烟灰块
	for i in range(flying_ash_chunks.size() - 1, -1, -1):
		var d: Dictionary = flying_ash_chunks[i]
		var m: MeshInstance3D = d["node"]
		d["t"] += dt
		d["vel"].y -= 4.8 * dt
		m.position += d["vel"] * dt
		m.rotation += Vector3(6.0, 4.0, 5.0) * dt
		if not d["checked"] and m.position.distance_to(ASHTRAY_POS) < 0.48:
			d["checked"] = true
			perfect_flicks += 1
			var mult := 1.5 + (0.5 if talent_watch_glint else 0.0)
			var bonus := int(180 * mult)
			_add_brag(bonus)
			suspicion = maxf(0.0, suspicion - 8.0)
			audio_mgr.play_sfx("SFX_Ash_Flick_Perfect.wav")
			_spawn_float_text("+%d 逼格！帅气入罐！露金表暴击 x%.1f！" % [bonus, mult], Color(1.0, 0.85, 0.24), 30)
			_trigger_watch_flex()
			m.queue_free()
			flying_ash_chunks.remove_at(i)
			continue
		if d["t"] >= 1.2 or m.position.y < 0.02:
			if not d["checked"]:
				_spawn_float_text("弹歪掉地上了！(-60 逼格)", Color(1.0, 0.55, 0.35), 22)
				brag_score = maxi(0, brag_score - 60)
			m.queue_free()
			flying_ash_chunks.remove_at(i)

	# 3D 烟圈飞行
	for i in range(flying_rings_3d.size() - 1, -1, -1):
		var d: Dictionary = flying_rings_3d[i]
		var m: MeshInstance3D = d["node"]
		d["t"] += dt
		m.position += d["vel"] * dt
		m.scale += Vector3.ONE * dt * 1.15
		m.rotate_z(dt * 2.2)
		if not d["hit"] and m.position.distance_to(AQIANG_HEAD_POS) < 0.55:
			d["hit"] = true
			suspicion = maxf(0.0, suspicion - 22.0)
			suspicion_freeze_timer = 5.0
			_set_aqiang_state("cough_wave", 2.5)
			if quiz_active:
				quiz_active = false
				quiz_panel.visible = false
				modal_overlay.visible = false
				_spawn_float_text("烟圈精准糊脸！阿强呛咳，强行打断追问！", Color(0.75, 0.55, 1.0), 30)
			else:
				_spawn_float_text("烟圈糊脸！阿强咳嗽挥手 (-22%怀疑)", Color(0.75, 0.55, 1.0), 26)
			_show_npc_bubble("咳咳咳……哥你这烟圈直接往我脸上呼啊！", "cough_wave", "")
		if d["t"] >= 2.2:
			m.queue_free()
			flying_rings_3d.remove_at(i)

	if drone_active:
		drone_node.position.z += 2.2 * dt
		if drone_node.position.z > 1.0:
			drone_active = false
			drone_node.visible = false

	if rocket_launching:
		rocket_vel_y += 7.5 * dt
		rocket_node.position.y += rocket_vel_y * dt
		rocket_node.position.x += sin(match_elapsed * 14.0) * 0.02
		cam_shake_strength = maxf(cam_shake_strength, 0.012)
		if rocket_node.position.y > 22.0:
			rocket_launching = false


# ---------------------------------------------------------------------------
# 7. 五套大幅度连贯手部动作（Tween 直接驱动 Pivot，绝不静态贴死）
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

	if zippo_root: zippo_root.visible = true
	if watering_can: watering_can.visible = false
	if zippo_lid: zippo_lid.rotation_degrees = Vector3.ZERO
	if zippo_flame: zippo_flame.visible = false

	audio_mgr.play_sfx("SFX_Zippo_Open_Ding.wav")
	_reset_hand_tween()

	# 1. 左手从左下角大幅抬起，右手向左上凑近火苗
	hand_tween.set_parallel(true)
	if left_pivot:
		hand_tween.tween_property(left_pivot, "position", Vector3(-0.08, -0.11, -0.32), 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		hand_tween.tween_property(left_pivot, "rotation_degrees", Vector3(6.0, -14.0, -8.0), 0.32)
	if right_pivot:
		hand_tween.tween_property(right_pivot, "position", Vector3(0.03, -0.09, -0.32), 0.36).set_trans(Tween.TRANS_CUBIC)
		hand_tween.tween_property(right_pivot, "rotation_degrees", Vector3(12.0, 28.0, 18.0), 0.36)

	# 2. 金属盖清脆翻开 110° + 亮火苗
	hand_tween.chain().set_parallel(false)
	hand_tween.tween_callback(func():
		if zippo_lid:
			var t2 := create_tween()
			t2.tween_property(zippo_lid, "rotation_degrees:z", -110.0, 0.16).set_trans(Tween.TRANS_BACK)
		if zippo_flame: zippo_flame.visible = true
		if zippo_light: zippo_light.light_energy = 2.8
		audio_mgr.play_sfx("SFX_Lighter_Spark_Flame.wav")
		audio_mgr.play_voice("Char00_Player/P_01_吹牛开场.mp3")
	)

	# 3. 停顿 0.75 秒点着烟头，冒出第一股轻烟
	hand_tween.tween_interval(0.75)

	# 4. 合盖收回左手，右手平滑归位
	hand_tween.tween_callback(func():
		if zippo_lid:
			var t3 := create_tween()
			t3.tween_property(zippo_lid, "rotation_degrees:z", 0.0, 0.15)
		if zippo_flame: zippo_flame.visible = false
		if zippo_light: zippo_light.light_energy = 0.0
	)
	hand_tween.tween_interval(0.05)
	hand_tween.chain().set_parallel(true)
	if left_pivot:
		hand_tween.tween_property(left_pivot, "position", left_hidden_pos, 0.35).set_trans(Tween.TRANS_CUBIC)
		hand_tween.tween_property(left_pivot, "rotation_degrees", Vector3.ZERO, 0.35)
	if right_pivot:
		hand_tween.tween_property(right_pivot, "position", right_base_pos, 0.38).set_trans(Tween.TRANS_CUBIC)
		hand_tween.tween_property(right_pivot, "rotation_degrees", Vector3.ZERO, 0.38)
	hand_tween.chain().tween_callback(func(): hand_state = "idle")

	if tutorial_active and tutorial_step == 1:
		tutorial_step = 2
		_spawn_float_text("✓ 第 1/5 步完成！已点着烟！", Color(0.35, 1.0, 0.55), 24)
	_rebuild_card_buttons()


func _set_inhale(active: bool) -> void:
	if not cig_lit or game_over or hand_state == "stealth":
		is_inhaling = false
		inhale_bar_bg.visible = false
		target_fov = base_fov
		return
	if active and not is_inhaling:
		is_inhaling = true
		hand_state = "inhaling"
		inhale_progress = 0.0
		target_fov = 54.0
		inhale_bar_bg.visible = true
		audio_mgr.play_sfx("SFX_Cigarette_Inhale_Crackle.wav")
	elif not active and is_inhaling:
		is_inhaling = false
		target_fov = base_fov
		inhale_bar_bg.visible = false
		hand_state = "exhaling"
		audio_mgr.play_sfx("SFX_Smoke_Exhale_Whoosh.wav")
		_spawn_exhale_plume()

		_reset_hand_tween()
		hand_tween.set_parallel(true)
		if right_pivot:
			hand_tween.tween_property(right_pivot, "position", right_base_pos, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			hand_tween.tween_property(right_pivot, "rotation_degrees", Vector3.ZERO, 0.32)
		hand_tween.chain().tween_callback(func(): hand_state = "idle")

		if inhale_progress >= 0.50 and inhale_progress <= 0.88:
			aura = mini(max_aura, aura + 2)
			smoke_ring_charges = mini(3, smoke_ring_charges + 1)
			_spawn_float_text("黄金醇香节奏！+2 气场 & 获得烟圈！", Color(1.0, 0.85, 0.25), 26)
			_refresh_hand_cards()
		elif inhale_progress >= 0.20:
			aura = mini(max_aura, aura + 1)
			_refresh_hand_cards()
		if tutorial_active and tutorial_step == 2:
			if inhale_progress >= 0.45:
				aura = maxi(aura, 2)
				tutorial_step = 3
				_spawn_float_text("✓ 第 2/5 步完成！已攒够气场！", Color(0.35, 1.0, 0.55), 24)
				_rebuild_card_buttons()
			else:
				_spawn_float_text("太快啦！按住久一点，进金色区再松手！", Color(1.0, 0.80, 0.28), 22)


func _spawn_exhale_plume() -> void:
	for i in range(6):
		var m := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.24, 0.24)
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.albedo_texture = tex_wisp
		mat.albedo_color = Color(0.88, 0.92, 0.98, 0.48)
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		qm.material = mat
		m.mesh = qm
		m.position = camera.global_position + (-camera.global_transform.basis.z * (0.28 + i * 0.06)) + Vector3(randf_range(-0.08, 0.08), -0.05, 0)
		add_child(m)
		var fwd := -camera.global_transform.basis.z.normalized()
		var tw := create_tween()
		tw.set_parallel(true)
		tw.tween_property(m, "position", m.position + fwd * randf_range(0.8, 1.4) + Vector3(randf_range(-0.2, 0.2), 0.25, 0), 1.1)
		tw.tween_property(m, "scale", Vector3.ONE * 2.6, 1.1)
		tw.tween_property(mat, "albedo_color:a", 0.0, 1.0)
		tw.chain().tween_callback(m.queue_free)


func _flick_ash() -> void:
	if not cig_lit or game_over or (ash_mm < 2.0 and not (tutorial_active and tutorial_step == 4)):
		return
	var fwd := -camera.global_transform.basis.z.normalized()
	var to_ashtray := (ASHTRAY_POS - camera.global_position).normalized()
	if tutorial_active and tutorial_step == 4 and fwd.dot(to_ashtray) < 0.88:
		_spawn_float_text("先把准星移向右下角铁罐烟灰缸，再按 [空格键]！", Color(1.0, 0.82, 0.28), 22)
		return
	hand_state = "flicking"
	ash_mm = 0.0

	_reset_hand_tween()
	if right_pivot:
		hand_tween.tween_property(right_pivot, "rotation_degrees", Vector3(12.0, 0.0, -8.0), 0.08)
		hand_tween.tween_property(right_pivot, "position", right_base_pos + Vector3(0.02, -0.06, 0.0), 0.09)
		hand_tween.parallel().tween_property(right_pivot, "rotation_degrees", Vector3(-28.0, -10.0, 14.0), 0.09)
		hand_tween.tween_property(right_pivot, "position", right_base_pos, 0.20).set_trans(Tween.TRANS_BACK)
		hand_tween.parallel().tween_property(right_pivot, "rotation_degrees", Vector3.ZERO, 0.20)
	hand_tween.tween_callback(func(): hand_state = "idle")

	var chunk := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.016
	sm.height = 0.028
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.55, 0.58)
	sm.material = mat
	chunk.mesh = sm
	chunk.position = ember_tip.global_position if ember_tip else (camera.global_position + (-camera.global_transform.basis.z * 0.35))
	add_child(chunk)
	var throw_dir := to_ashtray if (tutorial_active and tutorial_step == 4) else fwd
	flying_ash_chunks.append({"node": chunk, "vel": throw_dir * 2.8 + Vector3(0.0, 1.35, 0.0), "t": 0.0, "checked": false})

	if tutorial_active and tutorial_step == 4:
		smoke_ring_charges = maxi(smoke_ring_charges, 1)
		tutorial_step = 5
		_spawn_float_text("✓ 第 4/5 步完成！帅气弹灰暴击！", Color(0.35, 1.0, 0.55), 24)


func _trigger_watch_flex() -> void:
	if left_pivot == null:
		return
	if zippo_root: zippo_root.visible = false
	if watering_can: watering_can.visible = false
	var t := create_tween()
	t.tween_property(left_pivot, "position", Vector3(-0.14, -0.13, -0.32), 0.20).set_trans(Tween.TRANS_BACK)
	t.parallel().tween_property(left_pivot, "rotation_degrees", Vector3(12.0, 35.0, -18.0), 0.22)
	t.tween_interval(0.65)
	t.tween_property(left_pivot, "position", left_hidden_pos, 0.28)
	t.parallel().tween_property(left_pivot, "rotation_degrees", Vector3.ZERO, 0.28)


func _trigger_ash_drop() -> void:
	ash_mm = 0.0
	ash_drops += 1
	brag_score = maxi(0, brag_score - 200)
	suspicion = minf(100.0, suspicion + 12.0)
	cam_shake_strength = 0.022
	audio_mgr.play_sfx("SFX_Ash_Drop_Fail.wav")
	audio_mgr.play_voice("Char00_Player/P_06_掉灰社死.mp3")
	_spawn_float_text("-200 逼格！烟灰掉裤裆社死！", Color(1.0, 0.32, 0.32), 28)


func _trigger_cough_overload() -> void:
	is_inhaling = false
	inhale_bar_bg.visible = false
	target_fov = base_fov
	hand_state = "idle"
	_trigger_ash_drop()


func _exhale_smoke_ring() -> void:
	if not cig_lit or (smoke_ring_charges <= 0 and aura < 2) or game_over:
		return
	var fwd := -camera.global_transform.basis.z.normalized()
	var to_aqiang := (AQIANG_HEAD_POS - camera.global_position).normalized()
	if tutorial_active and tutorial_step == 5 and fwd.dot(to_aqiang) < 0.88:
		_spawn_float_text("先把准星对准阿强，再按 [鼠标右键] 吐烟圈！", Color(0.80, 0.55, 1.0), 22)
		return
	if smoke_ring_charges > 0:
		smoke_ring_charges -= 1
	else:
		aura -= 2
	audio_mgr.play_sfx("SFX_Smoke_Exhale_Whoosh.wav", 0.85)

	hand_state = "ring"
	_reset_hand_tween()
	if right_pivot:
		hand_tween.tween_property(right_pivot, "position", right_base_pos + Vector3(0.0, -0.05, 0.0), 0.14)
		hand_tween.tween_property(right_pivot, "position", right_base_pos, 0.22)
	hand_tween.tween_callback(func(): hand_state = "idle")

	for i in range(3):
		var ring := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.26, 0.26)
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.albedo_texture = tex_ring
		mat.albedo_color = Color(0.92, 0.96, 1.0, 0.78)
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		qm.material = mat
		ring.mesh = qm
		ring.position = camera.global_position + (-camera.global_transform.basis.z * (0.40 + i * 0.12))
		ring.look_at_from_position(ring.position, ring.position - camera.global_transform.basis.z, Vector3.UP)
		add_child(ring)
		var ring_dir := to_aqiang if (tutorial_active and tutorial_step == 5) else fwd
		flying_rings_3d.append({"node": ring, "vel": ring_dir * (2.6 + i * 0.2), "t": 0.0, "hit": false})
	_rebuild_card_buttons()

	if tutorial_active and tutorial_step == 5:
		_finish_tutorial()


func _try_door_stealth_water() -> void:
	if not door_crisis_active and not _self_test_mode:
		return
	if not _self_test_mode and cam_yaw_deg < 18.0:
		_spawn_float_text("先转视角看左侧拉门再按 [E]！", Color(1.0, 0.75, 0.25), 24)
		return
	hand_state = "stealth"
	if zippo_root: zippo_root.visible = false
	if watering_can: watering_can.visible = true
	if water_particles: water_particles.emitting = true
	audio_mgr.play_sfx("SFX_WateringCan_Pour.wav")

	_reset_hand_tween()
	hand_tween.set_parallel(true)
	if right_pivot:
		hand_tween.tween_property(right_pivot, "position", right_base_pos + Vector3(0.05, -0.45, 0.0), 0.18)
	if left_pivot:
		hand_tween.tween_property(left_pivot, "position", Vector3(-0.10, -0.14, -0.34), 0.22).set_trans(Tween.TRANS_BACK)
		hand_tween.tween_property(left_pivot, "rotation_degrees", Vector3(-26.0, 14.0, -8.0), 0.22)
	hand_tween.chain().set_parallel(false)
	hand_tween.tween_property(left_pivot, "rotation_degrees:z", 10.0, 0.45)
	hand_tween.tween_property(left_pivot, "rotation_degrees:z", -10.0, 0.45)
	hand_tween.tween_callback(func():
		if water_particles: water_particles.emitting = false
		if watering_can: watering_can.visible = false
		if zippo_root: zippo_root.visible = true
	)
	hand_tween.chain().set_parallel(true)
	if left_pivot:
		hand_tween.tween_property(left_pivot, "position", left_hidden_pos, 0.30)
		hand_tween.tween_property(left_pivot, "rotation_degrees", Vector3.ZERO, 0.30)
	if right_pivot:
		hand_tween.tween_property(right_pivot, "position", right_base_pos, 0.30)
	hand_tween.chain().tween_callback(func(): hand_state = "idle")

	if door_crisis_active:
		_finish_door_crisis(true)


func _finish_door_crisis(ok: bool) -> void:
	door_crisis_active = false
	door_shadow_node.visible = false
	lbl_alert.text = ""
	if ok:
		_add_brag(220)
		_spawn_float_text("+220 逼格！完美藏烟浇花躲过查岗！", Color(0.35, 1.0, 0.55), 28)
	else:
		brag_score = maxi(0, brag_score - 450)
		suspicion = minf(100.0, suspicion + 20.0)
		cam_shake_strength = 0.024
		audio_mgr.play_sfx("SFX_Ash_Drop_Fail.wav")
		_spawn_float_text("-450 逼格！转头慢了被屋里人抓包！", Color(1.0, 0.30, 0.30), 28)
	if sigma_timer > 0.0:
		audio_mgr.play_bgm("BGM_02_Sigma_LeiTingJiaHao_Phonk.wav", true)
	else:
		audio_mgr.play_bgm("BGM_01_ChillNight_LoFi.wav", true)


# ---------------------------------------------------------------------------
# 8. 自检脚本（验证 F / 左键 / 空格 / 右键 / E 节点真实位移旋转 + 截图）
# ---------------------------------------------------------------------------
func _run_self_test_and_capture() -> void:
	in_main_menu = false
	main_menu_overlay.visible = false
	hud_root.visible = true
	fp_hands_root.visible = true
	tutorial_active = true
	tutorial_step = 3
	aura = 3
	brag_score = 460
	ash_mm = 11.0

	var p_r0 := right_pivot.position
	var p_l0 := left_pivot.position

	# 1. Test F (light_up)
	_ignite_cigarette()
	await get_tree().create_timer(0.65).timeout
	var f_ok := left_pivot.position.distance_to(p_l0) > 0.15 and absf(zippo_lid.rotation_degrees.z) > 60.0 and zippo_flame.visible
	print("SELF_TEST_F:", f_ok, " left_delta=", left_pivot.position.distance_to(p_l0), " lid_z=", zippo_lid.rotation_degrees.z, " flame=", zippo_flame.visible)
	await get_tree().create_timer(1.4).timeout

	# 2. Test Left Mouse (inhale)
	_set_inhale(true)
	await get_tree().create_timer(0.35).timeout
	var lmb_ok := right_pivot.position.distance_to(p_r0) > 0.08
	print("SELF_TEST_INHALE:", lmb_ok, " right_delta=", right_pivot.position.distance_to(p_r0))
	_set_inhale(false)
	await get_tree().create_timer(0.4).timeout

	# 3. Test Space (flick_ash)
	ash_mm = 10.0
	_flick_ash()
	await get_tree().create_timer(0.16).timeout
	var spc_ok := absf(right_pivot.rotation_degrees.x) > 5.0 or flying_ash_chunks.size() > 0
	print("SELF_TEST_FLICK:", spc_ok, " rot_x=", right_pivot.rotation_degrees.x, " ash_chunks=", flying_ash_chunks.size())
	await get_tree().create_timer(0.35).timeout

	# 4. Test Right Mouse (smoke ring + AQiang cough)
	_exhale_smoke_ring()
	_set_aqiang_state("cough_wave", 1.5)
	await get_tree().create_timer(0.35).timeout
	var rmb_ok := flying_rings_3d.size() > 0 and absf(aq_arm_l.rotation_degrees.x) > 20.0
	print("SELF_TEST_RING:", rmb_ok, " rings=", flying_rings_3d.size(), " aq_arm_l_x=", aq_arm_l.rotation_degrees.x)

	# 5. Test E (stealth_water)
	_try_door_stealth_water()
	await get_tree().create_timer(0.28).timeout
	var e_ok := watering_can.visible and right_pivot.position.y < -0.25
	print("SELF_TEST_STEALTH_E:", e_ok, " can_vis=", watering_can.visible, " right_y=", right_pivot.position.y)
	await get_tree().create_timer(1.4).timeout

	# Reset clean frame for preview_v4_optimized.png
	_set_aqiang_state("idle_sip")
	hand_state = "idle"
	is_inhaling = false
	inhale_bar_bg.visible = false
	target_fov = base_fov
	cig_lit = true
	aura = 1
	brag_score = 460
	ash_mm = 11.0
	tutorial_active = true
	tutorial_step = 3
	_show_npc_bubble("哥，今天加班累不累？展开说说！", "idle_sip", "")
	_rebuild_card_buttons()
	_refresh_ui()
	await get_tree().create_timer(0.4).timeout

	var img := get_viewport().get_texture().get_image()
	img.save_png("d:/AI/yangtaichouyan/preview_v4_optimized.png")
	print("CAPTURE_PREVIEW_V4_SAVED")
	assert(f_ok and lmb_ok and spc_ok and rmb_ok and e_ok)
	print("SELF_TEST_ALL_PASS")
	get_tree().quit()


# ---------------------------------------------------------------------------
# 9. 卡牌、状态高亮与三幕递进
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
		var border_col := col.lightened(0.18) if can_play else Color(0.28, 0.30, 0.34, 0.55)
		var bg_col := Color(0.06, 0.10, 0.16, 0.92) if can_play else Color(0.03, 0.04, 0.06, 0.68)
		var st_norm := _make_box_style(bg_col, border_col, 8, 6)
		if can_play:
			st_norm.set_border_width_all(3)
		b.add_theme_stylebox_override("normal", st_norm)
		var st_hov := _make_box_style(Color(0.12, 0.18, 0.28, 0.98), col.lightened(0.42), 8, 6)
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
		l_key.add_theme_color_override("font_color", col.lightened(0.2) if can_play else Color(0.50, 0.53, 0.58))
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
	var susp_delta := maxf(12.0, float(c.get("suspicion", 12)) + 8.0)

	var ash_mult := 1.0 + clampf(ash_mm / 20.0, 0.0, 1.0) * 1.8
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
		_show_npc_bubble("啥？身材曼妙和这有啥关系？等会儿我 CPU 烧了……", "cpu_burn", "Char01_AQiang/AQ_04_CPU干烧.mp3")
	if cid == "A05" or cid == "T10" or combo_streak >= 3:
		_activate_sigma_mode()
	if sigma_timer > 0.0:
		combo_mult *= 1.6

	var total_brag := int(round(base_brag * ash_mult * combo_mult))
	_add_brag(total_brag)

	if suspicion_freeze_timer <= 0.0 and no_suspicion_turns <= 0 and cid != "A03" and not tutorial_active:
		if talent_social_aura:
			susp_delta *= 0.8
		suspicion = clampf(suspicion + susp_delta, 0.0, 100.0)

	audio_mgr.play_sfx("SFX_Card_Play_Combo.wav")
	cam_shake_strength = 0.012 if total_brag >= 400 else 0.006
	_spawn_float_text("+%d 逼格！(%s)" % [total_brag, str(c.get("name", ""))], Color(1.0, 0.86, 0.30), 28)

	if tutorial_active and tutorial_step == 3:
		ash_mm = maxf(ash_mm, 9.0)
		tutorial_step = 4
		_spawn_float_text("✓ 第 3/5 步完成！成功吹出第一句牛！", Color(0.35, 1.0, 0.55), 24)

	hand_cards.remove_at(idx)
	if hand_cards.is_empty():
		_refresh_hand_cards()
	else:
		_rebuild_card_buttons()


func _add_brag(amount: int) -> void:
	brag_score += amount
	var goal: int = ACT_GOALS[act_index - 1]
	if brag_score >= goal:
		_advance_act_or_end()


func _advance_act_or_end() -> void:
	if ending_countdown > 0.0 or game_over:
		return
	if act_index == 1:
		window_spectacle_node.visible = true
		audio_mgr.play_sfx("SFX_Victory_Fanfare_HangBao.wav")
		_spawn_float_text("第 1 幕达标！对面楼亮灯拼字奇观！", Color(1.0, 0.85, 0.25), 32)
		_open_talent_choice()
	elif act_index == 2:
		drone_node.visible = true
		drone_node.position = Vector3(2.4, 2.1, -6.5)
		drone_active = true
		audio_mgr.play_sfx("SFX_Victory_Fanfare_HangBao.wav")
		_spawn_float_text("第 2 幕达标！浮空无人机横幅飞过！", Color(0.45, 0.92, 1.0), 32)
		_open_talent_choice()
	elif act_index == 3 and not rocket_launched:
		rocket_launched = true
		rocket_launching = true
		rocket_node.visible = true
		rocket_vel_y = 0.6
		cam_shake_strength = 0.025
		audio_mgr.play_sfx("SFX_Victory_Fanfare_HangBao.wav")
		_set_aqiang_state("shock_awe", 4.0)
		_show_npc_bubble("卧槽！！窗外真飞起一根土火箭？！哥我服了！", "shock_awe", "Char01_AQiang/AQ_02_被吹服.mp3")
		_spawn_float_text("第 3 幕收官！土火箭升空！即将结算！", Color(1.0, 0.82, 0.22), 34)
		ending_countdown = 3.2


func _open_talent_choice() -> void:
	cig_lit = false
	is_inhaling = false
	inhale_bar_bg.visible = false
	target_fov = base_fov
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
	_show_npc_bubble("进入第 %d 幕！按 F 键用 Zippo 点燃下一支烟！" % act_index, "idle_sip", "")
	_rebuild_card_buttons()


func _activate_sigma_mode() -> void:
	if sigma_timer <= 0.0:
		audio_mgr.play_voice("Char00_Player/P_05_爆气形态.mp3")
		audio_mgr.play_bgm("BGM_02_Sigma_LeiTingJiaHao_Phonk.wav", true)
		_spawn_float_text("随橙想——【雷霆嘉豪】爆气降临！", Color(0.92, 0.45, 1.0), 34)
	sigma_timer = 15.0


func _start_quiz() -> void:
	quiz_active = true
	is_inhaling = false
	inhale_bar_bg.visible = false
	target_fov = base_fov
	var q := data_mgr.get_quiz_level_1()
	quiz_lbl_q.text = "阿强推眼镜打断你：\n“%s”" % str(q.get("question", ""))
	quiz_timer = 5.0
	quiz_panel.visible = true
	modal_overlay.visible = true
	_set_aqiang_state("doubt_push_glasses", 5.0)
	audio_mgr.play_voice("Char01_AQiang/AQ_03_轻度怀疑.mp3")


func _resolve_quiz(choice: int) -> void:
	quiz_active = false
	quiz_panel.visible = false
	modal_overlay.visible = false
	if choice == 0:
		suspicion = 0.0
		_add_brag(320)
		_set_aqiang_state("cpu_burn", 3.2)
		audio_mgr.play_voice("Char00_Player/P_04_已读乱回.mp3")
		_show_npc_bubble("啥？身材曼妙和光刻机有啥关系？我 CPU 烧了……", "cpu_burn", "Char01_AQiang/AQ_04_CPU干烧.mp3")
	elif choice == 1:
		suspicion = maxf(0.0, suspicion - 15.0)
		_add_brag(180)
		_show_npc_bubble("原来如此！大佬体验生活呢，是我浅薄了！", "idle_sip", "Char01_AQiang/AQ_02_被吹服.mp3")
	else:
		suspicion = minf(100.0, suspicion + 24.0)
		audio_mgr.play_bgm("BGM_04_Comedy_Drop_Sting.wav", false)
		_show_npc_bubble("哥你别硬扯了，越描越黑啊……", "doubt_push_glasses", "")


func _finish_game() -> void:
	game_over = true
	is_inhaling = false
	inhale_bar_bg.visible = false
	target_fov = base_fov
	var tier := "拉完了"
	var col := "#99aabb"
	if suspicion >= 100.0 and not rocket_launched:
		tier = "拉完了（怀疑度爆表社死）"
		col = "#ff5555"
	elif brag_score >= 3400:
		tier = "夯爆了（阳台传奇）"
		col = "#ffcc33"
	elif brag_score >= 3000:
		tier = "顶级（火箭冲天）"
		col = "#ff8833"
	elif brag_score >= 1800:
		tier = "人上人（小有格调）"
		col = "#55ccff"
	elif brag_score >= 800:
		tier = "NPC（勉强混个脸熟）"
		col = "#aaddaa"

	result_lbl.text = (
		"[center][font_size=24][color=%s]【从夯到拉】本局评级：%s[/color][/font_size][/center]\n\n" % [col, tier]
		+ "• 最终吹牛逼格：[b]%d[/b] / 3000\n" % brag_score
		+ "• 帅气入罐弹灰：[b]%d[/b] 次\n" % perfect_flicks
		+ "• 掉灰社死次数：[b]%d[/b] 次\n" % ash_drops
		+ "• 窗外土火箭奇观：[b]%s[/b]\n" % ("已成功升空！" if rocket_launched else "未达第 3 幕目标")
	)
	result_panel.visible = true
	modal_overlay.visible = true


func _toggle_healthy_mode(on: bool) -> void:
	healthy_mode = on
	if healthy_lollipop:
		healthy_lollipop.visible = on
	if fp_hands_root:
		for nm in ["CigFilter", "CigPaper", "EmberTip", "AshTip"]:
			var m := fp_hands_root.find_child(nm, true, false)
			if m and m is Node3D:
				(m as Node3D).visible = not on


func _show_npc_bubble(txt: String, st_name: String, voice_path: String) -> void:
	lbl_bubble.text = "阿强：" + txt
	bubble_panel.visible = true
	bubble_timer = 4.5
	if st_name != "":
		_set_aqiang_state(st_name, 2.5)
	if voice_path != "":
		audio_mgr.play_voice(voice_path)


func _refresh_ui() -> void:
	var act_names := ["第 1 幕：职场往事", "第 2 幕：隐世富豪", "第 3 幕：手搓火箭"]
	var goal: int = ACT_GOALS[act_index - 1]
	lbl_act.text = "%s (%d/%d支) %s" % [act_names[act_index - 1], act_index, 3, ("(已燃)" if cig_lit else "(按F点火)")]
	lbl_combo.text = "连招：%d | 悬灰：%.0fmm%s" % [combo_streak, ash_mm, (" | 雷霆嘉豪爆气!" if sigma_timer > 0.0 else "")]
	lbl_brag.text = "本幕逼格：%d / %d" % [brag_score, goal]
	bar_brag.max_value = goal
	bar_brag.value = mini(brag_score, goal)
	var frz := " (冻结%.1fs)" % suspicion_freeze_timer if suspicion_freeze_timer > 0.0 else ""
	lbl_suspicion.text = "怀疑度：%d%%%s" % [int(suspicion), frz]
	bar_suspicion.value = suspicion
	lbl_aura.text = "气场:%d | 烟圈:%d" % [aura, smoke_ring_charges]

	tutorial_panel.visible = tutorial_active
	if tutorial_active:
		var steps_txt := [
			"【教学 1/5】按 [F 键] 掏出 Zippo 点燃你的第一支烟",
			"【教学 2/5】按住 [鼠标左键] 把烟递到嘴边深吸，金色区松手吐烟攒气场！",
			"【教学 3/5】点击底部发光卡牌（或按键盘 1~4 键）打出第一句吹牛！",
			"【教学 4/5】对准右下角铁罐烟灰缸按 [空格键] 弹烟灰！",
			"【教学 5/5】对准阿强按 [鼠标右键] 吐烟圈糊脸，打断并冻结怀疑度！",
		]
		lbl_tutorial.text = steps_txt[clampi(tutorial_step - 1, 0, 4)]

	if is_inhaling:
		var h := clampf(inhale_progress, 0.0, 1.0) * 90.0
		inhale_bar_fill.position.y = 90.0 - h
		inhale_bar_fill.size.y = h
		inhale_bar_fill.color = Color(1.0, 0.85, 0.22) if (inhale_progress >= 0.55 and inhale_progress <= 0.85) else (Color(1.0, 0.25, 0.25) if inhale_progress > 0.85 else Color(0.35, 0.92, 1.0))

	var fwd := -camera.global_transform.basis.z.normalized()
	var to_ashtray := (ASHTRAY_POS - camera.global_position).normalized()
	var to_aqiang := (AQIANG_HEAD_POS - camera.global_position).normalized()
	if door_crisis_active and cam_yaw_deg >= 18.0:
		lbl_aim_hint.text = "已盯住拉门！快按 [E] 藏烟浇花！"
		aim_hint_panel.visible = true
		reticle_dot.color = Color(0.35, 1.0, 0.45)
	elif fwd.dot(to_ashtray) > 0.94:
		lbl_aim_hint.text = "瞄准烟灰缸！按 [空格] 帅气弹灰"
		aim_hint_panel.visible = true
		reticle_dot.color = Color(1.0, 0.85, 0.25)
	elif fwd.dot(to_aqiang) > 0.95:
		lbl_aim_hint.text = "已锁定阿强！按 [右键] 吐烟圈糊脸"
		aim_hint_panel.visible = true
		reticle_dot.color = Color(0.75, 0.52, 1.0)
	else:
		aim_hint_panel.visible = false
		reticle_dot.color = Color(1, 1, 1, 0.72)


func _make_smoke_particles(amt: int, life: float, smin: float, smax: float) -> GPUParticles3D:
	var gp := GPUParticles3D.new()
	gp.amount = amt
	gp.lifetime = life
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 22.0
	pm.initial_velocity_min = 0.12
	pm.initial_velocity_max = 0.28
	pm.gravity = Vector3(0.03, 0.15, 0.0)
	pm.scale_min = smin
	pm.scale_max = smax
	var qm := QuadMesh.new()
	qm.size = Vector2(0.18, 0.18)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.albedo_texture = tex_wisp
	mat.albedo_color = Color(0.85, 0.90, 0.96, 0.24)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.material = mat
	gp.process_material = pm
	gp.draw_pass_1 = qm
	return gp


func _make_water_particles() -> GPUParticles3D:
	var gp := GPUParticles3D.new()
	gp.amount = 36
	gp.lifetime = 0.65
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.2, -0.4, -1.0)
	pm.spread = 12.0
	pm.initial_velocity_min = 1.2
	pm.initial_velocity_max = 2.0
	pm.gravity = Vector3(0, -6.5, 0)
	pm.scale_min = 0.012
	pm.scale_max = 0.024
	var sm := SphereMesh.new()
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.55, 0.85, 1.0, 0.72)
	sm.material = mat
	gp.process_material = pm
	gp.draw_pass_1 = sm
	return gp
