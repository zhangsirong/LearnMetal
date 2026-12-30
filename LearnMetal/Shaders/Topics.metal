#include "Common.h"

// Area
constant float3 center = float3(0, .68, 0);
constant float radius = .68;

float hitSphere(float3 origin, float3 dir) {
    float3 q = origin - center;
    float b = dot(dir, q), d = b * b - dot(q, q) + radius * radius;
    return d < 0.0 ? -1.0 : -b - sqrt(d);
}

fragment float4 areaLight(Screen in [[stage_in]], constant Uniforms &u [[buffer(1)]]) {
    float2 uv = float2(in.uv.x, 1 - in.uv.y);
    float time = u.params.y;
    float3 eye = float3(0, 1.65, 4.2),
           ray = normalize(float3((uv - .5) * float2(1.35, 1.18) - float2(0, .17), -1));
    float3 light = float3(-1.24 * cos(time), 2.74, -.48);
    float t = hitSphere(eye, ray);
    float3 pos, n, base;
    if (t > 0.0) {
        pos = eye + t * ray;
        n = normalize(pos - center);
        base = float3(.91, .23, .065);
    } else if (ray.y < -.001) {
        pos = eye - ray * eye.y / ray.y;
        n = float3(0, 1, 0);
        base = float3(.36, .51, .63) * (.84 + .16 * fmod(floor(pos.x * 2.0) + floor(pos.z * 2.0), 2.0));
    } else {
        float3 q = eye + ray * ((light.y - eye.y) / ray.y) - light;
        return abs(q.x) < .92 && abs(q.z) < .51 ? float4(1, .97, .82, 1) : float4(.048, .082, .15, 1);
    }
    // 在水平矩形上均匀取样，光源余弦和接收面余弦分别计算。
    float sum = 0.0;
    for (int i = 0; i < 8; i++)
        for (int j = 0; j < 8; j++) {
            float3 delta =
                light + float3((float(i) - 3.5) * 1.84 / 8.0, 0, (float(j) - 3.5) * 1.02 / 8.0) - pos;
            float3 L = normalize(delta);
            float block = hitSphere(pos + .002 * n, L);
            if (block > 0.0 && block < length(delta))
                continue;
            sum += max(0.0, dot(n, L)) * max(0.0, L.y) / dot(delta, delta);
        }
    float3 c = base * (.064 + sum * (1.84 * 1.02 / 64.0) * 6.2);
    return float4(pow(c, float3(1.0 / 2.2)), 1);
}

// Frustum
fragment float4 frustum(Screen in [[stage_in]], constant Uniforms &u [[buffer(1)]]) {
    float2 uv = float2(in.uv.x, 1 - in.uv.y);
    float eyeX = u.params.x;
    float2 point = (uv - .5) * float2(6, 12);
    float depth = 5.0 + point.y;
    float edge = max(abs(point.x - eyeX) - depth * .5 * tan(3.14159265 / 6.0), abs(depth - 5.0) - 4.0);
    float3 c = edge < 0.0 ? float3(.065, .26, .36) : float3(.026, .054, .1);
    if (abs(edge) < .028)
        c = float3(.83, .92, 1);
    return float4(c, 1);
}

// Orbit
fragment float4 scanlines(Screen in [[stage_in]],
                          constant Uniforms &u [[buffer(1)]],
                          texture2d<float> scene [[texture(0)]]) {
    float2 uv = in.uv;
    float2 p = uv - .5;
    float3 c = scene.sample(linearClamp, uv).rgb;
    float scan = .93 + .07 * cos(uv.y * 6.283185 * 110.0);
    c += float3(.04, .06, .13) * (1.0 - abs(uv.y - .46));
    return float4(c * (1.12 - dot(p, p) * 1.4) * scan, 1);
}

// Water
fragment float4 water(Screen in [[stage_in]],
                      constant Uniforms &u [[buffer(1)]],
                      texture2d<float> grid [[texture(0)]]) {
    float2 uv = in.uv;
    float h = grid.sample(linearClamp, uv).r;
    float3 n = normalize(float3(h - grid.sample(linearClamp, uv, int2(1, 0)).r,
                                h - grid.sample(linearClamp, uv, int2(0, 1)).r,
                                .055));
    float2 cell = fract((uv + .045 * n.xy) * 15.0);
    float line = 1.0 - smoothstep(.0, .045, min(cell.x, cell.y));
    float3 c =
        mix(float3(.035, .17, .33), float3(.1, .88, .81), clamp(.29 + .62 * n.y + .35 * h, 0.0, 1.0));
    c += .13 * line + .7 * pow(max(dot(n, normalize(float3(-.3, .23, 1))), 0.0), 60.0);
    return float4(c, 1);
}

fragment float4 terrain(Raster in [[stage_in]], constant Uniforms &u [[buffer(1)]]) {
    float light = .34 + .74 * saturate(dot(normalize(in.normal), normalize(float3(-.45, .85, .64))));
    if (u.params.x == 78) {
        float3 bary = float3(in.uv, 1 - in.uv.x - in.uv.y);
        float3 d = smoothstep(float3(0), max(fwidth(bary), float3(.0001)), bary);
        light *= .32 + .68 * min(min(d.x, d.y), d.z);
    }
    return float4(in.color.rgb * light, 1);
}

fragment float4 planet(Raster in [[stage_in]], constant Uniforms &u [[buffer(1)]]) {
    float diffuse = .36 + .64 * saturate(dot(normalize(in.normal), normalize(float3(-.45, .85, .64))));
    return float4(in.color.rgb * mix(diffuse, 1.f, u.params.x), 1);
}

kernel void zeroGrid(texture2d<float, access::write> grid [[texture(0)]],
                     uint2 p [[thread_position_in_grid]]) {
    grid.write(float4(0), p);
}

kernel void advanceGrid(texture2d<float, access::read> src [[texture(0)]],
                        texture2d<float, access::write> dst [[texture(1)]],
                        constant float4 &step [[buffer(0)]],
                        uint2 p [[thread_position_in_grid]]) {
    uint w = src.get_width();
    float2 h = src.read(p).rg;
    float lap = src.read(uint2(max(p.x, 1u) - 1, p.y)).r + src.read(uint2(min(p.x + 1, w - 1), p.y)).r +
                src.read(uint2(p.x, max(p.y, 1u) - 1)).r + src.read(uint2(p.x, min(p.y + 1, w - 1))).r -
                4 * h.x;
    float next = h.x + .993 * (h.x - h.y) + .42 * lap;
    if (uint(step.x) % 26 == 0) {
        float2 d =
            (float2(p) + .5) / float(w) - .5 - float2(.23 * sin(step.x), -.16 * cos(step.x * .31));
        next += .52 * exp(-dot(d, d) * 1600);
    }
    dst.write(float4(next, h.x, 0, 1), p);
}

fragment float4 sprite(Raster in [[stage_in]], texture2d<float> atlas [[texture(0)]]) {
    return in.color * atlas.sample(linearClamp, in.uv);
}

fragment float4 glyph(Raster in [[stage_in]], texture2d<float> atlas [[texture(0)]]) {
    return float4(in.color.rgb, in.color.a * atlas.sample(linearClamp, in.uv).r);
}
