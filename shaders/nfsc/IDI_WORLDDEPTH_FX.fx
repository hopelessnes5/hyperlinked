// Effect: IDI_WORLDDEPTH_FX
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
shared float4x4 camBlendMatrices[16] : REG_camBlendMatrices;
texture DIFFUSEMAP_TEXTURE;

sampler DIFFUSEMAP_SAMPLER = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = Point;
    MinFilter = Point;
    MagFilter = Point;
};

struct vs_world_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
};

struct vs_world_p0_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
};

// Techniques: world (vs_1_1)
// Techniques: world (vs_1_1)
vs_world_p0_VS_OUT vs_world_p0(vs_world_p0_VS_IN i)
{
    vs_world_p0_VS_OUT o;

    // Transform the position into clip space; the depth is read from its w/z later.
    float4 clipPos = mul(i.position, WorldViewProj);
    o.position = clipPos;
    o.texcoord = clipPos;
    o.texcoord1 = i.texcoord.xy;

    return o;
}

struct ps_world_p0_PS_IN
{
    half4 texcoord : TEXCOORD;
    half2 texcoord1 : TEXCOORD1;
};

// Techniques: world (ps_2_0)
half4 ps_world_p0(ps_world_p0_PS_IN i) : COLOR
{
    // Perspective-divide z, and carry the diffuse alpha through.
    return (half4)float4((1 / i.texcoord.w) * i.texcoord.zzz, (tex2D(DIFFUSEMAP_SAMPLER, i.texcoord1).w));
}

struct vs_skinned_p0_VS_IN
{
    float4 position : POSITION;
    float4 blendweight : BLENDWEIGHT;
    float4 blendindices : BLENDINDICES;
};

struct vs_skinned_p0_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
};

// Techniques: skinned (vs_1_1)
// Techniques: skinned (vs_1_1)
vs_skinned_p0_VS_OUT vs_skinned_p0(vs_skinned_p0_VS_IN i)
{
    vs_skinned_p0_VS_OUT o;

    // Skin the position with the blended bone matrices, then project to clip space.
    float4x4 skinMatrix = camBlendMatrices[i.blendindices.x] * i.blendweight.x + camBlendMatrices[i.blendindices.y] * i.blendweight.y + camBlendMatrices[i.blendindices.z] * i.blendweight.z;
    float4 clipPos = mul((mul(float4(i.position.xyz, 1), skinMatrix)), WorldViewProj);
    o.position = clipPos;
    o.texcoord = clipPos;
    o.texcoord1 = 0;

    return o;
}

// Techniques: skinned (ps_2_0)
half4 ps_skinned_p0(half4 texcoord : TEXCOORD) : COLOR
{
    // Perspective-divide z; skinned geometry has no diffuse sample.
    return (half4)float4((1 / texcoord.w) * texcoord.zzz, 1);
}

technique world <int shader = 2;>
{
    pass p0
    {
        FogEnable = FALSE;
        CullMode = None;
        ZEnable = TRUE;
        AlphaBlendEnable = FALSE;
        ColorWriteEnable = 1;
        ZWriteEnable = TRUE;
        ZFunc = LessEqual;
        VertexShader = compile vs_1_1 vs_world_p0();
        PixelShader = compile ps_2_0 ps_world_p0();
    }
}

technique skinned <int shader = 2;>
{
    pass p0
    {
        FogEnable = FALSE;
        CullMode = None;
        ZEnable = TRUE;
        AlphaBlendEnable = FALSE;
        ColorWriteEnable = 1;
        ZWriteEnable = TRUE;
        ZFunc = LessEqual;
        VertexShader = compile vs_1_1 vs_skinned_p0();
        PixelShader = compile ps_2_0 ps_skinned_p0();
    }
}
