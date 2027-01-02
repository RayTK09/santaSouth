extends CharacterBody3D

const WALK_SPEED := 3.0
const RUN_SPEED := 6.0
const RUN_ACCELERATION : int = 10
const CAMERA_DEFAULT_FOV : int = 90
const CAMERA_RUN_FOV : int = 100

@onready var yRotation : Node3D = $Yrotation
@onready var camera : Camera3D = $Yrotation/Camera3D
@onready var light := $SpotLight3D

var currentState := playerStates.PLAY
var isRunning := false
var speed := 0.0
#camera stuff
var rotX : float
var rotY : float
var mouseSens : float = 0.01

enum playerStates {
	PLAY,
	PAUSED
}


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if currentState == playerStates.PLAY:
		if event is InputEventMouseMotion and get_tree().NOTIFICATION_APPLICATION_FOCUS_IN:
			rotX -= event.screen_relative.x * mouseSens
			rotY -= event.screen_relative.y * mouseSens
			camera.transform.basis = Basis()
			yRotation.transform.basis = Basis()
			yRotation.rotate_y(rotX)
			camera.rotate_x(rotY)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause") and currentState == playerStates.PLAY:
		currentState = playerStates.PAUSED
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		Engine.time_scale = 0
	elif Input.is_action_just_pressed("pause") and currentState == playerStates.PAUSED:
		currentState = playerStates.PLAY
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		Engine.time_scale = 1
		
	rotY = clampf(rotY, -PI / 2, PI / 2)
	camera.rotation.x = clampf(camera.rotation.x, -PI / 2, PI / 2)


func _physics_process(delta: float) -> void:
	if currentState == playerStates.PLAY:
		# Add the gravity.
		if not is_on_floor() and motion_mode != MotionMode.MOTION_MODE_FLOATING:
			velocity += get_gravity() * delta
		
		
		if Input.is_action_pressed("run"):
			isRunning = true
		else:
			isRunning = false
		
		var lightRotate := Quaternion(light.transform.basis)
		light.transform.basis = camera.global_transform.basis.slerp(lightRotate, 0.8)
		
		if get_tree().NOTIFICATION_APPLICATION_FOCUS_IN:
			var input_dir := Input.get_vector("left", "right", "forward", "back")
			var direction := (yRotation.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
			if direction:
				if isRunning:
					speed = move_toward(speed, RUN_SPEED, RUN_ACCELERATION * delta)
					camera.fov = lerpf(camera.fov, CAMERA_RUN_FOV, 0.1)
				else:
					speed = move_toward(speed, WALK_SPEED, RUN_ACCELERATION * delta)
					camera.fov = lerpf(camera.fov, CAMERA_DEFAULT_FOV, 0.1)
				
				velocity.x = direction.x * speed
				velocity.z = direction.z * speed
			else:
				speed = 0
				velocity.x = speed
				velocity.z = speed

		move_and_slide()
