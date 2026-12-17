shader_type canvas_item;
render_mode unshaded;

uniform vec2 drift = vec2(0.);
float hash(vec2 p){
	vec3 q = fract(p.xyx * vec3(.1031,.1030,.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float noise(vec2 p){
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),
		mix(hash(i+vec2(0,1)),hash(i+1.0),f.x),f.y);
}
float cloud(vec2 p){
	return noise(p)*.52 + noise(p*2.17)*.28 + noise(p*4.4)*.14 + noise(p*9.2)*.06;
}
void fragment(){
	vec2 uv=floor(UV*vec2(480,270))/vec2(480,270);
	vec2 p=uv*vec2(5.,8.) + drift + vec2(TIME*.018,0.);
	float n=cloud(p);
	float light=cloud(p+vec2(.0,.12));
	float v=floor(clamp(n+1.25*(n-light),0.,1.)*9.)/9.;
	vec3 col=mix(vec3(.055,.083,.13),vec3(.32,.41,.45),v);
	col+=vec3(.19,.075,.012)*smoothstep(.48,.9,n)*(1.-uv.y);
	COLOR=vec4(col*(1.-.55*dot(uv-.5,uv-.5)),1.);
}