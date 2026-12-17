extends Node2D

@export var sprites: Array[DestructableSprite2D]

const power: float = 16.0

func _unhandled_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton):
		
		if (event.button_index == MOUSE_BUTTON_LEFT):
			destruct_circle();
		
		if (event.button_index == MOUSE_BUTTON_MASK_RIGHT):
			destruct_rect();
		
	

func destruct_circle() -> void:
	for sprite:DestructableSprite2D in sprites:
		sprite.destruct_circle(
			get_global_mouse_position(), power
		);
		
	


func destruct_rect() -> void:
	for sprite:DestructableSprite2D in sprites:
		sprite.destruct_rect(
			Rect2(get_global_mouse_position(), Vector2(power, power))
		);
	
