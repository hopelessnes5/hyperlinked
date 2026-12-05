// Effect: IDI_WORLDNORMALMAPNOFOG_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_WORLDNORMALMAPNOFOG_FX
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

technique world_fixed <int shader = 0;>
{
    pass p0
    {
        FogEnable = FALSE;
        ColorWriteEnable = (ColorWriteMode);
        ZFunc = LessEqual;
        AddressU[0] = Wrap;
        AddressV[0] = Wrap;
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
        ColorOp[1] = Disable;
    }
}
