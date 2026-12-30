#include "Common.h"

vertex Raster transform(uint id [[vertex_id]],
                        const device Vertex *points [[buffer(0)]],
                        constant Uniforms &u [[buffer(1)]]) {
    Vertex v = points[id];
    float4 world = u.model * float4(v.position, 1);
    float3 n = normalize((u.model * float4(v.normal, 0)).xyz);
    return {u.vp * world, world.xyz, n, v.color * u.tint, v.uv};
}

fragment float4 pigment(Raster in [[stage_in]]) {
    return in.color;
}

fragment float4 solid(Raster in [[stage_in]], constant Uniforms &u [[buffer(1)]]) {
    float3 n = normalize(in.normal);
    float light = .36 + .64 * saturate(dot(n, normalize(float3(-.45, .85, .64))));
    return float4(mix(in.color.rgb * light, .5 * n + .5, u.params.z), in.color.a);
}

// 单个大三角形覆盖整个目标；uv 从左上角向下增长。
vertex Screen fullscreen(uint id [[vertex_id]]) {
    float2 p = float2((id << 1) & 2, id & 2);
    return {float4(p * float2(2, -2) + float2(-1, 1), 0, 1), p};
}

fragment float4 copyColor(Screen in [[stage_in]], texture2d<float> image [[texture(0)]]) {
    return image.sample(linearClamp, in.uv);
}
