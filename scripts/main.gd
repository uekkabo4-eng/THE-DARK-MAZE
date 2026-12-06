extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")

func _ready() -> void:
    _build_environment()
    _build_hospital()
    var player = PLAYER_SCENE.instantiate()
    add_child(player)
    player.global_position = Vector3(0, 1.0, 8)

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.008, 0.012, 0.018)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.22, 0.27, 0.30)
    env.ambient_light_energy = 0.35
    world.environment = env
    add_child(world)

    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-55, -25, 0)
    light.light_energy = 0.18
    light.shadow_enabled = false
    add_child(light)

func _build_hospital() -> void:
    # Main corridor: 4 m wide, 3 m high, 28 m long.
    _box("Floor", Vector3(0, -0.15, -4), Vector3(4, 0.3, 28), Color(0.16, 0.17, 0.17))
    _box("Ceiling", Vector3(0, 3.1, -4), Vector3(4, 0.25, 28), Color(0.12, 0.13, 0.14))
    _box("LeftWall", Vector3(-2.1, 1.5, -4), Vector3(0.2, 3, 28), Color(0.28, 0.29, 0.27))
    _box("RightWall", Vector3(2.1, 1.5, -4), Vector3(0.2, 3, 28), Color(0.25, 0.27, 0.27))

    # Cross corridor and side-room openings are suggested by short wall segments.
    _box("CrossFloor", Vector3(0, -0.16, -14), Vector3(18, 0.3, 3), Color(0.14, 0.15, 0.15))
    _box("CrossBackWall", Vector3(0, 1.5, -15.6), Vector3(18, 3, 0.2), Color(0.24, 0.25, 0.24))
    _box("CrossLeftWall", Vector3(-9, 1.5, -14), Vector3(0.2, 3, 3), Color(0.24, 0.25, 0.24))
    _box("CrossRightWall", Vector3(9, 1.5, -14), Vector3(0.2, 3, 3), Color(0.24, 0.25, 0.24))

    # Room-like alcoves branching from both sides.
    for z in [-2.0, -8.0, -20.0]:
        _box("LeftRoomFloor", Vector3(-4.2, -0.15, z), Vector3(4.0, 0.3, 4.5), Color(0.13, 0.14, 0.14))
        _box("LeftRoomOuter", Vector3(-6.3, 1.5, z), Vector3(0.2, 3, 4.5), Color(0.23, 0.24, 0.23))
        _box("RightRoomFloor", Vector3(4.2, -0.15, z), Vector3(4.0, 0.3, 4.5), Color(0.13, 0.14, 0.14))
        _box("RightRoomOuter", Vector3(6.3, 1.5, z), Vector3(0.2, 3, 4.5), Color(0.23, 0.24, 0.23))

    # A few cold ceiling lights, deliberately without shadows for low-end devices.
    for z in [5, -3, -11, -19]:
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(0, 2.75, z)
        lamp.light_color = Color(0.58, 0.72, 0.78)
        lamp.light_energy = 0.65
        lamp.omni_range = 7.0
        lamp.shadow_enabled = false
        add_child(lamp)

    # Distant red warning light.
    var red := OmniLight3D.new()
    red.position = Vector3(0, 2.1, -13.5)
    red.light_color = Color(0.8, 0.04, 0.025)
    red.light_energy = 0.8
    red.omni_range = 5.5
    red.shadow_enabled = false
    add_child(red)

    _make_exit_door()

func _make_exit_door() -> void:
    var door := StaticBody3D.new()
    door.name = "ExitDoor"
    door.position = Vector3(0, 1.25, -27.5)
    add_child(door)
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(1.8, 2.5, 0.16)
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.16, 0.17)
    mat.metallic = 0.55
    mesh.material_override = mat
    door.add_child(mesh)
    var shape := CollisionShape3D.new()
    var collision := BoxShape3D.new()
    collision.size = box.size
    shape.shape = collision
    door.add_child(shape)

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    add_child(body)

    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.95
    mesh.material_override = mat
    body.add_child(mesh)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
