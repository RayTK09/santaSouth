@tool
extends Node3D

@onready var animationPlayer : AnimationPlayer = $AnimationPlayer
@onready var lightIndicator := $armature/Skeleton3D/ModifierBoneTarget3D/state

@export var currentState := states.IDLE

enum states {
	IDLE,
	HIDE,
	FLASH,
	DOOR
}


func _process(_delta: float) -> void:
	if animationPlayer.current_animation != "hide position" and currentState == states.HIDE:
		animationPlayer.play("hide position")
		lightIndicator.mesh.material.emission = Color(1.0, 0.235, 0.0, 1.0)
	elif animationPlayer.current_animation != "flash position" and currentState == states.FLASH:
		animationPlayer.play("flash position")
		lightIndicator.mesh.material.emission = Color(1.0, 1.0, 1.0, 1.0)
	elif animationPlayer.current_animation != "door position" and currentState == states.DOOR:
		animationPlayer.play("door position")
		lightIndicator.mesh.material.emission = Color(1.0, 0.0, 0.0, 1.0)
