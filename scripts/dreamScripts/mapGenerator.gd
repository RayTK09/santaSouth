extends Node3D

@onready var getTiles := $tiles
@onready var hallwayTile := preload("res://scenes/dreamSequence/tiles/hallway.tscn")
@onready var cornerLeftTile := preload("res://scenes/dreamSequence/corner_left.tscn")
@onready var cornerRightTile := preload("res://scenes/dreamSequence/corner_right.tscn")

@export var mapSize : int = 10

var spawnedTiles : int = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if spawnedTiles < mapSize:
		generateMap()


func generateMap():
	var validTiles := []
	for y in getTiles.get_children().size():
		var checkTile : tile = getTiles.get_children()[y]
		for x in checkTile.connectors.size():
			if checkTile.connectors.get(x) == false:
				validTiles.append(checkTile)
				print("found empty!")
	
	var chooseRandom := randi_range(0, validTiles.size())
	var chooseConnector := randi_range(0, validTiles[chooseRandom - 1].getConnectors.size())
	var createTile := hallwayTile.instantiate()
	
	validTiles[chooseRandom - 1].connectors.set(chooseConnector - 1, true)
	getTiles.add_child(createTile)
	createTile.position = validTiles[chooseRandom - 1].getConnectors[chooseConnector - 1].global_position
	spawnedTiles += 1
