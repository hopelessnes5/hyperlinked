// Effect: IDI_UCAP_FX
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
shared float4x4 camBlendMatrices[16];
shared float4 cavPcaWeightsR[22];
shared float4 cavPcaWeightsG[22];
shared float4 cavPcaWeightsB[22];
shared float4 cavPcaWeightsX[8];
shared float4 cavPcaWeightsY[8];
shared float4 cavPcaWeightsZ[8];
shared float4 cavPcaWeightsNX[8];
shared float4 cavPcaWeightsNY[8];
shared float4 cavPcaWeightsNZ[8];
shared float4 cavFeatureHeights;
shared float4 cvLocalEyePos;
shared float cfBrightness;
float4x4 cmLocalDirectionMatrix;
float4x4 cmLocalColourMatrix;
float4 cvDiffuseMin : REG_cvDiffuseMin;
float4 cvDiffuseRange : REG_cvDiffuseRange;
float4 cvSpecularMin : REG_cvSpecularMin;
float4 cvSpecularRange : REG_cvSpecularRange;
float4 cvEnvmapMin : REG_cvEnvmapMin;
float4 cvEnvmapRange : REG_cvEnvmapRange;
float4 cvPowers : REG_cvPowers;
float4 cvClampAndScales;
float4 cvFlakes;
float4 cvVinylScales;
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

struct vs_main_p0_vs_3_0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 blendweight : BLENDWEIGHT;
    float4 blendindices : BLENDINDICES;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float4 texcoord4 : TEXCOORD4;
    float4 texcoord5 : TEXCOORD5;
    float4 texcoord6 : TEXCOORD6;
    float4 texcoord7 : TEXCOORD7;
    float4 texcoord8 : TEXCOORD8;
};

struct vs_main_p0_vs_3_0_VS_OUT
{
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float3 texcoord3 : TEXCOORD3;
};

// Techniques: main (vs_2_0, vs_3_0)
// Techniques: main (vs_3_0)
vs_main_p0_vs_3_0_VS_OUT vs_main_p0_vs_3_0(vs_main_p0_vs_3_0_VS_IN i)
{
    vs_main_p0_vs_3_0_VS_OUT o;

    // Ucap skinning: reconstruct the blended normal/position from the PCA
    // weight maps, build the 3-bone blend matrix, and compute the view vector.
    float normalX = dot(cavPcaWeightsNX[0], i.texcoord1) + dot(cavPcaWeightsNX[1], i.texcoord2) + dot(cavPcaWeightsNX[2], i.texcoord3) + dot(cavPcaWeightsNX[3], i.texcoord4) + dot(cavPcaWeightsNX[4], i.texcoord5) + dot(cavPcaWeightsNX[5], i.texcoord6) + dot(cavPcaWeightsNX[6], i.texcoord7) + dot(cavPcaWeightsNX[7], i.texcoord8);
    float normalY = dot(cavPcaWeightsNY[0], i.texcoord1) + dot(cavPcaWeightsNY[1], i.texcoord2) + dot(cavPcaWeightsNY[2], i.texcoord3) + dot(cavPcaWeightsNY[3], i.texcoord4) + dot(cavPcaWeightsNY[4], i.texcoord5) + dot(cavPcaWeightsNY[5], i.texcoord6) + dot(cavPcaWeightsNY[6], i.texcoord7) + dot(cavPcaWeightsNY[7], i.texcoord8);
    float normalZ = dot(cavPcaWeightsNZ[0], i.texcoord1) + dot(cavPcaWeightsNZ[1], i.texcoord2) + dot(cavPcaWeightsNZ[2], i.texcoord3) + dot(cavPcaWeightsNZ[3], i.texcoord4) + dot(cavPcaWeightsNZ[4], i.texcoord5) + dot(cavPcaWeightsNZ[5], i.texcoord6) + dot(cavPcaWeightsNZ[6], i.texcoord7) + dot(cavPcaWeightsNZ[7], i.texcoord8);
    float4 blendedNormal = normalize(float3(normalX, normalY, normalZ)).xyzw;
    float4x4 blendMatrix = camBlendMatrices[i.blendindices.x] * i.blendweight.x + camBlendMatrices[i.blendindices.y] * i.blendweight.y + camBlendMatrices[i.blendindices.z] * i.blendweight.z;
    float3 viewDir = normalize(cvLocalEyePos.xyz - i.position.xyz);
    float pcaPositionX = dot(cavPcaWeightsX[0], i.texcoord1) + dot(cavPcaWeightsX[1], i.texcoord2) + dot(cavPcaWeightsX[2], i.texcoord3) + dot(cavPcaWeightsX[3], i.texcoord4) + dot(cavPcaWeightsX[4], i.texcoord5) + dot(cavPcaWeightsX[5], i.texcoord6) + dot(cavPcaWeightsX[6], i.texcoord7) + dot(cavPcaWeightsX[7], i.texcoord8);
    float pcaPositionY = dot(cavPcaWeightsY[0], i.texcoord1) + dot(cavPcaWeightsY[1], i.texcoord2) + dot(cavPcaWeightsY[2], i.texcoord3) + dot(cavPcaWeightsY[3], i.texcoord4) + dot(cavPcaWeightsY[4], i.texcoord5) + dot(cavPcaWeightsY[5], i.texcoord6) + dot(cavPcaWeightsY[6], i.texcoord7) + dot(cavPcaWeightsY[7], i.texcoord8);
    float pcaPositionZ = dot(cavPcaWeightsZ[0], i.texcoord1) + dot(cavPcaWeightsZ[1], i.texcoord2) + dot(cavPcaWeightsZ[2], i.texcoord3) + dot(cavPcaWeightsZ[3], i.texcoord4) + dot(cavPcaWeightsZ[4], i.texcoord5) + dot(cavPcaWeightsZ[5], i.texcoord6) + dot(cavPcaWeightsZ[6], i.texcoord7) + dot(cavPcaWeightsZ[7], i.texcoord8);
    o.position = mul(mul(float4(pcaPositionX, pcaPositionY, pcaPositionZ, 1), blendMatrix), WorldViewProj);
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = float4(-(reflect(viewDir, mul(blendedNormal, (float4x3)blendMatrix))), 0);
    float clampedDiffuse = min(saturate(dot(viewDir, mul(blendedNormal, (float4x3)blendMatrix))), cvClampAndScales.x);
    o.texcoord2 = (clampedDiffuse * cvClampAndScales.z) * cvDiffuseRange + cvDiffuseMin;
    o.texcoord3 = mul(blendedNormal, (float4x3)blendMatrix);

    return o;
}

struct ps_main_p0_ps_3_0_PS_IN
{
    half2 texcoord : TEXCOORD;
    half3 texcoord1 : TEXCOORD1;
    half3 texcoord2 : TEXCOORD2;
    half3 texcoord3 : TEXCOORD3;
};

// Techniques: main (ps_3_0)
half4 ps_main_p0_ps_3_0(ps_main_p0_ps_3_0_PS_IN i) : COLOR
{
    // Specular map sample, plus the two detail-map V coordinates derived from
    // the feature height and the interpolated UV.
    half4 specularSample = tex2D(SPECULARMAP_SAMPLER, i.texcoord);
    half vinylBlendWeight = 0.300000012 * specularSample.w + 0.699999988;
    half detailY = -0.001953125 * cavFeatureHeights.x + 0.5 + i.texcoord.y;
    half2 detailUvY0 = 0.5 * detailY;
    half2 detailUvY1 = 0.5 * detailY + 0.25;

    // Project the surface normal into the local light basis and accumulate the
    // three lit colour rows (one per colour-matrix row).
    half3 surfaceNormal = normalize(i.texcoord3);
    half2 lightDot21 = saturate(float2(dot(transpose(cmLocalDirectionMatrix)[2].xyz, surfaceNormal), dot(transpose(cmLocalDirectionMatrix)[1].xyz, surfaceNormal)));
    half lightDot0Pow = pow((half)saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, surfaceNormal)), 1.5);
    half lightDot2Sq = lightDot21.y * lightDot21.y;
    half4 colourRow0 = transpose(cmLocalColourMatrix)[0];
    half litColourR = colourRow0.z * lightDot21.x + (colourRow0.x * lightDot0Pow + (lightDot2Sq * colourRow0.y) * specularSample.z);
    half4 colourRow1 = transpose(cmLocalColourMatrix)[1];
    half litColourG = colourRow1.z * lightDot21.x + (colourRow1.x * lightDot0Pow + (lightDot2Sq * colourRow1.y) * specularSample.z);
    half3 reflectDir = normalize(i.texcoord1);
    half4 colourRow2 = transpose(cmLocalColourMatrix)[2];
    half litColourB = colourRow2.z * lightDot21.x + (colourRow2.x * lightDot0Pow + (lightDot2Sq * colourRow2.y) * specularSample.z);
    half litLuma = 0.212500006 * (0.100000001 * litColourR) + 0.715399981 * (0.100000001 * litColourG) + 0.0720999986 * (0.100000001 * litColourB);

    // Flake/environment masks from the centred UV and the specular map's green
    // channel.
    half2 centredUv = half2(0.75, 0.5) - i.texcoord;
    half envWeight = centredUv.y >= 0 ? 1 - specularSample.y : 0;
    half flakeFade = min(max(centredUv.y >= 0 ? 0 : 1 - specularSample.y, 0), 0.100000001);
    half flakeBoost = 40 * flakeFade;
    half flakeMod = (1 - envWeight) * (-10 * flakeFade + 1);
    half shiftedUvX = i.texcoord.x - 0.25;
    half sampleUvX = shiftedUvX;

    // Four taps of the diffuse map at fixed UV offsets (0.5/0.25); the PCA
    // weights blend them into the feature normal below.
    half4 detailSampleA = 2 * (tex2D(DIFFUSEMAP_SAMPLER, half2(sampleUvX + 0.5, detailUvY0.x))) - 1;
    half4 detailSampleB = 2 * (tex2D(DIFFUSEMAP_SAMPLER, half2(sampleUvX + 0.5, detailUvY1.x))) - 1;
    half4 detailSampleC = 2 * (tex2D(DIFFUSEMAP_SAMPLER, half2(sampleUvX, detailUvY0.y))) - 1;
    half4 detailSampleD = 2 * (tex2D(DIFFUSEMAP_SAMPLER, half2(sampleUvX, detailUvY1.y))) - 1;

    // Warped feature-map UV: inside the blob mask the tap is shifted towards the
    // blob centre, otherwise it falls back to half the screen UV. The coverage
    // mask selects between the base PCA tap and the detail-blended normal.
    half2 halfUv = 0.5 * i.texcoord;
    half2 blobUv = i.texcoord - half2(0.75, 0.0625);
    half2 edgeUv = float2(blobUv.x, i.texcoord.y - 0.625);
    half2 maskUv = float2(shiftedUvX, edgeUv.y);
    float maskInX = maskUv.x >= 0 ? 1 : 0;
    float centreInX = centredUv.x >= 0 ? 1 : 0;
    float featureInNear = -0.001953125 * (half)(cavFeatureHeights.x - 256) + i.texcoord.y >= 0 ? 1 : 0;
    float featureInFar = 0.001953125 * (half)cavFeatureHeights.x - i.texcoord.y >= 0 ? 1 : 0;
    float coverageMask = maskInX * centreInX * featureInNear * featureInFar;
    half2 innerUv = float2(i.texcoord.x - 0.125, maskUv.y);
    half featureU = maskUv.x >= 0 ? (edgeUv.x >= 0 ? (0.5 * edgeUv.x + 0.625) : innerUv.x) : halfUv.x;
    half featureV = 0.5 * (i.texcoord.y - 0.125 >= 0 ? innerUv.y >= 0 ? (0.5 * innerUv.y + 0.5625) : blobUv.y : halfUv.y) + 0.625;
    half4 featureSample = 2 * (tex2D(DIFFUSEMAP_SAMPLER, float2(featureU, featureV))) - 1;

    // Decode the PCA feature normal from the base tap, and the fresnel term from
    // the reflection vector.
    half pcaR0 = dot(cavPcaWeightsR[0], featureSample);
    half pcaG0 = dot(cavPcaWeightsG[0], featureSample);
    half pcaB0 = dot(cavPcaWeightsB[0], featureSample);
    half2 fresnel = pow(float2((saturate(dot(transpose(cmLocalDirectionMatrix)[3].xyz, reflectDir))), (saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, reflectDir)))), cvPowers.y);

    // Assemble the specular colour from the PCA channels, then derive the
    // environment, fresnel and vinyl contributions.
    half3 specularColour = half3(exp2(2.20000005 * log2((half)saturate(-coverageMask >= 0 ? pcaR0 : ((((pcaR0 + (half)dot(cavPcaWeightsR[1], detailSampleD)) + (half)dot(cavPcaWeightsR[2], detailSampleC)) + (half)dot(cavPcaWeightsR[3], detailSampleB)) + (half)dot(cavPcaWeightsR[4], detailSampleA))))), exp2(2.20000005 * log2((half)saturate(-coverageMask >= 0 ? pcaG0 : ((((pcaG0 + (half)dot(cavPcaWeightsG[1], detailSampleD)) + (half)dot(cavPcaWeightsG[2], detailSampleC)) + (half)dot(cavPcaWeightsG[3], detailSampleB)) + (half)dot(cavPcaWeightsG[4], detailSampleA))))), exp2(2.20000005 * log2((half)saturate(-coverageMask >= 0 ? pcaB0 : ((half)dot(cavPcaWeightsB[4], detailSampleA) + ((half)dot(cavPcaWeightsB[3], detailSampleB) + ((half)dot(cavPcaWeightsB[2], detailSampleC) + (pcaB0 + (half)dot(cavPcaWeightsB[1], detailSampleD))))))))) * ((cvSpecularMin.xyz) + cvSpecularRange.xyz);
    half3 envMinColour = specularColour * cvEnvmapMin.xyz;
    half3 envRangeColour = specularSample.x * (specularColour * (half3)((cvEnvmapMin.xyz) + cvEnvmapRange.xyz));
    half3 specularTerm = (specularSample.x * specularColour) * cvPowers.z;
    half3 vinylColour = 10 * (specularSample.x * (specularColour * ((half3)(cvVinylScales.x * (0.100000001 * float3(litColourR, litColourG, litColourB) - litLuma) + litLuma) * i.texcoord2)));

    // Final per-channel combine (flake + environment + vinyl/specular), then the
    // gamma-space output with the luma/clamp mix.
    half finalR = flakeBoost * envRangeColour.x + (envWeight * envMinColour.x + (((specularSample.y * (specularSample.x * (specularSample.w * (fresnel.x * (half)(colourRow0.w * cvSpecularMin.x))))) * specularSample.x + (vinylColour.x * vinylBlendWeight + specularSample.y * (specularSample.x * (specularSample.w * ((half)(colourRow0.x * cvSpecularMin.x) * fresnel.y))))) * flakeMod + specularTerm.x));
    half finalG = flakeBoost * envRangeColour.y + (envWeight * envMinColour.y + (((specularSample.y * (specularSample.x * (specularSample.w * (fresnel.x * (half)(colourRow1.w * cvSpecularMin.y))))) * specularSample.x + (vinylColour.y * vinylBlendWeight + specularSample.y * (specularSample.x * (specularSample.w * ((half)(colourRow1.x * cvSpecularMin.y) * fresnel.y))))) * flakeMod + specularTerm.y));
    half finalB = flakeBoost * envRangeColour.z + (envWeight * envMinColour.z + (((specularSample.y * (specularSample.x * (specularSample.w * (fresnel.x * (half)(colourRow2.w * cvSpecularMin.z))))) * specularSample.x + (vinylColour.z * vinylBlendWeight + specularSample.y * (specularSample.x * (specularSample.w * ((half)(colourRow2.x * cvSpecularMin.z) * fresnel.y))))) * flakeMod + specularTerm.z));
    half finalLuma = 0.212500006 * finalR + 0.715399981 * finalG + 0.0720999986 * finalB;
    return float4(exp2(0.588235319 * log2((half)lerp(finalLuma, finalR, cvClampAndScales.y))), exp2(0.588235319 * log2((half)lerp(finalLuma, finalG, cvClampAndScales.y))), exp2(0.588235319 * log2((half)lerp(finalLuma, finalB, cvClampAndScales.y))), 1);
}

struct vs_main_p0_vs_2_0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 blendweight : BLENDWEIGHT;
    float4 blendindices : BLENDINDICES;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float4 texcoord4 : TEXCOORD4;
    float4 texcoord5 : TEXCOORD5;
    float4 texcoord6 : TEXCOORD6;
    float4 texcoord7 : TEXCOORD7;
    float4 texcoord8 : TEXCOORD8;
};

struct vs_main_p0_vs_2_0_VS_OUT
{
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float3 texcoord3 : TEXCOORD3;
};

// Techniques: main (vs_2_0, vs_3_0)
// Techniques: main (vs_2_0)
vs_main_p0_vs_2_0_VS_OUT vs_main_p0_vs_2_0(vs_main_p0_vs_2_0_VS_IN i)
{
    vs_main_p0_vs_2_0_VS_OUT o;

    // Ucap skinning: reconstruct the blended normal/position from the PCA
    // weight maps, build the 3-bone blend matrix, and compute the view vector.
    float normalX = dot(cavPcaWeightsNX[0], i.texcoord1) + dot(cavPcaWeightsNX[1], i.texcoord2) + dot(cavPcaWeightsNX[2], i.texcoord3) + dot(cavPcaWeightsNX[3], i.texcoord4) + dot(cavPcaWeightsNX[4], i.texcoord5) + dot(cavPcaWeightsNX[5], i.texcoord6) + dot(cavPcaWeightsNX[6], i.texcoord7) + dot(cavPcaWeightsNX[7], i.texcoord8);
    float normalY = dot(cavPcaWeightsNY[0], i.texcoord1) + dot(cavPcaWeightsNY[1], i.texcoord2) + dot(cavPcaWeightsNY[2], i.texcoord3) + dot(cavPcaWeightsNY[3], i.texcoord4) + dot(cavPcaWeightsNY[4], i.texcoord5) + dot(cavPcaWeightsNY[5], i.texcoord6) + dot(cavPcaWeightsNY[6], i.texcoord7) + dot(cavPcaWeightsNY[7], i.texcoord8);
    float normalZ = dot(cavPcaWeightsNZ[0], i.texcoord1) + dot(cavPcaWeightsNZ[1], i.texcoord2) + dot(cavPcaWeightsNZ[2], i.texcoord3) + dot(cavPcaWeightsNZ[3], i.texcoord4) + dot(cavPcaWeightsNZ[4], i.texcoord5) + dot(cavPcaWeightsNZ[5], i.texcoord6) + dot(cavPcaWeightsNZ[6], i.texcoord7) + dot(cavPcaWeightsNZ[7], i.texcoord8);
    float4 blendedNormal = normalize(float3(normalX, normalY, normalZ)).xyzw;
    float4x4 blendMatrix = camBlendMatrices[i.blendindices.x] * i.blendweight.x + camBlendMatrices[i.blendindices.y] * i.blendweight.y + camBlendMatrices[i.blendindices.z] * i.blendweight.z;
    float3 viewDir = normalize(cvLocalEyePos.xyz - i.position.xyz);
    float pcaPositionX = dot(cavPcaWeightsX[0], i.texcoord1) + dot(cavPcaWeightsX[1], i.texcoord2) + dot(cavPcaWeightsX[2], i.texcoord3) + dot(cavPcaWeightsX[3], i.texcoord4) + dot(cavPcaWeightsX[4], i.texcoord5) + dot(cavPcaWeightsX[5], i.texcoord6) + dot(cavPcaWeightsX[6], i.texcoord7) + dot(cavPcaWeightsX[7], i.texcoord8);
    float pcaPositionY = dot(cavPcaWeightsY[0], i.texcoord1) + dot(cavPcaWeightsY[1], i.texcoord2) + dot(cavPcaWeightsY[2], i.texcoord3) + dot(cavPcaWeightsY[3], i.texcoord4) + dot(cavPcaWeightsY[4], i.texcoord5) + dot(cavPcaWeightsY[5], i.texcoord6) + dot(cavPcaWeightsY[6], i.texcoord7) + dot(cavPcaWeightsY[7], i.texcoord8);
    float pcaPositionZ = dot(cavPcaWeightsZ[0], i.texcoord1) + dot(cavPcaWeightsZ[1], i.texcoord2) + dot(cavPcaWeightsZ[2], i.texcoord3) + dot(cavPcaWeightsZ[3], i.texcoord4) + dot(cavPcaWeightsZ[4], i.texcoord5) + dot(cavPcaWeightsZ[5], i.texcoord6) + dot(cavPcaWeightsZ[6], i.texcoord7) + dot(cavPcaWeightsZ[7], i.texcoord8);
    o.position = mul(mul(float4(pcaPositionX, pcaPositionY, pcaPositionZ, 1), blendMatrix), WorldViewProj);
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = float4(-(reflect(viewDir, mul(blendedNormal, (float4x3)blendMatrix))), 0);
    float clampedDiffuse = min(saturate(dot(viewDir, mul(blendedNormal, (float4x3)blendMatrix))), cvClampAndScales.x);
    o.texcoord2 = (clampedDiffuse * cvClampAndScales.z) * cvDiffuseRange + cvDiffuseMin;
    o.texcoord3 = mul(blendedNormal, (float4x3)blendMatrix);

    return o;
}

struct ps_main_p0_ps_2_0_PS_IN
{
    half2 texcoord : TEXCOORD;
    half3 texcoord1 : TEXCOORD1;
    half3 texcoord2 : TEXCOORD2;
    half3 texcoord3 : TEXCOORD3;
};

// Techniques: main (ps_2_0)
half4 ps_main_p0_ps_2_0(ps_main_p0_ps_2_0_PS_IN i) : COLOR
{
    // Specular map sample; x/y are the flake term and the vinyl blend weight.
    half2 specularSample = tex2D(SPECULARMAP_SAMPLER, i.texcoord).zw;
    half vinylBlendWeight = 0.300000012 * specularSample.y + 0.699999988;

    // Light the surface normal in the local basis; lightResponse folds the
    // three directional lobes into one scalar.
    half3 surfaceNormal = normalize(i.texcoord3);
    half ndotDir1 = saturate(dot(transpose(cmLocalDirectionMatrix)[1].xyz, surfaceNormal));
    half lightResponse = (half)saturate(dot(transpose(cmLocalDirectionMatrix)[2].xyz, surfaceNormal)) + (specularSample.x * (ndotDir1 * ndotDir1) + pow((half)saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, surfaceNormal)), 1.5));
    half litLuma = dot(float3(0.212500006, 0.715399981, 0.0720999986), (float3)(0.100000001 * lightResponse));

    // Reflection vector drives the fresnel term; the height map supplies the
    // specular/vinyl colour.
    half3 reflectDir = normalize(i.texcoord1);
    half2 fresnel = pow(float2((saturate(dot(transpose(cmLocalDirectionMatrix)[3].xyz, reflectDir))), (saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, reflectDir)))), cvPowers.y);
    half3 heightSpecular = exp2(2.20000005 * log2((tex2D(HEIGHTMAP_SAMPLER, i.texcoord).xyz))) * (half3)((cvSpecularMin.xyz) + cvSpecularRange.xyz);
    half3 vinylContribution = 10 * (heightSpecular * ((cvVinylScales.x * (0.100000001 * lightResponse - litLuma) + litLuma) * i.texcoord2));

    // x/w entries of each colour-matrix row, used by the final combine.
    half2 colourRow2 = transpose(cmLocalColourMatrix)[2].xw;
    half2 colourRow1 = transpose(cmLocalColourMatrix)[1].xw;
    half2 colourRow0 = transpose(cmLocalColourMatrix)[0].xw;
    return half4(exp2(0.588235319 * log2((half3)(heightSpecular * cvPowers.z + (float3((fresnel.x * (half)(colourRow0.y * cvSpecularMin.x)) * specularSample.y + (vinylContribution.x * vinylBlendWeight + specularSample.y * ((half)(colourRow0.x * cvSpecularMin.x) * fresnel.y)), (fresnel.x * (half)(colourRow1.y * cvSpecularMin.y)) * specularSample.y + (vinylContribution.y * vinylBlendWeight + specularSample.y * ((half)(colourRow1.x * cvSpecularMin.y) * fresnel.y)), (fresnel.x * (half)(colourRow2.y * cvSpecularMin.z)) * specularSample.y + (vinylContribution.z * vinylBlendWeight + specularSample.y * ((half)(colourRow2.x * cvSpecularMin.z) * fresnel.y))))))), 1);
}

struct vs_main_1_1_p0_VS_IN
{
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 blendweight : BLENDWEIGHT;
    float4 blendindices : BLENDINDICES;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float4 texcoord4 : TEXCOORD4;
};

struct vs_main_1_1_p0_VS_OUT
{
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float3 texcoord3 : TEXCOORD3;
};

// Techniques: main_1_1 (vs_1_1)
// Techniques: main_1_1 (vs_1_1)
vs_main_1_1_p0_VS_OUT vs_main_1_1_p0(vs_main_1_1_p0_VS_IN i)
{
    vs_main_1_1_p0_VS_OUT o;

    // Ucap skinning (vs_1_1): PCA-weighted normal and eye vector, blended by
    // three bone matrices, then lit per-vertex.
    float3 viewDir = normalize(cvLocalEyePos.xyz - i.position.xyz);
    float normalX = dot(cavPcaWeightsNX[0], i.texcoord1) + dot(cavPcaWeightsNX[1], i.texcoord2) + dot(cavPcaWeightsNX[2], i.texcoord3) + dot(cavPcaWeightsNX[3], i.texcoord4);
    float normalY = dot(cavPcaWeightsNY[0], i.texcoord1) + dot(cavPcaWeightsNY[1], i.texcoord2) + dot(cavPcaWeightsNY[2], i.texcoord3) + dot(cavPcaWeightsNY[3], i.texcoord4);
    float normalZ = dot(cavPcaWeightsNZ[0], i.texcoord1) + dot(cavPcaWeightsNZ[1], i.texcoord2) + dot(cavPcaWeightsNZ[2], i.texcoord3) + dot(cavPcaWeightsNZ[3], i.texcoord4);
    float4 blendedNormal = float4(normalX, normalY, normalZ, 0) / (length(float3(normalX, normalY, normalZ)));
    float4x4 blendMatrix = camBlendMatrices[i.blendindices.x] * i.blendweight.x + camBlendMatrices[i.blendindices.y] * i.blendweight.y + camBlendMatrices[i.blendindices.z] * i.blendweight.z;
    float blendRow0 = dot(blendedNormal.xyz, transpose(blendMatrix)[0].xyz) + blendedNormal.w * transpose(blendMatrix)[0].w;
    float blendRow1 = dot(blendedNormal.xyz, transpose(blendMatrix)[1].xyz) + blendedNormal.w * transpose(blendMatrix)[1].w;
    float blendRow2 = dot(blendedNormal.xyz, transpose(blendMatrix)[2].xyz) + blendedNormal.w * transpose(blendMatrix)[2].w;
    float viewDotNormal = viewDir.x * blendRow0 + viewDir.y * blendRow1 + viewDir.z * blendRow2;
    float pcaPositionX = dot(cavPcaWeightsX[0], i.texcoord1) + dot(cavPcaWeightsX[1], i.texcoord2) + dot(cavPcaWeightsX[2], i.texcoord3) + dot(cavPcaWeightsX[3], i.texcoord4);
    float pcaPositionY = dot(cavPcaWeightsY[0], i.texcoord1) + dot(cavPcaWeightsY[1], i.texcoord2) + dot(cavPcaWeightsY[2], i.texcoord3) + dot(cavPcaWeightsY[3], i.texcoord4);
    float pcaPositionZ = dot(cavPcaWeightsZ[0], i.texcoord1) + dot(cavPcaWeightsZ[1], i.texcoord2) + dot(cavPcaWeightsZ[2], i.texcoord3) + dot(cavPcaWeightsZ[3], i.texcoord4);
    o.position = mul(mul(float4(pcaPositionX, pcaPositionY, pcaPositionZ, 1), blendMatrix), WorldViewProj);
    o.texcoord = i.texcoord.xy;
    float3 reflectedView = (mul(blendedNormal.xyz, (float3x3)blendMatrix) + blendedNormal.w * blendMatrix[3].xyz) * -(2 * viewDotNormal) + viewDir;
    o.texcoord1 = float4(-reflectedView, 0);
    o.texcoord2 = 10 * (min(saturate(viewDotNormal), cvClampAndScales.x) * cvClampAndScales.z);
    o.texcoord3 = mul(blendedNormal.xyz, (float3x3)blendMatrix) + blendedNormal.w * blendMatrix[3].xyz;

    return o;
}

// Techniques: main_1_1 (ps_1_1)
float4 ps_main_1_1_p0(float2 texcoord : TEXCOORD) : COLOR
{
    return float4(tex2D(HEIGHTMAP_SAMPLER, texcoord).xyz, 1);
}

technique main <int shader = 3;>
{
    pass p0
    {
        ColorWriteEnable = (ColorWriteMode);
        ZFunc = LessEqual;
        CullMode = (Cull_Mode);
        VertexShader = compile vs_3_0 vs_main_p0_vs_3_0();
        PixelShader = compile ps_3_0 ps_main_p0_ps_3_0();
    }
}

technique main <int shader = 2;>
{
    pass p0
    {
        ColorWriteEnable = (ColorWriteMode);
        ZFunc = LessEqual;
        CullMode = (Cull_Mode);
        VertexShader = compile vs_2_0 vs_main_p0_vs_2_0();
        PixelShader = compile ps_2_0 ps_main_p0_ps_2_0();
    }
}

technique main_1_1 <int shader = 1;>
{
    pass p0
    {
        ColorWriteEnable = (ColorWriteMode);
        ZFunc = LessEqual;
        CullMode = (Cull_Mode);
        VertexShader = compile vs_1_1 vs_main_1_1_p0();
        PixelShader = compile ps_1_1 ps_main_1_1_p0();
    }
}
