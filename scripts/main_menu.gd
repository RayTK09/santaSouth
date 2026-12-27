extends Control

@onready var getGlobals : globals = get_node("/root/Global")





func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/mainNight.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
