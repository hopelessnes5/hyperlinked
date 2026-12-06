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

    // Blend the three bone matrices by weight.
    float4x4 skinMatrix = camBlendMatrices[i.blendindices.x] * i.blendweight.x + camBlendMatrices[i.blendindices.y] * i.blendweight.y + camBlendMatrices[i.blendindices.z] * i.blendweight.z;
    // Skinned position to clip space.
    o.position = mul(mul(float4(i.position.xyz, 1), skinMatrix), WorldViewProj);
    o.texcoord = i.texcoord;
    // Diffuse range/clamp packed for the pixel shader.
    o.texcoord1 = min(1, cvClampAndScales.x) * cvClampAndScales.z * cvDiffuseRange + cvDiffuseMin;
    // View-space reflection vector and the transformed normal.
    o.texcoord2 = float4(reflect(-(normalize(cvLocalEyePos - i.position.xyz)), mul(i.normal.xyz, (float3x4)skinMatrix).xyz), 0);
    o.texcoord3 = mul(i.normal.xyz, (float3x4)skinMatrix);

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
    // Specular mask (x = intensity, w = secondary) and diffuse albedo.
    half2 specularSample = tex2D(SPECULARMAP_SAMPLER, i.texcoord).xw;
    // Lerp the secondary specular mask from 0.7 up to 1.0.
    half specularLerp = 0.300000012 * specularSample.y + 0.699999988;
    // Local colour basis rows from the transposed colour matrix.
    half4 colourX = transpose(cmLocalColourMatrix)[0];
    half4 colourY = transpose(cmLocalColourMatrix)[1];
    // Reflection direction in view space.
    half3 reflectionDir = normalize(i.texcoord2);
    half4 colourZ = transpose(cmLocalColourMatrix)[2];
    half4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    // World normal transformed into the local direction basis.
    half3 localNormal = saturate(mul((normalize(i.texcoord3)), (float3x3)cmLocalDirectionMatrix).zxy);
    // Project the local normal onto each colour basis row.
    half colourDotX = colourX.z * localNormal.x + (colourX.x * localNormal.y + colourX.y * localNormal.z);
    half colourDotY = colourY.z * localNormal.x + (colourY.x * localNormal.y + colourY.y * localNormal.z);
    half colourDotZ = colourZ.z * localNormal.x + (colourZ.x * localNormal.y + colourZ.y * localNormal.z);
    // Luminance of the 0.1-scaled colour dots, used by the vinyl blend.
    half vinylLuma = 0.212500006 * (0.100000001 * colourDotX) + 0.715399981 * (0.100000001 * colourDotY) + 0.0720999986 * (0.100000001 * colourDotZ);
    // Two environment specular exponents: direction-matrix rows 3 and 0 dotted
    // with the reflection direction, then raised to cvPowers.y.
    half2 envPowers = pow(float2((saturate(dot(transpose(cmLocalDirectionMatrix)[3].xyz, reflectionDir))), (saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, reflectionDir)))), cvPowers.y);
    // Gamma-corrected diffuse tint scaled by the specular range.
    half3 specularTint = 0.5 * (exp2(2.20000005 * log2(diffuseSample.xyz)) * (half3)((cvSpecularMin.xyz) + cvSpecularRange.xyz));
    // Offset each colour dot from their shared luminance before the vinyl blend.
    float3 vinylOffset = 0.100000001 * float3(colourDotX, colourDotY, colourDotZ) - vinylLuma;
    // Vinyl flake highlight.
    half3 vinylSpecular = 20 * ((specularTint * ((half3)(cvVinylScales.x * vinylOffset + vinylLuma) * i.texcoord1.xyz)) * specularSample.x);
    // Combine the anisotropic specular terms per channel.
    half3 specularRGB = (specularSample.x * specularTint) * cvPowers.z + (float3((specularSample.y * (envPowers.x * (half)(colourX.w * cvSpecularMin.x))) * specularSample.x + (vinylSpecular.x * specularLerp + specularSample.x * (specularSample.y * ((half)(colourX.x * cvSpecularMin.x) * envPowers.y))), (specularSample.y * (envPowers.x * (half)(colourY.w * cvSpecularMin.y))) * specularSample.x + (vinylSpecular.y * specularLerp + specularSample.x * (specularSample.y * ((half)(colourY.x * cvSpecularMin.y) * envPowers.y))), (specularSample.y * (envPowers.x * (half)(colourZ.w * cvSpecularMin.z))) * specularSample.x + (vinylSpecular.z * specularLerp + specularSample.x * (specularSample.y * ((half)(colourZ.x * cvSpecularMin.z) * envPowers.y)))));
    half specularR = specularRGB.x;
    half specularG = specularRGB.y;
    half specularB = specularRGB.z;
    half specularLuma = 0.212500006 * specularR + 0.715399981 * specularG + 0.0720999986 * specularB;
    // Blend toward luminance by the clamp scale, then convert back from gamma space.
    return float4(exp2(0.588235319 * log2((half)lerp(specularLuma, specularR, cvClampAndScales.y))), exp2(0.588235319 * log2((half)lerp(specularLuma, specularG, cvClampAndScales.y))), exp2(0.588235319 * log2((half)lerp(specularLuma, specularB, cvClampAndScales.y))), diffuseSample.w * i.texcoord1.w);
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

    // Blend the three bone matrices by weight.
    float4x4 skinMatrix = camBlendMatrices[i.blendindices.x] * i.blendweight.x + camBlendMatrices[i.blendindices.y] * i.blendweight.y + camBlendMatrices[i.blendindices.z] * i.blendweight.z;
    // Skinned position to clip space.
    o.position = mul(mul(float4(i.position.xyz, 1), skinMatrix), WorldViewProj);
    o.texcoord = i.texcoord;
    // Diffuse range/clamp packed for the pixel shader.
    o.texcoord1 = min(1, cvClampAndScales.x) * cvClampAndScales.z * cvDiffuseRange + cvDiffuseMin;
    // View-space reflection vector and the transformed normal.
    o.texcoord2 = float4(reflect(-(normalize(cvLocalEyePos - i.position.xyz)), mul(i.normal.xyz, (float3x4)skinMatrix).xyz), 0);
    o.texcoord3 = mul(i.normal.xyz, (float3x4)skinMatrix);

    return o;
}

// Techniques: world (ps_1_1)
float4 ps_world_p0_ps_1_1(float2 texcoord : TEXCOORD) : COLOR
{
    // Diffuse-only fallback for the 1.1 pixel path.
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
