extends Node2D

func _ready() -> void:
	$CanvasLayer/ExtraC.visible = false
	$CanvasLayer/MainMenuC.visible = true

func _on_button_5_pressed() -> void:
	get_tree().quit(0)


func _on_start_pressed() -> void:
	print("HI start now")
	get_tree().change_scene_to_file("res://Scenes/pharloom.tscn") 
	pass # Replace with function body.


func _on_extra_pressed() -> void:
	$CanvasLayer/MainMenuC.visible = false
	$CanvasLayer/ExtraC.visible = true


func _on_back_e_pressed() -> void:
	$CanvasLayer/ExtraC.visible = false
	$CanvasLayer/MainMenuC.visible = true


func _on_setting_pressed() -> void:
	$CanvasLayer/MainMenuC.visible = false
	$CanvasLayer/SettingC.visible = true
	

func _on_back_s_pressed() -> void:
	$CanvasLayer/MainMenuC.visible = true
	$CanvasLayer/SettingC.visible = false
	
