// Effect: IDI_GHOSTCAR_FX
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
float4 cavHarmonicCoeff[10];
shared float4x4 cmWorldView;
float4x4 cmLocalDirectionMatrix;
float4x4 cmLocalColourMatrix;
shared float3 cvLocalEyePos;
float4 cvDiffuseMin;
float4 cvDiffuseRange;
float4 cvSpecularMin;
float4 cvSpecularRange;
float4 cvEnvmapMin;
float4 cvEnvmapRange;
float4 cvPowers;
float4 cvClampAndScales;
float4 cvFlakes;
float4 cvVinylScales;
texture DIFFUSEMAP_TEXTURE;

sampler DIFFUSEMAP_SAMPLER = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture ENVIROMAP_TEXTURE;

samplerCUBE ENVIROMAP_SAMPLER = sampler_state
{
    Texture = <ENVIROMAP_TEXTURE>;
    AddressU = Mirror;
    AddressV = Mirror;
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
};

struct vs_ghostcar_p0_vs_2_0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
};

struct vs_ghostcar_p0_vs_2_0_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: ghostcar (vs_1_1, vs_2_0)
// Techniques: ghostcar (vs_2_0)
vs_ghostcar_p0_vs_2_0_VS_OUT vs_ghostcar_p0_vs_2_0(vs_ghostcar_p0_vs_2_0_VS_IN i)
{
    vs_ghostcar_p0_vs_2_0_VS_OUT o;

    // View direction from the eye to the vertex.
    float3 viewDir = normalize(cvLocalEyePos - i.position.xyz);
    // Fresnel-style envmap tint from the clamp and scale terms.
    o.color = float4((min(saturate(dot(viewDir, i.normal.xyz)), cvClampAndScales.y) * cvClampAndScales.w) * cvEnvmapRange.xyz + cvEnvmapMin.xyz, 0);
    // Transform to clip space.
    o.position = mul(i.position, WorldViewProj);
    // View-space reflection vector and N dot V.
    o.texcoord = float4(mul(reflect(-viewDir, i.normal.xyz), (float3x3)cmWorldView), dot(viewDir, i.normal.xyz));

    return o;
}

struct ps_ghostcar_p0_ps_2_0_PS_IN
{
    float3 color : COLOR;
    half3 texcoord : TEXCOORD;
};

// Techniques: ghostcar (ps_2_0)
half4 ps_ghostcar_p0_ps_2_0(ps_ghostcar_p0_ps_2_0_PS_IN i) : COLOR
{
    // Blend the cube-map reflection with the vertex color.
    return half4(0.5 * (half3)((texCUBE(ENVIROMAP_SAMPLER, i.texcoord).xyz) * i.color), 1);
}

struct vs_ghostcar_p0_vs_1_1_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
};

struct vs_ghostcar_p0_vs_1_1_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

// Techniques: ghostcar (vs_1_1, vs_2_0)
// Techniques: ghostcar (vs_1_1)
vs_ghostcar_p0_vs_1_1_VS_OUT vs_ghostcar_p0_vs_1_1(vs_ghostcar_p0_vs_1_1_VS_IN i)
{
    vs_ghostcar_p0_vs_1_1_VS_OUT o;

    // View direction from the eye to the vertex.
    float3 viewDir = normalize(cvLocalEyePos - i.position.xyz);
    // Fresnel-style envmap tint from the clamp and scale terms.
    o.color = float4((min(saturate(dot(viewDir, i.normal.xyz)), cvClampAndScales.y) * cvClampAndScales.w) * cvEnvmapRange.xyz + cvEnvmapMin.xyz, 0);
    // Transform to clip space.
    o.position = mul(i.position, WorldViewProj);
    // View-space reflection vector and N dot V.
    o.texcoord = float4(mul(reflect(-viewDir, i.normal.xyz), (float3x3)cmWorldView), dot(viewDir, i.normal.xyz));

    return o;
}

struct ps_ghostcar_p0_ps_1_1_PS_IN
{
    float3 texcoord : TEXCOORD;
    float4 color : COLOR;
};

// Techniques: ghostcar (ps_1_1)
float4 ps_ghostcar_p0_ps_1_1(ps_ghostcar_p0_ps_1_1_PS_IN i) : COLOR
{
    // Blend the cube-map reflection with the vertex color.
    return float4(0.5 * (texCUBE(ENVIROMAP_SAMPLER, i.texcoord).xyz) * i.color.xyz, 1);
}

technique ghostcar <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_2_0 vs_ghostcar_p0_vs_2_0();
        PixelShader = compile ps_2_0 ps_ghostcar_p0_ps_2_0();
    }
}

technique ghostcar <int shader = 1;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_ghostcar_p0_vs_1_1();
        PixelShader = compile ps_1_1 ps_ghostcar_p0_ps_1_1();
    }
}
