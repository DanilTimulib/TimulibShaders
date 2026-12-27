// Base Code by NVIDIA Corp.
// Gaussian Blur by existical https://www.shadertoy.com/view/Xltfzj
// Edit and Port by Danil Timulib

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
	float3 orig = color;
	
	float luma = dot(color, float3(0.2126, 0.7152, 0.0722));
	float lum = abs(luma * 2.0 - 1.0);
	lum = lerp(0.5, 1.0, lum);
	
	float Pi = 6.28318530718;
	
	// GAUSSIAN BLUR SETTINGS {{{
	float Directions = 10.0; // BLUR DIRECTIONS (Default 16.0 - More is better but slower)
	float Quality = 1.0; // BLUR QUALITY (Default 3.0 - More is better but slower)
	float Size = 5.6; // BLUR SIZE (Radius)
	// GAUSSIAN BLUR SETTINGS }}}
	
	float2 Radius = Size/GetInputSize();
	
	float3 blur = color;
	
	for( float d=0.0; d<Pi; d+=Pi/Directions)
	{
		for(float i=1.0/Quality; i<1.001; i+=1.0/Quality)
		{
			blur += INPUT.SampleLevel(sam, pos+float2(cos(d),sin(d))*Radius*i, 0).rgb;		
		}
	}
	
	blur /= Quality * Directions + 1.0;
	float blurLum = dot(blur, float3(0.2126, 0.7152, 0.0722));
	float max_color = max(color.r, max(color.g, color.b));
	
	float black_point_float = 22 / 255;
	float white_point_float = 228 / 255;
	white_point_float = max(rcp(white_point_float - black_point_float), 0.001);
	float Level = saturate(max_color * white_point_float - (black_point_float * white_point_float));
	Level /= max(max_color, 0.001);
	luma = lerp(luma, luma * Level, lum);
	
	float Clarity = (0.5 + luma - blurLum);
	Clarity = lerp(2*Clarity + luma*(1-2*Clarity), 2*(1-Clarity)+(2*Clarity-1)*rsqrt(luma), luma > blurLum);
	color *= Clarity;
	color -= orig;
	color += max_color;
	color /= max(max_color, 0.001);
	color = lerp(orig, orig * color, Strength * 4.2 * lum);
	return float4(max(color, 0.0), 1);
}