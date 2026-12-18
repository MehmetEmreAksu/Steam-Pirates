shader_type spatial;
render_mode unshaded;
uniform bool pirate = false;
varying vec3 local_pos;
void vertex() {
	local_pos = VERTEX;
}
void fragment() {
	// Quantize in local coordinates to keep cloth detail attached through turns.
	vec3 p = floor(local_pos * 40.0 + .5)/40.0;
	float x = abs(p.x);
	float light = dot(normalize(NORMAL),normalize(vec3(-.32,.76,.62)));
	float shade = floor(clamp(light*.65+.42,.0,1.)*6.)/6.;
	vec3 ink = vec3(.15,.096,.14);
	vec3 trim = pirate ? vec3(.29,.19,.26) : vec3(.08,.46,.46);
	vec3 cloth = pirate ? vec3(.77,.23,.145) : vec3(1.,.81,.48);
	vec3 brass = vec3(.99,.67,.24);
	vec3 c = (x < .22 || x > .66) ? trim : cloth;
	float strap = min(abs(x-.22),min(abs(x-.65),abs(x-.86)));
	float seam = abs(fract(atan(p.y,p.z)*1.91+.5)-.5);
	if(seam < .04) c *= .67;
	if(strap < .04) c = ink;
	if(strap < .014) c = brass;
	if(x + abs(p.y-.125) < .155) c = brass;
	if(x + abs(p.y-.125) < .065) c = ink;
	if(abs(p.y-.525)<.021 && x<.6) c = mix(c,vec3(1.,.94,.68),.36);
	c = mix(ink,c,.43+.62*shade);
	if(dot(NORMAL,VIEW) < .27) c = ink;
	ALBEDO = c;
}
