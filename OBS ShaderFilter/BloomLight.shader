// Created by Danil Timulib

uniform float Strength <
    string label = "Strength";
    string widget_type = "slider";
    float minimum = 0.0;
    float maximum = 1.0;
    float step = 0.01;
> = 1.0;

float4 mainImage(VertData v_in) : TARGET
{
	float3 color = image.Sample(textureSampler, v_in.uv).rgb;
	
	float luma = dot(color, float3(0.2126, 0.7152, 0.0722));
	
	float2 inputPt = rcp(uv_size) * 2.0;
	
	float3 s = 0;
	
	s += image.Sample(textureSampler, v_in.uv + float2( inputPt.x,  0.0)).rgb;
	s += image.Sample(textureSampler, v_in.uv + float2(-inputPt.x,  0.0)).rgb;
	s += image.Sample(textureSampler, v_in.uv + float2( 0.0,  inputPt.y)).rgb;
	s += image.Sample(textureSampler, v_in.uv + float2( 0.0, -inputPt.y)).rgb;
	
	s += image.Sample(textureSampler, v_in.uv + float2( inputPt.x,  inputPt.y)).rgb;
	s += image.Sample(textureSampler, v_in.uv + float2(-inputPt.x,  inputPt.y)).rgb;
	s += image.Sample(textureSampler, v_in.uv + float2( inputPt.x, -inputPt.y)).rgb;
	s += image.Sample(textureSampler, v_in.uv + float2(-inputPt.x, -inputPt.y)).rgb;
	
	float3 blur = s / 8.0;
	
	float max_color = max(color.r, max(color.g, color.b));
	float3 bloom = 1.0 - (1.0 - max_color) * (1.0 - blur);
	bloom /= max(max_color, 0.001);
	bloom *= color;
	return float4(lerp(color, bloom, Strength * max(luma, 0.5)), 1.0);
}