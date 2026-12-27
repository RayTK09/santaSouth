extends Node3D

@onready var animationPlayer : AnimationPlayer = $AnimationPlayer
@onready var time := $Sprite3D

@export var doorClosed := false
@export var doorView : Node3D
@export var closetView : Node3D
@export var minutes := 0
@export var hours := 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	#door
	if doorView.active and Input.is_action_just_pressed("lmb"):
		animationPlayer.play("close door")
		doorClosed = true
	elif doorView.active and Input.is_action_just_released("lmb"):
		animationPlayer.play_backwards("close door")
		doorClosed = false
	
	#closet
	if closetView.active and Input.is_action_just_pressed("lmb"):
		animationPlayer.play("closet close")
		doorClosed = true
	elif closetView.active and Input.is_action_just_released("lmb"):
		animationPlayer.play_backwards("closet close")
		doorClosed = false
	
	if hours == 6: $Timer.stop()


func _on_timer_timeout() -> void:
	minutes += 1
	if minutes == 60:
		minutes = 0
		hours += 1
	
	if hours == 0:
		if minutes >= 10:
			time.text = "12:" + str(minutes)
		else:
			time.text = "12:0" + str(minutes)
	else:
		if minutes >= 10:
			time.text = str(hours) + ":" + str(minutes)
		else:
			time.text = str(hours) + ":0" + str(minutes)
