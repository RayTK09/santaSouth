extends Node3D

@onready var getTiles := $tiles
@onready var hallwayTile := preload("res://scenes/dreamSequence/tiles/hallway.tscn")
@onready var cornerLeftTile := preload("res://scenes/dreamSequence/tiles/corner_left.tscn")
@onready var cornerRightTile := preload("res://scenes/dreamSequence/tiles/corner_right.tscn")
@onready var tTile := preload("res://scenes/dreamSequence/tiles/t_intersect.tscn")

@export var mapSize : int = 10

var spawnedTiles : int = 0

var tileTypes := {
	"hallway" : 0.4,
	"cornerLeft" : 0.5,
	"cornerRight" : 0.6,
	"T Intersection" : 0.9,
}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	#if spawnedTiles < mapSize:
	pass


func generateMap():
	var validTiles := []
	for y in getTiles.get_children().size():
		var checkTile : tile = getTiles.get_children()[y]
		for x in checkTile.connectors.size():
			if checkTile.connectors.get(x) == false:
				validTiles.append(checkTile)
	
	if validTiles == []:
		return
	
	var chooseRandom := randi_range(0, validTiles.size() - 1)
	var chooseConnector := randi_range(0, validTiles[chooseRandom].getConnectors.size() - 1)
	var createTile = chooseTile(randf())
	
	validTiles[chooseRandom].connectors.set(chooseConnector, true)
	getTiles.add_child(createTile)
	createTile.position = validTiles[chooseRandom].getConnectors[chooseConnector].global_position
	createTile.transform.basis = validTiles[chooseRandom].getConnectors[chooseConnector].global_transform.basis
	spawnedTiles += 1


func chooseTile(random) -> Node:
	if random <= tileTypes.get("hallway"):
		return hallwayTile.instantiate()
	elif random >= tileTypes.get("hallway") and random <= tileTypes.get("cornerLeft"):
		return cornerLeftTile.instantiate()
	elif random >= tileTypes.get("cornerLeft") and random <= tileTypes.get("cornerRight"):
		return cornerLeftTile.instantiate()
	elif random >= tileTypes.get("cornerRight") and random <= tileTypes.get("T Intersection"):
		return tTile.instantiate()
	else:
		return hallwayTile.instantiate()


func hallwayEnds():
	var validTiles := []
	for y in getTiles.get_children().size():
		var checkTile : tile = getTiles.get_children()[y]
		for x in checkTile.connectors.size():
			if checkTile.connectors.get(x) == false:
				validTiles.append(checkTile)


func _on_timer_timeout() -> void:
	generateMap()
