extends Node2D
## Boot scene. Placeholder until the M1 vertical slice replaces it.

const TILE_SIZE: int = 32
const CHARACTER_CANVAS: int = 64


func _ready() -> void:
	print("PixelMMORPG boot OK - Godot %s" % Engine.get_version_info().string)
