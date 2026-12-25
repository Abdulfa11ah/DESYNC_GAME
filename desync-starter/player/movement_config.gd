class_name MovementConfig
extends Resource

@export_group("Run")
@export var speed := 145.0
@export var acceleration := 1500.0
@export var brake := 2000.0
@export var reverse := 2400.0
@export var air_acceleration := 1100.0
@export var air_brake := 900.0
@export_group("Jump")
@export var gravity := 1000.0
@export var terminal_speed := 480.0
@export var jump_speed := 310.0
@export var air_jump_speed := 310.0
@export_range(0, 1) var jump_cut := 0.45
@export var coyote_seconds := 0.1
@export var buffer_seconds := 0.12
@export var enable_air_jump := true
@export_group("Wall")
@export var enable_wall := true
@export var slide_speed := 70.0
@export var wall_push := 175.0
@export var wall_lift := 290.0
@export var steer_lock := 0.1
@export_group("Dash")
@export var enable_dash := true
@export var dash_speed := 300.0
@export var dash_seconds := 0.11
