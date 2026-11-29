shader_type canvas_item;
// Tints a sprite towards flash_color (hurt flash, telegraph pulse). Alpha is untouched (binary sprite alpha).
uniform vec4 flash_color : source_color = vec4(1.0);
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	COLOR = vec4(mix(COLOR.rgb, flash_color.rgb, flash_amount), COLOR.a);
}
