extends CharacterBody3D

@export var walk_speed: float = 3.5;
@export var sprint_speed: float = 5;
@export var jump_vel: float = 10;
@export var mouse_sens: float = 0.01;
@export var gravity: float = 9.8;
@export var friction = 10;
@export var air_res = 2;
@onready var camera: Camera3D = $Camera3D;
# Bob variables
const BOB_FREQ = 2.0;
const BOB_AMP = 0.08;
var t_bob = 0.0;

# Fov variables
const BASE_FOV: float = 90.0;
const FOV_CHANGE: float = 1.3;

var speed: float;
var is_sprinting: bool;

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; 

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; 
	
	# Recapture mouse
	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# Camera
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(- event.relative.x * mouse_sens)
		camera.rotate_x(- event.relative.y * mouse_sens)
		camera.rotation.x = clamp(camera.rotation.x,-1.5,1.5)

func _physics_process(delta: float) -> void:
	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta;
	
	# Jumping
	if is_on_floor() and Input.is_action_pressed("Jump"):
		velocity.y = jump_vel;
	
	# Sprinting
	if Input.is_action_pressed("Sprint"):
		speed = sprint_speed;
		is_sprinting = true;
	else:
		speed = walk_speed;
		is_sprinting = false;
	
	# Movement
	var input_dir = Input.get_vector("Left","Right","Forward","Back");
	var direction = (transform.basis * Vector3(input_dir.x,0,input_dir.y)).normalized();
	if is_on_floor():
		if direction:
			velocity.x = direction.x * speed;
			velocity.z = direction.z * speed;
		else:
			# Slow down gradually ground
			velocity.x = lerp(velocity.x, direction.x * speed, delta * friction)
			velocity.z = lerp(velocity.z, direction.z * speed, delta * friction)
	else:
		# Slow down gradually air
		velocity.x = lerp(velocity.x, direction.x * speed, delta * air_res)
		velocity.z = lerp(velocity.z, direction.z * speed, delta * air_res)
	
	# Head bob
	t_bob += delta * velocity.length() * float(is_on_floor())
	camera.transform.origin = _headbob(t_bob)
	
	
	# Fov
	
	var target_fov = BASE_FOV
	if is_sprinting and (abs(velocity.x) > 0.5 or abs(velocity.z) > 0.5):
		target_fov *= FOV_CHANGE

	#var velocity_clamp = clamp(velocity.length(), 0.5, sprint_speed * 2);
	#var target_fov = BASE_FOV + FOV_CHANGE * velocity_clamp;
	camera.fov = lerp(camera.fov, target_fov, delta * 15);
	
	move_and_slide();

func _headbob(time: float) -> Vector3:
	var pos = Vector3.ZERO
	
	pos.y = sin(time * BOB_FREQ) * BOB_AMP
	pos.x = cos(time * BOB_FREQ / 2) * BOB_AMP
	return pos
	
