/*----------------------------------------------|
| ::                B-Deband                 :: |
|-----------------------------------------------|
| Version: 1.0                                  |
| Author: Barbatos                              |
| Edit by Danil Timulib                         |
| License: MIT                                  |
'----------------------------------------------*/

#include "ReShade.fxh"

//----------|
// :: UI :: |
//----------|

uniform float Strength <
    ui_type = "slider";
    ui_label = "Strength";
    ui_min = 0.0;
    ui_max = 1.0;
    ui_step = 0.01;
> = 0.76;

uniform float Radius <
    ui_type = "slider";
    ui_label = "Radius";
    ui_min = 0.0;
    ui_max = 128.0;
    ui_step = 1.0;
> = 12.0;

uniform float Threshold <
    ui_type = "slider";
    ui_label = "Threshold";
    ui_min = 0.001;
    ui_max = 0.10;
    ui_step = 0.0001;
> = 0.026;

uniform int Iterations <
    ui_type = "slider";
    ui_label = "Quality Iterations";
    ui_min = 1;
    ui_max = 3;
> = 1;

// 0, 120 and 240 degrees in radians.
static const float ANGLE_OFFSETS[3] = {0.0, 2.09439510239, 4.18879020478};

//----------------|
// :: Functions ::|
//----------------|

float2 GetDirection(float base_angle, int iteration)
{
    float angle = base_angle + ANGLE_OFFSETS[iteration];
    float2 dir;
    sincos(angle, dir.y, dir.x);
    return dir;
}

/*------------------.
| :: Pixel Shader :: |
'------------------*/

float3 MainPS(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
    const float3 color = tex2Dlod(ReShade::BackBuffer, float4(uv, 0.0, 0.0)).rgb;
    float max_color = max(color.r, max(color.g, color.b));
    float luma = dot(color, float3(0.2126, 0.7152, 0.0722));
    luma = abs(luma * 2.0 - 1.0);
    luma = lerp(0.5, 1.0, luma);
    float3 result = color;
    
    float base_angle = frac(dot(pos.xy, float2(0.754877666, 0.569840296))) * (2.0 * 3.1415927);

    [loop]
    for (int i = 0; i < Iterations; i++)
    {
        float2 dir = GetDirection(base_angle, i);
        // 0.618034 = golden ratio conjugate.
        float radius_scale = 1.0 + (float(i) * 0.618034);
        float2 offset = dir * (Radius * radius_scale * ReShade::PixelSize);

        float3 s1 = tex2Dlod(ReShade::BackBuffer, float4(uv + offset, 0.0, 0.0)).rgb;
        float3 s2 = tex2Dlod(ReShade::BackBuffer, float4(uv - offset, 0.0, 0.0)).rgb;

        float3 avg = (s1 + s2) * 0.5;
        float3 delta = result - avg;
        
        float luma_diff = dot(abs(delta), float3(0.2126, 0.7152, 0.0722));
        float chroma_diff = length(delta.gb) * 0.5;
        float total_diff = luma_diff + chroma_diff;

        float adaptive_threshold = Threshold * (1.0 + float(i) * 0.25);
        
        float blend = smoothstep(adaptive_threshold * 0.3, adaptive_threshold * 1.8, total_diff);
        result = lerp(avg, result, blend);
    }
    
    result -= color;
    result += max_color;
    result /= max(max_color, 0.001);
    result *= color;
    result = lerp(color, result, Strength * luma);
        
    return saturate(result);
}

technique BaBa_Deband
 <
    ui_label = "BaBa: Deband";
 >
{
    pass
    {
        VertexShader = PostProcessVS;
        PixelShader = MainPS;
    }
}