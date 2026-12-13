/*----------------------------------------------|
| ::                B-Deband                 :: |
|-----------------------------------------------|
| Version: 1.0                                  |
| Author: Barbatos                              |
| Edit and Port by Danil Timulib                |
| License: MIT                                  |
'----------------------------------------------*/

//!MAGPIE EFFECT
//!VERSION 4

//!PARAMETER
//!LABEL Strength
//!DEFAULT 0.76
//!MIN 0
//!MAX 1
//!STEP 0.01
float Strength;

//!PARAMETER
//!LABEL Radius
//!DEFAULT 12
//!MIN 0
//!MAX 128
//!STEP 1
float Radius;

//!PARAMETER
//!LABEL Threshold
//!DEFAULT 0.026
//!MIN 0.001
//!MAX 0.1
//!STEP 0.001
float Threshold;

//!PARAMETER
//!LABEL Quality Iterations
//!DEFAULT 1
//!MIN 1
//!MAX 3
//!STEP 1
int Iterations;

//!TEXTURE
Texture2D INPUT;

//!TEXTURE
//!WIDTH INPUT_WIDTH
//!HEIGHT INPUT_HEIGHT
Texture2D OUTPUT;

//!SAMPLER
//!FILTER POINT
SamplerState sam;

//!PASS 1
//!STYLE PS
//!IN INPUT
//!OUT OUTPUT

// 0, 120 and 240 degrees in radians.
static const float ANGLE_OFFSETS[3] = {0.0, 2.09439510239, 4.18879020478};

float2 GetDirection(float base_angle, int iteration)
{
    float angle = base_angle + ANGLE_OFFSETS[iteration];
    float2 dir;
    sincos(angle, dir.y, dir.x);
    return dir;
}

float4 Pass1(float2 uv)
{
    const float3 color = INPUT.SampleLevel(sam, uv, 0).rgb;
    float max_color = max(color.r, max(color.g, color.b));
    float luma = dot(color, float3(0.2126, 0.7152, 0.0722));
    luma = abs(luma * 2.0 - 1.0);
    luma = lerp(0.5, 1.0, luma);
    float3 result = color;
    
    float2 pos = uv * GetInputSize();
    float base_angle = frac(dot(pos, float2(0.754877666, 0.569840296))) * (2.0 * 3.1415927);

    [loop]
    for (int i = 0; i < Iterations; i++)
    {
        float2 dir = GetDirection(base_angle, i);
        // 0.618034 = golden ratio conjugate.
        float radius_scale = 1.0 + (float(i) * 0.618034);
        float2 offset = dir * (Radius * radius_scale * GetInputPt());

        float3 s1 = INPUT.SampleLevel(sam, uv + offset, 0).rgb;
        float3 s2 = INPUT.SampleLevel(sam, uv - offset, 0).rgb;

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
        
    return float4(saturate(result), 1.0);
}