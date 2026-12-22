varying mediump vec2 var_texcoord0;

uniform lowp sampler2D tex0;
uniform vec4 vignette_color;
uniform vec4 vignette_params;

void main()
{
	vec2 uv = var_texcoord0.xy;
	float dist =  distance(uv, vec2(0.5)) * vignette_params.x;
	float vignette = smoothstep(0.9, 0.01, dist);
	vignette = mix(1.0, vignette, vignette_color.w);

	vec4 color = texture2D(tex0, uv);

	gl_FragColor = vec4(mix(vignette_color.rgb, color.rgb, vignette),
			vignette_color.w);
}
