extends Node3D

const PLAYER_SCRIPT := preload("res://scripts/player.gd")
const FINAL_BATTLE_SCRIPT := preload("res://scripts/final_battle.gd")
const ENVIRONMENTS := [
	"res://assets/environments_ready/01_plaza_central.glb",
	"res://assets/environments_ready/02_calle_casas.glb",
	"res://assets/environments_ready/03_parque.glb",
	"res://assets/environments_ready/04_taller_trineo.glb",
	"res://assets/environments_ready/05_callejon_bolsa.glb",
	"res://assets/environments_ready/06_polo_norte.glb"
]
const REINDEER_PATH := "res://assets/characters_ready/reno_3vistas.glb"
const KRAMPUS_PATH := "res://assets/characters_ready/krampus_3vistas.glb"
const SANTA_PATH := "res://assets/characters_ready/santa_3vistas.glb"
const ZONE_SPACING := 12.0

var player: CharacterBody3D
var objective_label: Label
var progress_label: Label
var hint_label: Label
var mission_index := 0
var objective_nodes: Array[Node3D] = []
var completed_in_mission := 0
var krampus: Node3D
var santa: Node3D
var final_battle: Node3D
var lives := 3
var mission_data := [
	{"title":"Repara las luces de la plaza", "hint":"Acércate a los tres focos dorados y pulsa E.", "count":3},
	{"title":"Recupera los adornos", "hint":"Busca y recoge las cuatro esferas brillantes en la calle.", "count":4},
	{"title":"Reúne al reno", "hint":"Encuentra al reno en el parque y pulsa E junto a él.", "count":1},
	{"title":"Repara el trineo", "hint":"Revisa las tres piezas brillantes junto al taller.", "count":3},
	{"title":"Encuentra la bolsa de Santa", "hint":"Sigue el callejón y recoge la bolsa roja brillante.", "count":1},
	{"title":"Rescata a Santa de Krampus", "hint":"Esquiva el hielo de Krampus; acércate a Santa y pulsa E.", "count":1}
]

func _ready() -> void:
	_build_world()
	_build_lighting()
	_build_hud()
	_spawn_player()
	_spawn_reindeer()
	_activate_mission(0)

func _build_world() -> void:
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(84, 0.3, 20)
	var floor_node := MeshInstance3D.new()
	floor_node.mesh = floor_mesh
	floor_node.position = Vector3(34, -0.23, 0)
	var snow := StandardMaterial3D.new()
	snow.albedo_color = Color("b8d4e7")
	snow.roughness = 0.96
	floor_node.material_override = snow
	add_child(floor_node)
	var floor_body := StaticBody3D.new()
	floor_body.position = Vector3(34, -0.4, 0)
	var floor_collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(84, 0.3, 20)
	floor_collision.shape = box
	floor_body.add_child(floor_collision)
	add_child(floor_body)

	for i in range(ENVIRONMENTS.size()):
		var packed := load(ENVIRONMENTS[i]) as PackedScene
		if packed:
			var zone := packed.instantiate() as Node3D
			zone.position = Vector3(float(i) * ZONE_SPACING, 0, 0)
			zone.scale = Vector3.ONE * 10.0
			add_child(zone)
		_add_zone_marker(i)
	_add_background_trees()

func _add_zone_marker(index: int) -> void:
	var post := MeshInstance3D.new()
	var pole := CylinderMesh.new()
	pole.top_radius = 0.035
	pole.bottom_radius = 0.035
	pole.height = 1.1
	post.mesh = pole
	post.position = Vector3(float(index) * ZONE_SPACING, 0.55, -5.2)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("493b4d")
	post.material_override = material
	add_child(post)
	var lamp := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.13
	sphere.height = 0.26
	lamp.mesh = sphere
	lamp.position = post.position + Vector3(0, 0.62, 0)
	var light_mat := StandardMaterial3D.new()
	light_mat.albedo_color = Color("ffd783")
	light_mat.emission_enabled = true
	light_mat.emission = Color("ffbf54")
	light_mat.emission_energy_multiplier = 1.6
	lamp.material_override = light_mat
	add_child(lamp)

func _add_background_trees() -> void:
	for i in range(14):
		var x := float(i) * 6.0 - 2.0
		for side in [-1.0, 1.0]:
			var tree := MeshInstance3D.new()
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 1.0
			cone.height = 2.8
			tree.mesh = cone
			tree.position = Vector3(x, 1.1, side * 8.5)
			tree.scale = Vector3(1.3, 1.2, 1.3)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color("4f8277") if i % 2 == 0 else Color("668d83")
			tree.material_override = mat
			add_child(tree)

func _build_lighting() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("526d88")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c2d9ed")
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.08
	world.environment = env
	add_child(world)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, -25, 0)
	light.light_color = Color("d6e8ff")
	light.light_energy = 1.25
	add_child(light)

func _spawn_player() -> void:
	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(-3.8, 0.0, 0.2)
	player.name = "Jugador"
	add_child(player)

func _spawn_reindeer() -> void:
	var packed := load(REINDEER_PATH) as PackedScene
	if packed:
		var deer := packed.instantiate() as Node3D
		deer.name = "RenoEncontrable"
		deer.position = Vector3(ZONE_SPACING * 2.0, 0.0, 1.2)
		deer.scale = Vector3.ONE * 0.9
		add_child(deer)

func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var panel := PanelContainer.new()
	panel.position = Vector2(24, 22)
	panel.size = Vector2(520, 152)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.075, 0.12, 0.86)
	style.border_color = Color("d6b66a")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	canvas.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	var title := Label.new()
	title.text = "SALVANDO LA NAVIDAD"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("ffe2a0"))
	box.add_child(title)
	objective_label = Label.new()
	objective_label.add_theme_font_size_override("font_size", 18)
	objective_label.add_theme_color_override("font_color", Color.WHITE)
	box.add_child(objective_label)
	progress_label = Label.new()
	progress_label.add_theme_font_size_override("font_size", 14)
	progress_label.add_theme_color_override("font_color", Color("cde2f4"))
	box.add_child(progress_label)
	hint_label = Label.new()
	hint_label.position = Vector2(24, 626)
	hint_label.size = Vector2(860, 56)
	hint_label.add_theme_font_size_override("font_size", 18)
	hint_label.add_theme_color_override("font_color", Color.WHITE)
	canvas.add_child(hint_label)
	var controls := Label.new()
	controls.text = "WASD / flechas: mover     E o ESPACIO: interactuar     Esc: salir"
	controls.position = Vector2(24, 686)
	controls.add_theme_font_size_override("font_size", 13)
	controls.add_theme_color_override("font_color", Color("d4e5f4"))
	canvas.add_child(controls)

func _activate_mission(index: int) -> void:
	for node in objective_nodes:
		if is_instance_valid(node): node.queue_free()
	objective_nodes.clear()
	mission_index = index
	completed_in_mission = 0
	if index >= mission_data.size():
		if is_instance_valid(final_battle): final_battle.stop_battle()
		objective_label.text = "¡Ganaste! Santa está libre"
		progress_label.text = "La Navidad está a salvo. Gracias por ayudar al Polo Norte."
		hint_label.text = "FIN  ·  Puedes seguir explorando el Polo Norte."
		if is_instance_valid(santa): santa.position.y += 0.35
		return
	var data: Dictionary = mission_data[index]
	objective_label.text = "%d/%d  ·  %s" % [index + 1, mission_data.size(), data.title]
	progress_label.text = "%s  0/%d" % [data.hint, data.count]
	hint_label.text = "Sigue las luces del camino hasta la siguiente zona."
	if index == 5:
		_begin_final_battle()
	else:
		_spawn_objectives(index)

func _begin_final_battle() -> void:
	player.global_position = Vector3(60.0, 0.0, 2.1)
	player.velocity = Vector3.ZERO
	krampus = _spawn_character(KRAMPUS_PATH, "Krampus", Vector3(62.8, 0.0, -1.3), 1.1)
	santa = _spawn_character(SANTA_PATH, "SantaRescatable", Vector3(66.0, 0.0, 1.0), 1.0)
	final_battle = Node3D.new()
	final_battle.set_script(FINAL_BATTLE_SCRIPT)
	add_child(final_battle)
	final_battle.rescue_completed.connect(_on_rescue_completed)
	final_battle.player_hit.connect(_on_player_hit)
	final_battle.start_battle(player, krampus.global_position, santa.global_position)
	progress_label.text = "Vidas: %d  ·  Krampus lanza proyectiles de hielo" % lives
	hint_label.text = "Muévete para esquivar. Llega al aro azul junto a Santa y pulsa E."

func _spawn_character(path: String, node_name: String, at: Vector3, model_scale: float) -> Node3D:
	var holder := Node3D.new()
	holder.name = node_name
	holder.position = at
	var packed := load(path) as PackedScene
	if packed:
		var model := packed.instantiate() as Node3D
		model.scale = Vector3.ONE * model_scale
		holder.add_child(model)
	add_child(holder)
	return holder

func _on_player_hit() -> void:
	lives -= 1
	if lives <= 0:
		lives = 3
		player.global_position = Vector3(60.0, 0.0, 2.1)
		player.velocity = Vector3.ZERO
	progress_label.text = "Vidas: %d  ·  esquiva los proyectiles" % lives

func _on_rescue_completed() -> void:
	_activate_mission(mission_data.size())

func _spawn_objectives(index: int) -> void:
	var center := float(index) * ZONE_SPACING
	var positions: Array[Vector3] = []
	match index:
		0: positions = [Vector3(center - 1.4, 0.45, -1.2), Vector3(center + 1.4, 0.45, -1.2), Vector3(center, 0.45, 1.7)]
		1: positions = [Vector3(center - 2.0, 0.45, -1.8), Vector3(center, 0.45, -2.0), Vector3(center + 2.0, 0.45, 0.8), Vector3(center - 1.0, 0.45, 1.8)]
		2: positions = [Vector3(center + 1.25, 0.45, 1.1)]
		3: positions = [Vector3(center - 1.5, 0.45, 0.0), Vector3(center, 0.45, 1.2), Vector3(center + 1.5, 0.45, -0.7)]
		4: positions = [Vector3(center + 1.0, 0.45, 0.0)]
	for i in range(positions.size()):
		var marker := Node3D.new()
		marker.name = "Objetivo_%02d" % i
		marker.position = positions[i]
		var orb := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.22
		sphere.height = 0.44
		orb.mesh = sphere
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("ffd45e")
		mat.emission_enabled = true
		mat.emission = Color("ffbf3f")
		mat.emission_energy_multiplier = 2.0
		orb.material_override = mat
		marker.add_child(orb)
		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.27
		torus.outer_radius = 0.33
		ring.mesh = torus
		ring.position.y = -0.34
		ring.rotation.x = PI / 2
		ring.material_override = mat
		marker.add_child(ring)
		add_child(marker)
		objective_nodes.append(marker)

func _process(_delta: float) -> void:
	if mission_index >= mission_data.size() or not is_instance_valid(player): return
	if mission_index == 5:
		if is_instance_valid(santa) and player.global_position.distance_to(santa.global_position) <= 2.3:
			hint_label.text = "¡Ya casi! Pulsa E para liberar a Santa."
		else:
			hint_label.text = "Esquiva el hielo y llega al aro azul junto a Santa."
		return
	var nearest: Node3D = null
	var nearest_distance := 999.0
	for node in objective_nodes:
		if not is_instance_valid(node): continue
		var d := player.global_position.distance_to(node.global_position)
		if d < nearest_distance:
			nearest_distance = d
			nearest = node
	if nearest and nearest_distance < 2.3:
		hint_label.text = "Pulsa E para interactuar"
	else:
		hint_label.text = "WASD / flechas para moverte · Acércate al brillo dorado"
	if Input.is_action_just_pressed("interact") and nearest and nearest_distance < 2.3:
		_complete_objective(nearest)

func _complete_objective(node: Node3D) -> void:
	if is_instance_valid(node): node.queue_free()
	completed_in_mission += 1
	var data: Dictionary = mission_data[mission_index]
	progress_label.text = "%s  %d/%d" % [data.hint, completed_in_mission, data.count]
	if completed_in_mission >= int(data.count):
		_activate_mission(mission_index + 1)
