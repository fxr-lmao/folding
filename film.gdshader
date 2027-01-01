shader_type canvas_item;
uniform sampler2D tex : repeat_enable, filter_linear;
void fragment(){
 float g=texture(tex,FRAGCOORD.xy/512.).g;
 vec4 c=COLOR;
 c.rgb*=.88+.13*g;
 c.a*=mix(.68,1.,smoothstep(.01,.22,g));
 COLOR=c;
}
