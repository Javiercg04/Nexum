shader_type canvas_item;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 color = texture(TEXTURE, UV);
    // Si el color es muy cercano al blanco, hacerlo transparente
    if (color.r > 0.9 && color.g > 0.9 && color.b > 0.9) {
        discard;
    }
    COLOR = color;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
