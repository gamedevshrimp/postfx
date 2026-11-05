varying mediump vec2 var_texcoord0;
uniform lowp sampler2D tex0;

void main()
{
	vec4 color = texture2D(tex0, var_texcoord0.xy);
	float gray = dot(color.rgb,vec3(0.299, 0.587, 0.114));

	gl_FragColor = vec4(vec3(gray),color.a);
}