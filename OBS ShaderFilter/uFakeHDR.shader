/*-------------------------------------------------|
| ::                 uFakeHDR                   :: |
| Version: 2.0                                     |
| Author: Barbatos                                 |
| Edit and Port by Danil Timulib                   |
| License: CC0                                     |
'-------------------------------------------------*/

uniform float INTENSITY <
    string label = "Intensity";
    string widget_type = "slider";
    float minimum = 0.0;
    float maximum = 1.0;
    float step = 0.01;
> = 1.0;

float4 mainImage(VertData v_in) : TARGET
{
    float3 color = image.Sample(textureSampler, v_in.uv).rgb;
    float luma = dot(color, float3(0.2126, 0.7152, 0.0722));
    float adjust = 0.5 * (1.0 + clamp(rcp(luma), 0.002, 2.0));
    luma = abs(luma * 2.0 - 1.0);
    luma = lerp(1.02, 1.52, luma);
    float3 powColor = pow(max(color, 0.0), 1.4);
    float max_color = max(powColor.r, max(powColor.g, powColor.b));
    float3 hdrColor = saturate(powColor * adjust);
    hdrColor -= powColor;
    hdrColor += max_color;
    hdrColor /= max(max_color, 0.001);
    color = lerp(color, hdrColor * powColor, INTENSITY * luma);

    return float4(max(color, 0.0), 1.0);
}