extends Node3D

@onready var travelPoints := $travelPoints.get_children()
@onready var camera := $Camera3D
@onready var light : SpotLight3D = $Camera3D/SpotLight3D
@onready var animationPlayer : AnimationPlayer = $AnimationPlayer
@onready var detectLightDoor := $door
@onready var detectLightCloset := $closet

@export var currentLocation := locations.COMPUTER

var lookBack := false
var flashlightLookAt : float
var mouseOnDoor := false
var mouseOnCloset := false

enum locations {
	COMPUTER,
	DOOR,
	CLOSET
}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	camera.rotation.y = PI / 2


func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("lmb") and mouseOnDoor:
		light.hide()
		animationPlayer.play("transition")
		await animationPlayer.animation_finished
		animationPlayer.play_backwards("lookUp")
		await animationPlayer.animation_finished
		camera.position = travelPoints[1].global_position
		camera.rotation = travelPoints[1].rotation
		currentLocation = locations.DOOR
		light.rotation.y = 0
	if Input.is_action_just_pressed("lmb") and mouseOnCloset:
		light.hide()
		animationPlayer.play("transition")
		await animationPlayer.animation_finished
		animationPlayer.play_backwards("lookUp")
		await animationPlayer.animation_finished
		camera.position = travelPoints[2].global_position
		camera.rotation = travelPoints[2].rotation
		currentLocation = locations.CLOSET
		camera.fov = 90
		light.rotation.y = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if currentLocation == locations.COMPUTER:
		lookAtDoors()
		light.rotation.y = lerp(light.rotation.y, flashlightLookAt, 0.1)
		
		if Input.is_action_just_pressed("back") and !lookBack:
			lookBack = true
			light.show()
		elif Input.is_action_just_pressed("back") and lookBack:
			lookBack = false
			light.hide()
	
	if currentLocation != locations.COMPUTER:
		doors()


func lookAtDoors():
	if lookBack and camera.rotation.y != -PI / 3:
		camera.rotation.y = lerp(camera.rotation.y, -PI / 3, 0.1)
	if !lookBack and camera.rotation.y != PI / 2:
		camera.rotation.y = lerp(camera.rotation.y, PI / 2, 0.1)


func doors():
	if Input.is_action_pressed("rmb"):
		light.show()
	else:
		light.hide()
	
	if Input.is_action_just_pressed("back"):
		camera.position = travelPoints[0].position
		camera.rotation.y = -PI / 3
		currentLocation = locations.COMPUTER
		camera.fov = 65
		light.show()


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
