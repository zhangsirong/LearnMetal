#include "Common.h"

float heightAt(int x, int y) {
    float u = (x + 256 + ((y + 256) / 32 % 2) * 32) % 64 - 31.5, v = (y + 256) % 32 - 15.5;
    float edge = min(32 - abs(u), 16 - abs(v));
    return saturate((edge - 1) / 4) * (.9 + .036 * cos(u) * sin(v * .6));
}

kernel void brickNormals(texture2d<float, access::write> dest [[texture(0)]],
                         uint2 p [[thread_position_in_grid]]) {
    int x = p.x, y = p.y;
    float3 n = normalize(
        float3(heightAt(x - 1, y) - heightAt(x + 1, y), heightAt(x, y - 1) - heightAt(x, y + 1), .45));
    dest.write(float4(.5 * n + .5, heightAt(x, y)), p);
}

float3 direction(uint3 p, uint width) {
    float2 q = (2 * float2(p.xy) + 1) / float(width) - 1;
    float x = q.x, y = q.y;
    float3 faces[] = {{1, -y, -x}, {-1, -y, x}, {x, 1, y}, {x, -1, -y}, {x, -y, 1}, {-x, -y, -1}};
    return normalize(faces[p.z]);
}

kernel void paintSky(texturecube<float, access::write> sky [[texture(0)]],
                     uint3 p [[thread_position_in_grid]]) {
    float3 d = direction(p, sky.get_width());
    float az = atan2(d.x, d.z), ridge = .09 + .05 * sin(8 * az) + .027 * cos(17 * az);
    float3 c;
    if (d.y < -.1) {
        float tile = fmod(floor(3 * d.x / d.y) + floor(3 * d.z / d.y), 2.f);
        c = tile == 0 ? float3(.072, .13, .18) : float3(.025, .047, .085);
    } else if (d.y < ridge)
        c = float3(.13 + ridge, .08, .09);
    else {
        c = mix(float3(.065, .27, .75), float3(2.8, .74, .21), pow(1 - d.y, 4.f));
        c += float3(18, 12, 6) * pow(saturate(dot(d, normalize(float3(-.4, .38, -1)))), 400.f);
    }
    sky.write(float4(c, 1), p.xy, p.z);
}

// 余弦加权半球与 GGX 重要性采样共用 Hammersley 点列。
constant uint samples = 128;
float3 sampleDirection(uint i, float rough) {
    float x = (float(i) + .5) / samples, a = float(reverse_bits(i)) * 1.46291808e-9;
    float z = rough < 0 ? sqrt(1 - x) : sqrt((1 - x) / (1 + (pow(rough, 4.f) - 1) * x));
    return float3(float2(cos(a), sin(a)) * sqrt(max(0.f, 1 - z * z)), z);
}

kernel void convolveSky(texturecube<float> sky [[texture(0)]],
                        texturecube<float, access::write> result [[texture(1)]],
                        constant float4 &params [[buffer(0)]],
                        uint3 p [[thread_position_in_grid]]) {
    uint level = uint(params.y), w = result.get_width(level);
    if (any(p.xy >= w))
        return;
    float3 n = direction(p, w),
           t = normalize(cross(n, abs(n.x) < .85 ? float3(1, 0, 0) : float3(0, 1, 0)));
    float3x3 basis(t, cross(n, t), n);
    float3 sum = 0;
    float total = 0;
    for (uint i = 0; i < samples; i++) {
        float3 h = basis * sampleDirection(i, params.x);
        float3 l = params.x < 0 ? h : reflect(-n, h);
        float weight = params.x < 0 ? 1 : saturate(dot(n, l));
        sum += sky.sample(linearClamp, l).rgb * weight;
        total += weight;
    }
    result.write(float4(sum / max(total, .0001f), 1), p.xy, p.z, level);
}

kernel void integrateBRDF(texture2d<float, access::write> lut [[texture(0)]],
                          uint2 p [[thread_position_in_grid]]) {
    float2 uv = (float2(p) + .5) / float(lut.get_width());
    float nv = uv.x, k = uv.y * uv.y * .5;
    float3 v = float3(sqrt(1 - nv * nv), 0, nv);
    float2 sum = 0;
    for (uint i = 0; i < samples; i++) {
        float3 h = sampleDirection(i, uv.y), l = reflect(-v, h);
        float nl = saturate(l.z), vh = saturate(dot(v, h));
        if (nl <= 0)
            continue;
        float g = nv / (nv * (1 - k) + k) * nl / (nl * (1 - k) + k);
        float f = pow(1 - vh, 5.f);
        sum += float2(1 - f, f) * g * vh / max(h.z * nv, .0001f);
    }
    lut.write(float4(sum / float(samples), 0, 1), p);
}
