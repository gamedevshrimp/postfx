varying mediump vec2 var_texcoord0;

uniform lowp sampler2D tex0;
uniform vec4 vignette_intensity;

void main()
{
	vec2 uv = var_texcoord0.xy;
	float dist = distance(uv, vec2(0.5));
	float vignette = smoothstep(0.9, 0.1, dist);
	vignette = mix(1.0, vignette, vignette_intensity.x);

	vec4 color = texture2D(tex0, uv);
	vec3 vignette_color = vec3(2.0, 0.0, 0.0);

	gl_FragColor = vec4(mix(vignette_color, color.rgb, vignette), 1.0);
}