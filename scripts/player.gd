
extends CharacterBody3D

@export var walk_speed: float = 3.0
@export var run_speed: float = 4.4
@export var mouse_sensitivity: float = 0.002
@export var touch_sensitivity: float = 0.004
@export var gravity: float = 9.8

@onready var head: Node3D = $Head
@onready var flashlight: SpotLight3D = $Head/Flashlight

var move_input := Vector2.ZERO
var joystick_touch := -1
var look_touch := -1
var joystick_origin := Vector2.ZERO
var running := false

func _ready() -> void:
    _create_mobile_hud()

    if not DisplayServer.is_touchscreen_available():
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion:
        if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
            _look(event.relative * mouse_sensitivity)

    elif event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

    elif event.is_action_pressed("flashlight"):
        _toggle_flashlight()

    elif event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < get_viewport().get_visible_rect().size.x * 0.48 and joystick_touch == -1:
                joystick_touch = event.index
                joystick_origin = event.position
                move_input = Vector2.ZERO
            elif look_touch == -1:
                look_touch = event.index

        else:
            if event.index == joystick_touch:
                joystick_touch = -1
                move_input = Vector2.ZERO

            if event.index == look_touch:
                look_touch = -1

    elif event is InputEventScreenDrag:
        if event.index == joystick_touch:
            var drag_delta: Vector2 = event.position - joystick_origin
            move_input = (drag_delta / 75.0).limit_length(1.0)

        elif event.index == look_touch:
            _look(event.relative * touch_sensitivity)

func _look(amount: Vector2) -> void:
    rotate_y(-amount.x)
    head.rotate_x(-amount.y)

    head.rotation.x = clamp(
        head.rotation.x,
        deg_to_rad(-78),
        deg_to_rad(78)
    )

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    var keyboard := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )

    var input_dir := move_input if move_input.length() > 0.05 else keyboard.normalized()

    var direction := (
        transform.basis * Vector3(input_dir.x, 0, input_dir.y)
    ).normalized()

    var speed := run_speed if running or Input.is_key_pressed(KEY_SHIFT) else walk_speed

    velocity.x = direction.x * speed
    velocity.z = direction.z * speed

    move_and_slide()

func _toggle_flashlight() -> void:
    flashlight.visible = not flashlight.visible

func _create_mobile_hud() -> void:
    var layer := CanvasLayer.new()
    layer.name = "MobileHUD"
    add_child(layer)

    var hint := Label.new()
    hint.text = "اسحب يسار الشاشة للحركة | اسحب يمين الشاشة للنظر"
    hint.add_theme_font_size_override("font_size", 16)
    hint.position = Vector2(15, 15)
    hint.size = Vector2(450, 35)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layer.add_child(hint)

    var flashlight_button := Button.new()
    flashlight_button.text = "الكشاف"
    flashlight_button.anchor_left = 1.0
    flashlight_button.anchor_right = 1.0
    flashlight_button.anchor_top = 1.0
    flashlight_button.anchor_bottom = 1.0
    flashlight_button.offset_left = -125
    flashlight_button.offset_right = -15
    flashlight_button.offset_top = -150
    flashlight_button.offset_bottom = -95
    flashlight_button.pressed.connect(_toggle_flashlight)
    layer.add_child(flashlight_button)

    var run_button := Button.new()
    run_button.text = "جري"
    run_button.anchor_left = 1.0
    run_button.anchor_right = 1.0
    run_button.anchor_top = 1.0
    run_button.anchor_bottom = 1.0
    run_button.offset_left = -125
    run_button.offset_right = -15
    run_button.offset_top = -85
    run_button.offset_bottom = -25

    run_button.button_down.connect(func():
        running = true
    )

    run_button.button_up.connect(func():
        running = false
    )

    layer.add_child(run_button)
