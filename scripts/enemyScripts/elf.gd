extends Node3D

@onready var agressionTimer := $aggroTimer
@onready var aggroDecrease := $aggroDecreaseTimer
@onready var mesh := $meshControl
@onready var getGlobals : globals = get_node("/root/Global")

@export var getRoot : playerRoom

var aggression : int = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if getRoot.room.doorClosed and getRoot.currentLocation == getRoot.locations.CLOSET:
		if aggroDecrease.is_stopped():
			aggroDecrease.start()
		agressionTimer.paused = true
	else:
		aggroDecrease.stop()
		agressionTimer.paused = false
	
	if aggression < 0: aggression = 0
	
	mesh.scale.y = aggression / 100


func _on_aggro_timer_timeout() -> void:
	aggression += getGlobals.night


func _on_aggro_decrease_timer_timeout() -> void:
	aggression -= 3
