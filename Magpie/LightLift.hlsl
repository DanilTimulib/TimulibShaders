// Created by Danil Timulib

//!MAGPIE EFFECT
//!VERSION 4

//!PARAMETER
//!LABEL Strength
//!DEFAULT 1
//!MIN 0
//!MAX 1
//!STEP 0.01
float Strength;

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
float4 Pass1(float2 pos)
{	
	float3 color = INPUT.SampleLevel(sam, pos, 0).rgb;
	float luma = dot(color, float3(0.2126, 0.7152, 0.0722));
	float max_color = max(color.r, max(color.g, color.b));
	float3 lift = 1.0 - (1.0 - color) * (1.0 - saturate(color));
	lift -= color;
	lift += max_color;
	lift /= max(max_color, 0.001);
	lift *= color;
	return float4(lerp(color, lift, Strength * max(luma, 0.5)), 1);
}
