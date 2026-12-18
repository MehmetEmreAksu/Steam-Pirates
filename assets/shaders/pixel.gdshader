shader_type canvas_item;
uniform sampler2D world : hint_screen_texture, filter_nearest, repeat_disable;
void fragment(){
	vec2 cell = SCREEN_PIXEL_SIZE * 2.0;
	vec2 p = (floor(SCREEN_UV / cell) + .5) * cell;
	vec3 c = texture(world,p).rgb;
	vec3 top = texture(world,p-vec2(0.,cell.y)).rgb;
	vec3 left = texture(world,p-vec2(cell.x,0.)).rgb;
	float edge = smoothstep(.32,.75,max(length(c-top),length(c-left)));
	COLOR = vec4(mix(floor(c*23.+.5)/23.,vec3(.09,.10,.17),edge*.56),1.);
}
