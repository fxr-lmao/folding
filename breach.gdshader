shader_type canvas_item;
render_mode unshaded;
uniform sampler2D grain_map : repeat_enable,filter_linear;
uniform float t;
uniform float motion;
uniform int cause;
const vec3 black=vec3(.021,.015,.025);
const vec3 red=vec3(.94,.12,.046);
const vec3 paper=vec3(1.,.875,.65);
float hash(float x){return fract(sin(x*314.86+23.3)*4414.18);}
float disk(vec2 p, float size){return 1.-smoothstep(size-.002,size+.002,length(p));}
vec3 glare(vec2 p,float g){
 float d=length(p);
 float a=atan(p.y,p.x+.0001);
 float filaments=hash(floor(a*149.))*.53+.36*hash(floor(a*62.));
 float lid=abs(p.y+.045*p.x)-(.34-.74*p.x*p.x)+.012*(g-.5);
 vec3 col=black+red*exp(-6.*abs(lid))*(.25+filaments);
 if(lid<0.){
  col=mix(paper,red,.33+smoothstep(.26,.68,d)*.54);
  if(d<.34) col=black;
  if(d<.315) col=red*(1.-.77*filaments*smoothstep(.17,.28,d));
  if(abs(d-.285)<.005||abs(d-.22)<.003)col=black;
  if(d<.145+.04*smoothstep(.09,.41,t)+.022*filaments)col=black;
  col+=paper*(disk(p+vec2(.105,.11),.031)+disk(p+vec2(.155,.062),.014));
 }
 return col;
}
vec3 shears(vec2 p,float g){
 vec2 q=vec2(p.x+sign(p.y)*t*.235,abs(p.y));
 float pitch=.119;
 float tooth=abs(fract(q.x/pitch)-.5);
 float h=q.y-.27+smoothstep(.0,.3,t)*.36-.28*tooth;
 vec3 c=black+vec3(.57,.19,.01)*max(0.,1.+h*9.);
 if(h>0.) c=mix(vec3(.18,.14,.12),paper,.3+tooth+.27*g);
 if(h>0.&&h<.01)c=paper;
 float plate=q.y-.425+smoothstep(.0,.3,t)*.36;
 if(plate>0.)c=black;
 if(plate>.03 && plate<.19)c=mix(black,vec3(1.,.56,.07),step(.5,fract((q.x-plate*.43)*5.9)));
 if(plate>.21)c=vec3(.23,.17,.13)*(.23+g);
 if(plate>.22 && plate<.32 && length(vec2(mod(q.x,.14)-.07,plate-.267))<.021)c=black;
 return c;
}
vec3 copy_face(vec2 p, float g){
 p.y+=.11*p.x;
 vec2 h=p; h.x=abs(p.x);
 vec3 c=red*(.45+g);
 if(max(h.x-.492,abs(p.y)-.387)<0. && p.x-p.y<.69){
  c=black+vec3(.055,.017,.025)*g;
  if(abs(p.x-abs(p.y)*1.18)<.002 || abs(p.y+p.x*.64)<.002)c+=vec3(.18,.04,.03);
  vec2 e=(h-vec2(.204,-.072))*vec2(1.,.44);
  float d=length(e);
  c+=red*exp(-22.*d);
  if(d<.055+c.r*.03)c=red;
  if(d<.036)c=black;
  if(d<.009)c=paper;
  if(p.x-p.y>.54)c=vec3(.3,.17,.115);
  float smile=abs(p.y-.23+1.42*h.x*h.x)+.021*abs(fract(h.x*28.)-.5);
  if(smile<.048-.39*h.x*h.x && h.x<.32)c=paper*(.52+.38*g)*step(.075,fract(p.x*42.));
 }
 if(p.y>.4)c=red*step(p.y,.46);
 return c;
}
vec3 ink(vec2 p,float g){
 float x=floor((p.x+1.)*42.);
 float level=-p.y+.2*hash(x)+.05*g-smoothstep(0.,.39,t)*1.39+.38;
 vec3 col=vec3(.42,.17,.56)*g;
 if(level<0.) {
  col=black+vec3(.077,.02,.08)*g;
  for(int i=0;i<16;i++){
   float j=float(i);
   vec2 d=p-vec2(hash(j)*1.48-.74,hash(j+19.)*.88-.44);
   d.x=abs(d.x)-.05;
   d.y*=.46;
   col+=vec3(.64,.2,.9)*disk(d,.023);
   col+=paper*disk(d,.009);
  }
 }
 return col;
}
vec3 shutter(vec2 p,float g){
 float a=atan(p.y,p.x+.001);
 float d=length(p);
 float iris=.36-.27*smoothstep(.02,.27,t);
 vec3 c=mix(black,vec3(.53,.84,1.),fract(1.27*a+t+d));
 if(d<iris)c=red;
 if(d<iris*.69)c=black;
 if(abs(d-.4)<.035 || abs(d-.5)<.04)c=black;
 if(abs(d-.44)<.015)c=paper;
 if(d>.58)c=black;
 c+=.76*vec3(.57,.86,1.)*exp(-42.*abs(t-.19));
 return c*(.7+.52*g);
}
vec3 split(vec2 p,float g){
 float angle=.68-.62*smoothstep(.04,.31,t);
 vec2 d=abs(p);
 float blade=abs(d.y-angle*d.x);
 vec3 c=red*(g+.28);
 if(d.x<.44 && d.y<.27)c=black;
 if(length((d-vec2(.19,.105))*vec2(.61,1.6))<.066)c=red;
 if(blade<.115)c=black;
 if(blade<.091)c=paper*(.44+g);
 if(blade<.047)c=vec3(.49,.54,.61)*(.67+g);
 if(length(p)<.094)c=black;
 if(length(p)<.058)c=red;
 return c;
}
void fragment(){
 vec2 p=(UV-.5)*vec2(SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,1.);
 float wave=motion*(1.-smoothstep(.25,.72,t));
 float cut=hash(floor(UV.y*31.)+floor(t*18.)*42.);
 p.x+=wave*max(0.,cut-.93)*1.26;
 p+=wave*.016*vec2(sin(66.*t),cos(87.*t));
 p/=mix(1.03,.28+smoothstep(0.,.14,t)*.86+t*.27,motion);
 vec3 noise=texture(grain_map,FRAGCOORD.xy/512.+floor(t*15.*motion)*.24).rgb;
 float grit=noise.g;
 vec3 col=black;
 if(cause==1) col=glare(p,grit);
 else if(cause==2) col=shears(p,grit);
 else if(cause==3) col=copy_face(p,grit);
 else if(cause==4) col=ink(p,grit);
 else if(cause==5) col=shutter(p,grit);
 else col=split(p,grit);
 col*=.68+.4*grit+.18*noise.r;
 col+=.097*noise.r;
 col*=1.-smoothstep(.39,.95,length(UV-.5));
 COLOR=vec4(mix(col,black,smoothstep(.43,.87,t)),smoothstep(0.,.045,t));
}
