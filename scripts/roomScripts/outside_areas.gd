extends Node3D
class_name outside

@onready var cameras := $cameras.get_children()
@onready var lightOne : SpotLight3D = $"cameras/SubViewport/window side/SpotLight3D"
@onready var lightTwo : SpotLight3D = $"cameras/SubViewport2/window front/SpotLight3D"

@export var lightFlash := 80
@export var flashOn := false
@export var cam1Selected := false
@export var cam2Selected := false


func _process(_delta: float) -> void:
	if flashOn:
		if cam1Selected:
			lightOne.light_energy = lightFlash
		if cam2Selected:
			lightTwo.light_energy = lightFlash
