/*----------------------------------------------|
| ::                B-Deband                 :: |
|-----------------------------------------------|
| Version: 1.0                                  |
| Author: Barbatos                              |
| Edit and Port by Danil Timulib                |
| License: MIT                                  |
'----------------------------------------------*/

uniform float Strength <
    string label = "Strength";
    string widget_type = "slider";
    float minimum = 0.0;
    float maximum = 1.0;
    float step = 0.01;
> = 1.0;

uniform float Radius <
    string label = "Radius";
    string widget_type = "slider";
    float minimum = 0.0;
    float maximum = 128.0;
    float step = 1.0;
> = 12.0;

uniform float Threshold <
    string label = "Threshold";
    string widget_type = "slider";
    float minimum = 0.001;
    float maximum = 0.1;
    float step = 0.0001;
> = 0.026;

uniform int Iterations <
    string label = "Quality Iterations";
    string widget_type = "select";
    int    option_0_value = 1;
    string option_0_label = "1";
    int    option_1_value = 2;
    string option_1_label = "2";
    int    option_2_value = 3;
    string option_2_label = "3";
> = 1;

float2 GetDirection(float base_angle, int iteration)
{
    float angle = base_angle;
    
    if(iteration == 1)
        angle += 2.09439510239;
    else if(iteration == 2)
        angle += 4.18879020478;
    
    float2 dir;
    sincos(angle, dir.y, dir.x);
    return dir;
}

float4 mainImage(VertData v_in) : TARGET
{
    const float3 color = image.Sample(textureSampler, v_in.uv).rgb;
    float max_color = max(color.r, max(color.g, color.b));
    float luma = dot(color, float3(0.2126, 0.7152, 0.0722));
    luma = abs(luma * 2.0 - 1.0);
    luma = lerp(0.5, 1.0, luma);
    float3 result = color;
    
    float2 pos = v_in.uv * uv_size;
    float base_angle = frac(dot(pos, float2(0.754877666, 0.569840296))) * (2.0 * 3.1415927);

    [loop]
    for (int i = 0; i < Iterations; i++)
    {
        float2 dir = GetDirection(base_angle, i);
        // 0.618034 = golden ratio conjugate.
        float radius_scale = 1.0 + (float(i) * 0.618034);
        float2 offset = dir * (Radius * radius_scale * rcp(uv_size));

        float3 s1 = image.Sample(textureSampler, v_in.uv + offset).rgb;
        float3 s2 = image.Sample(textureSampler, v_in.uv - offset).rgb;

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