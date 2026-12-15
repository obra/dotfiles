// Canvas-space dots retain their spacing and movement during navigation.
precision highp float;

varying vec2 v_coords;
uniform vec2 size;
uniform vec2 u_camera;

const vec4 BG_COLOR = vec4(0.039, 0.067, 0.090, 1.0);
const vec4 DOT_COLOR = vec4(0.20, 0.32, 0.36, 1.0);
const float DOT_SPACING = 80.0;
const float DOT_RADIUS = 1.0;

void main() {
    vec2 canvas_pos = v_coords * size + mod(u_camera, DOT_SPACING);
    vec2 grid = mod(canvas_pos, DOT_SPACING);
    vec2 dist = min(grid, DOT_SPACING - grid);
    float dot_alpha = 1.0 - smoothstep(DOT_RADIUS - 0.5, DOT_RADIUS + 0.5, length(dist));
    gl_FragColor = mix(BG_COLOR, DOT_COLOR, dot_alpha);
}
