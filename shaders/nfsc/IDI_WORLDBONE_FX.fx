// Effect: IDI_WORLDBONE_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_WORLDBONE_FX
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
float4 cavHarmonicCoeff[10];
shared float4x4 cmWorldView : REG_cmWorldView;
shared float3 cvLocalEyePos : REG_cvLocalEyePos;
shared float4x4 camBlendMatrices[16] : REG_camBlendMatrices;
float4 cvDiffuseMin : REG_cvDiffuseMin;
float4 cvDiffuseRange : REG_cvDiffuseRange;
float4 cvSpecularMin : REG_cvSpecularMin;
float4 cvSpecularRange : REG_cvSpecularRange;
float4 cvEnvmapMin : REG_cvEnvmapMin;
float4 cvEnvmapRange : REG_cvEnvmapRange;
float4 cvPowers : REG_cvPowers;
float4x4 cmLocalDirectionMatrix : REG_cmLocalDirectionMatrix;
float4x4 cmLocalColourMatrix : REG_cmLocalColourMatrix;
float4 cvClampAndScales : REG_cvClampAndScales;
float4 cvFlakes : REG_cvFlakes;
float4 cvVinylScales : REG_cvVinylScales;
shared float cfBrightness : REG_cfBrightness;
texture DIFFUSEMAP_TEXTURE;

sampler DIFFUSEMAP_SAMPLER = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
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

texture NORMALMAP_TEXTURE;

sampler NORMALMAP_SAMPLER = sampler_state
{
    Texture = <NORMALMAP_TEXTURE>;
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
    AddressU = Wrap;
    AddressV = Wrap;
};

texture SPECULARMAP_TEXTURE;

sampler SPECULARMAP_SAMPLER = sampler_state
{
    Texture = <SPECULARMAP_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
};

texture HEIGHTMAP_TEXTURE;

sampler HEIGHTMAP_SAMPLER = sampler_state
{
    Texture = <HEIGHTMAP_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
};

float querty = -3;

struct vs_world_p0_vs_3_0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 texcoord : TEXCOORD;
    float4 blendweight : BLENDWEIGHT;
    float4 blendindices : BLENDINDICES;
};

struct vs_world_p0_vs_3_0_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
};

// Techniques: world (vs_1_1, vs_3_0)
// Techniques: world (vs_3_0)
vs_world_p0_vs_3_0_VS_OUT vs_world_p0_vs_3_0(vs_world_p0_vs_3_0_VS_IN i)
{
    vs_world_p0_vs_3_0_VS_OUT o;

    float4x4 t0 = camBlendMatrices[i.blendindices.x] * i.blendweight.x + camBlendMatrices[i.blendindices.y] * i.blendweight.y + camBlendMatrices[i.blendindices.z] * i.blendweight.z;
    o.position = mul(mul(float4(i.position.xyz, 1), t0), WorldViewProj);
    o.texcoord = i.texcoord;
    o.texcoord1 = min(1, cvClampAndScales.x) * cvClampAndScales.z * cvDiffuseRange + cvDiffuseMin;
    o.texcoord2 = float4(reflect(-(normalize(cvLocalEyePos - i.position.xyz)), mul(i.normal.xyz, (float3x4)t0).xyz), 0);
    o.texcoord3 = mul(i.normal.xyz, (float3x4)t0);

    return o;
}

struct ps_world_p0_ps_3_0_PS_IN
{
    half2 texcoord : TEXCOORD;
    half4 texcoord1 : TEXCOORD1;
    half3 texcoord2 : TEXCOORD2;
    half3 texcoord3 : TEXCOORD3;
};

// Techniques: world (ps_3_0)
half4 ps_world_p0_ps_3_0(ps_world_p0_ps_3_0_PS_IN i) : COLOR
{
    half2 t0 = tex2D(SPECULARMAP_SAMPLER, i.texcoord).xw;
    half t1 = 0.300000012 * t0.y + 0.699999988;
    half4 t2 = transpose(cmLocalColourMatrix)[0];
    half4 t3 = transpose(cmLocalColourMatrix)[1];
    half3 t4 = normalize(i.texcoord2);
    half4 t5 = transpose(cmLocalColourMatrix)[2];
    half4 t6 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    half3 t8 = saturate(mul((normalize(i.texcoord3)), (float3x3)cmLocalDirectionMatrix).zxy);
    half t9 = t2.z * t8.x + (t2.x * t8.y + t2.y * t8.z);
    half t10 = t3.z * t8.x + (t3.x * t8.y + t3.y * t8.z);
    half t11 = t5.z * t8.x + (t5.x * t8.y + t5.y * t8.z);
    half t12 = 0.212500006 * (0.100000001 * t9) + 0.715399981 * (0.100000001 * t10) + 0.0720999986 * (0.100000001 * t11);
    half2 t16 = pow(float2((saturate(dot(transpose(cmLocalDirectionMatrix)[3].xyz, t4))), (saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, t4)))), cvPowers.y);
    half3 t18 = 0.5 * (exp2(2.20000005 * log2(t6.xyz)) * (half3)((cvSpecularMin.xyz) + cvSpecularRange.xyz));
    half3 t20 = 20 * ((t18 * ((half3)(cvVinylScales.x * (0.100000001 * float3(t9, t10, t11) - t12) + t12) * i.texcoord1.xyz)) * t0.x);
    half3 t22 = (t0.x * t18) * cvPowers.z + (float3((t0.y * (t16.x * (half)(t2.w * cvSpecularMin.x))) * t0.x + (t20.x * t1 + t0.x * (t0.y * ((half)(t2.x * cvSpecularMin.x) * t16.y))), (t0.y * (t16.x * (half)(t3.w * cvSpecularMin.y))) * t0.x + (t20.y * t1 + t0.x * (t0.y * ((half)(t3.x * cvSpecularMin.y) * t16.y))), (t0.y * (t16.x * (half)(t5.w * cvSpecularMin.z))) * t0.x + (t20.z * t1 + t0.x * (t0.y * ((half)(t5.x * cvSpecularMin.z) * t16.y)))));
    half t23 = t22.x;
    half t24 = t22.y;
    half t25 = t22.z;
    half t26 = 0.212500006 * t23 + 0.715399981 * t24 + 0.0720999986 * t25;
    return float4(exp2(0.588235319 * log2((half)lerp(t26, t23, cvClampAndScales.y))), exp2(0.588235319 * log2((half)lerp(t26, t24, cvClampAndScales.y))), exp2(0.588235319 * log2((half)lerp(t26, t25, cvClampAndScales.y))), t6.w * i.texcoord1.w);
}

struct vs_world_p0_vs_1_1_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 texcoord : TEXCOORD;
    float4 blendweight : BLENDWEIGHT;
    float4 blendindices : BLENDINDICES;
};

struct vs_world_p0_vs_1_1_VS_OUT
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
};

// Techniques: world (vs_1_1, vs_3_0)
// Techniques: world (vs_1_1)
vs_world_p0_vs_1_1_VS_OUT vs_world_p0_vs_1_1(vs_world_p0_vs_1_1_VS_IN i)
{
    vs_world_p0_vs_1_1_VS_OUT o;

    float4x4 t0 = camBlendMatrices[i.blendindices.x] * i.blendweight.x + camBlendMatrices[i.blendindices.y] * i.blendweight.y + camBlendMatrices[i.blendindices.z] * i.blendweight.z;
    o.position = mul(mul(float4(i.position.xyz, 1), t0), WorldViewProj);
    o.texcoord = i.texcoord;
    o.texcoord1 = min(1, cvClampAndScales.x) * cvClampAndScales.z * cvDiffuseRange + cvDiffuseMin;
    o.texcoord2 = float4(reflect(-(normalize(cvLocalEyePos - i.position.xyz)), mul(i.normal.xyz, (float3x4)t0).xyz), 0);
    o.texcoord3 = mul(i.normal.xyz, (float3x4)t0);

    return o;
}

// Techniques: world (ps_1_1)
float4 ps_world_p0_ps_1_1(float2 texcoord : TEXCOORD) : COLOR
{
    return tex2D(DIFFUSEMAP_SAMPLER, texcoord);
}

technique world <int shader = 3;>
{
    pass p0
    {
        CullMode = (Cull_Mode);
        ZEnable = TRUE;
        ZWriteEnable = TRUE;
        AlphaBlendEnable = FALSE;
        VertexShader = compile vs_3_0 vs_world_p0_vs_3_0();
        PixelShader = compile ps_3_0 ps_world_p0_ps_3_0();
    }
}

technique world <int shader = 1;>
{
    pass p0
    {
        CullMode = (Cull_Mode);
        ZEnable = TRUE;
        ZWriteEnable = TRUE;
        AlphaBlendEnable = FALSE;
        VertexShader = compile vs_1_1 vs_world_p0_vs_1_1();
        PixelShader = compile ps_1_1 ps_world_p0_ps_1_1();
    }
}
