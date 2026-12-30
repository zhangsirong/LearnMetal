#include "Common.h"

constexpr sampler mipClamp(filter::linear, mip_filter::linear, address::clamp_to_edge);

fragment float4 textured(Raster in [[stage_in]],
                         constant Uniforms &u [[buffer(1)]],
                         texture2d<float> wood [[texture(0)]],
                         texture2d<float> face [[texture(1)]]) {
    int lesson = int(u.params.x);
    float2 uv = in.uv;
    if (lesson == 10)
        uv = float2(uv.x * 2, uv.y * 2 - 1);
    float3 a = wood.sample(mipClamp, uv).rgb;
    if (lesson == 8)
        return float4(a * in.color.rgb, 1);
    float3 b = lesson == 10 ? face.sample(linearRepeat, uv).rgb : face.sample(mipClamp, uv).rgb;
    return float4(mix(a, b, lesson == 10 ? .45f : u.params.y), 1);
}

struct Material {
    float3 base, specular;
    float power;
};

float3 phong(Material m, float3 n, float3 v, float3 l) {
    float diffuse = saturate(dot(n, l));
    float spec = pow(saturate(dot(reflect(-l, n), v)), m.power);
    return diffuse * m.base + spec * m.specular;
}

float attenuation(float3 delta) {
    float d = length(delta);
    return 1 / (1 + .09 * d + .032 * d * d);
}

fragment float4 lightScene(Raster in [[stage_in]],
                           constant Uniforms &u [[buffer(1)]],
                           constant float4 *lamps [[buffer(2)]],
                           texture2d<float> albedo [[texture(0)]],
                           texture2d<float> spec [[texture(1)]],
                           texture2d<float> emission [[texture(2)]]) {
    int id = int(u.params.x);
    float3 n = normalize(in.normal), v = normalize(u.eye.xyz - in.world);
    Material m = {float3(1, .5, .31), float3(.5), 32};
    if (id == 18)
        return float4(m.base * u.tint.rgb, 1);
    if (id == 20)
        m = {float3(.85, .32, .18), float3(.92, .8, .7), 64};
    if (id >= 21) {
        m.base = albedo.sample(mipClamp, in.uv).rgb;
        m.specular = spec.sample(mipClamp, in.uv).rgb;
    }
    float3 c = 0;
    if (id <= 22 || id == 24) {
        float3 d = u.extra.xyz - in.world;
        c = (.17 * m.base + phong(m, n, v, normalize(d))) * u.tint.rgb;
        if (id == 24)
            c *= attenuation(d);
        if (id == 22)
            c = .35 * c + emission.sample(mipClamp, in.uv * .32 + .34).rgb;
    }
    if (id == 23 || id >= 26) {
        float3 l = normalize(float3(.2, 1, .3));
        c = (.23 * m.base + .72 * phong(m, n, v, l)) * (id == 27 ? float3(1, .65, .4) : float3(1));
    }
    if (id >= 26) {
        for (int j = 0; j < 4; j++) {
            float3 d = lamps[j].xyz - in.world;
            c += lamps[4 + j].rgb * attenuation(d) * (.08 * m.base + phong(m, n, v, normalize(d)));
        }
    }
    if (id >= 25) {
        float3 front = id == 27 ? normalize(-u.eye.xyz) : float3(0, 0, -1);
        float cone = smoothstep(cos(.21f), cos(.115f), dot(-v, front));
        c += cone * attenuation(u.eye.xyz - in.world) * phong(m, n, v, v);
        if (id == 25)
            c += .11 * m.base;
    }
    return float4(c, 1);
}
