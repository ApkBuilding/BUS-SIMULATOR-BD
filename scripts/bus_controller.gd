extends CharacterBody3D
class_name BusController

@export var acceleration := 12.0
@export var braking := 22.0
@export var max_speed := 32.0
@export var steering_rate := 1.8
@export var drag := 4.0

var throttle := 0.0
var brake_input := 0.0
var steering := 0.0
var speed := 0.0

func set_controls(throttle_value: float, brake_value: float, steering_value: float) -> void:
    throttle = clampf(throttle_value, 0.0, 1.0)
    brake_input = clampf(brake_value, 0.0, 1.0)
    steering = clampf(steering_value, -1.0, 1.0)

func _physics_process(delta: float) -> void:
    if not Input.is_key_pressed(KEY_W) and not Input.is_key_pressed(KEY_UP):
        if not Input.is_key_pressed(KEY_S) and not Input.is_key_pressed(KEY_DOWN):
            if not Input.is_key_pressed(KEY_A) and not Input.is_key_pressed(KEY_LEFT) and not Input.is_key_pressed(KEY_D) and not Input.is_key_pressed(KEY_RIGHT):
                pass
    var keyboard_throttle := float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
    var keyboard_brake := float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
    var keyboard_steer := float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
    if keyboard_throttle > 0.0 or keyboard_brake > 0.0 or keyboard_steer != 0.0:
        set_controls(keyboard_throttle, keyboard_brake, keyboard_steer)

    if throttle > 0.0:
        speed = move_toward(speed, max_speed * throttle, acceleration * delta)
    elif brake_input > 0.0:
        speed = move_toward(speed, 0.0, braking * brake_input * delta)
    else:
        speed = move_toward(speed, 0.0, drag * delta)

    rotate_y(-steering * steering_rate * delta * clampf(absf(speed) / max_speed, 0.15, 1.0))
    var forward := -global_transform.basis.z
    velocity.x = forward.x * speed
    velocity.z = forward.z * speed
    velocity.y -= 24.0 * delta
    move_and_slide()
