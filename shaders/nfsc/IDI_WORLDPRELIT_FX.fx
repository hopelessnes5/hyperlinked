// Effect: IDI_WORLDPRELIT_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_WORLDPRELIT_FX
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

struct vs_world_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_world_p0_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
};

// Techniques: world (vs_1_1)
// Techniques: world (vs_1_1)
vs_world_p0_VS_OUT vs_world_p0(vs_world_p0_VS_IN i)
{
    vs_world_p0_VS_OUT o;

    float4 t0 = mul(i.position, WorldViewProj);
    float2 t2 = 1 - (saturate((cvFogValue.x - t0.z) * cvFogValue.y));
    o.color = i.color;
    o.fog = (lit(t2.x, t2.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = t0;
    o.texcoord = i.texcoord.xy;

    return o;
}

struct ps_world_p0_PS_IN
{
    float2 texcoord : TEXCOORD;
    float4 color : COLOR;
};

// Techniques: world (ps_1_1)
float4 ps_world_p0(ps_world_p0_PS_IN i) : COLOR
{
    return 2 * (tex2D(DIFFUSEMAP_SAMPLER, i.texcoord)) * i.color;
}

technique world <int shader = 1;>
{
    pass p0
    {
        FogEnable = TRUE;
        FogColor = (FogColor);
        ColorWriteEnable = 7;
        ZFunc = LessEqual;
        CullMode = (Cull_Mode);
        VertexShader = compile vs_1_1 vs_world_p0();
        PixelShader = compile ps_1_1 ps_world_p0();
    }
}

technique world_fixed <int shader = 0;>
{
    pass p0
    {
        FogEnable = TRUE;
        FogColor = (FogColor);
        ColorWriteEnable = 7;
        ZFunc = LessEqual;
        AddressU[0] = Wrap;
        AddressV[0] = Wrap;
        CullMode = (Cull_Mode);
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
        ColorOp[1] = Disable;
    }
}
