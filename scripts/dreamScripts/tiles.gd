extends Node3D
class_name tile

@onready var getConnectors := $connectors.get_children()
@onready var checkCollisions := $checkCollisions

@export var connectors := {}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in getConnectors.size():
		connectors[i] = false
	
	await get_tree().physics_frame
	await get_tree().physics_frame
	if checkCollisions.get_overlapping_areas().size() > 0:
		queue_free()
		print("deleted")
	print(connectors.size())


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
