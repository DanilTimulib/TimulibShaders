// Created by Danil Timulib

#include "ReShade.fxh"

uniform float Strength <
	ui_type = "slider";
	ui_min = 0.0; ui_max = 1.0;
> = 1.0;

float3 PS(float4 vpos : SV_Position, float2 texcoord : TexCoord) : SV_Target
{	
	float3 color = tex2Dlod(ReShade::BackBuffer, float4(texcoord, 0.0, 0.0)).rgb;
	float luma = dot(color, float3(0.2126, 0.7152, 0.0722));
	float max_color = max(color.r, max(color.g, color.b));
	float3 lift = 1.0 - (1.0 - color) * (1.0 - saturate(color));
	lift -= color;
	lift += max_color;
	lift /= max(max_color, 0.001);
	lift *= color;
	return lerp(color, lift, Strength * max(luma, 0.5));
}

technique LightLift
{
	pass
	{
		VertexShader = PostProcessVS;
		PixelShader = PS;
	}
}