extends Node3D

@onready var getPositions := $positions.get_children()
@onready var moveTimer := $moveTimer
@onready var deathTimer := $deathTimer
@onready var flashTimer := $flashTimer
@onready var doorTimer := $doorTimer
@onready var hideTimer := $hideTimer

@export var getRoot : playerRoom
@export var aiLevel : int = 1

var currentState := states.IDLE

enum states {
	IDLE,
	HIDE,
	FLASH,
	DOOR
}


func _ready() -> void:
	moveTimer.wait_time = moveTimer.wait_time / aiLevel


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if getRoot.flashlightOn and currentState == states.FLASH:
		if flashTimer.is_stopped():
			flashTimer.start()
		else:
			flashTimer.paused = false
	
	if getRoot.currentLocation == getRoot.locations.DOOR and getRoot.room.doorClosed:
		deathTimer.stop()
		if doorTimer.is_stopped():
			doorTimer.start()
	
	if getRoot.hiding:
		if hideTimer.is_stopped():
			hideTimer.start()


func _on_move_timer_timeout() -> void:
	var randomNum := randi_range(1, 10)
	if randomNum <= aiLevel:
		currentState = randi_range(states.HIDE, states.DOOR)
		moveTimer.stop()
		deathTimer.start()
		match currentState:
			states.HIDE:
				getPositions[currentState].show()
			states.FLASH:
				getPositions[currentState].show()
			states.DOOR:
				getPositions[currentState].show()


func _on_death_timer_timeout() -> void:
	print("ded")


func _on_door_timer_timeout() -> void:
	getPositions[currentState].hide()
	currentState = states.IDLE


func _on_flash_timer_timeout() -> void:
	getPositions[currentState].hide()
	currentState = states.IDLE


func _on_hide_timer_timeout() -> void:
	getPositions[currentState].hide()
	currentState = states.IDLE
