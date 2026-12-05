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
vs_TwoPassBlur_p0_VS_OUT vs_TwoPassBlur_p0(vs_TwoPassBlur_p0_VS_IN i)
{
    vs_TwoPassBlur_p0_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

half4 ps_TwoPassBlur_p0(float2 texcoord : TEXCOORD) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[1].xy));
    half4 t1 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[0].xy));
    half4 t2 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[2].xy));
    half4 t3 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[3].xy));
    half4 t4 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[4].xy));
    half4 t5 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[5].xy));
    half4 t6 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[6].xy));
    half4 t7 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[7].xy));
    half4 t8 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[8].xy));
    half4 t9 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[9].xy));
    half4 t10 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[10].xy));
    half4 t11 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[11].xy));
    half4 t12 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[12].xy));
    half4 t13 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[13].xy));
    half4 t14 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[14].xy));
    half4 t15 = t0 * cavSampleWeights[1];
    half4 t16 = cavSampleWeights[0] * t1 + t15;
    half4 t17 = cavSampleWeights[2] * t2 + t16;
    half4 t18 = cavSampleWeights[3] * t3 + t17;
    half4 t19 = cavSampleWeights[4] * t4 + t18;
    half4 t20 = cavSampleWeights[5] * t5 + t19;
    half4 t21 = cavSampleWeights[6] * t6 + t20;
    half4 t22 = cavSampleWeights[7] * t7 + t21;
    half4 t23 = cavSampleWeights[8] * t8 + t22;
    half4 t24 = cavSampleWeights[9] * t9 + t23;
    half4 t25 = cavSampleWeights[10] * t10 + t24;
    half4 t26 = cavSampleWeights[11] * t11 + t25;
    half4 t27 = cavSampleWeights[12] * t12 + t26;
    half4 t28 = cavSampleWeights[13] * t13 + t27;
    return (half4)(cavSampleWeights[14] * t14 + t28);
}

half4 ps_GaussBlur5x5_p0(float2 texcoord : TEXCOORD) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[1].xy));
    half4 t1 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[0].xy));
    half4 t2 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[2].xy));
    half4 t3 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[3].xy));
    half4 t4 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[4].xy));
    half4 t5 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[5].xy));
    half4 t6 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[6].xy));
    half4 t7 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[7].xy));
    half4 t8 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[8].xy));
    half4 t9 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[9].xy));
    half4 t10 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[10].xy));
    half4 t11 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[11].xy));
    half4 t12 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[12].xy));
    half4 t13 = t0 * cavSampleWeights[1];
    half4 t14 = cavSampleWeights[0] * t1 + t13;
    half4 t15 = cavSampleWeights[2] * t2 + t14;
    half4 t16 = cavSampleWeights[3] * t3 + t15;
    half4 t17 = cavSampleWeights[4] * t4 + t16;
    half4 t18 = cavSampleWeights[5] * t5 + t17;
    half4 t19 = cavSampleWeights[6] * t6 + t18;
    half4 t20 = cavSampleWeights[7] * t7 + t19;
    half4 t21 = cavSampleWeights[8] * t8 + t20;
    half4 t22 = cavSampleWeights[9] * t9 + t21;
    half4 t23 = cavSampleWeights[10] * t10 + t22;
    half4 t24 = cavSampleWeights[11] * t11 + t23;
    return (half4)(cavSampleWeights[12] * t12 + t24);
}

half4 ps_DownScale4x4_p0(float2 texcoord : TEXCOORD) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[0].xy));
    half4 t1 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[10].xy));
    half4 t2 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[11].xy));
    half4 t3 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[12].xy));
    half4 t4 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[13].xy));
    half4 t5 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[14].xy));
    half4 t6 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[15].xy));
    half4 t7 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[1].xy));
    half4 t8 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[2].xy));
    half4 t9 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[3].xy));
    half4 t10 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[4].xy));
    half4 t11 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[5].xy));
    half4 t12 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[6].xy));
    half4 t13 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[7].xy));
    half4 t14 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[8].xy));
    half4 t15 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[9].xy));
    return 0.0625 * (t6 + (t5 + (t4 + (t3 + ((t1 + (t15 + (t14 + (t13 + (t12 + (t11 + (t10 + (t9 + (t8 + (t0 + t7)))))))))) + t2)))));
}

half4 ps_DownScale2x2_p0(float2 texcoord : TEXCOORD) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[0].xy));
    half4 t1 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[1].xy));
    half4 t2 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[2].xy));
    half4 t3 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[3].xy));
    return 0.25 * (t3 + (t2 + (t0 + t1)));
}

half4 ps_DownScale2x2ForMotionBlur_p0(float2 texcoord : TEXCOORD) : COLOR
{
    half2 t0 = texcoord + cavSampleOffsets[1].xy;
    half2 t1 = texcoord + cavSampleOffsets[0].xy;
    half2 t2 = texcoord + cavSampleOffsets[2].xy;
    half2 t3 = texcoord + cavSampleOffsets[3].xy;
    half t4 = tex2D(DEPTHBUFFER_SAMPLER, t0).x;
    half t5 = tex2D(DEPTHBUFFER_SAMPLER, t1).x;
    half t6 = tex2D(DEPTHBUFFER_SAMPLER, t2).x;
    half t7 = tex2D(DEPTHBUFFER_SAMPLER, t3).x;
    half4 t8 = tex2D(DIFFUSEMAP_SAMPLER, t0);
    half4 t9 = tex2D(DIFFUSEMAP_SAMPLER, t1);
    half4 t10 = tex2D(DIFFUSEMAP_SAMPLER, t2);
    half4 t11 = tex2D(DIFFUSEMAP_SAMPLER, t3);
    half4 t12 = 0.25 * (t11.xywz + (t10.xywz + (t9.xywz + t8.xywz)));
    half t13 = 1 / -0.25 * (t7 + (t6 + (t5 + t4))) + 1;
    half t14 = saturate(t13 * cvBlurParams.x + cvBlurParams.y);
    return half4((t12.z * t12.xyw + t12.xyw) * t14, t14);
}

half4 ps_DownScaleForBloom_p0(float2 texcoord : TEXCOORD) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[0].xy));
    half4 t1 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[10].xy));
    half4 t2 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[11].xy));
    half4 t3 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[12].xy));
    half4 t4 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[13].xy));
    half4 t5 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[14].xy));
    half4 t6 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[15].xy));
    half4 t7 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[1].xy));
    half4 t8 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[2].xy));
    half4 t9 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[3].xy));
    half4 t10 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[4].xy));
    half4 t11 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[5].xy));
    half4 t12 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[6].xy));
    half4 t13 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[7].xy));
    half4 t14 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[8].xy));
    half4 t15 = tex2D(DIFFUSEMAP_SAMPLER, (half2)(texcoord + cavSampleOffsets[9].xy));
    half4 t16 = 0.0625 * (t6 + (t5 + (t4 + (t3 + ((t1 + (t15 + (t14 + (t13 + (t12 + (t11 + (t10 + (t9 + (t8 + (t0 + t7)))))))))) + t2)))));
    half t17 = saturate(t16.w);
    return half4(t16.xyz * ((t16.xyz * t16.xyz) * t17), t17);
}

half4 ps_BlendTextures_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half4 t0 = tex2D(MISCMAP1_SAMPLER, texcoord);
    half4 t1 = tex2D(DIFFUSEMAP_SAMPLER, texcoord);
    half4 t2 = t0 * cavSampleWeights[0].y;
    return (half4)(t1 * cavSampleWeights[0].x + t2);
}

half4 ps_CombineReflectionColourAndHeadlightAlpha_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half3 t0 = tex2D(DIFFUSEMAP_SAMPLER, texcoord).xyz;
    half3 t1 = tex2D(MISCMAP1_SAMPLER, texcoord).xyz;
    return (half4)float4(t0, dot(float3(0.212500006, 0.715399981, 0.0720999986), t1));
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
