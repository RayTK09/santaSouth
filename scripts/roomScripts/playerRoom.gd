extends Node3D
class_name playerRoom

@onready var travelPoints := $travelPoints.get_children()
@onready var camera := $Camera3D
@onready var light : SpotLight3D = $Camera3D/SpotLight3D
@onready var animationPlayer : AnimationPlayer = $AnimationPlayer
@onready var detectLightDoor := $door
@onready var detectLightCloset := $closet
@onready var room := $mainRoom
@onready var pcScreen := $pcScreen
@onready var camSideView := $pcScreenCamSide
@onready var camFrontView := $pcScreenCamFront
@onready var getControls := $Camera3D/Control.get_children()
@onready var getRotateXTimer := $Camera3D/Timer
@onready var endScreen := $Camera3D/Control/nightFinished
@onready var deathScreen := $Camera3D/Control/death
@onready var toMenuTimer := $Camera3D/Control/toMenuTimer

@export var cameras : outside
@export var currentLocation := locations.COMPUTER
@export var flashlightOn := false
@export var hiding := false
@export var gameEnd := false
@export var dead := false

var playerLookAt : float
var playerLookX : float
var cameraFov : float
var flashlightLookAt : float
var lookBack := false
var lookingAtWindow := false
var mouseOnDoor := false
var mouseOnCloset := false
var cameraOn := false
#lookPositions
var lookAtPc := PI / 2
var lookBehind := -PI / 3
var leftWindow := PI
var rightWindow := PI / 3
var lookAtDoor := -PI / 2
#camera fov's
var defaultFov : int = 65
var onPcFov : int = 40
var closetFov : int = 90

enum locations {
	COMPUTER,
	DOOR,
	CLOSET,
	TABLE
}

enum controls {
	S,
	A,
	D,
	SPACE,
	LMB,
	RMB
}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	camera.rotation.y = lookAtPc
	cameraFov = defaultFov


func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("lmb") and !hiding:
		if mouseOnDoor:
			light.hide()
			detectLightDoor.input_ray_pickable = false
			travelPoints[0].active = false
			
			animationPlayer.play("transition")
			await animationPlayer.animation_finished
			rotateCameraX(true)
			camera.position = travelPoints[locations.DOOR].global_position
			playerLookAt = travelPoints[locations.DOOR].global_rotation.y
			currentLocation = locations.DOOR
			light.rotation.y = 0
		if mouseOnCloset:
			light.hide()
			detectLightCloset.input_ray_pickable = false
			travelPoints[0].active = false
			
			animationPlayer.play("transition")
			await animationPlayer.animation_finished
			rotateCameraX(true)
			camera.position = travelPoints[locations.CLOSET].global_position
			playerLookAt = lookAtDoor
			currentLocation = locations.CLOSET
			cameraFov = closetFov
			light.rotation.y = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	camera.rotation.x = lerp(camera.rotation.x, playerLookX, 0.05)
	camera.rotation.y = lerp(camera.rotation.y, playerLookAt, 0.1)
	camera.fov = lerp(camera.fov, cameraFov, 0.05)
	showControls()
	
	
	#cameras
	if playerLookAt == lookAtPc or hiding:
		cameraSystem()
		if Input.is_action_just_pressed("hide"):
			if !hiding and !cameraOn:
				rotateCameraX(false)
				await getRotateXTimer.timeout
				camera.position = travelPoints[locations.TABLE].position
				currentLocation = locations.TABLE
				playerLookAt = lookAtDoor
				hiding = true
				rotateCameraX(true)
			elif hiding:
				rotateCameraX(false)
				await getRotateXTimer.timeout
				currentLocation = locations.COMPUTER
				camera.position = travelPoints[locations.COMPUTER].position
				playerLookAt = lookAtPc
				hiding = false
				rotateCameraX(true)
			
	
	if currentLocation == locations.COMPUTER and !cameraOn:
		if !lookingAtWindow:
			lookAtDoors()
			
			if Input.is_action_just_pressed("back") and !lookBack:
				lookBack = true
				light.show()
			elif Input.is_action_just_pressed("back") and lookBack:
				lookBack = false
				light.hide()
			
		lookAtWindows()
		light.rotation.y = lerp(light.rotation.y, flashlightLookAt, 0.06)
		
	
	if currentLocation == locations.DOOR or currentLocation == locations.CLOSET:
		doors()
	
	if room.hours == 6:
		gameEnd = true
		if toMenuTimer.is_stopped():
			toMenuTimer.start()
		endScreen.show()
	
	if dead:
		toMenuTimer.wait_time = 2
		if toMenuTimer.is_stopped():
			toMenuTimer.start()
		deathScreen.show()
	
	if gameEnd or dead:
		Engine.time_scale = 0
	
	
	


func rotateCameraX(lookingUp : bool):
	if lookingUp:
		camera.rotation.x = -PI / 2
		playerLookX = 0
		getRotateXTimer.start()
		
	else:
		camera.rotation.x = 0
		playerLookX = -PI / 2
		await get_tree().physics_frame
		getRotateXTimer.start()


func cameraSystem():
	if !hiding:
		if Input.is_action_just_pressed("camera") and !cameraOn:
			cameraFov = onPcFov
			cameraOn = true
			pcScreen.hide()
			camSideView.show()
			camFrontView.hide()
		elif Input.is_action_just_pressed("camera") and cameraOn:
			cameraFov = defaultFov
			cameraOn = false
			pcScreen.show()
			camSideView.hide()
			camFrontView.hide()
	
	if cameraOn:
		if Input.is_action_just_pressed("left") and !camSideView.visible:
			camSideView.show()
			camFrontView.hide()
		if Input.is_action_just_pressed("right") and !camFrontView.visible:
			camSideView.hide()
			camFrontView.show()


func lookAtWindows():
	if !lookBack:
		if Input.is_action_just_pressed("left") and !lookingAtWindow:
			lookingAtWindow = true
			playerLookAt = leftWindow
			camera.global_position.x += 1
			flashlightLookAt = 0
			light.position.z = 2
		if Input.is_action_just_pressed("right") and !lookingAtWindow:
			lookingAtWindow = true
			playerLookAt = rightWindow
			flashlightLookAt = -PI / 12
			light.position.z = 1
		
		if lookingAtWindow and playerLookAt == leftWindow:
			if Input.is_action_just_pressed("right"):
				camera.global_position.x -= 1
				playerLookAt = lookAtPc
				lookingAtWindow = false
				light.position.z = 0
		if lookingAtWindow and playerLookAt == rightWindow:
			if Input.is_action_just_pressed("left"):
				playerLookAt = lookAtPc
				lookingAtWindow = false
		
		if Input.is_action_pressed("rmb") and lookingAtWindow:
			light.show()
			flashlightOn = true
		else:
			light.hide()
			flashlightOn = false


func lookAtDoors():
	if lookBack and camera.rotation.y != lookBehind:
		playerLookAt = lookBehind
	if !lookBack and camera.rotation.y != lookAtPc:
		playerLookAt = lookAtPc


func doors():
	if !room.doorClosed:
		if Input.is_action_pressed("rmb"):
			light.show()
			flashlightOn = true
		else:
			light.hide()
			flashlightOn = false
	else:
		light.hide()
	
	match currentLocation:
		locations.DOOR:
			travelPoints[locations.DOOR].active = true
		locations.CLOSET:
			travelPoints[locations.CLOSET].active = true
			light.position.z = 2
	
	if Input.is_action_just_pressed("back"):
		animationPlayer.play("transition")
		await animationPlayer.animation_finished
		rotateCameraX(true)
		camera.position = travelPoints[0].position
		camera.rotation.y = lookBehind
		currentLocation = locations.COMPUTER
		cameraFov = defaultFov
		detectLightDoor.input_ray_pickable = true
		detectLightCloset.input_ray_pickable = true
		travelPoints[locations.COMPUTER].active = true
		travelPoints[locations.DOOR].active = false
		travelPoints[locations.CLOSET].active = false
		light.position.z = 0
		light.show()


func showControls():
	if playerLookAt == lookAtPc:
		getControls[controls.LMB].hide()
		getControls[controls.RMB].hide()
		getControls[controls.D].show()
		getControls[controls.A].show()
		getControls[controls.S].show()
		getControls[controls.SPACE].show()
	
	if cameraOn:
		getControls[controls.D].hide()
		getControls[controls.A].hide()
		getControls[controls.S].hide()
		getControls[controls.SPACE].hide()
	
	if lookingAtWindow:
		if playerLookAt == leftWindow:
			getControls[controls.A].hide()
			getControls[controls.S].hide()
			getControls[controls.SPACE].hide()
			getControls[controls.RMB].show()
		elif playerLookAt == rightWindow:
			getControls[controls.D].hide()
			getControls[controls.S].hide()
			getControls[controls.SPACE].hide()
			getControls[controls.RMB].show()
	
	if playerLookAt == lookBehind and !hiding:
		getControls[controls.S].show()
		getControls[controls.A].hide()
		getControls[controls.D].hide()
		getControls[controls.SPACE].hide()
		getControls[controls.LMB].hide()
		getControls[controls.RMB].hide()
	
	if currentLocation != locations.COMPUTER and !hiding:
		getControls[controls.LMB].show()
		getControls[controls.RMB].show()
		getControls[controls.S].show()
	
	if animationPlayer.is_playing():
		getControls[controls.LMB].hide()
		getControls[controls.RMB].hide()
		getControls[controls.D].hide()
		getControls[controls.A].hide()
		getControls[controls.S].hide()
		getControls[controls.SPACE].hide()
	
	if hiding:
		getControls[controls.D].hide()
		getControls[controls.A].hide()
		getControls[controls.S].hide()
		getControls[controls.SPACE].hide()


func _on_door_mouse_entered() -> void:
	flashlightLookAt = deg_to_rad(-25)
	mouseOnDoor = true


func _on_door_mouse_exited() -> void:
	mouseOnDoor = false


func _on_closet_mouse_entered() -> void:
	flashlightLookAt = deg_to_rad(10)
	mouseOnCloset = true


func _on_closet_mouse_exited() -> void:
	mouseOnCloset = false


func _on_look_x_finished() -> void:
	print("emitted")


func _on_to_menu_timer_timeout() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
