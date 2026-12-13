// Draws a border in the color held by palette slot 199, which `ghostty-color`
// sets per terminal via OSC 4. While the slot holds its default, nothing is drawn.
const int SLOT = 199;
const vec3 UNSET = vec3(255.0, 0.0, 175.0) / 255.0; // #ff00af, must match ghostty.conf
const float WIDTH = 10.0; // physical pixels (5pt on Retina)

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);
    vec3 color = iPalette[SLOT];
    if (distance(color, UNSET) < 0.01) return;
    vec2 d = min(fragCoord, iResolution.xy - fragCoord);
    if (min(d.x, d.y) < WIDTH) fragColor = vec4(color, 1.0);
}
