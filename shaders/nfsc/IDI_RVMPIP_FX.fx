// Effect: IDI_RVMPIP_FX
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
shared float4 cvDownSampleOffset0 : REG_cvDownSampleOffset0;
shared float4 cvDownSampleOffset1 : REG_cvDownSampleOffset1;
shared float4 cvVisualEffectFadeColour : REG_cvVisualEffectFadeColour;
shared float4 cvVisualTreatmentParams : REG_cvVisualTreatmentParams;
shared float cfBloomScale : REG_cfBloomScale;
shared bool cbDepthOfFieldEnabled;
shared bool cbDrawDepthOfField;
shared float4 cvBlurParams : REG_cvBlurParams;
texture DIFFUSE_TEXTURE;

sampler DIFFUSEMAP_SAMPLER = sampler_state
{
    Texture = <DIFFUSE_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture OPACITYMAP_TEXTURE;

sampler OPACITYMAP_SAMPLER = sampler_state
{
    Texture = <OPACITYMAP_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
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
    MipFilter = None;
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

shared float cfRVMWorldBrightness : REG_cfRVMWorldBrightness;

samplerCUBE ENVIROMAP_SAMPLER = sampler_state
{
    AddressU = Mirror;
    AddressV = Mirror;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

struct vs_rvm_p0_vs_2_0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_rvm_p0_vs_2_0_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

// Techniques: rvm (vs_1_1, vs_2_0)
// Techniques: rvm (vs_2_0)
vs_rvm_p0_vs_2_0_VS_OUT vs_rvm_p0_vs_2_0(vs_rvm_p0_vs_2_0_VS_IN i)
{
    vs_rvm_p0_vs_2_0_VS_OUT o;

    // Rear-view mirror: split the vertical UV at y == 0 (step is 1 only when
    // ySquared is zero) and bias the mirror half upward by 0.25.
    float ySquared = i.texcoord.y * i.texcoord.y;
    o.color = i.color;
    o.position = i.position;
    o.texcoord = i.texcoord;
    o.texcoord1 = float4(i.texcoord.x, 0.5 * step(ySquared, -ySquared) + i.texcoord.y - 0.25, i.texcoord.zw);

    return o;
}

struct ps_rvm_p0_ps_2_0_PS_IN
{
    float3 color : COLOR;
    half2 texcoord : TEXCOORD;
    half2 texcoord1 : TEXCOORD1;
};

// Techniques: rvm (ps_2_0)
half4 ps_rvm_p0_ps_2_0(ps_rvm_p0_ps_2_0_PS_IN i) : COLOR
{
    // Rear-view mirror composite: the misc map (scaled by the visual treatment
    // parameter) indexes the volumetric colour look-up; opacity is the opacity
    // map's alpha attenuated by the vertex-colour blue channel.
    float3 volumeColour = tex3D(VOLUMEMAP_SAMPLER, (half3)((tex2D(MISCMAP1_SAMPLER, i.texcoord1).xyz) * cvVisualTreatmentParams.x)).xyz;
    float opacityAlpha = tex2D(OPACITYMAP_SAMPLER, i.texcoord).w;
    return (half4)float4(volumeColour, opacityAlpha * i.color.z);
}

struct vs_pip_p0_vs_2_0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_pip_p0_vs_2_0_VS_OUT
{
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

// Techniques: pip (vs_1_1, vs_2_0)
// Techniques: pip (vs_2_0)
vs_pip_p0_vs_2_0_VS_OUT vs_pip_p0_vs_2_0(vs_pip_p0_vs_2_0_VS_IN i)
{
    vs_pip_p0_vs_2_0_VS_OUT o;

    // Picture-in-picture: same y == 0 split, but the offset is taken from the
    // down-sample offset so the inset stays centred.
    float ySquared = i.texcoord.y * i.texcoord.y;
    o.position = i.position;
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = float4(i.texcoord.x, lerp(-cvDownSampleOffset0.x, cvDownSampleOffset0.x, step(ySquared, -ySquared)) + i.texcoord.y, i.texcoord.zw);

    return o;
}

struct ps_pip_p0_ps_2_0_PS_IN
{
    half2 texcoord : TEXCOORD;
    half2 texcoord1 : TEXCOORD1;
};

// Techniques: pip (ps_2_0)
half4 ps_pip_p0_ps_2_0(ps_pip_p0_ps_2_0_PS_IN i) : COLOR
{
    // Picture-in-picture composite: misc-map colour drives the volume lookup,
    // opacity is taken straight from the opacity map.
    float3 volumeColour = tex3D(VOLUMEMAP_SAMPLER, (half3)((tex2D(MISCMAP1_SAMPLER, i.texcoord1).xyz) * cvVisualTreatmentParams.x)).xyz;
    float opacityAlpha = tex2D(OPACITYMAP_SAMPLER, i.texcoord).w;
    return half4(volumeColour, opacityAlpha);
}

struct vs_pip_p0_vs_1_1_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_pip_p0_vs_1_1_VS_OUT
{
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

// Techniques: pip (vs_1_1, vs_2_0)
// Techniques: pip (vs_1_1)
vs_pip_p0_vs_1_1_VS_OUT vs_pip_p0_vs_1_1(vs_pip_p0_vs_1_1_VS_IN i)
{
    vs_pip_p0_vs_1_1_VS_OUT o;

    // Picture-in-picture: same y == 0 split, expanded by hand instead of lerp
    // because this profile has no lrp instruction.
    float ySquared = i.texcoord.y * i.texcoord.y;
    o.position = i.position;
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = float4(i.texcoord.x, step(ySquared, -ySquared) * (2 * cvDownSampleOffset0.x) - cvDownSampleOffset0.x + i.texcoord.y, i.texcoord.zw);

    return o;
}

struct ps_pip_p0_ps_1_1_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
};

// Techniques: pip (ps_1_1)
float4 ps_pip_p0_ps_1_1(ps_pip_p0_ps_1_1_PS_IN i) : COLOR
{
    return float4(tex2D(MISCMAP1_SAMPLER, i.texcoord).xyz, tex2D(OPACITYMAP_SAMPLER, i.texcoord1).w);
}

struct vs_rvm_p0_vs_1_1_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_rvm_p0_vs_1_1_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

// Techniques: rvm (vs_1_1, vs_2_0)
// Techniques: rvm (vs_1_1)
vs_rvm_p0_vs_1_1_VS_OUT vs_rvm_p0_vs_1_1(vs_rvm_p0_vs_1_1_VS_IN i)
{
    vs_rvm_p0_vs_1_1_VS_OUT o;

    // Rear-view mirror: split the vertical UV at y == 0 (step is 1 only when
    // ySquared is zero) and bias the mirror half upward by 0.25.
    float ySquared = i.texcoord.y * i.texcoord.y;
    o.color = i.color;
    o.position = i.position;
    o.texcoord = i.texcoord;
    o.texcoord1 = float4(i.texcoord.x, 0.5 * step(ySquared, -ySquared) + i.texcoord.y - 0.25, i.texcoord.zw);

    return o;
}

struct ps_rvm_p0_ps_1_1_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float4 color : COLOR;
};

// Techniques: rvm (ps_1_1)
float4 ps_rvm_p0_ps_1_1(ps_rvm_p0_ps_1_1_PS_IN i) : COLOR
{
    // Rear-view mirror composite (ps_1_1): misc-map colour with opacity alpha
    // attenuated by the vertex-colour blue channel.
    return float4(tex2D(MISCMAP1_SAMPLER, i.texcoord1).xyz, (tex2D(OPACITYMAP_SAMPLER, i.texcoord).w) * i.color.z);
}

technique rvm <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_2_0 vs_rvm_p0_vs_2_0();
        PixelShader = compile ps_2_0 ps_rvm_p0_ps_2_0();
    }
}

technique pip <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_2_0 vs_pip_p0_vs_2_0();
        PixelShader = compile ps_2_0 ps_pip_p0_ps_2_0();
    }
}

technique pip <int shader = 1;>
{
    pass p0
    {
        CullMode = None;
        VertexShader = compile vs_1_1 vs_pip_p0_vs_1_1();
        PixelShader = compile ps_1_1 ps_pip_p0_ps_1_1();
    }
}

technique rvm <int shader = 1;>
{
    pass p0
    {
        CullMode = None;
        AlphaBlendEnable = TRUE;
        SrcBlend = SrcAlpha;
        DestBlend = InvSrcAlpha;
        VertexShader = compile vs_1_1 vs_rvm_p0_vs_1_1();
        PixelShader = compile ps_1_1 ps_rvm_p0_ps_1_1();
    }
}
