extends Node3D

@onready var travelPoints := $travelPoints.get_children()
@onready var camera := $Camera3D

@export var currentLocation := locations.COMPUTER

enum locations {
	COMPUTER,
	DOOR,
	CLOSET
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("back"):
		camera.rotate_y(PI)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
