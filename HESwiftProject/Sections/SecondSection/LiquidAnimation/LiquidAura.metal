//
//  LiquidAura.metal
//  HESwiftProject
//
//  Created by mac on 2026/7/21.
//  Copyright © 2026 hemeng. All rights reserved.
//
// =============================================================================
// 调参速查（视觉效果主要改本文件；速度也可只改 LiquidMetalAuraView.speed）
// =============================================================================
//
// 【亮度】搜索：`color * 1.35`
//   - 加大（如 1.45）→ 更亮；减小 → 更暗
//   - 建议范围：1.15 ~ 1.50
//
// 【饱和度】搜索：`mix(float3(luma), color, 1.58)`
//   - 第三个参数：1.0 = 保持原色；>1 更艳；越大越「浓」
//   - 建议范围：1.2 ~ 1.7（过大容易过曝、色块发假）
//
// 【整体快慢】优先改 Swift：`LiquidMetalAuraView.speed`（页面里约 1.75）
//   - 本文件里 `freqs[8]` 也会乘在时间上，改 freqs 等于单独加快某个色核
//
// 【流动更明显】
//   - `amps[8]`：色核位移幅度，越大挪得越远（圆心仍会被 clamp 在画面内）
//   - 域扭曲 `* 0.12` / `* 0.04`：加大 → 颜色交界更「搅动」
//
// 【换颜色 / 色块位置】
//   - `colors[8]`：每个色核的 RGB（0~1）
//   - `bases[8]`：色核大本营位置，归一化坐标 (0,0)=左上 (1,1)=右下
//   - `radii[8]`：色核影响半径，越大该色铺得越开
//
// 【弧顶外形】函数 `domeMask`
//   - `center.y` 更大（如下移到 1.25）→ 弧更鼓、顶边更靠上（过大贴顶会变平直）
//   - `radius.y`（约 1.26）加大 → 弧更高；减小 → 弧更扁、上方留白更多
//   - `inner`(0.80) / `outer`(0.98)：羽化带；两值差越大边缘越软
//   - sin 前面的 0.015 / 0.018 / 0.035：弧的微呼吸幅度；保持小，避免出现多波峰
//   - 不要沿 uv.x 加多个 sin 波纹，否则弧会变成波浪顶
//
// 【发灰发闷】
//   - `softWeight` 里 `2.4`：加大 → 色核更「实」、少糊成灰；减小 → 更软更融合
//   - `baseColor * 0.45`：底色权重，减小 → 鲜艳色核更主导；加大 → 更均匀但易闷
//
// =============================================================================
// 流光感是怎么来的？（不是单独加了流光贴图/粒子）
// =============================================================================
//
// 颜色交界处「淌过去」的流光感，来自下面三层叠加，没有单独的流光图层。
//
// 1) 域扭曲（贡献最大）
//    代码：noise(...) 算出 warp，再用 wuv = uv + warp 去采样颜色。
//    含义：每个像素先不直接用自己的坐标取色，而是被噪声把坐标「拧歪」一点再取色；
//    噪声里带了时间 t，拧歪方向会持续变化。
//    效果：交界线不是硬切直线，而是弯弯曲曲、随时间游走的条带 → 像流光在缝里滑。
//    加强：加大 warp 系数 `0.12` / `0.04`；减弱：改小它们。
//    加快扭曲变化：加大 noise 里 t 前面的系数（如 0.28、0.22）。
//
// 2) 多个色核软混合
//    画面上有 8 个彩色「光团」（色核）。每个像素对所有色核算距离，
//    用 softWeight（高斯衰减）加权混合。
//    相邻色（如黄与青）重叠区会混出中间色；色核圆心又在缓慢移动（amps + sin/cos），
//    重叠带跟着挪 → 这是「色带在流动」的底子。
//
// 3) 时间驱动的错位运动
//    各色核 freqs 不同，再乘全局 speed，运动不同步。
//    交界处哪边占优会来回切换；再配上域扭曲，就会出现明暗/色相掠过的感觉。
//    pulse（色核大小与亮度呼吸）会再加强一点「亮带扫过」的感觉。
//
// 一句话：
//   软混合色核提供可流动的色带 → 域扭曲把交界搅成不规则并随时间变形
//   → 不同步运动让亮带错开滑过 → 观感上就是流光。
//
// =============================================================================

#include <metal_stdlib>
using namespace metal;

struct AuraVertexOut {
    float4 position [[position]];
    float2 uv; // 像素归一化坐标：左上 (0,0) → 右下 (1,1)
};

/// 与 Swift `LiquidAuraRenderer.Uniforms` 布局一致
struct AuraUniforms {
    float time;        // 已运行秒数
    float speed;       // 速度倍率；实际动画时间 t = time * speed
    float2 resolution; // 可绘制像素宽高
};

/// 顶点着色器：画一个覆盖整个屏幕的大三角形（3 个顶点即可铺满）
vertex AuraVertexOut liquidAuraVertex(uint vid [[vertex_id]]) {
    float2 positions[3] = {
        float2(-1.0, -1.0),
        float2( 3.0, -1.0),
        float2(-1.0,  3.0)
    };
    float2 pos = positions[vid];
    AuraVertexOut out;
    out.position = float4(pos, 0.0, 1.0);
    // NDC y 向上，转成 UIKit 习惯的 uv（y 向下）
    out.uv = float2((pos.x + 1.0) * 0.5, 1.0 - (pos.y + 1.0) * 0.5);
    return out;
}

static float hash(float2 p) {
    return fract(sin(dot(p, float2(127.1, 311.7))) * 43758.5453);
}

/// 平滑噪声：液体扭曲、弧边微扰都用它
static float noise(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i + float2(0.0, 0.0)), hash(i + float2(1.0, 0.0)), u.x),
               mix(hash(i + float2(0.0, 1.0)), hash(i + float2(1.0, 1.0)), u.x), u.y);
}

/// 色核圆心限制在画面内，避免跑出光晕区域
static float2 clampCenter(float2 p) {
    return clamp(p, float2(0.08), float2(0.92));
}

/// 色核软边缘权重：距离越远权重越小。
/// 指数里的 2.4：↑ 更实、少发灰；↓ 更糊、更融合。
static float softWeight(float dist, float radius) {
    float x = dist / max(radius, 0.001);
    return exp(-x * x * 2.4);
}

/// 软边半椭圆外形遮罩（决定「弧顶光晕」轮廓，不是颜色本身）。
/// 始终保持【单一弧线】；只允许整体小幅呼吸，不要沿 x 加多频波纹。
static float domeMask(float2 uv, float t, float aspect) {
    // center：椭圆圆心（在底边外侧）。y 越大圆心越靠下，弧顶相对更高
    float2 center = float2(
        0.50 + 0.015 * sin(t * 0.40), // 左右微晃幅度
        1.22 + 0.018 * sin(t * 0.35)  // 上下微呼吸
    );
    // radius.x 控制左右鼓起；radius.y 控制弧顶高度（调弧优先改这个）
    float2 radius = float2(
        1.18 * max(aspect, 0.9),
        1.26 + 0.035 * sin(t * 0.32)  // 高度呼吸；保持小幅度
    );

    float2 p = (uv - center) / radius;
    float d = length(p);

    // 只微扰羽化宽度，不改变单弧形态
    float edgeNoise = (noise(uv * float2(1.6, 1.2) + float2(t * 0.10, t * 0.08)) - 0.5) * 0.02;
    // inner→开始变透明；outer→全透明。差值越大边缘越软
    float inner = 0.80 + edgeNoise;
    float outer = 0.98 + edgeNoise * 0.4;
    return 1.0 - smoothstep(inner, outer, d);
}

/// 片元着色器：每个像素算一次颜色。视觉调参几乎都在这里。
fragment float4 liquidAuraFragment(AuraVertexOut in [[stage_in]],
                                   constant AuraUniforms &uniforms [[buffer(0)]]) {
    float2 uv = in.uv;
    float t = uniforms.time * uniforms.speed;
    float aspect = uniforms.resolution.x / max(uniforms.resolution.y, 1.0);

    // -------------------------------------------------------------------------
    // 1) 域扭曲：让采样坐标「搅动」，颜色交界更像液体
    //    改 `0.12` / `0.04`：加大更乱、更流动；减小更稳
    //    改 t 前面的系数：扭曲变化快慢
    // -------------------------------------------------------------------------
    float n1 = noise(uv * 2.4 + float2(t * 0.28, t * 0.18));
    float n2 = noise(uv * 2.1 + float2(-t * 0.22, t * 0.30));
    float n3 = noise(uv * 4.0 + float2(t * 0.16, -t * 0.12));
    float2 warp = (float2(n1, n2) - 0.5) * 0.12 + (float2(n3, 1.0 - n3) - 0.5) * 0.04;
    float2 wuv = uv + warp;

    // -------------------------------------------------------------------------
    // 2) 底层铺色：保证区域始终有色，避免空洞
    //    最后 `* 1.12`：底色亮度；`mix(..., 0.45)`：冷暖混合比例
    // -------------------------------------------------------------------------
    float3 baseCool = mix(float3(0.62, 0.22, 1.00), float3(0.20, 0.65, 1.00), smoothstep(0.15, 0.95, wuv.y));
    float3 baseWarm = mix(float3(1.00, 0.42, 0.22), float3(1.0, 0.92, 0.22), smoothstep(0.2, 0.85, wuv.x));
    float3 baseColor = mix(baseCool, baseWarm, 0.45);
    baseColor = mix(baseColor, float3(0.18, 0.92, 0.95), 0.20 * smoothstep(0.35, 1.0, wuv.y));
    baseColor = clamp(baseColor * 1.12, 0.0, 1.0);

    // -------------------------------------------------------------------------
    // 3) 色核（彩色「光团」）：软混合后形成流动色带
    //    bases  = 大本营位置 (0~1)
    //    colors = RGB
    //    amps   = 位移幅度（流动明显程度）
    //    freqs  = 各自运动频率（再乘全局 speed）
    //    radii  = 影响半径
    // -------------------------------------------------------------------------
    const int count = 8;
    float2 bases[8] = {
        float2(0.32, 0.28), // 红橙（上）
        float2(0.52, 0.22), // 橙
        float2(0.78, 0.32), // 黄（右）
        float2(0.86, 0.52), // 黄绿
        float2(0.62, 0.78), // 青
        float2(0.38, 0.88), // 钴蓝（下）
        float2(0.16, 0.55), // 紫（左）
        float2(0.28, 0.42)  // 洋红
    };
    float3 colors[8] = {
        float3(1.00, 0.30, 0.20),
        float3(1.00, 0.58, 0.10),
        float3(1.00, 0.94, 0.12),
        float3(0.55, 1.00, 0.28),
        float3(0.10, 0.95, 1.00),
        float3(0.22, 0.40, 1.00),
        float3(0.72, 0.22, 1.00),
        float3(1.00, 0.22, 0.70)
    };
    float2 amps[8] = {
        float2(0.22, 0.16),
        float2(0.23, 0.15),
        float2(0.18, 0.20),
        float2(0.17, 0.19),
        float2(0.21, 0.15),
        float2(0.19, 0.12),
        float2(0.17, 0.21),
        float2(0.20, 0.18)
    };
    float freqs[8] = { 0.85, 0.95, 0.78, 0.90, 0.82, 0.75, 0.88, 1.05 };
    float phases[8] = { 0.2, 1.1, 2.0, 2.8, 0.9, 1.7, 0.5, 2.4 };
    float radii[8] = { 0.46, 0.44, 0.48, 0.42, 0.46, 0.44, 0.45, 0.40 };

    // 底色权重 0.45：↓ 鲜艳色核更抢眼；↑ 更均匀但易闷
    float3 accum = baseColor * 0.45;
    float weightSum = 0.45;

    for (int i = 0; i < count; i++) {
        float phase = t * freqs[i] + phases[i];
        float2 center = bases[i] + float2(
            amps[i].x * sin(phase) + amps[i].x * 0.45 * cos(phase * 1.7),
            amps[i].y * cos(phase * 1.15) + amps[i].y * 0.40 * sin(phase * 1.45)
        );
        center = clampCenter(center);

        // pulse：该色核明暗/大小呼吸。0.20 是振幅
        float pulse = 0.88 + 0.20 * sin(phase * 1.05 + float(i) * 0.7);
        float radius = radii[i] * pulse;

        float dist = length(wuv - center);
        float w = softWeight(dist, radius) * pulse;
        accum += colors[i] * w;
        weightSum += w;
    }

    float3 color = accum / max(weightSum, 0.001);

    // -------------------------------------------------------------------------
    // ★ 最终调色（最常改的两个数）
    //   饱和度：mix 的第 3 个参数 1.58（↑ 更艳）
    //   亮度  ：后面的 * 1.35（↑ 更亮）
    // -------------------------------------------------------------------------
    float luma = dot(color, float3(0.299, 0.587, 0.114));
    color = mix(float3(luma), color, 1.58);
    color = clamp(color * 1.35, 0.0, 1.0);

    // 4) 乘上弧形遮罩：弧外透明
    float mask = domeMask(uv, t, aspect);
    return float4(color * mask, mask);
}
