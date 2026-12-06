// Effect: IDI_HDR_FX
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
shared float cfMiddleGray : MIDDLE_GRAY;
shared float cfVisualEffectBrightness : VISUAL_EFFECT_BRIGHTNESS;
float4 cvTextureOffset : TEXTUREOFFSET;
shared float4 cavSampleOffsets[16] : SAMPLEOFFSETS;
shared float4 cavSampleWeights[16] : SAMPLEWEIGHTS;
shared float cfBloomScale : BLOOM_SCALE;
shared float cfBrightPassThreshold : BRIGHT_PASS_THRESHOLD;
shared float4 cvCoeffs0 : CURVE_COEFFS_0;
texture DIFFUSEMAP_TEXTURE;

sampler DIFFUSEMAP_SAMPLER = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
    AddressU = (BaseAddressU);
    AddressV = (BaseAddressV);
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
};

sampler MISCMAP1_SAMPLER = sampler_state
{
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

sampler MISCMAP2_SAMPLER = sampler_state
{
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

struct vs_finalhdrpass_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_finalhdrpass_p0_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: finalhdrpass (vs_1_1), screen_passthru (vs_1_1), yuvmovie (vs_1_1), screen_passthru_alpha_tag (vs_1_1), downscale4x4_t0_uves_hdr (vs_1_1), bloom (vs_1_1), blur (vs_1_1), calculate_luminance (vs_1_1), calculate_adaptation (vs_1_1), attenuate (vs_1_1), TwoPassBlur (vs_1_1), GaussBlur5x5 (vs_1_1), DebugShowRedChannel (vs_1_1)
// Techniques: finalhdrpass (vs_1_1), screen_passthru (vs_1_1), yuvmovie (vs_1_1), screen_passthru_alpha_tag (vs_1_1), downscale4x4_t0_uves_hdr (vs_1_1), bloom (vs_1_1), blur (vs_1_1), calculate_luminance (vs_1_1), calculate_adaptation (vs_1_1), attenuate (vs_1_1), TwoPassBlur (vs_1_1), GaussBlur5x5 (vs_1_1), DebugShowRedChannel (vs_1_1)
vs_finalhdrpass_p0_VS_OUT vs_finalhdrpass_p0(vs_finalhdrpass_p0_VS_IN i)
{
    vs_finalhdrpass_p0_VS_OUT o;

    o.color = 2004318080;
    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

// Techniques: finalhdrpass (ps_2_0)
// Final composite: combine HDR colour scaled by middle gray / adapted
// luminance with the bloom buffer, preserving the source alpha.
float4 ps_finalhdrpass_p0(float2 texcoord : TEXCOORD) : COLOR
{
    float3 hdrColor = tex2D(DIFFUSEMAP_SAMPLER, texcoord).xyz;
    float3 bloomColor = tex2D(MISCMAP1_SAMPLER, texcoord).xyz;
    float adaptedLuminance = (tex2D(MISCMAP2_SAMPLER, 0.5).x) + 0.00100000005;
    return float4(2 * hdrColor.xy * cfMiddleGray * (1 / adaptedLuminance) + bloomColor.xy * cfBloomScale, 2 * hdrColor.z * cfMiddleGray / adaptedLuminance + bloomColor.z * cfBloomScale, tex2D(DIFFUSEMAP_SAMPLER, texcoord).w);
}

struct vs_world_masked_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_world_masked_p0_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: world_masked (vs_1_1)
// Techniques: world_masked (vs_1_1)
vs_world_masked_p0_VS_OUT vs_world_masked_p0(vs_world_masked_p0_VS_IN i)
{
    vs_world_masked_p0_VS_OUT o;

    o.color = i.color;
    o.position = mul(i.position, WorldViewProj);
    o.texcoord = i.texcoord + cvTextureOffset;

    return o;
}

// Techniques: world_masked (ps_2_0)
// Modulate the diffuse texture by the misc map.
float4 ps_world_masked_p0(float2 texcoord : TEXCOORD) : COLOR
{
    return (tex2D(DIFFUSEMAP_SAMPLER, texcoord)) * (tex2D(MISCMAP1_SAMPLER, texcoord));
}

// Techniques: screen_passthru (ps_2_0)
// Pass the screen texture through unchanged.
float4 ps_screen_passthru_p0(float2 texcoord : TEXCOORD) : COLOR
{
    return tex2D(DIFFUSEMAP_SAMPLER, texcoord);
}

// Techniques: yuvmovie (ps_2_0)
// YUV to RGB conversion for movie playback.
float4 ps_yuvmovie_p0(float2 texcoord : TEXCOORD) : COLOR
{
    float luma = 1.16438305 * (tex2D(DIFFUSEMAP_SAMPLER, texcoord).x);
    float chromaU = (tex2D(MISCMAP1_SAMPLER, float2(0, texcoord.y)).y) - 0.5;
    float chromaV = (tex2D(MISCMAP2_SAMPLER, float2(0, texcoord.y)).z) - 0.5;
    return float4(luma + 1.59602702 * chromaV, luma - 0.391761988 * chromaU - 0.812968016 * chromaV, luma + 2.01723194 * chromaU, 0);
}

// Techniques: screen_passthru_alpha_tag (ps_2_0)
// Premultiply RGB by alpha and tag alpha with luminance.
float4 ps_screen_passthru_alpha_tag_p0(float2 texcoord : TEXCOORD) : COLOR
{
    float4 sceneColor = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    return float4(sceneColor.xyz * sceneColor.w, dot(float3(0.212500006, 0.715399981, 0.0720999986), sceneColor.xyz));
}

struct ps_downscale4x4_t0_uves_hdr_p0_PS_OUT
{
    float4 color : COLOR;
    float4 color1 : COLOR1;
};

// Techniques: downscale4x4_t0_uves_hdr (ps_2_0)
// Techniques: downscale4x4_t0_uves_hdr (ps_2_0)
// 4x4 box downscale; the second output is weighted by the accumulated alpha.
ps_downscale4x4_t0_uves_hdr_p0_PS_OUT ps_downscale4x4_t0_uves_hdr_p0(float2 texcoord : TEXCOORD)
{
    ps_downscale4x4_t0_uves_hdr_p0_PS_OUT o;

    // Sum all 16 offset taps of the source texture.
    float4 tapSum = (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[0].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[1].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[2].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[3].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[4].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[5].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[6].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[7].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[8].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[9].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[10].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[11].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[12].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[13].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[14].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[15].xy));
    o.color = float4(0.0625 * tapSum.xyz, dot(float3(0.212500006, 0.715399981, 0.0720999986), 0.0625 * tapSum.xyz));
    o.color1 = 0.0625 * float4(tapSum.xyz * (-0.0625 * tapSum.w + 1), tapSum.w);

    return o;
}

// Techniques: bloom (ps_2_0), TwoPassBlur (ps_2_0)
// Weighted 16-tap bloom blur.
float4 ps_bloom_p0(float2 texcoord : TEXCOORD) : COLOR
{
    return cavSampleWeights[0] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[0].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[1].xy)) * cavSampleWeights[1]
    + cavSampleWeights[2] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[2].xy))
    + cavSampleWeights[3] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[3].xy))
    + cavSampleWeights[4] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[4].xy))
    + cavSampleWeights[5] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[5].xy))
    + cavSampleWeights[6] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[6].xy))
    + cavSampleWeights[7] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[7].xy))
    + cavSampleWeights[8] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[8].xy))
    + cavSampleWeights[9] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[9].xy))
    + cavSampleWeights[10] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[10].xy))
    + cavSampleWeights[11] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[11].xy))
    + cavSampleWeights[12] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[12].xy))
    + cavSampleWeights[13] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[13].xy))
    + cavSampleWeights[14] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[14].xy))
    + cavSampleWeights[15] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[15].xy));
}

// Techniques: blur (ps_2_0), GaussBlur5x5 (ps_2_0)
// Weighted 13-tap Gaussian blur.
float4 ps_blur_p0(float2 texcoord : TEXCOORD) : COLOR
{
    return cavSampleWeights[0] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[0].xy))
    + (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[1].xy)) * cavSampleWeights[1]
    + cavSampleWeights[2] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[2].xy))
    + cavSampleWeights[3] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[3].xy))
    + cavSampleWeights[4] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[4].xy))
    + cavSampleWeights[5] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[5].xy))
    + cavSampleWeights[6] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[6].xy))
    + cavSampleWeights[7] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[7].xy))
    + cavSampleWeights[8] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[8].xy))
    + cavSampleWeights[9] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[9].xy))
    + cavSampleWeights[10] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[10].xy))
    + cavSampleWeights[11] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[11].xy))
    + cavSampleWeights[12] * (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[12].xy));
}

struct vs_brightpass_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_brightpass_p0_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: brightpass (vs_2_0)
// Techniques: brightpass (vs_2_0)
vs_brightpass_p0_VS_OUT vs_brightpass_p0(vs_brightpass_p0_VS_IN i)
{
    vs_brightpass_p0_VS_OUT o;

    o.color = 2004318080;
    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

// Techniques: brightpass (ps_2_0)
// Tone-map by adapted luminance, then extract and re-weight the bright part.
float4 ps_brightpass_p0(float2 texcoord : TEXCOORD) : COLOR
{
    float3 toneMapped = (tex2D(DIFFUSEMAP_SAMPLER, texcoord).xyz) * (cfMiddleGray / (max((tex2D(MISCMAP1_SAMPLER, 0.5).x), cfMiddleGray) + 0.00100000005));
    float brightAmount = max(max(max(toneMapped.x, toneMapped.y), toneMapped.z) - cfBrightPassThreshold, 0);
    return float4(toneMapped * (2 * brightAmount / (brightAmount + cfBrightPassThreshold)), tex2D(DIFFUSEMAP_SAMPLER, texcoord).w);
}

// Techniques: calculate_luminance (ps_2_0)
// Average luminance over nine offset taps.
float4 ps_calculate_luminance_p0(float2 texcoord : TEXCOORD) : COLOR
{
    float luminanceSum = dot(float3(0.212500006, 0.715399981, 0.0720999986), (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[0].xy).xyz))
    + dot(float3(0.212500006, 0.715399981, 0.0720999986), (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[1].xy).xyz))
    + dot(float3(0.212500006, 0.715399981, 0.0720999986), (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[2].xy).xyz))
    + dot(float3(0.212500006, 0.715399981, 0.0720999986), (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[3].xy).xyz))
    + dot(float3(0.212500006, 0.715399981, 0.0720999986), (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[4].xy).xyz))
    + dot(float3(0.212500006, 0.715399981, 0.0720999986), (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[5].xy).xyz))
    + dot(float3(0.212500006, 0.715399981, 0.0720999986), (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[6].xy).xyz))
    + dot(float3(0.212500006, 0.715399981, 0.0720999986), (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[7].xy).xyz))
    + dot(float3(0.212500006, 0.715399981, 0.0720999986), (tex2D(DIFFUSEMAP_SAMPLER, texcoord + cavSampleOffsets[8].xy).xyz));
    return float4(0.111111112 * luminanceSum, 0.111111112 * luminanceSum, 0.111111112 * luminanceSum, 1);
}

// Techniques: calculate_adaptation (ps_2_0)
// Blend the previous adapted luminance toward the current one.
float4 ps_calculate_adaptation_p0() : COLOR
{
    float currentLuminance = tex2D(DIFFUSEMAP_SAMPLER, 0.5).x;
    float previousLuminance = tex2D(MISCMAP1_SAMPLER, 0.5).x;
    return float4(lerp(previousLuminance, currentLuminance, 0.0199999996), lerp(previousLuminance, currentLuminance, 0.0199999996), lerp(previousLuminance, currentLuminance, 0.0199999996), 1);
}

// Techniques: attenuate (ps_2_0)
// Scale by the curve coefficients and subtract a small bias.
float4 ps_attenuate_p0(float2 texcoord : TEXCOORD) : COLOR
{
    return float4((tex2D(DIFFUSEMAP_SAMPLER, texcoord).xyz) * cvCoeffs0.xyz - 0.00170000002, tex2D(DIFFUSEMAP_SAMPLER, texcoord).w);
}

// Techniques: DebugShowRedChannel (ps_2_0)
// Debug view: show the red channel as grey.
float4 ps_DebugShowRedChannel_p0(float2 texcoord : TEXCOORD) : COLOR
{
    return float4(tex2D(DIFFUSEMAP_SAMPLER, texcoord).xxx, 1);
}

technique finalhdrpass <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_finalhdrpass_p0();
        PixelShader = compile ps_2_0 ps_finalhdrpass_p0();
    }
}

technique world_masked <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_world_masked_p0();
        PixelShader = compile ps_2_0 ps_world_masked_p0();
    }
}

technique screen_passthru <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_finalhdrpass_p0();
        PixelShader = compile ps_2_0 ps_screen_passthru_p0();
    }
}

technique yuvmovie <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_finalhdrpass_p0();
        PixelShader = compile ps_2_0 ps_yuvmovie_p0();
    }
}

technique screen_passthru_alpha_tag <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_finalhdrpass_p0();
        PixelShader = compile ps_2_0 ps_screen_passthru_alpha_tag_p0();
    }
}

technique downscale4x4_t0_uves_hdr <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_finalhdrpass_p0();
        PixelShader = compile ps_2_0 ps_downscale4x4_t0_uves_hdr_p0();
    }
}

technique bloom <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_finalhdrpass_p0();
        PixelShader = compile ps_2_0 ps_bloom_p0();
    }
}

technique blur <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_finalhdrpass_p0();
        PixelShader = compile ps_2_0 ps_blur_p0();
    }
}

technique brightpass <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_2_0 vs_brightpass_p0();
        PixelShader = compile ps_2_0 ps_brightpass_p0();
    }
}

technique calculate_luminance <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_finalhdrpass_p0();
        PixelShader = compile ps_2_0 ps_calculate_luminance_p0();
    }
}

technique calculate_adaptation <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_finalhdrpass_p0();
        PixelShader = compile ps_2_0 ps_calculate_adaptation_p0();
    }
}

technique attenuate <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_finalhdrpass_p0();
        PixelShader = compile ps_2_0 ps_attenuate_p0();
    }
}

technique TwoPassBlur <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_finalhdrpass_p0();
        PixelShader = compile ps_2_0 ps_bloom_p0();
    }
}

technique GaussBlur5x5 <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_finalhdrpass_p0();
        PixelShader = compile ps_2_0 ps_blur_p0();
    }
}

technique DebugShowRedChannel <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_finalhdrpass_p0();
        PixelShader = compile ps_2_0 ps_DebugShowRedChannel_p0();
    }
}
