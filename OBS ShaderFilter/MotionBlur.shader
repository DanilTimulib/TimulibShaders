// Created by Danil Timulib

uniform texture2d previous_output;

uniform float Strength <
    string label = "Motion Blur intensity";
    string widget_type = "slider";
    float minimum = 0.0;
    float maximum = 0.9;
    float step = 0.01;
> = 0.52;

float4 mainImage(VertData v_in) : TARGET
{
	float4 curr = image.Sample(textureSampler, v_in.uv);
	float4 prev = previous_output.Sample(textureSampler, v_in.uv);
	float luma = dot(curr.rgb, float3(0.2126, 0.7152, 0.0722));
	luma = abs(luma * 2.0 - 1.0);
	luma = lerp(0.5, 1.0, luma);
	float curr_max_color = max(curr.r, max(curr.g, curr.b));
	float prev_max_color = max(prev.r, max(prev.g, prev.b));
	prev_max_color = lerp(curr_max_color, prev_max_color, Strength * luma);
	prev_max_color /= max(curr_max_color, 0.001);
	return float4(curr.rgb * prev_max_color, curr.a);
}