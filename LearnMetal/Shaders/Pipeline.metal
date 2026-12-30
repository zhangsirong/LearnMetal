#include "Common.h"

fragment float4 sobel(Screen in [[stage_in]], texture2d<float> source [[texture(0)]]) {
    if (in.uv.x < .5)
        return source.sample(linearClamp, in.uv);
    float2 g = 0;
    for (int x = -1; x <= 1; x++)
        for (int y = -1; y <= 1; y++) {
            float3 c = source.sample(linearClamp, in.uv + float2(x, y) / float(source.get_width())).rgb;
            g += dot(c, float3(.299, .587, .114)) * float2(x * (2 - abs(y)), y * (2 - abs(x)));
        }
    return float4(float3(.04, .09, .15) + float3(.28, .91, .8) * length(g), 1);
}

inline Raster flatVertex(float2 p, float4 c) {
    return {float4(p, 0, 1), float3(0), float3(0, 0, 1), c, float2(0)};
}

vertex Raster waveform(uint i [[vertex_id]],
                       device const float2 *points [[buffer(0)]],
                       constant Uniforms &u [[buffer(1)]],
                       device const float4 *colors [[buffer(2)]]) {
    return flatVertex(points[i], colors[i] * u.tint);
}

vertex Raster sharedTransform(uint i [[vertex_id]],
                              device const Vertex *v [[buffer(0)]],
                              constant Uniforms &u [[buffer(1)]],
                              constant float4x4 &shared [[buffer(2)]]) {
    return flatVertex((u.model * shared * float4(v[i].position, 1)).xy, u.tint);
}

fragment float4 stripes(Raster in [[stage_in]]) {
    float stripe = step(.42f, fract((in.position.x - in.position.y) / 14.f));
    return mix(in.color, float4(1, .43, .22, 1), .45 + .55 * stripe);
}

vertex Raster houses(uint id [[vertex_id]], constant float2 *centers [[buffer(0)]]) {
    const float2 corners[] = {
        {-1, -1}, {1, -1}, {1, .4}, {1, .4}, {-1, .4}, {-1, -1}, {-1.2, .4}, {1.2, .4}, {0, 1.4}};
    uint i = id / 9, j = id % 9;
    return flatVertex(centers[i] + .19 * corners[j],
                      j >= 6 ? float4(1, .38 + .045 * i, .24, 1) : float4(.12 + i * .07, .75, .86, 1));
}

vertex Raster pinwheels(uint id [[vertex_id]],
                        uint instance [[instance_id]],
                        device const Vertex *v [[buffer(0)]],
                        constant Uniforms &u [[buffer(1)]],
                        constant float4 *items [[buffer(2)]]) {
    float4 data = items[instance];
    float a = u.params.y * (1 + data.w * 3) + data.w * 6;
    float2 dir = float2(cos(a), sin(a));
    float2 p = float2x2(dir, float2(-dir.y, dir.x)) * v[id].position.xy;
    return flatVertex(data.xy + p * data.z,
                      mix(float4(.1, .88, .93, 1), float4(1, .63, .24, 1), data.w));
}

fragment float4 compareSamples(Screen in [[stage_in]],
                               texture2d<float> single [[texture(0)]],
                               texture2d<float> multi [[texture(1)]]) {
    return in.uv.x < .5 ? single.sample(nearestClamp, in.uv) : multi.sample(nearestClamp, in.uv);
}

struct Sheet {
    float4 color;
    float weight;
};

Sheet sheet(float2 uv, float index) {
    float i = uv.x < .5 ? index : 2 - index;
    float2 p = float2(fract(uv.x * 2), uv.y) - .5;
    float a = i * 2.094395;
    p = float2x2(float2(cos(a), -sin(a)), float2(sin(a), cos(a))) * p;
    if (length((p - float2(0, .112)) / float2(.29, .23)) > 1)
        discard_fragment();
    float3 c = i < .5 ? float3(.12, .9, 1) : i < 1.5 ? float3(1, .24, .18) : float3(1, .81, .08);
    float depth = .3 + .12 * i + .22 * p.x;
    return {float4(c, .66), clamp(pow(1 - depth, 3.f) * 8, .1f, 4.f)};
}

fragment float4 over(Screen in [[stage_in]], constant Uniforms &u [[buffer(1)]]) {
    return sheet(in.uv, u.params.x).color;
}

struct Accumulation {
    float4 sum [[color(0)]];
    float reveal [[color(1)]];
};

fragment Accumulation accumulate(Screen in [[stage_in]], constant Uniforms &u [[buffer(1)]]) {
    Sheet layer = sheet(in.uv, u.params.x);
    return {float4(layer.color.rgb, 1) * layer.color.a * layer.weight, layer.color.a};
}

fragment float4 composite(Screen in [[stage_in]],
                          texture2d<float> sums [[texture(0)]],
                          texture2d<float> transmittance [[texture(1)]]) {
    float4 v = sums.sample(nearestClamp, in.uv);
    return float4(mix(v.rgb / max(v.a, .0001f),
                      float3(.04, .08, .15),
                      transmittance.sample(nearestClamp, in.uv).r),
                  1);
}

vertex Raster skin(uint id [[vertex_id]],
                   device const Vertex *points [[buffer(0)]],
                   constant Uniforms &u [[buffer(1)]]) {
    float3 v = points[id].position;
    float4 p = float4(v.xy, 0, 1);
    float3 c = mix(float3(.1, .87, .83), float3(1, .58, .17), v.z);
    return flatVertex(mix(u.vp * p, u.model * p, v.z).xy, float4(c * (1 + v.y * .74 - u.params.x), 1));
}
