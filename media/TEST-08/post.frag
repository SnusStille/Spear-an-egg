#version 330
uniform sampler2D pic,logo;
uniform float time,flash,title,speed,burst,dim;
uniform vec2 focus;
in vec2 uv;
out vec4 outColor;
float hash(float n){return fract(sin(n*37.31)*1234.123);}
void main(){
 vec2 asp=vec2(.5625,1.);
 vec2 r=(uv-focus)*asp;
 float d=length(r);
 vec4 pixel=textureLod(pic,uv,0.); float level=3.22*pixel.a;vec3 c=textureLod(pic,uv,level).rgb;
 float a=atan(r.y,r.x)*.15915494+.5;
 if(speed>.0){
    float spike=hash(floor(a*240.));
    float line=smoothstep(.65,.98,spike)*smoothstep(.26,.9,d)*speed;
    c+=vec3(.55,.78,.85)*line*.39;
 }
 if(burst>.0) {
   float shoot=pow(.5+.5*sin(a*94.2478+time*1.4+sin(a*43.9823-time*2.)*1.8),6.);
   float strength=shoot*(1.-smoothstep(.0,.85,d))*.32+.29*exp(-d*3.);
   c+=vec3(1.,.82,.38)*strength*burst*.68;
 }
 c=(c-.50)*1.045+.50;
 c=mix(vec3(dot(c,vec3(.24,.63,.13))),c,1.096);
 float vign=dot((uv-.5),(uv-.5));
 c*=1.-vign*.31;
 if(dim>0.) {
   float a1=atan(uv.y-.51,(uv.x-.286)*.5625);
   float stripe=smoothstep(.54,.56,sin(a1*17.+time*.68));
   vec3 blue=mix(vec3(.035,.14,.73),vec3(.015,.66,1.),.19*stripe+.62*exp(-length((uv-vec2(.27,.5))*asp)*2.12));
   c=mix(c,blue,dim*(1.-smoothstep(.27,.66,uv.x))*.94);
 }
 if(title>.001){
   vec2 v=((uv-vec2(.283,.495))*vec2(1.,-1800./1300./.5625)/(title*.493))+.5;
   if(all(lessThan(abs(v-.5),vec2(.5)))) {
     vec4 ink=texture(logo,v);
     ink.rgb+=ink.a*.49*pow(max(0.,1.-abs(v.x+v.y*.3-(time-9.08)*1.76)*6.),1.8);
     c=c*(1.-ink.a)+ink.rgb;
   }
 }
 c=mix(c,vec3(1.,1.,.965),flash);
 outColor=vec4(c,1.);
}
