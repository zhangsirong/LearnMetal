#pragma once
#include <metal_stdlib>
using namespace metal;
struct Vertex {
    float3 position, normal;
    float4 color;
    float2 uv;
};

struct Uniforms {
    float4x4 vp, model;
    float4 tint, params, eye, extra;
};

struct Raster {
    float4 position [[position]];
    float3 world, normal;
    float4 color;
    float2 uv;
};

struct Screen {
    float4 position [[position]];
    float2 uv;
};

constexpr sampler linearClamp(filter::linear, address::clamp_to_edge);
constexpr sampler linearRepeat(filter::linear, address::repeat);
constexpr sampler nearestClamp(filter::nearest, address::clamp_to_edge);
