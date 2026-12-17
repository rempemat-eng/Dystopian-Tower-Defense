shader_type canvas_item;
render_mode unshaded;
#include "res://src/print_finish.gdshaderinc"
void fragment() {
	COLOR = vec4(finish_print(COLOR.rgb), COLOR.a);
}
