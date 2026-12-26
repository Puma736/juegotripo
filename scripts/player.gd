extends CharacterBody3D

const MODEL_PATH := "res://assets/characters_ready/nino_3vistas.glb"
const SPEED := 4.3
const GRAVITY := 18.0

var visual: Node3D
var gait := 0.0
var camera: Camera3D

func _ready() -> void:
	_add_input_actions()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.24
	capsule.height = 1.0
	var collider := CollisionShape3D.new()
	collider.shape = capsule
	collider.position.y = 0.5
	add_child(collider)

	visual = Node3D.new()
	visual.name = "NinoVisual"
	add_child(visual)
	var packed := load(MODEL_PATH) as PackedScene
	if packed:
		var model := packed.instantiate() as Node3D
		model.scale = Vector3.ONE
		visual.add_child(model)

	camera = Camera3D.new()
	camera.name = "ThirdPersonCamera"
	camera.position = Vector3(0, 5.0, 8.0)
	camera.fov = 58
	add_child(camera)
	camera.look_at(global_position + Vector3(0, 0.65, 0), Vector3.UP)
	camera.current = true

func _physics_process(delta: float) -> void:
	var input_dir := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var direction := Vector3(input_dir.x, 0, input_dir.y).normalized()
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0
	move_and_slide()

	if direction.length() > 0.05:
		gait += delta * 10.5
		visual.position.y = absf(sin(gait)) * 0.055
		visual.rotation.z = sin(gait) * 0.025
		visual.rotation.y = atan2(-direction.x, -direction.z)
	else:
		visual.position.y = move_toward(visual.position.y, 0.0, delta * 0.25)
		visual.rotation.z = move_toward(visual.rotation.z, 0.0, delta * 0.2)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_tree().quit()

func _add_input_actions() -> void:
	var keys := {
		"move_forward": [KEY_W, KEY_UP],
		"move_back": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"interact": [KEY_E, KEY_SPACE]
	}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for keycode in keys[action]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			if not InputMap.action_has_event(action, event):
				InputMap.action_add_event(action, event)
