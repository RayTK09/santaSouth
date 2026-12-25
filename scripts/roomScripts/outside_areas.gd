extends Node3D
class_name outside

@onready var animationFlash := $cameras/camFlash
@onready var root := $".."

@export var flash1On := false
@export var flash2On := false
@export var cam1Selected := false
@export var cam2Selected := false


func _process(_delta: float) -> void:
	
	if Input.is_action_just_pressed("lmb"):
		if cam1Selected:
			animationFlash.play("cam1Flash")
			flash1On = true
			await animationFlash.animation_finished
			flash1On = false
		if cam2Selected:
			animationFlash.play("cam2Flash")
			flash2On = true
			await animationFlash.animation_finished
			flash2On = false



func _on_flash_button_1_mouse_entered() -> void:
	cam1Selected = true


func _on_flash_button_1_mouse_exited() -> void:
	cam1Selected = false


func _on_flash_button_2_mouse_entered() -> void:
	cam2Selected = true


func _on_flash_button_2_mouse_exited() -> void:
	cam2Selected = false


func _on_flash_button_1_visibility_changed() -> void:
	if cam1Selected:
		cam1Selected = false


func _on_flash_button_2_visibility_changed() -> void:
	if cam2Selected:
		cam2Selected = false
