#version 330 core

in vec3 vColor;
out vec4 FragColor;

uniform float uTime;
uniform float uIntensity;

void main()
{
    // Базова пульсація яскравості (крок 3 методички)
    float pulse = 0.70 + 0.30 * sin(uTime * 2.0);

    // Самостійна модифікація, варіант A:
    // кожен канал кольору отримує власну фазу, що залежить від vColor і uTime,
    // тому відтінки "пливуть" по трикутнику.
    vec3 shifted = 0.5 + 0.5 * vec3(
        sin(uTime * 1.0 + vColor.r * 6.2831),
        sin(uTime * 1.3 + vColor.g * 6.2831),
        sin(uTime * 1.7 + vColor.b * 6.2831)
    );
    vec3 mixedColor = mix(vColor, shifted, 0.35);

    // Самостійна модифікація, варіант B:
    // smoothstep створює короткий періодичний спалах (раз на 2.5 с).
    float phase = fract(uTime * 0.4);
    float flash = smoothstep(0.0, 0.08, phase) * (1.0 - smoothstep(0.08, 0.35, phase));

    vec3 animatedColor = mixedColor * pulse * uIntensity + vec3(0.30) * flash * uIntensity;
    FragColor = vec4(clamp(animatedColor, 0.0, 1.0), 1.0);
}
