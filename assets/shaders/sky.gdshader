shader_type canvas_item;
uniform vec2 scroll;
uniform float storm;
float hash(vec2 p){
 return fract(sin(dot(mod(p,128.),vec2(41.3,289.1)))*43758.54);
}
float noise(vec2 p){
 vec2 i=floor(p), f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
float cloud(vec2 p){
 return noise(p)*.51+noise(p*2.14)*.26+noise(p*4.32)*.14+noise(p*9.1)*.09;
}
void fragment(){
 vec2 u=floor(UV*vec2(288,162))/162.;
 vec2 p=u+scroll*.00016;
 float d=distance(p,vec2(.86,.28));
 vec3 sky=mix(vec3(.15,.46,.61),vec3(1.,.81,.57),smoothstep(-.15,.74,u.y));
 sky+=vec3(.52,.32,.13)*exp(-5.*d)+vec3(.6,.6,.45)*step(d,.067);
 sky=mix(sky, mix(vec3(.13,.16,.25),vec3(.74,.45,.31),u.y),storm);
 for(int i=0;i<3;i++){
  float l=float(i);
  vec2 layer=u+scroll*vec2(.00025+l*.00028,.00008+l*.00007);
  vec2 z=(layer+vec2(TIME*(.003+l*.003),l*7.2))*vec2(3.4-l*.56,6.-l);
  float f=cloud(z);
  float h=layer.y+f*.56-.74-l*.178;
  float shade=clamp(floor((f*1.28-h*1.5)*7.)/7.,0.,1.);
  vec3 c=mix(vec3(.28,.51,.65),vec3(1.,.94,.77),shade);
  c=mix(c,mix(vec3(.095,.15,.24),vec3(.68,.55,.50),shade),storm);
  c+=vec3(.12,.09,.05)*(1.-step(.016,h));
  sky=mix(sky,c,step(0.,h)*(.68+l*.14));
 }
 COLOR=vec4(floor(sky*32.0+.5)/32.0,1.);
}
