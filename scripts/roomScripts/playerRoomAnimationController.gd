extends Node3D

@onready var animationPlayer : AnimationPlayer = $AnimationPlayer

@export var doorClosed := false
@export var closetClosed := false
@export var doorView : Node3D
@export var closetView : Node3D


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	#door
	if !doorClosed and doorView.active and Input.is_action_just_pressed("lmb"):
		animationPlayer.play("close door")
	elif doorClosed and doorView.active and Input.is_action_just_released("lmb"):
		animationPlayer.play_backwards("close door")
	
	#closet
	if !closetClosed and closetView.active and Input.is_action_just_pressed("lmb"):
		animationPlayer.play("closet close")
	elif closetClosed and closetView.active and Input.is_action_just_released("lmb"):
		animationPlayer.play_backwards("closet close")
