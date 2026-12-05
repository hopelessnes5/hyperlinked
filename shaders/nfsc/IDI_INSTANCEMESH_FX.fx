// Effect: IDI_INSTANCEMESH_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_INSTANCEMESH_FX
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
float4x4 INSTANCEMATRICES[50];
float4 INSTANCECOLORS[50];

struct vs_TShader_Instancing_P0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord1 : TEXCOORD1;
};

struct vs_TShader_Instancing_P0_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
};

// Techniques: TShader_Instancing (vs_2_0)
// Techniques: TShader_Instancing (vs_2_0)
vs_TShader_Instancing_P0_VS_OUT vs_TShader_Instancing_P0(vs_TShader_Instancing_P0_VS_IN i)
{
    vs_TShader_Instancing_P0_VS_OUT o;

    o.color = INSTANCECOLORS[i.texcoord1.x];
    o.position = mul(float4(i.position.xyz, 1), INSTANCEMATRICES[i.texcoord1.x]);
    o.texcoord = 0;

    return o;
}

// Techniques: TShader_Instancing (ps_1_1)
float4 ps_TShader_Instancing_P0(float4 color : COLOR) : COLOR
{
    return color;
}

technique TShader_Instancing <int shader = 2;>
{
    pass P0
    {
        VertexShader = compile vs_2_0 vs_TShader_Instancing_P0();
        PixelShader = compile ps_1_1 ps_TShader_Instancing_P0();
        ZEnable = TRUE;
        CullMode = None;
        AlphaBlendEnable = FALSE;
    }
}
