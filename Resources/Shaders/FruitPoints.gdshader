shader_type canvas_item;
 
uniform float float_strength = 0.1;
uniform float float_speed = 2.0;

void vertex() {
	float movement = sin(TIME * float_speed);

	VERTEX.y += movement
		* (1.0 / TEXTURE_PIXEL_SIZE.y)
		* float_strength;
}
