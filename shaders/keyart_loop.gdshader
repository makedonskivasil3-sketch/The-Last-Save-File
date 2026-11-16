shader_type canvas_item;
// "The two slots" key art (assets/art/keyart_two_slots.png), brought to life
// as a locked, 8-second seamless loop. Nothing is redrawn: every effect
// modulates the painted pixels, so the composition, Rue and the room stay
// exactly as painted.
//
//   0-8 s  the CRT's light breathes; dust drifts through it; the window's
//          stars and Rue's eye glow softly; fine grain
//   ~5.4 s one cyan/magenta registration error on Rue's silhouette, ~0.2 s
//
// Every motion is periodic in LOOP seconds, so frame LOOP equals frame 0.
// Coordinates are the painting's pixels (1344x752).
// glitch = 0 removes the registration error (Settings: reduce flashing).

uniform float glitch : hint_range(0.0, 1.0) = 1.0;
// Seconds into the loop; negative = follow the engine clock (TIME). The
// recorder sets it per frame so the file starts exactly on frame 0.
uniform float clock = -1.0;

const float LOOP = 8.0;
const vec2 SIZE = vec2(1344.0, 752.0);
const vec4 SCREEN = vec4(946.0, 248.0, 1190.0, 476.0);  // CRT glass
const vec4 WINDOW = vec4(618.0, 118.0, 745.0, 272.0);
const vec4 RUE = vec4(700.0, 388.0, 800.0, 618.0);
const vec2 EYE = vec2(771.0, 443.0);
const vec4 DUST = vec4(560.0, 180.0, 1240.0, 660.0);   // where the light falls
const int MOTES = 56;
const vec2 FACE = vec2(757.0, 442.0);  // kept clear of the glitch

float hash(float n) { return fract(sin(n * 127.1) * 43758.5453); }
float hash2(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

// Soft inside-a-rectangle mask, `f` pixels of feather.
float box(vec2 p, vec4 r, float f) {
	vec2 a = smoothstep(r.xy - f, r.xy + f, p);
	vec2 b = 1.0 - smoothstep(r.zw - f, r.zw + f, p);
	return a.x * a.y * b.x * b.y;
}

// How lit a painted pixel is: the CRT's cyan, not the black room.
float lit(vec3 c) {
	return smoothstep(0.07, 0.45, dot(c, vec3(0.15, 0.55, 0.45)));
}

void fragment() {
	float t = mod(clock < 0.0 ? TIME : clock, LOOP);
	float ph = t / LOOP;  // 0..1 over the loop
	vec2 p = UV * SIZE;
	vec4 base = texture(TEXTURE, UV);
	vec3 c = base.rgb;

	// The CRT breathes: one slow swell per loop, a faint 50 Hz-ish shimmer
	// on top (both periodic in LOOP).
	float swell = 0.5 + 0.5 * sin(TAU * ph - 1.2);
	float shimmer = sin(TAU * ph * 24.0) * 0.25 + sin(TAU * ph * 37.0) * 0.15;
	float light = lit(c);
	c *= 1.0 + light * (0.07 * swell + 0.012 * shimmer);

	// A soft refresh band rolls down the glass once per loop.
	float screen = box(p, SCREEN, 6.0);
	float band_y = mix(SCREEN.y - 60.0, SCREEN.w + 60.0, ph);
	float band = exp(-pow((p.y - band_y) / 18.0, 2.0));
	float lines = 0.5 + 0.5 * sin(p.y * 1.6);
	c += screen * (band * 0.06 + lines * 0.012) * vec3(0.55, 1.0, 0.95);

	// Stars in the window twinkle, out of step with each other.
	float win = box(p, WINDOW, 2.0);
	float star = smoothstep(0.25, 0.6, dot(c, vec3(0.33)));
	float tw = sin(TAU * (ph * 2.0 + hash2(floor(p / 3.0))));
	c *= 1.0 + win * star * 0.35 * tw;

	// Rue's eye: a slow glow, half a beat after the light.
	float eye = exp(-dot(p - EYE, p - EYE) / 50.0);
	float eye_pulse = 0.5 + 0.5 * sin(TAU * ph - 2.4);
	c += eye * (0.10 + 0.12 * eye_pulse) * vec3(0.85, 1.0, 1.0);

	// Dust in the light: each mote falls through its own column once per
	// loop and fades in and out at the ends, so the wrap never shows.
	float dust = 0.0;
	for (int i = 0; i < MOTES; i++) {
		float fi = float(i);
		float off = hash(fi + 1.0);
		float k = fract(ph + off);
		vec2 m = vec2(
			mix(DUST.x, DUST.z, hash(fi + 7.0)) + 14.0 * sin(TAU * (ph + hash(fi + 3.0))),
			mix(DUST.y, DUST.w, hash(fi + 11.0)) + 70.0 * (k - 0.5));
		float r = 1.0 + 1.6 * hash(fi + 5.0);
		float d = length(p - m);
		float fade = sin(3.14159265 * k);
		float in_light = lit(texture(TEXTURE, m / SIZE).rgb);
		dust += smoothstep(r + 0.8, r - 0.4, d) * fade * (0.15 + 0.85 * in_light);
	}
	c += min(dust, 1.0) * 0.5 * vec3(0.7, 1.0, 0.95);

	// The registration error: ~0.2 s, once, on Rue only. The red and blue
	// planes slide a few pixels apart; flat areas don't change, so only her
	// edges show it. Her face is left alone.
	float g = smoothstep(5.30, 5.36, t) * (1.0 - smoothstep(5.48, 5.56, t)) * glitch;
	float rue = box(p, RUE, 10.0) * smoothstep(16.0, 30.0, length(p - FACE));
	if (g * rue > 0.001) {
		// Two pixels: a thin fringe on her outline, not a double image.
		vec2 dx = vec2(2.0 * g * rue / SIZE.x, 0.0);
		float rr = texture(TEXTURE, UV + dx).r;
		float bb = texture(TEXTURE, UV - dx).b;
		float lift = 1.0 + light * (0.07 * swell);
		c.r = mix(c.r, rr * lift + (c.r - base.r * lift), rue * g);
		c.b = mix(c.b, bb * lift + (c.b - base.b * lift), rue * g);
	}

	// Fine grain, 12 different frames per second, repeating with the loop.
	float frame = mod(floor(t * 12.0), LOOP * 12.0);
	c += (hash2(floor(p) + frame * 17.0) - 0.5) * 0.018;

	COLOR = vec4(c, base.a);
}
