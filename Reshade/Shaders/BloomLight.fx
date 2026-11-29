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
	
	float2 inputPt = BUFFER_PIXEL_SIZE * 2.0;
	
	float3 s = 0;
	
	s += tex2Dlod(ReShade::BackBuffer, float4(texcoord + float2( inputPt.x,  0.0), 0.0, 0.0)).rgb;
	s += tex2Dlod(ReShade::BackBuffer, float4(texcoord + float2(-inputPt.x,  0.0), 0.0, 0.0)).rgb;
	s += tex2Dlod(ReShade::BackBuffer, float4(texcoord + float2( 0.0,  inputPt.y), 0.0, 0.0)).rgb;
	s += tex2Dlod(ReShade::BackBuffer, float4(texcoord + float2( 0.0, -inputPt.y), 0.0, 0.0)).rgb;
	
	s += tex2Dlod(ReShade::BackBuffer, float4(texcoord + float2( inputPt.x,  inputPt.y), 0.0, 0.0)).rgb;
	s += tex2Dlod(ReShade::BackBuffer, float4(texcoord + float2(-inputPt.x,  inputPt.y), 0.0, 0.0)).rgb;
	s += tex2Dlod(ReShade::BackBuffer, float4(texcoord + float2( inputPt.x, -inputPt.y), 0.0, 0.0)).rgb;
	s += tex2Dlod(ReShade::BackBuffer, float4(texcoord + float2(-inputPt.x, -inputPt.y), 0.0, 0.0)).rgb;
	
	float3 blur = s / 8.0;
	
	float max_color = max(color.r, max(color.g, color.b));
	float3 bloom = 1.0 - (1.0 - max_color) * (1.0 - blur);
	bloom /= max(max_color, 0.001);
	bloom *= color;
	return lerp(color, bloom, Strength * max(luma, 0.5));
}

technique BloomLight
{
	pass
	{
		VertexShader = PostProcessVS;
		PixelShader = PS;
	}
}