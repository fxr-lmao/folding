shader_type canvas_item;
render_mode unshaded;
uniform sampler2D tex : repeat_enable,filter_linear;
uniform float menu;
uniform float alert;
uniform float injury;
uniform vec3 danger;
uniform float dim;
uniform float motion;
void fragment(){
 vec2 uv=UV-0.5;
 float d=dot(uv,uv);
 float grain=texture(tex,FRAGCOORD.xy/512.+floor(TIME*9.*motion)*.372).r;
 float v=smoothstep(.095,.56,d);
 float shade=max(menu*(1.-smoothstep(.31,.66,UV.x))*.84,v*.8);
 vec3 col=vec3(.026,.03,.039);
 float red=alert*smoothstep(.08,.59,d);
 col=mix(col,danger*.7,red);
 float edge=abs(grain-.5);
 float a=min(.96,shade+red+.16*edge);
 col+=step(.5,grain)*edge*.082/(a+.1);
 float tear=injury*smoothstep(.02,.34,d+.036*grain);
 col=mix(col,vec3(.95,.099,.04),tear);
 a=max(a,tear);
 COLOR=vec4(mix(col,vec3(.024,.028,.031),dim),mix(a,1.,dim));
}
