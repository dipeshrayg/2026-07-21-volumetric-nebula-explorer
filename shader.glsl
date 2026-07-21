precision mediump float;

uniform float u_time;
uniform vec2 u_resolution;
uniform vec3 u_color;
uniform float u_density;

// Hash function for pseudo-random number generation
float hash(vec3 p) {
    p = fract(p * 0.3183099 + 0.1);
    p *= 17.0;
    return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

// 3D noise function using hash
float noise(vec3 p) {
    vec3 i = floor(p);
    vec3 f = fract(p);

    float n000 = hash(i + vec3(0.0, 0.0, 0.0));
    float n100 = hash(i + vec3(1.0, 0.0, 0.0));
    float n010 = hash(i + vec3(0.0, 1.0, 0.0));
    float n110 = hash(i + vec3(1.0, 1.0, 0.0));
    float n001 = hash(i + vec3(0.0, 0.0, 1.0));
    float n101 = hash(i + vec3(1.0, 0.0, 1.0));
    float n011 = hash(i + vec3(0.0, 1.0, 1.0));
    float n111 = hash(i + vec3(1.0, 1.0, 1.0));

    vec3 u = f * f * (3.0 - 2.0 * f);

    return mix(mix(mix(n000, n100, u.x), mix(n010, n110, u.x), u.y), 
               mix(mix(n001, n101, u.x), mix(n011, n111, u.x), u.y), u.z);
}

// Evaluate the nebula density
float nebulaDensity(vec3 p) {
    float d = 0.0;
    float scale = 1.0;

    for (int i = 0; i < 5; i++) {
        d += noise(p * scale) / scale;
        scale *= 2.0;
    }

    return d;
}

// Main raymarching function
float raymarch(vec3 ro, vec3 rd) {
    float totalDensity = 0.0;
    const int steps = 64;
    const float stepSize = 0.05;

    vec3 p = ro;
    for (int i = 0; i < steps; i++) {
        float density = nebulaDensity(p) * u_density;
        totalDensity += density * stepSize;

        // Exit early if density becomes significant
        if (totalDensity > 1.0) {
            break;
        }

        // Advance along the ray
        p += rd * stepSize;
    }

    return totalDensity;
}

void main() {
    // Normalize screen coordinates to [-1, 1]
    vec2 uv = gl_FragCoord.xy / u_resolution;
    uv = uv * 2.0 - 1.0;
    uv.x *= u_resolution.x / u_resolution.y;

    // Camera and ray setup
    vec3 ro = vec3(0.0, 0.0, -2.0); // Ray origin
    vec3 rd = normalize(vec3(uv, 1.0)); // Ray direction

    // Compute nebula density along the ray
    float density = raymarch(ro, rd);

    // Base color modulated by density
    vec3 color = u_color * density;

    // Apply gamma correction
    color = pow(color, vec3(1.0 / 2.2));

    gl_FragColor = vec4(color, 1.0);
}