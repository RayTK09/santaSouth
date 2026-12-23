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

enum locations {
	COMPUTER,
	DOOR,
	CLOSET
}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	camera.rotation.y = PI / 2


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("back") and !lookBack:
		lookBack = true
		light.show()
	elif Input.is_action_just_pressed("back") and lookBack:
		lookBack = false
		light.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	lookAtDoors()
	light.rotation.y = lerp(light.rotation.y, flashlightLookAt, 0.1)


func lookAtDoors():
	if lookBack and camera.rotation.y != -PI / 3:
		camera.rotation.y = lerp(camera.rotation.y, -PI / 3, 0.1)
	if !lookBack and camera.rotation.y != PI / 2:
		camera.rotation.y = lerp(camera.rotation.y, PI / 2, 0.1)
		


func _on_door_mouse_entered() -> void:
	flashlightLookAt = deg_to_rad(-23)


func _on_closet_mouse_entered() -> void:
	flashlightLookAt = deg_to_rad(13)
