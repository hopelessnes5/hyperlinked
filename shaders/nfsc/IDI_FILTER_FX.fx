// Effect: IDI_FILTER_FX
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
float4 FilterWeights[4] : FILTERWEIGHTS;
texture FilterTexture0 : FILTERTEXTURE0;
texture FilterTexture1 : FILTERTEXTURE1;
texture FilterTexture2 : FILTERTEXTURE2;
texture FilterTexture3 : FILTERTEXTURE3;
float3 LUMINANCE_VECTOR = float3(0.6125, 0.5154, 0.0721);

sampler filter_sampler0 = sampler_state
{
    Texture = <FilterTexture0>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

sampler filter_sampler1 = sampler_state
{
    Texture = <FilterTexture1>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

sampler filter_sampler2 = sampler_state
{
    Texture = <FilterTexture2>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

sampler filter_sampler3 = sampler_state
{
    Texture = <FilterTexture3>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

struct vs_filter_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
};

struct vs_filter_p0_VS_OUT
{
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
    float2 texcoord3 : TEXCOORD3;
};

// Techniques: filter (vs_1_1)
vs_filter_p0_VS_OUT vs_filter_p0(vs_filter_p0_VS_IN i)
{
    vs_filter_p0_VS_OUT o;

    o.position = i.position;
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = i.texcoord1.xy;
    o.texcoord2 = i.texcoord2.xy;
    o.texcoord3 = i.texcoord3.xy;

    return o;
}

float4 ps_filter_p0(float2 texcoord : TEXCOORD) : COLOR
{
    float4 t0 = tex2D(filter_sampler0, texcoord);
    return t0 * FilterWeights[0];
}

struct ps_filter_p1_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
};

float4 ps_filter_p1(ps_filter_p1_PS_IN i) : COLOR
{
    float4 t0 = tex2D(filter_sampler0, i.texcoord);
    float4 t1 = tex2D(filter_sampler1, i.texcoord1);
    return t0 * FilterWeights[0] + t1 * FilterWeights[1];
}

struct ps_filter_p2_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
};

float4 ps_filter_p2(ps_filter_p2_PS_IN i) : COLOR
{
    float4 t0 = tex2D(filter_sampler0, i.texcoord);
    float4 t1 = tex2D(filter_sampler1, i.texcoord1);
    float4 t2 = tex2D(filter_sampler2, i.texcoord2);
    return t0 * FilterWeights[0] + t1 * FilterWeights[1] + t2 * FilterWeights[2];
}

struct ps_filter_p3_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
    float2 texcoord3 : TEXCOORD3;
};

float4 ps_filter_p3(ps_filter_p3_PS_IN i) : COLOR
{
    float4 t0 = tex2D(filter_sampler0, i.texcoord);
    float4 t1 = tex2D(filter_sampler1, i.texcoord1);
    float4 t2 = tex2D(filter_sampler2, i.texcoord2);
    float4 t3 = tex2D(filter_sampler3, i.texcoord3);
    return t0 * FilterWeights[0] + t1 * FilterWeights[1] + t2 * FilterWeights[2] + t3 * FilterWeights[3];
}

struct ps_filter_p4_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
    float2 texcoord3 : TEXCOORD3;
};

float4 ps_filter_p4(ps_filter_p4_PS_IN i) : COLOR
{
    float3 t0 = tex2D(filter_sampler0, i.texcoord).xyz;
    float3 t1 = tex2D(filter_sampler1, i.texcoord1).xyz;
    float3 t2 = tex2D(filter_sampler2, i.texcoord2).xyz;
    float3 t3 = t0 * FilterWeights[0].xyz + t1 * FilterWeights[1].xyz + t2 * FilterWeights[2].xyz;
    float3 t4 = tex2D(filter_sampler3, i.texcoord3).xyz;
    float3 t5 = t4 * FilterWeights[3].xyz;
    return float4(t5 + t3, dot(LUMINANCE_VECTOR, t5 + t3));
}

struct ps_filter_p5_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
    float2 texcoord3 : TEXCOORD3;
};

float4 ps_filter_p5(ps_filter_p5_PS_IN i) : COLOR
{
    float4 t0 = tex2D(filter_sampler0, i.texcoord);
    float4 t1 = tex2D(filter_sampler1, i.texcoord1);
    float4 t2 = tex2D(filter_sampler2, i.texcoord2);
    float4 t3 = t0 * FilterWeights[0] + t1 * FilterWeights[1] + t2 * FilterWeights[2];
    float4 t4 = tex2D(filter_sampler3, i.texcoord3);
    float4 t5 = t4 * FilterWeights[3];
    return float4((t5.w + t3.w) * (t5.xyz + t3.xyz), t5.w + t3.w);
}

technique filter <int shader = 1;>
{
    pass p0
    {
        ColorWriteEnable = (ColorWriteMode);
        FogEnable = FALSE;
        CullMode = None;
        ZEnable = FALSE;
        ZWriteEnable = FALSE;
        VertexShader = compile vs_1_1 vs_filter_p0();
        PixelShader = compile ps_1_1 ps_filter_p0();
    }
    pass p1
    {
        ColorWriteEnable = (ColorWriteMode);
        FogEnable = FALSE;
        CullMode = None;
        ZEnable = FALSE;
        ZWriteEnable = FALSE;
        VertexShader = compile vs_1_1 vs_filter_p0();
        PixelShader = compile ps_1_1 ps_filter_p1();
    }
    pass p2
    {
        ColorWriteEnable = (ColorWriteMode);
        FogEnable = FALSE;
        CullMode = None;
        ZEnable = FALSE;
        ZWriteEnable = FALSE;
        VertexShader = compile vs_1_1 vs_filter_p0();
        PixelShader = compile ps_1_1 ps_filter_p2();
    }
    pass p3
    {
        ColorWriteEnable = (ColorWriteMode);
        FogEnable = FALSE;
        CullMode = None;
        ZEnable = FALSE;
        ZWriteEnable = FALSE;
        VertexShader = compile vs_1_1 vs_filter_p0();
        PixelShader = compile ps_1_1 ps_filter_p3();
    }
    pass p4
    {
        ColorWriteEnable = (ColorWriteMode);
        FogEnable = FALSE;
        CullMode = None;
        ZEnable = FALSE;
        ZWriteEnable = FALSE;
        VertexShader = compile vs_1_1 vs_filter_p0();
        PixelShader = compile ps_1_1 ps_filter_p4();
    }
    pass p5
    {
        ColorWriteEnable = (ColorWriteMode);
        FogEnable = FALSE;
        CullMode = None;
        ZEnable = FALSE;
        ZWriteEnable = FALSE;
        VertexShader = compile vs_1_1 vs_filter_p0();
        PixelShader = compile ps_1_1 ps_filter_p5();
    }
}
