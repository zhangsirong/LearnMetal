#include "Common.h"

// Neon
fragment float4 neon(Screen in [[stage_in]], constant Uniforms &u [[buffer(1)]]) {
    float2 uv = float2(in.uv.x, 1 - in.uv.y);
    float time = u.params.y;
    float2 p = 2.0 * uv - 1.0;
    float r = length(p);
    float3 c = float3(.003, .009, .023);
    c += float3(.02, 1.7, 4.5) * exp(-75.0 * abs(r - .71));
    c += float3(5.0, 1.6, .035) * exp(-23.0 * abs(r - .46));
    for (int i = 0; i < 8; i++) {
        float a = float(i) * .785398 + time;
        float2 q = p - .71 * float2(cos(a), sin(a));
        c += float3(3.0, .16, .48) * smoothstep(.067, .07, .11 - length(q));
    }
    c += float3(.32, 3, 2.2) * max(0.0, 1.0 - 4.0 * r);
    return float4(c, 1);
}

// Tone
fragment float4 toneMap(Screen in [[stage_in]],
                        constant Uniforms &u [[buffer(1)]],
                        texture2d<float> scene [[texture(0)]],
                        texture2d<float> glow [[texture(1)]]) {
    float2 uv = in.uv;
    float mode = u.params.x;
    float3 c = scene.sample(linearClamp, uv).rgb;
    if (uv.x > .5 && mode > 0.0)
        c += glow.sample(linearClamp, uv).rgb * (mode == 1.0 ? .72 : .24);
    if (uv.x > .5 || mode > 0.0)
        c = 1.0 - exp(-c * .82);
    if (abs(uv.x - .5) < .003)
        c = float3(.1);
    return float4(pow(c, float3(1.0 / 2.2)), 1);
}

// Blur
float3 sampleLight(texture2d<float> source, float3 axis, float2 p) {
    float3 c = source.sample(linearClamp, p).rgb;
    return axis.z > .5 ? c * smoothstep(.85, 1.5, max(c.r, max(c.g, c.b))) : c;
}

fragment float4 filterBright(Screen in [[stage_in]],
                             constant Uniforms &u [[buffer(1)]],
                             texture2d<float> source [[texture(0)]]) {
    float2 uv = in.uv;
    float3 axis = u.params.xyz;
    float3 sum = float3(0);
    if (axis.x * axis.y > .5) {
        // 3×3 帐篷核，中心权重 4，边缘 2，四角 1。
        float2 texel = 1.0 / float2(source.get_width());
        for (int x = -1; x <= 1; x++)
            for (int y = -1; y <= 1; y++) {
                sum += sampleLight(source, axis, uv + texel * float2(x, y)) *
                       float((2 - abs(x)) * (2 - abs(y))) / 16.0;
            }
    } else {
        float weight = 0.0;
        for (int i = -7; i <= 7; i++) {
            float w = exp(-float(i * i) / 21.0);
            sum += w * sampleLight(source, axis, uv + float(i) * axis.xy / 112.0);
            weight += w;
        }
        sum /= weight;
    }
    return float4(sum, 1);
}

// Deferred
fragment float4 deferredLight(Screen in [[stage_in]],
                              constant Uniforms &u [[buffer(1)]],
                              texture2d<float> colors [[texture(0)]],
                              texture2d<float> normals [[texture(1)]],
                              texture2d<float> positions [[texture(2)]]) {
    float2 uv = in.uv;
    float time = u.params.y;
    float4x4 view = u.vp;
    bool preview = uv.x < 1.0 / 3.0;
    float2 p = preview ? fract(uv * 3.0) : uv - float2(.16, 0);
    float3 c = colors.sample(linearClamp, p).rgb, n = normals.sample(linearClamp, p).rgb,
           P = positions.sample(linearClamp, p).rgb;
    if (preview) {
        c = uv.y < .333 ? c : uv.y < .666 ? n * .5 + .5 : P * .095 + float3(.5, .5, 1);
        if (fract(3.0 * uv.y) < .018 || uv.x > .327)
            c = float3(.025);
    } else {
        float3 light = float3(.12);
        for (int i = 0; i < 14; i++) {
            float a = float(i) * 2.4 + time;
            float2 xz = (.6 + .21 * float(i)) * float2(cos(a), sin(a));
            float3 L = (view * float4(xz.x, 1.75, xz.y, 1)).xyz - P;
            float3 tint = .58 + .52 * cos(float3(0, 2, 4) + float(i) * 1.89);
            light += tint * max(0.0, dot(normalize(L), n)) / (.3 + dot(L, L));
        }
        c *= light;
    }
    return float4(c, 1);
}

// Occlusion
fragment float4 occlusion(Screen in [[stage_in]],
                          constant Uniforms &u [[buffer(1)]],
                          texture2d<float> colors [[texture(0)]],
                          texture2d<float> normals [[texture(1)]],
                          texture2d<float> positions [[texture(2)]]) {
    float2 uv = in.uv;
    float4x4 projection = u.vp;
    float3 P = positions.sample(nearestClamp, uv).rgb, n = normals.sample(nearestClamp, uv).rgb;
    if (P.z >= 0.0) {
        return float4(.1, .16, .22, 1);
    }
    float3 t = normalize(cross(n, abs(n.x) < .85 ? float3(1, 0, 0) : float3(0, 1, 0)));
    float3x3 basis = float3x3(t, cross(n, t), n);
    float blocked = 0.0;
    for (int i = 0; i < 32; i++) {
        float angle = 2.4 * float(i), z = (float(i) + .5) / 32.0;
        float3 ray = float3(sqrt(1.0 - z * z) * float2(cos(angle), sin(angle)), z);
        float3 Q = P + basis * ray * (.12 + .5 * fract(float(i) * .37));
        float4 projected = projection * float4(Q, 1);
        float2 uvQ = .5 + float2(.5, -.5) * projected.xy / projected.w;
        if (any(abs(uvQ - .5) > float2(.5)))
            continue;
        float depth = positions.sample(nearestClamp, uvQ).z;
        blocked += step(Q.z + .022, depth) * (1.0 - smoothstep(.54, 1.1, abs(depth - P.z)));
    }
    float ao = max(.06, 1.0 - 1.5 * blocked / 32.0);
    float3 color = colors.sample(linearClamp, uv).rgb;
    return float4(uv.x < .5 ? float3(ao) : color * (.68 * ao + .36 * max(n.z, 0.0)), 1);
}

struct GBuffer {
    float4 color [[color(0)]];
    float4 normal [[color(1)]];
    float4 position [[color(2)]];
};

fragment GBuffer geometryPass(Raster in [[stage_in]], constant float4x4 &view [[buffer(2)]]) {
    return {
        in.color, float4(normalize((view * float4(in.normal, 0)).xyz), 1), view * float4(in.world, 1)};
}

fragment float4 upsample(Screen in [[stage_in]],
                         texture2d<float> small [[texture(0)]],
                         texture2d<float> original [[texture(1)]]) {
    float3 c = 0;
    for (int i = -1; i <= 1; i++)
        for (int j = -1; j <= 1; j++) {
            float2 uv = in.uv + float2(i, j) / float(small.get_width());
            c += small.sample(linearClamp, uv).rgb * float((2 - abs(i)) * (2 - abs(j))) / 16.f;
        }
    return float4(c + original.sample(linearClamp, in.uv).rgb, 1);
}
