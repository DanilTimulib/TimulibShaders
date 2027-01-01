/* Lanczos-2 image upscaler
*
* Created by goingdigital https://www.shadertoy.com/view/ftlSDX
* Port by Danil Timulib
*
* This takes a reduced resolution source, and scales it up while preserving detail.
* It is very close to an ideal Lanczos-2 filter, but 5 texture fetches instead of 16.
*
* Algorithm based on Jorge Jimenez's SIGGRAPH 2016 paper
* [Jimenez2016] Filmic SMAA: Sharp Morphological and Temporal
Antialiasing
* https://research.activision.com/publications/archives/filmic-smaasharp-morphological-and-temporal-antialiasing
*
* [Djovnov2012] Bicubic Filtering in Fewer Taps
* https://vec3.ca/bicubic-filtering-in-fewer-taps
*
* I've rolled by own tap coefficients, as seem to be much more accurate to Lanczos-2
* than the references above.
*/

//!MAGPIE EFFECT
//!VERSION 4

//!TEXTURE
Texture2D INPUT;

//!TEXTURE
Texture2D OUTPUT;

//!SAMPLER
//!FILTER LINEAR
SamplerState sam;

//!PASS 1
//!STYLE PS
//!IN INPUT
//!OUT OUTPUT
float4 Pass1(float2 pos)
{
    // Scale constants
    float4 scale = float4(
        1.0 / GetOutputSize(),
        GetOutputSize() / GetOutputSize()
    );
    
    // Source position in fractions of a texel
    float2 src_pos = scale.zw * pos * GetOutputSize();
    // Source bottom left texel centre
    float2 src_centre = floor(src_pos - 0.5) + 0.5;
    // f is position. f.x runs left to right, y bottom to top, z right to left, w top to bottom
    float4 f; f.zw = 1.0 - (f.xy = src_pos - src_centre);
    // Calculate weights in x and y in parallel.
    // These polynomials are piecewise approximation of Lanczos kernel
    // Calculator here: https://gist.github.com/going-digital/752271db735a07da7617079482394543
    float4 l2_w0_o3 = ((1.5672 * f - 2.6445) * f + 0.0837) * f + 0.9976;
    float4 l2_w1_o3 = ((-0.7389 * f + 1.3652) * f - 0.6295) * f - 0.0004;

    float4 w1_2 = l2_w0_o3;
    float2 w12 = w1_2.xy + w1_2.zw;
    float4 wedge = l2_w1_o3.xyzw * w12.yxyx;
    // Calculate texture read positions. tc12 uses bilinear interpolation to do 4 reads in 1.
    float2 tc12 = scale.xy * (src_centre + w1_2.zw / w12);
    float2 tc0 = scale.xy * (src_centre - 1.0);
    float2 tc3 = scale.xy * (src_centre + 2.0);
    // Sharpening adjustment
    // Thanks mad_gooze for the normalization fix.
    float sum = wedge.x + wedge.y + wedge.z + wedge.w + w12.x * w12.y;    
    wedge /= sum;
    float3 color =
        INPUT.SampleLevel(sam, float2(tc12.x, tc0.y), 0).rgb * wedge.y +
        INPUT.SampleLevel(sam, float2(tc0.x, tc12.y), 0).rgb * wedge.x +
        INPUT.SampleLevel(sam, tc12.xy, 0).rgb * (w12.x * w12.y) +
        INPUT.SampleLevel(sam, float2(tc3.x, tc12.y), 0).rgb * wedge.z +
        INPUT.SampleLevel(sam, float2(tc12.x, tc3.y), 0).rgb * wedge.w;
    return float4(color, 1);
}
