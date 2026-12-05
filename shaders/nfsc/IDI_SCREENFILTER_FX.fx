// Effect: IDI_SCREENFILTER_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_SCREENFILTER_FX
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
texture GAINMAP;
texture RAMPMAP;
float FilterBlend : FILTERBLEND;
float SaturationScale = 0.4;
float4 TintColor : TINTCOLOR;
shared float4 ScreenOffset : SCREENOFFSET;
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

sampler samp = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

sampler samp_gainmap = sampler_state
{
    Texture = <GAINMAP>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

sampler samp_rampmap = sampler_state
{
    Texture = <RAMPMAP>;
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
    float4 texcoord : TEXCOORD;
};

// Techniques: filter (vs_1_1)
// Techniques: filter (vs_1_1)
vs_filter_p0_VS_OUT vs_filter_p0(vs_filter_p0_VS_IN i)
{
    vs_filter_p0_VS_OUT o;

    o.color = i.color;
    o.position = i.position;
    o.texcoord = i.texcoord;

    return o;
}

// Techniques: filter (ps_1_1)
float4 ps_filter_p0(float2 texcoord : TEXCOORD) : COLOR
{
    float3 t0 = tex2D(samp, texcoord).xyz;
    float t1 = dot(float3(0.300000012, 0.589999974, 0.109999999), t0);
    return float4(t0, t1) * (1 - TintColor.w) + (t1 * TintColor.w);
}

// Techniques: filter (ps_1_1)
float4 ps_filter_p1(float2 texcoord : TEXCOORD) : COLOR
{
    float4 t1 = tex2D(samp, texcoord);
    float t3 = tex2D(samp_gainmap, t1.wx).w;
    return lerp(t1, float4((tex2D(samp_gainmap, (tex2D(samp, texcoord).yz)).xyz), t3), (saturate(1 - t3)));
}

technique filter <int shader = 1;>
{
    pass p0
    {
        FogEnable = FALSE;
        ColorWriteEnable = 15;
        CullMode = None;
        ZEnable = FALSE;
        ZWriteEnable = FALSE;
        VertexShader = compile vs_1_1 vs_filter_p0();
        PixelShader = compile ps_1_1 ps_filter_p0();
    }
    pass p1
    {
        FogEnable = FALSE;
        ColorWriteEnable = 15;
        CullMode = None;
        ZEnable = FALSE;
        ZWriteEnable = FALSE;
        VertexShader = compile vs_1_1 vs_filter_p0();
        PixelShader = compile ps_1_1 ps_filter_p1();
    }
}
