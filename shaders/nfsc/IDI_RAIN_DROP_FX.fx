// Effect: IDI_RAIN_DROP_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_RAIN_DROP_FX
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
texture DIFFUSEMAP_TEXTURE;
texture DISPLACEMAP;
float4 RAINDROPOFFSET;
float RAINDROPALPHA;

sampler samp = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

sampler sampdisplace = sampler_state
{
    Texture = <DISPLACEMAP>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

struct vs_filter_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_filter_p0_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
};

// Techniques: filter (vs_1_1)
// Techniques: filter (vs_1_1)
vs_filter_p0_VS_OUT vs_filter_p0(vs_filter_p0_VS_IN i)
{
    vs_filter_p0_VS_OUT o;

    o.color = i.color;
    o.position = i.position;
    o.texcoord = i.texcoord.xy;

    return o;
}

// Techniques: filter (ps_2_0)
half4 ps_filter_p0(half2 texcoord : TEXCOORD) : COLOR
{
    half3 t0 = tex2D(sampdisplace, texcoord).yzw;
    return (half4)float4(1.20000005 * (tex2D(samp, (half2)(t0.xy * RAINDROPOFFSET.zw + RAINDROPOFFSET.xy)).xyz), t0.z * RAINDROPALPHA);
}

technique filter <int shader = 2;>
{
    pass p0
    {
        FogEnable = FALSE;
        ColorWriteEnable = 7;
        AlphaTestEnable = FALSE;
        AlphaBlendEnable = TRUE;
        SrcBlend = SrcAlpha;
        DestBlend = InvSrcAlpha;
        CullMode = None;
        TexCoordIndex[0] = 0;
        TexCoordIndex[1] = 1;
        TexCoordIndex[2] = 2;
        ZEnable = FALSE;
        ZWriteEnable = FALSE;
        VertexShader = compile vs_1_1 vs_filter_p0();
        PixelShader = compile ps_2_0 ps_filter_p0();
    }
}
