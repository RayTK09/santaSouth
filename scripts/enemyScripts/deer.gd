extends Node3D

@onready var getWallPositions := $walls.get_children()
@onready var getWindowPositions := $windows.get_children()
@onready var moveTimer := $Timer
@onready var cooldownTimer := $cooldown
@onready var deathTimer := $deathTimer
@onready var windowTimer := $windowTimer
@onready var audioPlayers := $audioPlayers.get_children()

@export var aiLevel : int = 1
@export var flashed := false
@export var getRoot : playerRoom

var chooseSide : int
var currentPosition : int = 0


func _ready() -> void:
	moveTimer.wait_time = moveTimer.wait_time / aiLevel

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if chooseSide == 0 and getRoot.cameras.flash1On:
		camFlash()
	if chooseSide == 1 and getRoot.cameras.flash2On:
		camFlash()
	
	flashlightScareAway()


func camFlash():
	if cooldownTimer.is_stopped() and currentPosition != 2:
		cooldownTimer.start()
		moveTimer.stop()
		currentPosition = 0
		for i in getWallPositions.size():
			getWallPositions[chooseSide].hide()


func flashlightScareAway():
	if getRoot.flashlightOn and getRoot.playerLookAt == getRoot.leftWindow:
		if currentPosition == 2:
			deathTimer.paused = true
			if !windowTimer.is_stopped():
				windowTimer.paused = false
			else:
				windowTimer.start()
		else:
			windowTimer.paused = true
			deathTimer.paused = false
	
	if getRoot.flashlightOn and getRoot.playerLookAt == getRoot.rightWindow:
		if currentPosition == 2:
			deathTimer.paused = true
			if !windowTimer.is_stopped():
				windowTimer.paused = false
			else:
				windowTimer.start()
		else:
			windowTimer.paused = true
			deathTimer.paused = false


func _on_timer_timeout() -> void:
	var randomNum := randi_range(1, 10)
	if randomNum <= aiLevel and currentPosition == 0:
		chooseSide = randi_range(0, 1)
		getWallPositions[chooseSide].show()
		currentPosition = 1
	elif currentPosition == 1:
		getWallPositions[chooseSide].hide()
		getWindowPositions[chooseSide].show()
		moveTimer.stop()
		deathTimer.start()
		currentPosition = 2
		audioPlayers[chooseSide].play()
		


func _on_cooldown_timeout() -> void:
	moveTimer.start()


func _on_death_timer_timeout() -> void:
	getRoot.dead = true


func _on_window_timer_timeout() -> void:
	deathTimer.stop()
	cooldownTimer.start()
	getWindowPositions[chooseSide].hide()
	%AnimationPlayer.play("lightsOut")
