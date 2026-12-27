extends Node3D

@onready var animationPlayer : AnimationPlayer = $AnimationPlayer

@export var doorClosed := false
@export var doorView : Node3D
@export var closetView : Node3D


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
		print("closed")
	elif closetView.active and Input.is_action_just_released("lmb"):
		animationPlayer.play_backwards("closet close")
		doorClosed = false
