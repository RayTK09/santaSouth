extends Node3D

@onready var agressionTimer := $aggroTimer
@onready var aggroDecrease := $aggroDecreaseTimer
@onready var mesh := $meshControl
@onready var getGlobals : globals = get_node("/root/Global")

@export var getRoot : playerRoom

var aggression : int = 1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if getRoot.room.doorClosed and getRoot.currentLocation == getRoot.locations.CLOSET:
		if aggroDecrease.is_stopped():
			aggroDecrease.start()
		agressionTimer.paused = true
	else:
		aggroDecrease.stop()
		agressionTimer.paused = false
	
	if aggression < 1: aggression = 1
	
	mesh.scale.y = float(aggression) / 100
	
	if aggression >= 100:
		getRoot.dead = true


func _on_aggro_timer_timeout() -> void:
	aggression += getGlobals.night


func _on_aggro_decrease_timer_timeout() -> void:
	aggression -= 3
