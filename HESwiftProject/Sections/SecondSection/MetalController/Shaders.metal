//
//  TestMetal.metal
//  HESwiftProject
//
//  Created by HeMeng on 2024/10/12.
//  Copyright © 2024 hemeng. All rights reserved.
//

#include <metal_stdlib>
using namespace metal;

typedef struct
{
    float4 clipSpacePosition [[position]];
    float3 pixelColor;
} RasterizerData;

// 顶点着色器
vertex RasterizerData vertexLearnShader(uint vertexID [[ vertex_id ]], constant vector_float4 *vertexArray [[ buffer(0) ]]) {
    RasterizerData out;
    out.clipSpacePosition = vertexArray[vertexID];
    return out;
}

// 片元着色器
fragment float4 fragmentLearnShader(RasterizerData input [[stage_in]]) {
    // 蓝色
    half4 colorTex = half4(0, 0, 1, 1);
    return float4(colorTex);
}
