#include "Common.h"

struct DistanceDepth {
    float value [[depth(any)]];
};

fragment DistanceDepth radialDepth(Raster in [[stage_in]], constant Uniforms &u [[buffer(1)]]) {
    return {distance(in.world, u.extra.xyz) / 16};
}

fragment float4 pointShadow(Raster in [[stage_in]],
                            constant Uniforms &u [[buffer(1)]],
                            depthcube<float> map [[texture(0)]]) {
    float3 l = u.extra.xyz - in.world;
    float visible = step(length(l) - .035, map.sample(nearestClamp, -l) * 16);
    float light = visible * 1.4 / (1 + .06 * dot(l, l)) * saturate(dot(in.normal, normalize(l)));
    return float4(in.color.rgb * (.28 + .82 * light), 1);
}

float pcf(float4 clip, depth2d<float> map) {
    float3 s = clip.xyz / clip.w;
    if (any(abs(s.xy) > 1))
        return 1;
    float2 uv = .5 + s.xy * float2(.5, -.5);
    float lit = 0;
    for (int x = -1; x <= 1; x++)
        for (int y = -1; y <= 1; y++) {
            float z = map.sample(nearestClamp, uv + float2(x, y) / float(map.get_width()));
            lit += step(s.z - .002, z);
        }
    return lit / 9;
}

fragment float4 directionalShadow(Raster in [[stage_in]],
                                  constant Uniforms &u [[buffer(1)]],
                                  constant float4x4 *vp [[buffer(2)]],
                                  depth2d<float> nearMap [[texture(0)]],
                                  depth2d<float> farMap [[texture(1)]]) {
    bool cascaded = u.params.x == 74;
    float3 forward = normalize(float3(0, .55, 0) - u.eye.xyz);
    bool farZone = cascaded && dot(in.world - u.eye.xyz, forward) > 6.65;
    float4 world = float4(in.world, 1);
    float visible = farZone ? pcf(vp[1] * world, farMap) : pcf(vp[0] * world, nearMap);
    float3 tint = in.color.rgb;
    if (cascaded)
        tint *= farZone ? float3(.65, .89, 1.2) : float3(1.15, .94, .73);
    return float4(tint * (.28 + .82 * visible * saturate(dot(in.normal, normalize(u.extra.xyz)))), 1);
}
