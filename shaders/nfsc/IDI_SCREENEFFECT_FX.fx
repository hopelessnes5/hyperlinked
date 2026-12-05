// Effect: IDI_SCREENEFFECT_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_SCREENEFFECT_FX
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
shared float4 cavSampleOffsets[16] : REG_cavSampleOffsets;
shared float4 cavSampleWeights[16] : REG_cavSampleWeights;
shared float4 cvBlurParams : REG_cvBlurParams;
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

texture MISCMAP1_TEXTURE;

sampler MISCMAP1_SAMPLER = sampler_state
{
    Texture = <MISCMAP1_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture MISCMAP2_TEXTURE;

sampler MISCMAP2_SAMPLER = sampler_state
{
    Texture = <MISCMAP2_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

struct vs_TwoPassBlur_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_TwoPassBlur_p0_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: TwoPassBlur (vs_1_1), GaussBlur5x5 (vs_1_1), DownScale4x4 (vs_1_1), DownScale2x2 (vs_1_1), DownScale2x2ForMotionBlur (vs_1_1), DownScaleForBloom (vs_1_1), BlendTextures (vs_1_1), CombineReflectionColourAndHeadlightAlpha (vs_1_1)
// Techniques: TwoPassBlur (vs_1_1), GaussBlur5x5 (vs_1_1), DownScale4x4 (vs_1_1), DownScale2x2 (vs_1_1), DownScale2x2ForMotionBlur (vs_1_1), DownScaleForBloom (vs_1_1), BlendTextures (vs_1_1), CombineReflectionColourAndHeadlightAlpha (vs_1_1)
vs_TwoPassBlur_p0_VS_OUT vs_TwoPassBlur_p0(vs_TwoPassBlur_p0_VS_IN i)
{
    vs_TwoPassBlur_p0_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

// Techniques: TwoPassBlur (ps_2_0)
half4 ps_TwoPassBlur_p0(float2 texcoord : TEXCOORD) : COLOR
{
    return (half4)(cavSampleWeights[14] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[14].xy))) + (cavSampleWeights[13] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[13].xy))) + (cavSampleWeights[12] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[12].xy))) + (cavSampleWeights[11] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[11].xy))) + (cavSampleWeights[10] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[10].xy))) + (cavSampleWeights[9] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[9].xy))) + (cavSampleWeights[8] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[8].xy))) + (cavSampleWeights[7] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[7].xy))) + (cavSampleWeights[6] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[6].xy))) + (cavSampleWeights[5] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[5].xy))) + (cavSampleWeights[4] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[4].xy))) + (cavSampleWeights[3] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[3].xy))) + (cavSampleWeights[2] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[2].xy))) + (cavSampleWeights[0] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[0].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[1].xy))) * cavSampleWeights[1])))))))))))))));
}

// Techniques: GaussBlur5x5 (ps_2_0)
half4 ps_GaussBlur5x5_p0(float2 texcoord : TEXCOORD) : COLOR
{
    return (half4)(cavSampleWeights[12] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[12].xy))) + (cavSampleWeights[11] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[11].xy))) + (cavSampleWeights[10] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[10].xy))) + (cavSampleWeights[9] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[9].xy))) + (cavSampleWeights[8] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[8].xy))) + (cavSampleWeights[7] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[7].xy))) + (cavSampleWeights[6] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[6].xy))) + (cavSampleWeights[5] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[5].xy))) + (cavSampleWeights[4] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[4].xy))) + (cavSampleWeights[3] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[3].xy))) + (cavSampleWeights[2] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[2].xy))) + (cavSampleWeights[0] * (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[0].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[1].xy))) * cavSampleWeights[1])))))))))))));
}

// Techniques: DownScale4x4 (ps_2_0)
half4 ps_DownScale4x4_p0(float2 texcoord : TEXCOORD) : COLOR
{
    return 0.0625 * ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[15].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[14].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[13].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[12].xy))) + (((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[10].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[9].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[8].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[7].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[6].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[5].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[4].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[3].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[2].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[0].xy))) + (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[1].xy))))))))))))) + (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[11].xy))))))));
}

// Techniques: DownScale2x2 (ps_2_0)
half4 ps_DownScale2x2_p0(float2 texcoord : TEXCOORD) : COLOR
{
    return 0.25 * ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[3].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[2].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[0].xy))) + (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[1].xy))))));
}

// Techniques: DownScale2x2ForMotionBlur (ps_2_0)
half4 ps_DownScale2x2ForMotionBlur_p0(float2 texcoord : TEXCOORD) : COLOR
{
    half2 t0 = texcoord + cavSampleOffsets[1].xy;
    half2 t1 = texcoord + cavSampleOffsets[0].xy;
    half2 t2 = texcoord + cavSampleOffsets[2].xy;
    half2 t3 = texcoord + cavSampleOffsets[3].xy;
    half4 t12 = 0.25 * ((tex2D(DIFFUSEMAP_SAMPLER, t3)).xywz + ((tex2D(DIFFUSEMAP_SAMPLER, t2)).xywz + ((tex2D(DIFFUSEMAP_SAMPLER, t1)).xywz + (tex2D(DIFFUSEMAP_SAMPLER, t0)).xywz)));
    half t14 = saturate((1 / -0.25 * ((tex2D(DEPTHBUFFER_SAMPLER, t3).x) + ((tex2D(DEPTHBUFFER_SAMPLER, t2).x) + ((tex2D(DEPTHBUFFER_SAMPLER, t1).x) + (tex2D(DEPTHBUFFER_SAMPLER, t0).x)))) + 1) * cvBlurParams.x + cvBlurParams.y);
    return half4((t12.z * t12.xyw + t12.xyw) * t14, t14);
}

// Techniques: DownScaleForBloom (ps_2_0)
half4 ps_DownScaleForBloom_p0(float2 texcoord : TEXCOORD) : COLOR
{
    half4 t16 = 0.0625 * ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[15].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[14].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[13].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[12].xy))) + (((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[10].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[9].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[8].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[7].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[6].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[5].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[4].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[3].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[2].xy))) + ((tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[0].xy))) + (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[1].xy))))))))))))) + (tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[11].xy))))))));
    half t17 = saturate(t16.w);
    return half4(t16.xyz * ((t16.xyz * t16.xyz) * t17), t17);
}

// Techniques: BlendTextures (ps_2_0)
half4 ps_BlendTextures_p0(half2 texcoord : TEXCOORD) : COLOR
{
    return (half4)((tex2D(DIFFUSEMAP_SAMPLER, texcoord)) * cavSampleWeights[0].x + ((tex2D(MISCMAP1_SAMPLER, texcoord)) * cavSampleWeights[0].y));
}

// Techniques: CombineReflectionColourAndHeadlightAlpha (ps_2_0)
half4 ps_CombineReflectionColourAndHeadlightAlpha_p0(half2 texcoord : TEXCOORD) : COLOR
{
    return (half4)float4((tex2D(DIFFUSEMAP_SAMPLER, texcoord).xyz), dot(float3(0.212500006, 0.715399981, 0.0720999986), (tex2D(MISCMAP1_SAMPLER, texcoord).xyz)));
}

technique TwoPassBlur <int shader = 2;>
{
    pass p0
    {
        CullMode = None;
        VertexShader = compile vs_1_1 vs_TwoPassBlur_p0();
        PixelShader = compile ps_2_0 ps_TwoPassBlur_p0();
    }
}

technique GaussBlur5x5 <int shader = 2;>
{
    pass p0
    {
        CullMode = None;
        VertexShader = compile vs_1_1 vs_TwoPassBlur_p0();
        PixelShader = compile ps_2_0 ps_GaussBlur5x5_p0();
    }
}

technique DownScale4x4 <int shader = 2;>
{
    pass p0
    {
        CullMode = None;
        VertexShader = compile vs_1_1 vs_TwoPassBlur_p0();
        PixelShader = compile ps_2_0 ps_DownScale4x4_p0();
    }
}

technique DownScale2x2 <int shader = 2;>
{
    pass p0
    {
        CullMode = None;
        VertexShader = compile vs_1_1 vs_TwoPassBlur_p0();
        PixelShader = compile ps_2_0 ps_DownScale2x2_p0();
    }
}

technique DownScale2x2ForMotionBlur <int shader = 2;>
{
    pass p0
    {
        CullMode = None;
        VertexShader = compile vs_1_1 vs_TwoPassBlur_p0();
        PixelShader = compile ps_2_0 ps_DownScale2x2ForMotionBlur_p0();
    }
}

technique DownScaleForBloom <int shader = 2;>
{
    pass p0
    {
        CullMode = None;
        VertexShader = compile vs_1_1 vs_TwoPassBlur_p0();
        PixelShader = compile ps_2_0 ps_DownScaleForBloom_p0();
    }
}

technique BlendTextures <int shader = 2;>
{
    pass p0
    {
        CullMode = None;
        VertexShader = compile vs_1_1 vs_TwoPassBlur_p0();
        PixelShader = compile ps_2_0 ps_BlendTextures_p0();
    }
}

technique CombineReflectionColourAndHeadlightAlpha <int shader = 2;>
{
    pass p0
    {
        CullMode = None;
        VertexShader = compile vs_1_1 vs_TwoPassBlur_p0();
        PixelShader = compile ps_2_0 ps_CombineReflectionColourAndHeadlightAlpha_p0();
    }
}
