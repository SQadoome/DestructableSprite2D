shader_type canvas_item;

uniform sampler2D map_texture: filter_nearest;

void fragment() {
	float value = texture(
		map_texture,
		vec2(
			UV.x, 
			UV.y
		)).r;
	
	COLOR.a = value;
}
