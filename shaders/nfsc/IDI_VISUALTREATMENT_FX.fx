// Effect: IDI_VISUALTREATMENT_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

shared float4x4 WorldViewProj;
shared float4x4 cmWorldViewProj : REG_cmWorldViewProj;
shared int ColorWriteMode;
shared int Cull_Mode;
shared int BaseMinTextureFilter;
shared int BaseMagTextureFilter;
shared int BaseMipTextureFilter;
shared int BaseTextureFilterParam;
shared int BaseAddressU;
shared int BaseAddressV;
shared float FocalRange;
shared float4 cvFogColour;
shared int FogColor;
shared float4 cvFogValue;
float4x4 LocalWorld;
float cfFogEnable : REG_cfFogEnable;
shared float4 cvVertexPowerBrightness : REG_cvVertexPowerBrightness;
shared float4 cvDownSampleOffset0 : REG_cvDownSampleOffset0;
shared float4 cvDownSampleOffset1 : REG_cvDownSampleOffset1;
shared float4 cvVisualEffectFadeColour : REG_cvVisualEffectFadeColour;
shared float cfVisualEffectFilterBlend : REG_cfVisualEffectFilterBlend;
shared float4 cvVisualTreatmentParams : REG_cvVisualTreatmentParams;
shared float cfBloomScale : REG_cfBloomScale;
shared float4 cvDepthOfFieldParams : REG_cvDepthOfFieldParams;
shared bool cbHDREnabled;
shared bool cbDepthOfFieldEnabled;
shared bool cbDrawDepthOfField;
shared float4 cvBlurParams : REG_cvBlurParams;
float4 cvTextureOffset : REG_cvTextureOffset;
texture DIFFUSEMAP_TEXTURE;

sampler DIFFUSEMAP_SAMPLER = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture MOTIONBLUR_TEXTURE;

sampler MOTIONBLUR_SAMPLER = sampler_state
{
    Texture = <MOTIONBLUR_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture MISCMAP2_TEXTURE;

sampler MISCMAP2_SAMPLER = sampler_state
{
    Texture = <MISCMAP2_TEXTURE>;
    AddressU = Clamp;
    AddressV = Wrap;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture MISCMAP3_TEXTURE;

sampler MISCMAP3_SAMPLER = sampler_state
{
    Texture = <MISCMAP3_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

sampler MISCMAP4_SAMPLER = sampler_state
{
};

texture MISCMAP5_TEXTURE;

sampler MISCMAP5_SAMPLER = sampler_state
{
    Texture = <MISCMAP5_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture MISCMAP6_TEXTURE;

sampler MISCMAP6_SAMPLER = sampler_state
{
    Texture = <MISCMAP6_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture DEPTHBUFFER_TEXTURE;

sampler DEPTHBUFFER_SAMPLER = sampler_state
{
    Texture = <DEPTHBUFFER_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture VOLUMEMAP_TEXTURE;

sampler3D VOLUMEMAP_SAMPLER = sampler_state
{
    Texture = <VOLUMEMAP_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    AddressW = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture BLENDVOLUMEMAP_TEXTURE;

sampler3D BLENDVOLUMEMAP_SAMPLER = sampler_state
{
    Texture = <BLENDVOLUMEMAP_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    AddressW = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

float kWeights[8] = { 6, 5, 4, 3, 2, 1, 1, 1 };

struct vs_visualtreatment_p0_vs_1_1_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_visualtreatment_p0_vs_1_1_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: visualtreatment (vs_1_1), screen_passthru (vs_1_1)
// Techniques: visualtreatment (vs_1_1)
vs_visualtreatment_p0_vs_1_1_VS_OUT vs_visualtreatment_p0_vs_1_1(vs_visualtreatment_p0_vs_1_1_VS_IN i)
{
    vs_visualtreatment_p0_vs_1_1_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

// Techniques: visualtreatment (ps_2_0)
// Volume-map colour modulation of the scene texture.
half4 ps_visualtreatment_p0_ps_2_0(half2 texcoord : TEXCOORD) : COLOR
{
    half4 sceneColor = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    return half4((half3)(((tex3D(VOLUMEMAP_SAMPLER, (half3)(cfBloomScale * (tex2D(MISCMAP3_SAMPLER, texcoord).xyz) + sceneColor.xyz)).xyz) * (tex2D(MISCMAP2_SAMPLER, texcoord).z)) * cvVisualTreatmentParams.x), sceneColor.w);
}

struct vs_visualtreatment_enchanced_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_visualtreatment_enchanced_p0_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: visualtreatment_enchanced (vs_2_0), uvesovercliff (vs_2_0), uvesovercliffdarken (vs_2_0)
// Techniques: visualtreatment_enchanced (vs_2_0), uvesovercliff (vs_2_0), uvesovercliffdarken (vs_2_0)
vs_visualtreatment_enchanced_p0_VS_OUT vs_visualtreatment_enchanced_p0(vs_visualtreatment_enchanced_p0_VS_IN i)
{
    vs_visualtreatment_enchanced_p0_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

// Techniques: visualtreatment_enchanced (ps_2_0)
// Depth of field and volumetric colour, then bloom and screen fade grading.
half4 ps_visualtreatment_enchanced_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half sceneDepth = tex2D(DEPTHBUFFER_SAMPLER, texcoord).x;
    half safeDepth = 1 - -(sceneDepth - 1) * (sceneDepth - 1) >= 0 ? 0.999999881 : sceneDepth;
    half4 sceneColor = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    half2 dofParams = tex2D(MISCMAP2_SAMPLER, texcoord).yz;
    half dofAmount = saturate(safeDepth * (half)(((abs((half)((1 / safeDepth) - cvDepthOfFieldParams.x))) - cvDepthOfFieldParams.y) * cvDepthOfFieldParams.z));
    float dofBias = -dofAmount >= 0 ? 0.5 : 0;
    half blurRadius = dofAmount * cvDepthOfFieldParams.w;
    half3 blurredColor = lerp(sceneColor.xyz, (tex2Dbias(MISCMAP6_SAMPLER, half4(texcoord, 0, (blurRadius))).xyz), (saturate(blurRadius)));
    half4 dofColor = float4(-cbDepthOfFieldEnabled >= 0 ? sceneColor.xyz : (float3(-cbDrawDepthOfField >= 0 ? blurredColor.x : (dofBias
    + (0.300000012 * (1 - dofAmount) + blurredColor.x)), -cbDrawDepthOfField >= 0 ? blurredColor.yz : (dofBias
    + blurredColor.yz))), -cbDepthOfFieldEnabled >= 0 ? sceneColor.w : sceneColor.w);
    half volumeU = dofColor.x;
    half2 volumeV = dofColor.yz;
    half3 volumeColor = lerp((tex3D(VOLUMEMAP_SAMPLER, float3(volumeU, volumeV)).xyz), (tex3D(BLENDVOLUMEMAP_SAMPLER, float3(volumeU, volumeV)).xyz), cvVisualTreatmentParams.z);
    return (half4)float4((lerp((lerp(volumeColor, (dot(float3(0.212500006, 0.715399981, 0.0720999986), volumeColor)), (saturate(dofParams.x) * cvVisualTreatmentParams.y)) * dofParams.y
    + (half3)((tex2D(MISCMAP3_SAMPLER, texcoord).xyz) * cfBloomScale)), cvVisualEffectFadeColour.xyz, cvVisualEffectFadeColour.w)) * cvVisualTreatmentParams.xxx, dofColor.w);
}

struct vs_motionblur_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float4 texcoord4 : TEXCOORD4;
    float4 texcoord5 : TEXCOORD5;
    float4 texcoord6 : TEXCOORD6;
    float4 texcoord7 : TEXCOORD7;
};

struct vs_motionblur_p0_VS_OUT
{
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
    float2 texcoord3 : TEXCOORD3;
    float2 texcoord4 : TEXCOORD4;
    float2 texcoord5 : TEXCOORD5;
    float2 texcoord6 : TEXCOORD6;
    float2 texcoord7 : TEXCOORD7;
};

// Techniques: motionblur (vs_3_0)
// Techniques: motionblur (vs_3_0)
vs_motionblur_p0_VS_OUT vs_motionblur_p0(vs_motionblur_p0_VS_IN i)
{
    vs_motionblur_p0_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = i.texcoord1.xy;
    o.texcoord2 = i.texcoord2.xy;
    o.texcoord3 = i.texcoord3.xy;
    o.texcoord4 = i.texcoord4.xy;
    o.texcoord5 = i.texcoord5.xy;
    o.texcoord6 = i.texcoord6.xy;
    o.texcoord7 = i.texcoord7.xy;

    return o;
}

struct ps_motionblur_p0_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
    float2 texcoord3 : TEXCOORD3;
    float2 texcoord4 : TEXCOORD4;
    float2 texcoord5 : TEXCOORD5;
    float2 texcoord6 : TEXCOORD6;
    float2 texcoord7 : TEXCOORD7;
};

// Techniques: motionblur (ps_3_0)
// Eight neighbouring motion-blur taps, each clamped against a reciprocal
// falloff, then combined with the kWeights kernel.
half4 ps_motionblur_p0(ps_motionblur_p0_PS_IN i) : COLOR
{
    float weight1 = 0.0434782617 * kWeights[1];
    float weight0 = 0.0434782617 * kWeights[0];
    // Sample the eight taps and keep their RGB.
    half4 sample1 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord1);
    half3 color1 = sample1.xyz;
    half4 sample0 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord);
    half3 color0 = sample0.xyz;
    half4 sample2 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord2);
    half3 color2 = sample2.xyz;
    half4 sample3 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord3);
    half3 color3 = sample3.xyz;
    half4 sample4 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord4);
    half3 color4 = sample4.xyz;
    half4 sample5 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord5);
    half3 color5 = sample5.xyz;
    half4 sample6 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord6);
    half3 color6 = sample6.xyz;
    half4 sample7 = tex2D(MOTIONBLUR_SAMPLER, i.texcoord7);
    half3 color7 = sample7.xyz;
    // Reciprocal falloff per tap (cvBlurParams.x is the blur strength).
    half3 inv1 = 1 / (cvBlurParams.x - color1);
    half3 inv0 = 1 / (cvBlurParams.x - color0);
    half3 inv2 = 1 / (cvBlurParams.x - color2);
    half3 inv3 = 1 / (cvBlurParams.x - color3);
    half3 inv4 = 1 / (cvBlurParams.x - color4);
    half3 inv5 = 1 / (cvBlurParams.x - color5);
    half3 inv6 = 1 / (cvBlurParams.x - color6);
    half3 inv7 = 1 / (cvBlurParams.x - color7);
    // Weighted sum of max(sample, sample * falloff); alpha uses raw tap alpha.
    return half4((max(color7, (float3(inv7.x, (inv7.y), (inv7.z)) * color7))), sample7.w) * (0.0434782617 * kWeights[7])
    + (half4((max(color6, (float3(inv6.x, (inv6.y), (inv6.z)) * color6))), sample6.w) * (0.0434782617 * kWeights[6])
        + (half4((max(color5, (float3(inv5.x, (inv5.y), (inv5.z)) * color5))), sample5.w) * (0.0434782617 * kWeights[5])
            + (half4((max(color4, (float3(inv4.x, (inv4.y), (inv4.z)) * color4))), sample4.w) * (0.0434782617 * kWeights[4])
                + (half4((max(color3, (float3(inv3.x, (inv3.y), (inv3.z)) * color3))), sample3.w) * (0.0434782617 * kWeights[3])
                    + (half4((max(color2, (float3(inv2.x, (inv2.y), (inv2.z)) * color2))), sample2.w) * (0.0434782617 * kWeights[2])
                        + (float4((max(color0, (float3(inv0.x, (inv0.y), (inv0.z)) * color0))) * weight0
                                + (max(color1, (float3(inv1.x, (inv1.y), (inv1.z)) * color1))) * weight1, sample0.w * weight0 + sample1.w * weight1)))))));
}

struct vs_composite_blur_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_composite_blur_p0_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: composite_blur (vs_3_0)
// Techniques: composite_blur (vs_3_0)
vs_composite_blur_p0_VS_OUT vs_composite_blur_p0(vs_composite_blur_p0_VS_IN i)
{
    vs_composite_blur_p0_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

// Techniques: composite_blur (ps_3_0)
half4 ps_composite_blur_p0(half2 texcoord : TEXCOORD) : COLOR
{
    // Composite the motion-blur buffer over the scene by blur strength.
    half4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    half3 diffuseColor = diffuseSample.xyz;
    half4 motionSample = tex2D(MOTIONBLUR_SAMPLER, texcoord);
    return float4((half)(motionSample.w * cvBlurParams.x) * (motionSample.xyz - diffuseColor) + diffuseColor, diffuseSample.w);
}

// Techniques: uvesovercliff (ps_2_0)
half4 ps_uvesovercliff_p0(half2 texcoord : TEXCOORD) : COLOR
{
    // Build a cell-aligned UV and a per-axis sign for the cliff pattern.
    half2 offsetUv = texcoord + (half2)cvTextureOffset.xy;
    float2 cellSign = offsetUv >= 0 ? 0.25 : -0.25;
    // Base intensity from the scene luminance, then a procedural pattern delta.
    half baseIntensity = 1.60000002 * (half)pow((half)(1.60000002 * (half)dot(float3(0.212500006, 0.715399981, 0.0720999986), (tex2D(DIFFUSEMAP_SAMPLER, texcoord).xyz))), 1.12000000);
    // Per-axis phase of the repeating cliff cells.
    float cellPhaseX = cellSign.x * frac(offsetUv.x / cellSign.x) + 3;
    float cellPhaseY = cellSign.y * frac(offsetUv.y / cellSign.y) + 3;
    half patternDelta = baseIntensity * saturate((half)frac(exp2(3.20367098 * cellPhaseX) * exp2(2.83257604 * cellPhaseY)) - 0.5) - baseIntensity;
    return half4(0.300000012 * patternDelta + baseIntensity, 0.300000012 * patternDelta + baseIntensity, 0.300000012 * patternDelta + baseIntensity, baseIntensity);
}

// Techniques: uvesovercliffdarken (ps_2_0)
half4 ps_uvesovercliffdarken_p0(half2 texcoord : TEXCOORD) : COLOR
{
    // Fade the scene colour toward the visual-effect fade colour.
    half4 sceneColor = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    return (half4)float4(lerp(sceneColor.xyz, cvVisualEffectFadeColour.xyz, cvVisualEffectFadeColour.w), sceneColor.w);
}

// Techniques: screen_passthru (ps_2_0)
// Pass the screen texture through unchanged.
half4 ps_screen_passthru_p0(half2 texcoord : TEXCOORD) : COLOR
{
    return (tex2D(DIFFUSEMAP_SAMPLER, texcoord));
}

struct vs_visualtreatment_p0_vs_1_1_2_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_visualtreatment_p0_vs_1_1_2_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

// Techniques: visualtreatment (vs_1_1), screen_passthru (vs_1_1)
// Techniques: screen_passthru (vs_1_1), visualtreatment (vs_1_1)
vs_visualtreatment_p0_vs_1_1_2_VS_OUT vs_visualtreatment_p0_vs_1_1_2(vs_visualtreatment_p0_vs_1_1_2_VS_IN i)
{
    vs_visualtreatment_p0_vs_1_1_2_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;
    o.texcoord1 = i.texcoord;

    return o;
}

struct ps_visualtreatment_p0_ps_1_1_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
};

// Techniques: visualtreatment (ps_1_1)
// Low-end visual treatment: add bloom, then tint by the treatment params.
float4 ps_visualtreatment_p0_ps_1_1(ps_visualtreatment_p0_ps_1_1_PS_IN i) : COLOR
{
    return float4(((tex2D(MISCMAP3_SAMPLER, i.texcoord1).xyz) * cfBloomScale + (tex2D(DIFFUSEMAP_SAMPLER, i.texcoord).xyz)) * cvVisualTreatmentParams.xxx, tex2D(DIFFUSEMAP_SAMPLER, i.texcoord).w);
}

technique visualtreatment <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_visualtreatment_p0_vs_1_1();
        PixelShader = compile ps_2_0 ps_visualtreatment_p0_ps_2_0();
    }
}

technique visualtreatment_enchanced <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_2_0 vs_visualtreatment_enchanced_p0();
        PixelShader = compile ps_2_0 ps_visualtreatment_enchanced_p0();
    }
}

technique motionblur <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_motionblur_p0();
        PixelShader = compile ps_3_0 ps_motionblur_p0();
    }
}

technique composite_blur <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_composite_blur_p0();
        PixelShader = compile ps_3_0 ps_composite_blur_p0();
    }
}

technique uvesovercliff <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_2_0 vs_visualtreatment_enchanced_p0();
        PixelShader = compile ps_2_0 ps_uvesovercliff_p0();
    }
}

technique uvesovercliffdarken <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_2_0 vs_visualtreatment_enchanced_p0();
        PixelShader = compile ps_2_0 ps_uvesovercliffdarken_p0();
    }
}

technique screen_passthru <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_visualtreatment_p0_vs_1_1_2();
        PixelShader = compile ps_2_0 ps_screen_passthru_p0();
    }
}

technique visualtreatment <int shader = 1;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_visualtreatment_p0_vs_1_1_2();
        PixelShader = compile ps_1_1 ps_visualtreatment_p0_ps_1_1();
    }
}
