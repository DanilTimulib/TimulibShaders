/*-------------------------------------------------|
| ::                 uFakeHDR                   :: |
| Version: 2.0                                     |
| Author: Barbatos                                 |
| Edit by Danil Timulib                            |
| License: CC0                                     |
'-------------------------------------------------*/

#include "ReShade.fxh"

uniform float INTENSITY <
    ui_type = "slider";
    ui_label = "Intensity";
    ui_tooltip = "Adjusts the strength of the HDR effect.";
    ui_min = 0.0; ui_max = 1.0;
> = 1.0;

float3 FHDR(float4 vpos : SV_Position, float2 uv : TexCoord) : SV_Target
{
    float3 color = tex2Dlod(ReShade::BackBuffer, float4(uv, 0.0, 0.0)).rgb;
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

    return max(color, 0.0);
}

technique uFakeHDR
<
    ui_label = "uFakeHDR";
    ui_tooltip = "Make the game less gray ;)";
>
{
    pass
    {
        VertexShader = PostProcessVS;
        PixelShader = FHDR;
    }
}