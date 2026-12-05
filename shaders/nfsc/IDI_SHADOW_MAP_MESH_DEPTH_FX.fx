// Effect: IDI_SHADOW_MAP_MESH_DEPTH_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_SHADOW_MAP_MESH_DEPTH_FX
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

struct vs_depth_technique_noalpha_p0_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord1 : TEXCOORD1;
};

// Techniques: depth_technique_noalpha (vs_1_1)
// Techniques: depth_technique_noalpha (vs_1_1)
vs_depth_technique_noalpha_p0_VS_OUT vs_depth_technique_noalpha_p0(float4 position : POSITION)
{
    vs_depth_technique_noalpha_p0_VS_OUT o;

    o.position = mul(position, WorldViewProj);
    o.texcoord1 = mul(position, WorldViewProj).zzzw;

    return o;
}

// Techniques: depth_technique_noalpha (ps_2_0)
float4 ps_depth_technique_noalpha_p0(float4 texcoord1 : TEXCOORD1) : COLOR
{
    return float4(texcoord1.z / texcoord1.w, texcoord1.z / texcoord1.w, texcoord1.z / texcoord1.w, 1);
}

technique depth_technique_noalpha <int shader = 2;>
{
    pass p0
    {
        ColorWriteEnable = (ColorWriteMode);
        AlphaTestEnable = FALSE;
        AlphaBlendEnable = FALSE;
        ZFunc = LessEqual;
        CullMode = None;
        VertexShader = compile vs_1_1 vs_depth_technique_noalpha_p0();
        PixelShader = compile ps_2_0 ps_depth_technique_noalpha_p0();
    }
}
