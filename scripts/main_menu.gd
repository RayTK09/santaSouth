extends Control

@onready var getGlobals : globals = get_node("/root/Global")
@onready var fadeoutBox := $ColorRect

var startFadeout := false
var alpha := 0.0


func _process(delta: float) -> void:
	if startFadeout:
		alpha += delta * 5
		fadeoutBox.modulate = Color(0.0, 0.0, 0.0, alpha)
	
	if alpha >= 1:
		get_tree().change_scene_to_file("res://scenes/mainNight.tscn")


func _on_play_pressed() -> void:
	startFadeout = true


func _on_quit_pressed() -> void:
	get_tree().quit()
