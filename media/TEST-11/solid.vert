#version 330
in vec3 p,n;
in vec4 color;
in mat4 model;
uniform mat4 vp,lightvp;
out vec3 local,normal,world,shadow;
flat out vec4 paint;
void main(){
  vec4 v=model*vec4(p,1.);
  gl_Position=vp*v;
  paint=color;
  local=p;world=v.xyz;
  normal=normalize(transpose(inverse(mat3(model)))*n);
  shadow=(lightvp*v).xyz*.5+.5;
}
