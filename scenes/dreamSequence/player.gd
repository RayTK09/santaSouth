extends CharacterBody3D

const WALK_SPEED := 3.0
const RUN_SPEED := 6.0
const RUN_ACCELERATION : int = 10

@onready var yRotation : Node3D = $Yrotation
@onready var camera : Camera3D = $Yrotation/Camera3D
@onready var light := $SpotLight3D

var isRunning := false
var speed := 0.0
#camera stuff
var rotX : float
var rotY : float
var mouseSens : float = 0.01


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and get_tree().NOTIFICATION_APPLICATION_FOCUS_IN:
		rotX -= event.screen_relative.x * mouseSens
		rotY -= event.screen_relative.y * mouseSens
		camera.transform.basis = Basis()
		yRotation.transform.basis = Basis()
		yRotation.rotate_y(rotX)
		camera.rotate_x(rotY)


func _process(_delta: float) -> void:
	rotY = clampf(rotY, -PI / 2, PI / 2)
	camera.rotation.x = clampf(camera.rotation.x, -PI / 2, PI / 2)


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	
	if Input.is_action_pressed("run"):
		isRunning = true
	else:
		isRunning = false
	
	light.rotation.y = lerpf(light.rotation.y, yRotation.rotation.y, 0.1)
	light.rotation.x = lerpf(light.rotation.x, camera.rotation.x, 0.1)
	
	if get_tree().NOTIFICATION_APPLICATION_FOCUS_IN:
		var input_dir := Input.get_vector("left", "right", "forward", "back")
		var direction := (yRotation.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			if isRunning:
				speed = move_toward(WALK_SPEED, RUN_SPEED, RUN_ACCELERATION * delta)
			else:
				speed = WALK_SPEED
			
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
		else:
			speed = 0
			velocity.x = speed
			velocity.z = speed

	move_and_slide()
