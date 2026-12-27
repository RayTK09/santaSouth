extends Node3D

@onready var getPositions := $positions.get_children()
@onready var moveTimer := $moveTimer
@onready var deathTimer := $deathTimer
@onready var flashTimer := $flashTimer
@onready var doorTimer := $doorTimer
@onready var hideTimer := $hideTimer
@onready var lightIndicator := $MeshInstance3D/state
@onready var mesh := $MeshInstance3D
#sounds
@onready var audioPlayer := $MeshInstance3D/AudioStreamPlayer3D
@onready var atDoorSFX := load("res://assets/sounds/doorKnock.mp3")
@onready var openDoorSFX := load("res://assets/sounds/doorOpen.mp3")
@onready var closeDoorSFX := load("res://assets/sounds/doorClose.mp3")
@onready var walkSFX := load("res://assets/sounds/walk.wav")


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
	if aiLevel == 1:
		moveTimer.wait_time = 10.0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if getRoot.flashlightOn and currentState == states.FLASH:
		if flashTimer.is_stopped():
			flashTimer.start()
		else:
			flashTimer.paused = false
	else:
		flashTimer.paused = true
	
	if currentState == states.DOOR:
		if getRoot.currentLocation == getRoot.locations.DOOR and getRoot.room.doorClosed:
			if doorTimer.is_stopped():
				doorTimer.start()
	
	if getRoot.hiding and currentState == states.HIDE:
		deathTimer.stop()
		if hideTimer.is_stopped():
			hideTimer.start()
			audioPlayer.stream = openDoorSFX
			audioPlayer.play()
	
	if !hideTimer.is_stopped() and !getRoot.hiding:
		pass
	


func _on_move_timer_timeout() -> void:
	var randomNum := randi_range(1, 10)
	if randomNum <= aiLevel:
		mesh.show()
		currentState = randi_range(states.HIDE, states.DOOR)
		deathTimer.start()
		audioPlayer.stream = walkSFX
		audioPlayer.play()
		match currentState:
			states.HIDE:
				mesh.position = getPositions[states.HIDE].position
				lightIndicator.mesh.material.emission = Color(1.0, 0.235, 0.0, 1.0)
			states.FLASH:
				mesh.position = getPositions[states.FLASH].position
				lightIndicator.mesh.material.emission = Color(1.0, 1.0, 1.0, 1.0)
			states.DOOR:
				mesh.position = getPositions[states.DOOR].position
				lightIndicator.mesh.material.emission = Color(1.0, 0.0, 0.0, 1.0)


func _on_death_timer_timeout() -> void:
	getRoot.dead = true


func _on_door_timer_timeout() -> void:
	deathTimer.stop()
	mesh.hide()
	currentState = states.IDLE
	moveTimer.start()
	audioPlayer.stream = atDoorSFX
	audioPlayer.play()


func _on_flash_timer_timeout() -> void:
	deathTimer.stop()
	mesh.hide()
	currentState = states.IDLE
	moveTimer.start()


func _on_hide_timer_timeout() -> void:
	deathTimer.stop()
	mesh.hide()
	currentState = states.IDLE
	moveTimer.start()
	audioPlayer.stream = closeDoorSFX
	audioPlayer.play()
