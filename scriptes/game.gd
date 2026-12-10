class_name Game
extends Node2D

@onready var out_of_map_death_zone: Area2D = $OutOfMapDeathZone
@onready var lavinia: Lavinia = $Lavinia

func _on_out_of_map_death_zone_body_entered(body: Node2D) -> void:
	if body is Lavinia:
		lavinia.die()
