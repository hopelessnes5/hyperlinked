// Effect: IDI_FE_MASK_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_FE_MASK_FX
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
shared int FECOLORWRITEFLAG;
texture FEMaskMap;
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

sampler samp_mask = sampler_state
{
    Texture = <FEMaskMap>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

struct vs_world_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

struct vs_world_p0_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
};

// Techniques: world (vs_1_1)
// Techniques: world (vs_1_1)
vs_world_p0_VS_OUT vs_world_p0(vs_world_p0_VS_IN i)
{
    vs_world_p0_VS_OUT o;

    o.color = i.color * float4(2, 2, 2, 1);
    o.position = mul(i.position, WorldViewProj);
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = i.texcoord1.xy;

    return o;
}

struct ps_world_p0_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float4 color : COLOR;
};

// Techniques: world (ps_1_1)
// Pixel stage: keep diffuse RGB, scale alpha by the mask texture, then modulate
// by the vertex colour.
float4 ps_world_p0(ps_world_p0_PS_IN i) : COLOR
{
    float4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    float maskAlpha = tex2D(samp_mask, i.texcoord1).w;
    return float4(diffuseSample.xyz, diffuseSample.w * maskAlpha) * i.color;
}

technique world <int shader = 1;>
{
    pass p0
    {
        FogEnable = FALSE;
        ColorWriteEnable = 7;
        TexCoordIndex[0] = 0;
        TexCoordIndex[1] = 1;
        TexCoordIndex[2] = 2;
        AddressU[0] = Wrap;
        AddressV[0] = Wrap;
        ZFunc = LessEqual;
        CullMode = None;
        VertexShader = compile vs_1_1 vs_world_p0();
        PixelShader = compile ps_1_1 ps_world_p0();
    }
}

technique world_fixed <int shader = 0;>
{
    pass p0
    {
        FogEnable = FALSE;
        ColorWriteEnable = (FECOLORWRITEFLAG);
        ZFunc = LessEqual;
        TexCoordIndex[0] = 0;
        TexCoordIndex[1] = 1;
        TexCoordIndex[2] = 2;
        AddressU[0] = Wrap;
        AddressV[0] = Wrap;
        AddressU[1] = Clamp;
        AddressV[1] = Clamp;
        CullMode = None;
        Lighting = FALSE;
        MipFilter[0] = Linear;
        MinFilter[0] = Linear;
        MagFilter[0] = Linear;
        VertexShader = NULL;
        PixelShader = NULL;
        Texture[0] = <DIFFUSEMAP_TEXTURE>;
        ColorArg1[0] = Texture;
        ColorArg2[0] = Diffuse;
        ColorOp[0] = Modulate2x;
        AlphaArg1[0] = Texture;
        AlphaArg2[0] = Diffuse;
        AlphaOp[0] = Modulate;
        Texture[1] = <FEMaskMap>;
        ColorArg1[1] = Texture;
        ColorArg2[1] = Current;
        ColorOp[1] = ModulateAlpha_AddColor;
        AlphaArg1[1] = Texture;
        AlphaArg2[1] = Current;
        AlphaOp[1] = Modulate;
        ColorOp[2] = Disable;
    }
}
