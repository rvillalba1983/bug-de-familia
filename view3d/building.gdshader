shader_type spatial;
render_mode cull_back;
uniform vec3 tint : source_color = vec3(1.0);
uniform float night = 0.0;
varying vec3 n;
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5);}
void vertex(){ n = NORMAL; }
void fragment(){
	vec3 c = COLOR.rgb; vec2 uv = UV; vec2 size = floor(UV2+0.5); vec3 glow = vec3(0.0);
	float edge = min(min(uv.x, size.x-uv.x), min(uv.y, size.y-uv.y));
	if (abs(n.y) < 0.5) {
		c *= mix(0.62, 1.08, uv.y/size.y);
		vec2 cell = vec2(46.0, 52.0);
		vec2 q = vec2(uv.x + 14.0, uv.y - 14.0);
		vec2 id = floor(q/cell); vec2 f = fract(q/cell)*cell;
		bool fits = size.y > 60.0 && (id.y+1.0)*cell.y + 6.0 < size.y && id.x*cell.x > 4.0 && (id.x+1.0)*cell.x - 14.0 < size.x - 8.0 && id.y >= 0.0;
		if (fits) {
			vec2 d = max(vec2(10.0,14.0)-f, f-vec2(36.0,40.0)); float w = max(d.x,d.y);
			if (w < 2.5) c = vec3(0.105,0.055,0.165);
			if (w < 0.0 && abs(f.x-23.0) > 1.0) {
				float r = h(id + size);
				if (r < 0.4) { float k = floor(h(id*3.1+size)*4.0);
					vec3 neon = k<1.0?vec3(0.0,0.9,1.0):k<2.0?vec3(1.0,0.12,0.56):k<3.0?vec3(0.78,1.0,0.0):vec3(1.0,0.83,0.0);
					c = neon*0.75; glow = neon*mix(0.15,0.7,night);
				} else c = vec3(0.07,0.04,0.12);
			}
		}
		vec2 b = floor(uv/vec2(17.0,9.0)); if (h(b+size)<0.07) c *= 0.7;
	} else { if (edge > 6.0) c *= 0.72; }
	if (edge < 2.2) { c = vec3(0.105,0.055,0.165); glow = vec3(0.0); }
	ALBEDO = pow(c,vec3(2.2))*tint; EMISSION = pow(glow,vec3(2.2)); ROUGHNESS = 1.0; SPECULAR = 0.0;
}
