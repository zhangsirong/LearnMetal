#include "Common.h"

// Gloss
fragment float4 gloss(Screen in [[stage_in]], constant Uniforms &u [[buffer(1)]]) {
    float2 uv = float2(in.uv.x, 1 - in.uv.y);
    float time = u.params.y;
    float2 q = (float2(fract(2.0 * uv.x) * .5, uv.y) - float2(.25, .5)) * 4.55;
    float z = 1.0 - dot(q, q);
    float3 c = mix(float3(.026, .05, .1), float3(.14, .23, .33), uv.y);
    if (z > 0.0) {
        float3 N = float3(q, sqrt(z)), V = float3(0, 0, 1),
               L = normalize(float3(sin(time * 1.6), .68, 1.0));
        float phong = max(dot(reflect(-L, N), V), 0.0);
        float blinn = max(dot(normalize(L + V), N), 0.0);
        c = float3(.03, .46, .62) * (.14 + .86 * max(dot(N, L), 0.0));
        c += pow(uv.x < .5 ? phong : blinn, 32.0) * float3(1, .91, .72);
    }
    return float4(c, 1);
}

// Gamma
float3 decode(float3 c) {
    return select(pow((c + .055) / 1.055, float3(2.4)), c / 12.92, c <= float3(.04045));
}

float3 encode(float3 c) {
    return select(1.055 * pow(c, float3(1.0 / 2.4)) - .055, c * 12.92, c <= float3(.0031308));
}

fragment float4 gammaBands(Screen in [[stage_in]], constant Uniforms &u [[buffer(1)]]) {
    float2 uv = float2(in.uv.x, 1 - in.uv.y);
    float y = fract(2.0 * uv.y);
    float3 c = y < .33 ? float3(.22, .78, 1) : y < .66 ? float3(1, .52, .2) : float3(1);
    float light = (floor(16.0 * uv.x) + .5) / 16.0;
    float3 result = uv.y > .5 ? c * light : encode(decode(c) * light);
    if (y < .07 || y > .93)
        result = float3(.032, .062, .12);
    return float4(result, 1);
}

// Brick
float2 marchUV(texture2d<float> brick, float2 p, float3 viewTS) {
    float2 stepUV = .075 * viewTS.xy / viewTS.z / 32.0;
    float depth = 0.0;
    for (int i = 0; i < 32; i++) {
        if (depth >= 1.0 - brick.sample(linearRepeat, p).a)
            break;
        p -= stepUV;
        depth += 1.0 / 32.0;
    }
    return p;
}

fragment float4 brickWall(Screen in [[stage_in]],
                          constant Uniforms &u [[buffer(1)]],
                          texture2d<float> brick [[texture(0)]]) {
    float2 uv = float2(in.uv.x, 1 - in.uv.y);
    float time = u.params.y;
    float parallax = u.params.x == 47;
    float2 q = float2(fract(uv.x * 2.0) * .5, uv.y) - float2(.25, .5);
    float angle = parallax * (.79 + .29 * sin(time));
    float3 T = float3(cos(angle), 0, -sin(angle)), B = float3(0, 1, 0);
    float3x3 worldToTangent = transpose(float3x3(T, B, cross(T, B)));
    float2 p = (q + .5) * 2.1;
    float3 light = normalize(worldToTangent * float3(.46 * sin(time * 2.8) - q.x, .31 - q.y, .58));
    if (parallax > .5 && uv.x > .5)
        p = marchUV(brick, p, worldToTangent * float3(0, 0, 1));
    float4 tex = brick.sample(linearRepeat, p);
    float3 n = uv.x < .5 && parallax < .5 ? float3(0, 0, 1) : normalize(tex.rgb * 2.0 - 1.0);
    float3 c = mix(float3(.28, .33, .38), float3(.96, .42, .23), smoothstep(.04, .42, tex.a));
    c *= .28 + .78 * max(dot(n, light), 0.0);
    if (abs(uv.x - .5) < .004)
        c = float3(.04, .08, .14);
    return float4(c, 1);
}

// BRDF
constant float pi = 3.14159265;

float geometry(float nd, float k) {
    return nd / (nd * (1.0 - k) + k);
}

float3 direct(float3 n, float3 l, float3 base, float metal, float rough) {
    float3 v = float3(0, 0, 1), h = normalize(v + l);
    float nv = max(n.z, .001), nl = max(dot(n, l), 0.0), nh = max(dot(n, h), 0.0);
    float a = rough * rough, d = nh * nh * (a * a - 1.0) + 1.0;
    float D = a * a / (pi * d * d);
    float k = (rough + 1.0) * (rough + 1.0) / 8.0;
    float G = geometry(nv, k) * geometry(nl, k);
    float3 f0 = mix(float3(.04), base, metal);
    float3 F = f0 + (1.0 - f0) * pow(1.0 - h.z, 5.0);
    float3 spec = D * G * F / max(.0001, 4.0 * nv * nl);
    return ((1.0 - F) * (1.0 - metal) * base / pi + spec) * nl;
}

fragment float4 microfacet(Screen in [[stage_in]], constant Uniforms &u [[buffer(1)]]) {
    float2 uv = float2(in.uv.x, 1 - in.uv.y);
    float time = u.params.y;
    float pairMode = u.params.x == 53;
    bool pair = pairMode > .5;
    float2 cell = floor(uv * 5.0);
    float2 q =
        pair ? float2(fract(uv.x * 2.0) - .5, (uv.y - .5) * 2.0) * 2.27 : (fract(uv * 5.0) - .5) * 2.37;
    float r2 = dot(q, q);
    float3 c = mix(float3(.003, .008, .022), float3(.035, .054, .081), uv.y);
    if (r2 < 1.0) {
        float3 n = float3(q, sqrt(1.0 - r2));
        float3 base = pair ? (uv.x < .5 ? float3(.04, .42, .48) : float3(.97, .47, .094))
                           : float3(.81, .18, .065);
        float metal = pair ? step(.5, uv.x) : cell.y * .25;
        float rough = pair ? .29 : .12 + cell.x * .21;
        c = base * .046;
        for (int i = 0; i < 2; i++) {
            float3 delta = float3(i == 0 ? -1.1 : 1.1, .76 + .45 * sin(time * 2.0 + float(i)), 1.4) -
                           float3(uv - .5, 0);
            float3 radiance = (i == 0 ? float3(17, 18, 20) : float3(16, 12, 9)) / dot(delta, delta);
            c += radiance * direct(n, normalize(delta), base, metal, rough);
        }
    }
    return float4(pow(c / (1.0 + c), float3(1.0 / 2.2)), 1);
}

// Sky
fragment float4 sky(Screen in [[stage_in]],
                    constant Uniforms &u [[buffer(1)]],
                    texturecube<float> sky [[texture(0)]]) {
    float2 uv = float2(in.uv.x, 1 - in.uv.y);
    float time = u.params.y;
    float2 pos = uv * 2. - 1.;
    float r2 = dot(pos, pos);
    float3 ray = normalize(float3(pos, -1.55));
    if (r2 < .43) {
        float3 normal = normalize(float3(pos, sqrt(.43 - r2)));
        ray = reflect(ray, normal);
    }
    float a = time * .35;
    ray.xz = float2x2(cos(a), sin(a), -sin(a), cos(a)) * ray.xz;
    float3 linear = sky.sample(linearClamp, ray).rgb;
    return float4(pow(linear / (linear + .65), float3(.4545)), 1);
}

// IBL
fragment float4 illustrateIBL(Screen in [[stage_in]],
                              constant Uniforms &u [[buffer(1)]],
                              texturecube<float> sky [[texture(0)]],
                              texturecube<float> diffuseMap [[texture(1)]],
                              texturecube<float> prefilter [[texture(2)]],
                              texture2d<float> brdf [[texture(3)]]) {
    float2 uv = float2(in.uv.x, 1 - in.uv.y);
    float specular = u.params.x == 55;
    constexpr sampler lod(filter::linear, mip_filter::linear);
    float2 p = uv * 2.0 - 1.0;
    float3 c = sky.sample(linearClamp, normalize(float3(p, -1.35))).rgb;
    bool glossy = specular > .5;
    float2 q = glossy ? float2(fract(uv.x * 3.0) * 2.0 - 1.0, p.y * 3.0) * 1.06 : p * 1.49;
    if (dot(q, q) < 1.0) {
        float3 n = float3(q, sqrt(1.0 - dot(q, q)));
        float3 base = glossy ? float3(.96, .65, .27) : float3(.89, .87, .8);
        float metal = glossy ? .94 : 0.0;
        float rough = glossy ? .04 + floor(uv.x * 3.0) * .39 : .65;
        float3 f0 = mix(float3(.04), base, metal);
        float3 F = f0 + (max(float3(1.0 - rough), f0) - f0) * pow(1.0 - n.z, 5.0);
        c = (1.0 - F) * (1.0 - metal) * base * diffuseMap.sample(linearClamp, n).rgb;
        if (glossy) {
            float3 R = reflect(float3(0, 0, -1), n);
            float3 env = prefilter.sample(lod, R, level(rough * 5.0)).rgb;
            float2 coeff = brdf.sample(linearClamp, float2(n.z, rough)).rg;
            c += env * (f0 * coeff.x + coeff.y);
        }
    }
    return float4(pow(c / (1.0 + c), float3(1.0 / 2.2)), 1);
}
