/*-------------------------------------------------|
| ::                 uFakeHDR                   :: |
| Version: 2.0                                     |
| Author: Barbatos                                 |
| Edit and Port by Danil Timulib                   |
| License: CC0                                     |
'-------------------------------------------------*/

//!MAGPIE EFFECT
//!VERSION 4

//!PARAMETER
//!LABEL Intensity
// Adjusts the strength of the HDR effect.
//!DEFAULT 1
//!MIN 0
//!MAX 1
//!STEP 0.01
float INTENSITY;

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
//!DESC FHDR
//!STYLE PS
//!IN INPUT
//!OUT OUTPUT
float4 Pass1(float2 pos)
{
    float3 color = INPUT.SampleLevel(sam, pos, 0).rgb;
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