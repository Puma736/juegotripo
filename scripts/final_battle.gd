extends Node3D

signal player_hit
signal rescue_completed

const PROJECTILE_SPEED := 6.0
const PROJECTILE_INTERVAL := 1.45
const PROJECTILE_LIFETIME := 5.0
const HIT_COOLDOWN := 0.9
const RESCUE_DISTANCE := 1.8

var _player: CharacterBody3D
var _krampus_position := Vector3.ZERO
var _santa_position := Vector3.ZERO
var _rescue_marker: Node3D
var _projectiles: Array[Dictionary] = []
var _active := false
var _spawn_timer := 0.0
var _hit_cooldown := 0.0


func start_battle(player: CharacterBody3D, krampus_position: Vector3, santa_position: Vector3) -> void:
	_clear_projectiles()
	if is_instance_valid(_rescue_marker):
		_rescue_marker.queue_free()

	_player = player
	_krampus_position = krampus_position
	_santa_position = santa_position
	_active = is_instance_valid(_player)
	_spawn_timer = 0.8
	_hit_cooldown = 0.0
	_make_rescue_marker()


func stop_battle() -> void:
	_active = false
	_clear_projectiles()


func _physics_process(delta: float) -> void:
	if not _active or not is_instance_valid(_player):
		return

	_hit_cooldown = maxf(0.0, _hit_cooldown - delta)
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_ice_projectile()
		_spawn_timer = PROJECTILE_INTERVAL

	_update_projectiles(delta)
	if _player.global_position.distance_to(_santa_position) <= RESCUE_DISTANCE and Input.is_action_just_pressed("interact"):
		_active = false
		_clear_projectiles()
		rescue_completed.emit()


func _spawn_ice_projectile() -> void:
	var origin := _krampus_position + Vector3.UP * 1.1
	var target := _player.global_position + Vector3.UP * 0.5
	var direction := (target - origin).normalized()
	if direction.length_squared() < 0.001:
		direction = Vector3.FORWARD

	var projectile := _make_ice_projectile()
	add_child(projectile)
	projectile.global_position = origin
	_projectiles.append({
		"node": projectile,
		"velocity": direction * PROJECTILE_SPEED,
		"age": 0.0
	})


func _update_projectiles(delta: float) -> void:
	for i in range(_projectiles.size() - 1, -1, -1):
		var shot: Dictionary = _projectiles[i]
		var projectile := shot.get("node") as Node3D
		if not is_instance_valid(projectile):
			_projectiles.remove_at(i)
			continue

		projectile.global_position += shot["velocity"] * delta
		shot["age"] = float(shot["age"]) + delta
		_projectiles[i] = shot

		var player_center := _player.global_position + Vector3.UP * 0.5
		if projectile.global_position.distance_to(player_center) <= 0.48:
			if _hit_cooldown <= 0.0:
				player_hit.emit()
				_hit_cooldown = HIT_COOLDOWN
			_remove_projectile(i)
		elif float(shot["age"]) >= PROJECTILE_LIFETIME:
			_remove_projectile(i)


func _remove_projectile(index: int) -> void:
	var projectile := _projectiles[index].get("node") as Node3D
	if is_instance_valid(projectile):
		projectile.queue_free()
	_projectiles.remove_at(index)


func _clear_projectiles() -> void:
	for shot in _projectiles:
		var projectile := shot.get("node") as Node3D
		if is_instance_valid(projectile):
			projectile.queue_free()
	_projectiles.clear()


func _make_ice_projectile() -> Node3D:
	var projectile := Node3D.new()
	projectile.name = "ProyectilDeHielo"
	var mesh_instance := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.18
	sphere.height = 0.36
	mesh_instance.mesh = sphere
	mesh_instance.scale = Vector3(0.78, 1.35, 0.78)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("a9efff")
	material.emission_enabled = true
	material.emission = Color("64dfff")
	material.emission_energy_multiplier = 2.2
	material.roughness = 0.24
	mesh_instance.material_override = material
	projectile.add_child(mesh_instance)

	var light := OmniLight3D.new()
	light.light_color = Color("74ddff")
	light.light_energy = 0.75
	light.omni_range = 1.8
	projectile.add_child(light)
	return projectile


func _make_rescue_marker() -> void:
	_rescue_marker = Node3D.new()
	_rescue_marker.name = "ZonaDeRescate"
	add_child(_rescue_marker)
	_rescue_marker.global_position = _santa_position + Vector3.UP * 0.06

	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.56
	torus.outer_radius = 0.66
	ring.mesh = torus
	ring.rotation.x = PI / 2.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("9ef4ff")
	material.emission_enabled = true
	material.emission = Color("63dfff")
	material.emission_energy_multiplier = 1.3
	ring.material_override = material
	_rescue_marker.add_child(ring)
