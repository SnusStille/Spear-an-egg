#version 330
uniform float t;
uniform int theme;
in vec2 uv;
out vec4 outColor;
void main(){
 vec3 low[4]=vec3[4](vec3(.025,.05,.46),vec3(.30,.008,.23),vec3(.006,.083,.22),vec3(.055,.007,.21));
 vec3 hi[4]=vec3[4](vec3(.05,.94,1.),vec3(1.,.51,.023),vec3(.015,.99,.43),vec3(.78,.12,1.));
 vec2 p=(uv-.5)*vec2(.5625,1.);float r=length(p);
 float a=atan(p.y,p.x);
 float k=pow(max(0.,1.-r*1.94),1.25);
 float f=.5+.5*sin(a*22.+t*1.44+sin(a*8.+t)*2.-r*3.);
 float wave=smoothstep(.6,.65,f)*.11+.12*pow(f,6.);
 vec3 col=mix(low[theme],hi[theme],k*1.32+wave*(1.-r));
 if(theme==0)col=mix(vec3(.29,.92,1.),vec3(.005,.36,.95),uv.y)+wave*.137;
 if(theme==2)col=mix(vec3(.13,.02,.51),vec3(.018,.88,1.),k*1.11+wave);
 col+=vec3(.72,.93,1.)*.22*exp(-r*r*22.);
 col+=.062*smoothstep(.8,1.,cos(r*55.-9.*t+sin(5.*a-3.*t)*.9));
 outColor=vec4(col,1.);
}
