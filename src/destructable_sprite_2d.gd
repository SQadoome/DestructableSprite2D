class_name DestructableSprite2D
extends Sprite2D

## Responsible for managing a destructable Sprite2D. Uses a packedbytearray to store the
## sprite`s texture as a map. Batches changes to the map and sends them to a shader responsible
## for the drawing of the texture.
##
## @Note: This class is not associated with any physics system.

var image: Image
const map_shader: Shader = preload("res://src/hide_shader.gdshader");

var map_changed: bool = false

func _enter_tree() -> void:
	texture_changed.connect(create_image);
	
	material = ShaderMaterial.new();
	material.shader = map_shader;
	
	if (is_instance_valid(texture)):
		create_image();
	

func _ready() -> void:
	pass
	

func _physics_process(_delta: float) -> void:
	if (map_changed == true):
		update_shader();
		map_changed = false;
	

func create_image() -> void:
	if (not is_instance_valid(texture)):
		push_error("Attempted to create a map with no texture")
		return;
	
	var width: int = ceil(texture.get_width());
	var height: int = ceil(texture.get_height());
	
	image = Image.create_empty(
		width,
		height,
		false,
		Image.Format.FORMAT_R8
	);
	
	image.fill(Color8((255), 0, 0));
	

func update_shader() -> void:
	(material as ShaderMaterial).set_shader_parameter(
		&"map_texture", ImageTexture.create_from_image(image)
	);
	

func can_destruct() -> bool:
	if (not is_instance_valid(image)):
		push_error("Attempted to destruct a sprite with no texture");
		return false;
	return true;
	

## Destructs a point on the map based on the provided global position.
func desturct_point(pos: Vector2) -> void:
	if (not can_destruct()):
		return;
	
	var top_left_cell: Vector2 = (global_position - Vector2(image.get_width() / 2, image.get_height() / 2));
	var cell: Vector2i = pos - top_left_cell;
	
	image.set_pixelv(cell, Color8(0, 0, 0, 0));
	map_changed = true;
	

## Destructs a rectangle from the map based on the rect sizes and provided global position.
func destruct_rect(rect: Rect2) -> void:
	if (not can_destruct()):
		return;
	
	rect.position -= global_position - (Vector2(image.get_width(), image.get_height()) / 2);
	image.fill_rect(rect, Color8(0, 0, 0, 0));
	map_changed = true;
	

## Destructs a circle based on a provided global position and radius.
func destruct_circle(pos: Vector2, radius: float) -> void:
	if (not can_destruct()):
		return;
	
	var top_left_cell: Vector2i = (global_position - Vector2(image.get_width() / 2, image.get_height() / 2));
	
	var center: Vector2i = pos;
	center -= top_left_cell;
	
	var kill_pixel: Callable = func(inner_point: Vector2i) -> void:
		if (inner_point.x < 0 or inner_point.x > image.get_width() - 1 or
			inner_point.y < 0 or inner_point.y > image.get_height() - 1):
			return;
		
		image.set_pixelv(inner_point, Color8(0, 0, 0, 0));
	
	var left_mid := Vector2i(center.x - radius, center.y);
	var r_squared: int = radius*radius;
	
	for y:int in radius:
		var destroy_mode: bool = false;
		
		for x:int in radius + 1:
			var point := Vector2i(left_mid.x + x, left_mid.y + y);
			
			if (point.distance_squared_to(center) <= (r_squared - radius)) and not destroy_mode:
				destroy_mode = true;
			
			if (destroy_mode == true):
				kill_pixel.call(point);
				
				# copy to other 3 quadrants
				kill_pixel.call(center + Vector2i(radius - x, y));
				kill_pixel.call(left_mid + Vector2i(x, -y));
				kill_pixel.call(center + Vector2i(radius - x, -y));
				
			
	
	map_changed = true;
	
