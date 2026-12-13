shader_type canvas_item;

// Cortina negra en diagonal desde arriba a la izquierda, con borde de puntos.
// destapar invierte la máscara: en vez de puntos negros se abren agujeros.
uniform float progreso : hint_range(0.0, 1.0) = 0.0;
uniform bool destapar = false;
uniform float tam_celda = 28.0;
uniform float ancho_borde = 0.3;   // largo de la zona de puntos, en fracción de la diagonal
uniform float pixel = 4.0;

void fragment() {
	vec2 res = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 p = (floor(SCREEN_UV * res / pixel) + 0.5) * pixel;

	// Grilla girada 45°.
	float c = 0.70710678;
	mat2 rot = mat2(vec2(c, -c), vec2(c, c));
	vec2 centro_q = (floor(rot * p / tam_celda) + 0.5) * tam_celda;
	vec2 centro = transpose(rot) * centro_q;

	float diag = (centro.x + centro.y) / (res.x + res.y);
	float frente = progreso * (1.0 + ancho_borde);
	float t = clamp((frente - diag) / ancho_borde, 0.0, 1.0);

	// Con radio 0.75 de la celda los puntos vecinos se solapan y tapan todo.
	float dentro = step(length(p - centro), t * tam_celda * 0.75);

	COLOR = vec4(0.0, 0.0, 0.0, destapar ? 1.0 - dentro : dentro);
}
