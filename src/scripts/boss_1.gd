extends CharacterBody3D

@export var move_speed = 2;
@export var max_hp = 100;
@export var target: Node3D;

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D

var hp: float;
var gravity = 9.8;

func _ready() -> void:
	hp = max_hp;

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta;
	
	nav_agent.target_position = target.global_position;
	if not nav_agent.is_navigation_finished():
		var next_pos = nav_agent.get_next_path_position()
		var desired_dir = (global_position.direction_to(next_pos))
		desired_dir.y = 0
		desired_dir = desired_dir.normalized()
		velocity.x = desired_dir.x * move_speed
		velocity.z = desired_dir.z * move_speed
	else:
		velocity.x = 0;
		velocity.z = 0;
	move_and_slide()
