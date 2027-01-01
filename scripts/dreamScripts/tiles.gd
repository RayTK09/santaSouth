extends Node3D

@onready var getConnectors := $connectors.get_children()
@onready var checkCollisions := $checkCollisions

@export var connectors := {}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in getConnectors.size():
		connectors[i] = false
	
	await get_tree().physics_frame
	if checkCollisions.get_overlapping_bodies().size() > 1:
		queue_free()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
