shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D tex : repeat_enable, filter_linear_mipmap;
uniform vec3 wash;
uniform vec3 alarm;
uniform vec3 subject;
uniform float warning;
uniform float outage;
uniform float breaker;
uniform float menu;
uniform float room_z;
uniform float finish;
uniform float lane;
uniform float decor;
uniform float cut_side;
varying vec3 p;
varying vec3 local;
varying vec3 n;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-vec3(0.,0.,room_z);
 local=VERTEX;
 n=abs((MODEL_MATRIX*vec4(NORMAL,0.)).xyz);
}
void fragment(){
 vec2 st=n.y>.6 ? p.xz : (n.z>.6?p.xy:p.zy);
 vec3 grain=texture(tex,st*.41).rgb;
 float grit=texture(tex,st*.09).g;
 vec3 col=COLOR.rgb*(.58+.42*grit+.44*grain.g+.18*(grain.r-.5));
 float dist=length(CAMERA_POSITION_WORLD-vec3(0.,0.,room_z)-p);
 float dy=abs(mod(p.z+1.0,6.)-3.);
 float x=abs(p.x);
 float pool=exp(-.086*x*x-.29*dy*dy);
 float shad=1.-.88*exp(-3.*length((p.xz-subject.xz)*vec2(1.,2.)));
 float floor_y=step(p.y,0.04);
 float steel=.38+.62*n.y+.22*n.z;
 float lamp=(.31+.7*pool+.13*max(0.,p.y/4.))*(1.-.58*exp(-2.*abs(p.y))*(1.-n.y));
 vec3 tint=mix(wash,alarm,warning);
 vec3 fog=tint*.114;
 if(menu<.5 && finish<.5) {
  float wide=1.-step(.5,decor);
  float office=step(4.5,decor)+wide;
  lamp+=.22*wide+.26*step(3.5,decor);
  lamp+=.42*wide*smoothstep(2.2,7.5,x);
  if(floor_y>.5 && UV.x<.5 && abs(p.y)<.002) {
   vec2 tile=fract(p.xz+vec2(.5,0.));
   if(office>.5){
    float weave=step(.5,fract(6.*(p.x+p.z)))*step(.52,fract(6.*(p.x-p.z)));
    col*=.93+.13*weave;
    if(wide>.5 && x<1.77)col=mix(col,vec3(.5,.12,.072)*(.7+.5*grain.r),.96);
   }else if(decor<1.5){
    col*=.43+.53*step(.95,max(tile.x,tile.y));
    col+=vec3(.19,.32,.5)*exp(-2.1*abs(mod(p.z,4.)-2.))*smoothstep(.2,4.,x);
   }else if(decor<2.5){
    col*=.78+.28*fract(p.x*4.)+.064*sin(p.z*1.2);
   }else if(decor<3.5){
    col*=.55+.5*step(.18,fract((p.z+p.x)*9.));
   }else{
    col*=.55+.53*step(.02,min(tile.x,tile.y));
   }
  }
 }
 vec3 rgb=col*lamp*steel*tint;
 rgb+=tint*vec3(.18)*exp(-1.2*abs(p.y-1.27))*smoothstep(3.,4.5,x);
 rgb+=col*.44*exp(-.35*length(p-subject-vec3(0.,1.,0.)));
 if (floor_y>0.) {
  float damp=.12+grain.g*grain.b*.7;
  rgb+=tint*damp*(.46*pool+.13*exp(-.8*x));
  rgb*=(1.-smoothstep(3.2,4.65,x))*.75+.25;
  rgb*=shad;
  if(abs(cut_side)>.5){
    rgb+=vec3(.68,.029,.01)*step(-.24,p.x*cut_side)*(.34+.38*step(.73,fract(.8*(p.x+p.z))));
    if(abs(p.x*cut_side+.24)<.054)rgb=vec3(1.,.88,.62);
  }
  rgb+=vec3(.78,.028,.012)*step(0.,warning-.05)*step(0.,1.16-abs(p.x-lane))*(.32+.3*grain.b+.32*step(1.09,abs(p.x-lane)));
 }
 if (menu>.5) {
  vec2 d=p.xy-vec2(2.35,3.55);
  float glow=exp(-.135*dot(d,d));
  float red=exp(-.42*abs(p.x-1.25));
  rgb=col*vec3(.24,.32,.35)*steel*(.25+grain.g*.3);
  rgb+=vec3(.84,.065,.018)*glow*(.35+.9*grain.g)*(.22+col.r);
  rgb+=vec3(.35,.045,.009)*red*grain.g;
  if (floor_y>0.) {
   float spec=exp(-abs(p.x-1.24)*1.7)*(.3+grain.b);
   float spot=exp(-.62*dot((p.xz-subject.xz)*vec2(.96,1.5),(p.xz-subject.xz)*vec2(.96,1.5)));
   rgb=col*(.14+vec3(1.,.85,.65)*spot)*(.26+grain.b)+vec3(1.,.09,.014)*spec*grain.g;
   rgb*=1.-.86*exp(-5.*abs(p.x-subject.x-.11*p.z))*step(0.,p.z);
   rgb*=shad;
  if(abs(cut_side)>.5){
    rgb+=vec3(.68,.029,.01)*step(-.24,p.x*cut_side)*(.34+.38*step(.73,fract(.8*(p.x+p.z))));
    if(abs(p.x*cut_side+.24)<.054)rgb=vec3(1.,.88,.62);
  }
  }
  fog=vec3(.038,.04,.047);
 }
 if (UV.x>.5) {rgb=COLOR.rgb; if (UV.x>1.5) rgb=mix(rgb,alarm,warning)*(1.-breaker*.99);}
 if (UV.y>.5) rgb*=.24;
 rgb=mix(rgb,fog,1.-exp(-.0014*dist*dist));
 ALBEDO=mix(rgb*(1.-outage),COLOR.rgb*(.84+.13*grain.g),finish);
}
