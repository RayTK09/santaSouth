extends Node3D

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

@export var cameras : outside
@export var currentLocation := locations.COMPUTER

var playerLookAt : float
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
#camera fov's
var defaultFov : int = 65
var onPcFov : int = 40
var closetFov : int = 90

enum locations {
	COMPUTER,
	DOOR,
	CLOSET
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
	if Input.is_action_just_pressed("lmb"):
		if mouseOnDoor:
			light.hide()
			detectLightDoor.input_ray_pickable = false
			travelPoints[0].active = false
			animationPlayer.play("transition")
			await animationPlayer.animation_finished
			animationPlayer.play_backwards("lookUp")
			await animationPlayer.animation_finished
			camera.position = travelPoints[1].global_position
			camera.rotation = travelPoints[1].rotation
			currentLocation = locations.DOOR
			light.rotation.y = 0
		if mouseOnCloset:
			light.hide()
			detectLightCloset.input_ray_pickable = false
			travelPoints[0].active = false
			animationPlayer.play("transition")
			await animationPlayer.animation_finished
			animationPlayer.play_backwards("lookUp")
			await animationPlayer.animation_finished
			camera.position = travelPoints[2].global_position
			camera.rotation = travelPoints[2].rotation
			currentLocation = locations.CLOSET
			cameraFov = closetFov
			light.rotation.y = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	camera.fov = lerp(camera.fov, cameraFov, 0.05)
	showControls()
	
	#cameras
	if playerLookAt == lookAtPc:
		cameraSystem()
	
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
		camera.rotation.y = lerp(camera.rotation.y, playerLookAt, 0.1)
		light.rotation.y = lerp(light.rotation.y, flashlightLookAt, 0.06)
		
	
	if currentLocation != locations.COMPUTER:
		doors()


func cameraSystem():
	if Input.is_action_just_pressed("camera") and !cameraOn:
		cameraFov = onPcFov
		cameraOn = true
		pcScreen.hide()
		camSideView.show()
	elif Input.is_action_just_pressed("camera") and cameraOn:
		cameraFov = defaultFov
		cameraOn = false
		pcScreen.show()
		camSideView.hide()
	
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
		if Input.is_action_just_pressed("right") and !lookingAtWindow:
			lookingAtWindow = true
			playerLookAt = rightWindow
			flashlightLookAt = -PI / 12
		
		if lookingAtWindow and playerLookAt == leftWindow:
			if Input.is_action_just_pressed("right"):
				camera.global_position.x -= 1
				playerLookAt = lookAtPc
				lookingAtWindow = false
		if lookingAtWindow and playerLookAt == rightWindow:
			if Input.is_action_just_pressed("left"):
				playerLookAt = lookAtPc
				lookingAtWindow = false
		
		if Input.is_action_pressed("rmb") and lookingAtWindow:
			light.show()
		else:
			light.hide()


func lookAtDoors():
	if lookBack and camera.rotation.y != lookBehind:
		playerLookAt = lookBehind
	if !lookBack and camera.rotation.y != lookAtPc:
		playerLookAt = lookAtPc


func doors():
	if !room.doorClosed:
		if Input.is_action_pressed("rmb"):
			light.show()
		else:
			light.hide()
	else:
		light.hide()
	
	match currentLocation:
		locations.DOOR:
			travelPoints[1].active = true
		locations.CLOSET:
			travelPoints[2].active = true
	
	if Input.is_action_just_pressed("back"):
		animationPlayer.play("transition")
		await animationPlayer.animation_finished
		animationPlayer.play("lookUp")
		camera.position = travelPoints[0].position
		camera.rotation.y = lookBehind
		currentLocation = locations.COMPUTER
		cameraFov = defaultFov
		detectLightDoor.input_ray_pickable = true
		detectLightCloset.input_ray_pickable = true
		travelPoints[0].active = true
		travelPoints[1].active = false
		travelPoints[2].active = false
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
	
	if playerLookAt == lookBehind:
		getControls[controls.S].show()
		getControls[controls.A].hide()
		getControls[controls.D].hide()
		getControls[controls.SPACE].hide()
		getControls[controls.LMB].hide()
		getControls[controls.RMB].hide()
	
	if currentLocation != locations.COMPUTER:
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


func _on_door_mouse_entered() -> void:
	flashlightLookAt = deg_to_rad(-15)
	mouseOnDoor = true


func _on_door_mouse_exited() -> void:
	mouseOnDoor = false


func _on_closet_mouse_entered() -> void:
	flashlightLookAt = deg_to_rad(5)
	mouseOnCloset = true


func _on_closet_mouse_exited() -> void:
	mouseOnCloset = false


func _on_flash_button_mouse_entered() -> void:
	pass # Replace with function body.


func _on_flash_button_mouse_exited() -> void:
	pass # Replace with function body.
