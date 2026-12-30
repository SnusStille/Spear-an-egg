#version 330
in vec3 local,normal,world,shadow;
flat in vec4 paint;
out vec4 outColor;
uniform vec3 camera,sun;
uniform sampler2DShadow depthmap;
uniform float time,focal;
float clamp01(float a){return clamp(a,0.,1.);}
float hash(float n){return fract(sin(n*37.31)*1234.123);}
float capsule(vec2 p,vec2 a,vec2 b){
 vec2 v=b-a;
 return length(p-a-v*clamp01(dot(p-a,v)/dot(v,v)));
}
float fracture(vec2 p,float t){
 float val=1000.;
 for(int i=0;i<6;i++) {
   float an=1.047*float(i)+.32;
   vec2 v=vec2(cos(an),sin(an)), uv=vec2(dot(p,v),dot(p,vec2(v.y,-v.x)));
   if(uv.x<-.02)continue;
   float x=uv.x*4.85;
   float y=mix(hash(floor(x)+float(i)*7.),hash(floor(x)+1.+float(i)*7.),fract(x));
   float s=abs(uv.y-(y-.5)*.24*min(x,1.))*.83;
   val=min(val,max(s,uv.x-t*(.67+hash(float(i)+.2)*.85)));
 }
 return val;
}
void main(){
 vec3 N=normalize(normal),V=normalize(camera-world);
 if(dot(V,N)<0.)N=-N;
 float d=distance(camera,world);
 float rim=1.-clamp01(dot(N,V));
 vec3 base=paint.rgb;
 int mat=int(paint.w+.5);
 float glow=0.,shiny=.14,gloss=45.;
 float edge=.19;
 float heat=0.;
 if(mat==7){shiny=.51;gloss=42.;edge=.31;}
 if(mat==1){shiny=.51;gloss=63.;edge=.31;}
 if(mat==2){shiny=.31;gloss=135.;edge=.07;}
 if(mat==3){glow=1.;}
 if(mat==4 || mat==8){
   vec3 u=normalize(local);
   float lon=atan(u.x,u.z)*.95493;
   float lat=asin(u.y)*1.32;
   vec2 cell=vec2(lon+.51*mod(floor(lat+.5),2.)+.07,lat+.05);
   float spot=length((fract(cell+.5)-.5)*vec2(.98,1.2));
   base=mix(mat==8 ? vec3(.32,.08,.71) : vec3(.008,.754,.74),mat==8 ? vec3(.08,.855,1.) : vec3(1.,.945,.764),1.-smoothstep(.262,.276,spot));
   shiny=.4;gloss=75.;
   float t=time-(mat==8?7.04:3.04);
   if(t>0. && t<1.04 && local.z>0.){
    vec2 pos=local.xy-vec2(-.45,-.08);
    float r=fracture(pos,smoothstep(0.,.21,t)*.35+smoothstep(.24,.45,t)*.36+smoothstep(.49,.91,t)*.66);
    float width=.014+.017*smoothstep(.70,1.48,t);
    heat=max(heat,(1.-smoothstep(width*.33,width,r))+.51*exp(-r*22.));
   }
   if(t>.53)heat+=pow(clamp01((t-.53)/.47),3.)*1.1*(1.-smoothstep(1.,1.38,t));
 }
 if(mat==5){shiny=.015;edge=.08;}
 if(mat==6){glow=.67;shiny=.04;}
 float ndl=dot(N,sun);
 float lit=1.;
 if(max(abs(shadow.x-.5),abs(shadow.y-.5))<.493&&shadow.z<1.){
   lit=texture(depthmap,vec3(shadow.xy,shadow.z-.00072-.00128*(1.-abs(ndl))));
 }
 if(mat==7)lit=1.;
 float sky=N.y*.5+.5;
 vec3 amb=mix(vec3(.74,.53,.61),vec3(.66,.8,1.02),sky)*.80;
 vec3 key=vec3(1.,.925,.75)*(.20+.416*max(ndl,0.))*smoothstep(-.16,.22,ndl)*lit;
 vec3 kick=vec3(1.,.84,.49)*pow(max(0.,dot(N,normalize(vec3(.7,.36,-.57)))),3.)*.57;
 vec3 spec=vec3(1.,.983,.91)*pow(clamp01(dot(N,normalize(sun+V))),gloss)*lit*shiny;
 vec3 c=base*(amb+key+.076*clamp01(dot(N,V)))+kick*base+spec+pow(rim,3.)*vec3(.63,.91,1.)*edge;
 c+=shiny*.26*pow(max(0.,dot(N,normalize(vec3(-.6,.68,.54)))),8.);
 if(mat==7)c+=vec3(.69,.78,.72)*(.3*pow(1.-abs(sin(local.x*4.+time*3.)),5.)+.43*pow(1.-abs(sin(local.x*3.+time*4.)),10.));
 c=mix(c,base,glow);
 c=mix(c,vec3(1.26,.79,.05),clamp01(heat));
 c+=vec3(.65,.97,.68)*max(0.,heat-.69);
 float fog=1.-exp(-.027*max(0.,d-7.5));
 c=mix(c,vec3(.66,.88,1.),fog);
 outColor=vec4(c,clamp01((d-focal)/4.));
}
