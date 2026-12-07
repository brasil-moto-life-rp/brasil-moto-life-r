extends Node3D
## Cena principal: monta o cenário 3D inicial, o jogador, a moto, a câmera e a interface.

var player: Player
var moto: Motorcycle
var cam: FollowCamera
var ui: MobileControls
var sun: DirectionalLight3D
var _save_timer := 0.0


func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_city()
	_spawn_actors()
	ui = MobileControls.new()
	add_child(ui)
	ui.fullscreen_btn.pressed.connect(_toggle_fullscreen)
	ui.quality_btn.pressed.connect(_cycle_quality)
	_apply_quality()


func _build_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.25, 0.5, 0.85)
	sky_mat.sky_horizon_color = Color(0.7, 0.82, 0.95)
	sky_mat.ground_horizon_color = Color(0.7, 0.82, 0.95)
	sky_mat.ground_bottom_color = Color(0.35, 0.4, 0.3)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.7, 0.82, 0.95)
	env.fog_density = 0.002
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)


func _build_ground() -> void:
	MeshUtil.static_box(self, Vector3(600, 1, 600), Vector3(0, -0.5, 0), Color(0.25, 0.5, 0.22))
	var asphalt := Color(0.15, 0.15, 0.17)
	MeshUtil.box(self, Vector3(8, 0.02, 600), Vector3(0, 0.01, 0), asphalt)          # rodovia (eixo Z)
	MeshUtil.box(self, Vector3(600, 0.02, 8), Vector3(0, 0.012, -80), asphalt)       # rua transversal
	for i in range(40):
		MeshUtil.box(self, Vector3(0.2, 0.025, 3.0), Vector3(0, 0.02, -290.0 + i * 15.0), Color(0.95, 0.95, 0.9))


func _build_city() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var pastel: Array[Color] = [
		Color(0.95, 0.85, 0.6), Color(0.6, 0.8, 0.9), Color(0.9, 0.6, 0.6),
		Color(0.7, 0.9, 0.7), Color(0.95, 0.95, 0.85), Color(0.85, 0.7, 0.9)]
	var roof_color := Color(0.65, 0.3, 0.2)
	for side in [-1, 1]:
		var s: float = float(side)
		for i in range(14):
			var z := -250.0 + i * 38.0
			if absf(z + 80.0) < 10.0:
				continue
			var w := rng.randf_range(8.0, 14.0)
			var d := rng.randf_range(8.0, 12.0)
			var h := rng.randf_range(4.0, 11.0)
			var x: float = s * (7.0 + d / 2.0)
			var wall_color: Color = pastel[rng.randi() % pastel.size()]
			var body := MeshUtil.static_box(self, Vector3(d, h, w), Vector3(x, h / 2.0, z), wall_color)
			MeshUtil.box(body, Vector3(d + 0.4, 0.3, w + 0.4), Vector3(0, h / 2.0 + 0.15, 0), roof_color)
			MeshUtil.box(body, Vector3(0.05, 2.0, 1.2), Vector3(-s * (d / 2.0 + 0.01), -h / 2.0 + 1.0, 0), Color(0.35, 0.2, 0.1))

	for i in range(40):
		var sign_x := 1.0 if rng.randf() > 0.5 else -1.0
		var tx: float = rng.randf_range(35.0, 120.0) * sign_x
		var tz: float = rng.randf_range(-280.0, 280.0)
		var th := rng.randf_range(2.0, 3.5)
		MeshUtil.cylinder(self, 0.25, th, Vector3(tx, th / 2.0, tz), Color(0.4, 0.27, 0.15))
		MeshUtil.sphere(self, rng.randf_range(1.5, 2.4), Vector3(tx, th + 1.0, tz), Color(0.15, 0.5, 0.2))


func _spawn_actors() -> void:
	moto = Motorcycle.new()
	moto.position = Vector3(0, 0.05, 0)
	add_child(moto)

	player = Player.new()
	player.position = Vector3(-2.0, 0.1, 3.0)
	add_child(player)

	cam = FollowCamera.new()
	add_child(cam)
	cam.global_position = player.global_position + Vector3.UP * 1.4
	cam.set_target(player)
	cam.exclude_body(player)
	cam.exclude_body(moto)

	player.camera = cam
	player.moto = moto
	player.mounted.connect(func(): cam.set_target(moto))
	player.dismounted.connect(func(): cam.set_target(player))


func _toggle_fullscreen() -> void:
	var w := get_window()
	if w.mode == Window.MODE_FULLSCREEN:
		w.mode = Window.MODE_WINDOWED
	else:
		w.mode = Window.MODE_FULLSCREEN


func _cycle_quality() -> void:
	SaveGame.data["quality"] = (int(SaveGame.data["quality"]) + 1) % 3
	_apply_quality()
	SaveGame.save()


func _apply_quality() -> void:
	var q := int(SaveGame.data["quality"])
	sun.shadow_enabled = q >= 1
	get_viewport().msaa_3d = Viewport.MSAA_4X if q == 2 else Viewport.MSAA_DISABLED
	var names := ["BAIXO", "MÉDIO", "ALTO"]
	ui.quality_btn.label_text = names[q]


func _process(delta: float) -> void:
	if player == null or ui == null:
		return
	_save_timer += delta
	if _save_timer > 5.0:
		_save_timer = 0.0
		SaveGame.save()
	var money := int(SaveGame.data["money"])
	if player.riding:
		SaveGame.add_distance(absf(moto.speed) * delta)
		ui.interact_btn.label_text = "DESCER"
		ui.info_label.text = "%d km/h   R$ %d" % [int(absf(moto.speed) * 3.6), money]
	else:
		ui.interact_btn.label_text = "SUBIR"
		var hint := "Toque em SUBIR para pilotar" if player.near_moto() \
				else "Ande até a moto (joystick à esquerda)"
		ui.info_label.text = "R$ %d\n%s" % [money, hint]
