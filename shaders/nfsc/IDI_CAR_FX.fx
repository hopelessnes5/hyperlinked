// Effect: IDI_CAR_FX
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
shared float4x4 cmWorldView : REG_cmWorldView;
float4x4 cmLocalDirectionMatrix : REG_cmLocalDirectionMatrix;
float4x4 cmLocalColourMatrix : REG_cmLocalColourMatrix;
shared float3 cvLocalEyePos : REG_cvLocalEyePos;
shared float cfEnvmapPullAmount : REG_cfEnvmapPullAmount;
float4 cvDiffuseMin : REG_cvDiffuseMin;
float4 cvDiffuseRange : REG_cvDiffuseRange;
float4 cvSpecularMin : REG_cvSpecularMin;
float4 cvSpecularRange : REG_cvSpecularRange;
float4 cvEnvmapMin : REG_cvEnvmapMin;
float4 cvEnvmapRange : REG_cvEnvmapRange;
float4 cvPowers : REG_cvPowers;
float4 cvClampAndScales : REG_cvClampAndScales;
float4 cvFlakes : REG_cvFlakes;
float4 cvVinylScales : REG_cvVinylScales;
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

texture MISCMAP1_TEXTURE;

sampler MISCMAP1_SAMPLER = sampler_state
{
    Texture = <MISCMAP1_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture VOLUMEMAP_TEXTURE;

sampler3D VOLUMEMAP_SAMPLER = sampler_state
{
    Texture = <VOLUMEMAP_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    AddressW = Wrap;
    MipFilter = Point;
    MinFilter = Point;
    MagFilter = Point;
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

struct vs_car_p0_vs_3_0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 texcoord : TEXCOORD;
};

struct vs_car_p0_vs_3_0_VS_OUT
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 color1 : COLOR1;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float3 texcoord4 : TEXCOORD4;
    float fog : FOG;
};

// Techniques: car (vs_2_0, vs_3_0)
// Techniques: car (vs_3_0)
vs_car_p0_vs_3_0_VS_OUT vs_car_p0_vs_3_0(vs_car_p0_vs_3_0_VS_IN i)
{
    vs_car_p0_vs_3_0_VS_OUT o;

    // View vector from the surface to the eye, and N dot V.
    float3 eyeVec = cvLocalEyePos - i.position.xyz;
    float eyeLength = length(eyeVec);
    float nDotV = dot(eyeVec / eyeLength, i.normal.xyz);
    // Mirrored eye direction used for the environment reflection.
    float facingTerm = abs(nDotV) + abs(nDotV);
    float3 reflectDir = facingTerm * -i.normal.xyz + eyeVec / eyeLength;
    float3 negReflectDir = -reflectDir;
    // Fresnel-style power weights for the diffuse and environment terms.
    float2 powerWeights = min(pow((saturate(nDotV)), cvPowers.xz), cvClampAndScales.xy) * cvClampAndScales.zw;
    // Clip-space position.
    float4 clipPos = mul(i.position, WorldViewProj);
    // Normal products feeding the spherical-harmonic ambient lighting.
    float4 normalSq = i.normal.xyzx * i.normal.xyzy;
    // Ambient irradiance from the spherical-harmonic coefficients.
    float3 ambientColor = saturate(cavHarmonicCoeff[1].xyz * normalSq.x + cavHarmonicCoeff[0].xyz + cavHarmonicCoeff[2].xyz * normalSq.y + cavHarmonicCoeff[3].xyz * normalSq.z + cavHarmonicCoeff[4].xyz * normalSq.w + cavHarmonicCoeff[5].xyz * (i.normal.x * i.normal.z) + cavHarmonicCoeff[6].xyz * (i.normal.y * i.normal.z) + cavHarmonicCoeff[7].xyz * i.normal.x + cavHarmonicCoeff[8].xyz * i.normal.y + cavHarmonicCoeff[9].xyz * i.normal.z);
    o.position = clipPos;
    // Diffuse lighting and opacity.
    o.color = float4(ambientColor * (powerWeights.x * cvDiffuseRange.xyz + cvDiffuseMin.xyz), powerWeights.x * cvDiffuseRange.w + cvDiffuseMin.w);
    // Environment tint and luminance-driven flake term.
    o.color1 = float4(powerWeights.y * cvEnvmapRange.xyz + cvEnvmapMin.xyz, dot(float3(0.212500006, 0.715399981, 0.0720999986), ambientColor) * (powerWeights.x * cvFlakes.w + cvFlakes.z));
    // Environment reflection direction and facing mask.
    o.texcoord = float4(mul((normalize(float3(negReflectDir.xy, (cfEnvmapPullAmount * negReflectDir.z - reflectDir.z)))), (float3x3)cmWorldView), -0.75 * ((nDotV < 0) ? 1 : 0) + 1);
    // Diffuse UV with a view-dependent bias.
    o.texcoord1 = float4(i.texcoord.xyz, 0.100000001 * dot(-(eyeVec / eyeLength), i.normal.xyz) - 0.600000024);
    // Eye direction and distance-based flake fade.
    o.texcoord2 = float4(eyeVec / eyeLength, 0.0399999991 * saturate(-0.25 * eyeLength + 1.20000005) * cvFlakes.y);
    // World normal and position for volumetric sampling.
    o.texcoord3 = i.normal;
    o.texcoord4 = 20 * i.position.xyz;
    // Exponential fog.
    o.fog = pow(1 - saturate((cvFogValue.x - clipPos.z) * cvFogValue.y), cvFogValue.w) * cvFogValue.z * -cfFogEnable + 1;

    return o;
}

struct ps_car_p0_ps_3_0_PS_IN
{
    half4 color : COLOR;
    half4 color1 : COLOR1;
    half4 texcoord : TEXCOORD;
    half4 texcoord1 : TEXCOORD1;
    half4 texcoord2 : TEXCOORD2;
    half3 texcoord3 : TEXCOORD3;
    half3 texcoord4 : TEXCOORD4;
    half fog : FOG;
};

// Techniques: car (ps_3_0)
half4 ps_car_p0_ps_3_0(ps_car_p0_ps_3_0_PS_IN i) : COLOR
{
    // Diffuse map with mip bias.
    half4 diffuseSample = tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord1);
    // Vinyl-layer mask derived from the diffuse alpha.
    half2 vinylMask = 1 - min(diffuseSample.w, (half2)max(cvVinylScales.yz, 0));
    half3 specularRange = cvSpecularRange.xyz;
    // View direction and the normal perturbed by the volume map.
    half3 viewDir = normalize(i.texcoord2.xyz);
    half3 perturbedNormal = normalize((i.texcoord3 * (rsqrt(dot(i.texcoord3, i.texcoord3))) + 2 * ((tex3Dbias(VOLUMEMAP_SAMPLER, half4(i.texcoord4, -3)).xyz) - 0.5) * i.texcoord2.w));
    // Reflection of the view direction about the perturbed normal.
    half3 reflectionDir = perturbedNormal * -(2 * dot(-viewDir, perturbedNormal)) - viewDir;
    // Environment reflection plus the vinyl blend of the diffuse colour.
    half3 litColor = 2 * (((texCUBE(ENVIROMAP_SAMPLER, i.texcoord.xyz).xyz) * i.color1.xyz) * vinylMask.y) * i.texcoord.w + (diffuseSample.w * (((cvVinylScales.x) * (i.color.xyz - i.color1.w) + i.color1.w) * diffuseSample.xyz - i.color.xyz) + i.color.xyz);
    // Specular factors projected onto the local direction matrix axes.
    half3 specFactors = saturate(pow(float3((saturate(dot(transpose(cmLocalDirectionMatrix)[2].xyz, reflectionDir))), (saturate(dot(transpose(cmLocalDirectionMatrix)[1].xyz, reflectionDir))), (saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, reflectionDir)))), cvPowers.y));
    // Specular colour per axis (z, y, x).
    half3 specZ = specFactors.z * specularRange + cvSpecularMin.xyz;
    half3 specY = specFactors.y * specularRange + cvSpecularMin.xyz;
    half3 specX = specFactors.x * specularRange + cvSpecularMin.xyz;
    // Combine local colour-matrix specular with the lit colour, then apply fog and alpha.
    return float4(i.fog * (half3)((float3((specFactors.x * (specX.x * (half)cmLocalColourMatrix[2][0])) * vinylMask.x + ((specFactors.y * (specY.x * (half)cmLocalColourMatrix[1][0])) * vinylMask.x + ((specFactors.z * (specZ.x * (half)cmLocalColourMatrix[0][0])) * vinylMask.x + litColor.x)), (specFactors.x * (specX.y * (half)cmLocalColourMatrix[2][1])) * vinylMask.x + ((specFactors.y * (specY.y * (half)cmLocalColourMatrix[1][1])) * vinylMask.x + ((specFactors.z * (specZ.y * (half)cmLocalColourMatrix[0][1])) * vinylMask.x + litColor.y)), (specFactors.x * (specX.z * (half)cmLocalColourMatrix[2][2])) * vinylMask.x + ((specFactors.y * (specY.z * (half)cmLocalColourMatrix[1][2])) * vinylMask.x + ((specFactors.z * (specZ.z * (half)cmLocalColourMatrix[0][2])) * vinylMask.x + litColor.z)))) - cvFogColour.xyz) + (half3)cvFogColour.xyz, diffuseSample.w * i.color.w);
}

struct vs_lowlod_p0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 texcoord : TEXCOORD;
};

struct vs_lowlod_p0_VS_OUT
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 color1 : COLOR1;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

// Techniques: lowlod (vs_3_0)
// Techniques: lowlod (vs_3_0)
vs_lowlod_p0_VS_OUT vs_lowlod_p0(vs_lowlod_p0_VS_IN i)
{
    vs_lowlod_p0_VS_OUT o;

    // Normalized view direction and saturated N dot V.
    float3 viewDir = normalize(cvLocalEyePos - i.position.xyz);
    float nDotV = saturate(dot(viewDir, i.normal.xyz));
    // Fresnel-style power weights for the diffuse and environment terms.
    float2 powerWeights = min(pow(nDotV, cvPowers.xz), cvClampAndScales.xy) * cvClampAndScales.zw;
    // Normal products feeding the spherical-harmonic ambient lighting.
    float4 normalSq = i.normal.xyzx * i.normal.xyzy;
    // Ambient irradiance from the spherical-harmonic coefficients.
    float3 ambientColor = saturate(cavHarmonicCoeff[1].xyz * normalSq.x + cavHarmonicCoeff[0].xyz + cavHarmonicCoeff[2].xyz * normalSq.y + cavHarmonicCoeff[3].xyz * normalSq.z + cavHarmonicCoeff[4].xyz * normalSq.w + cavHarmonicCoeff[5].xyz * (i.normal.x * i.normal.z) + cavHarmonicCoeff[6].xyz * (i.normal.y * i.normal.z) + cavHarmonicCoeff[7].xyz * i.normal.x + cavHarmonicCoeff[8].xyz * i.normal.y + cavHarmonicCoeff[9].xyz * i.normal.z);
    o.position = mul(i.position, WorldViewProj);
    // Diffuse lighting and opacity.
    o.color = float4(ambientColor * (powerWeights.x * cvDiffuseRange.xyz + cvDiffuseMin.xyz), powerWeights.x * cvDiffuseRange.w + cvDiffuseMin.w);
    // Environment tint and luminance-driven flake term.
    o.color1 = float4(powerWeights.y * cvEnvmapRange.xyz + cvEnvmapMin.xyz, dot(float3(0.212500006, 0.715399981, 0.0720999986), ambientColor) * (powerWeights.x * cvFlakes.w + cvFlakes.z));
    // Diffuse UV with a facing mask.
    o.texcoord = float4(i.texcoord.xy, -0.75 * ((nDotV < 0.150000006) ? 1 : 0) + 1, i.texcoord.w);
    // Environment reflection and a view-dependent specular exponent.
    o.texcoord1 = float4(mul(reflect(-viewDir, i.normal.xyz), (float3x3)cmWorldView), pow(dot((normalize(float3(viewDir.xy, (viewDir.z + 1)))), i.normal.xyz), cvPowers.y));

    return o;
}

struct ps_lowlod_p0_PS_IN
{
    half4 color : COLOR;
    half4 color1 : COLOR1;
    half3 texcoord : TEXCOORD;
    half4 texcoord1 : TEXCOORD1;
};

// Techniques: lowlod (ps_3_0)
half4 ps_lowlod_p0(ps_lowlod_p0_PS_IN i) : COLOR
{
    // Diffuse map sample.
    half4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord.xy);
    // Specular tint + environment reflection + vinyl blend of the diffuse colour.
    return float4(float3(0.200000003, 0.150000006, 0.150000006) * ((i.texcoord1.w * (half3)cvSpecularRange.xyz + (half3)cvSpecularMin.xyz) * i.texcoord1.w) + (2 * (((texCUBE(ENVIROMAP_SAMPLER, i.texcoord1.xyz).xyz) * i.color1.xyz) * i.texcoord.z) + (diffuseSample.w * (((half)cvVinylScales.x * (i.color.xyz - i.color1.w) + i.color1.w) * diffuseSample.xyz - i.color.xyz) + i.color.xyz)), diffuseSample.w * i.color.w);
}

struct vs_car_p0_vs_2_0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 texcoord : TEXCOORD;
};

struct vs_car_p0_vs_2_0_VS_OUT
{
    float4 color : COLOR;
    float4 color1 : COLOR1;
    float fog : FOG;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float3 texcoord4 : TEXCOORD4;
};

// Techniques: car (vs_2_0, vs_3_0)
// Techniques: car (vs_2_0)
vs_car_p0_vs_2_0_VS_OUT vs_car_p0_vs_2_0(vs_car_p0_vs_2_0_VS_IN i)
{
    vs_car_p0_vs_2_0_VS_OUT o;

    // View vector from the surface to the eye, and N dot V.
    float3 eyeVec = cvLocalEyePos - i.position.xyz;
    float eyeLength = length(eyeVec);
    float nDotV = dot(eyeVec / eyeLength, i.normal.xyz);
    // Mirrored eye direction used for the environment reflection.
    float3 reflectDir = (2 * abs(nDotV)) * -i.normal.xyz + eyeVec / eyeLength;
    float3 negReflectDir = -reflectDir;
    float nDotVSat = saturate(nDotV);
    // Fresnel-style power weights (vs_2_0 uses lit instead of pow).
    float2 powerWeights = min(lit(nDotVSat, nDotVSat, cvPowers.z).z, cvClampAndScales.yx) * cvClampAndScales.wz;
    // Clip-space position.
    float4 clipPos = mul(i.position, WorldViewProj);
    // Normal products feeding the spherical-harmonic ambient lighting.
    float4 normalSq = i.normal.xyzx * i.normal.xyzy;
    // Ambient irradiance from the spherical-harmonic coefficients.
    float3 ambientColor = saturate(cavHarmonicCoeff[1].xyz * normalSq.x + cavHarmonicCoeff[0].xyz + cavHarmonicCoeff[2].xyz * normalSq.y + cavHarmonicCoeff[3].xyz * normalSq.z + cavHarmonicCoeff[4].xyz * normalSq.w + cavHarmonicCoeff[5].xyz * (i.normal.x * i.normal.z) + cavHarmonicCoeff[6].xyz * (i.normal.y * i.normal.z) + cavHarmonicCoeff[7].xyz * i.normal.x + cavHarmonicCoeff[8].xyz * i.normal.y + cavHarmonicCoeff[9].xyz * i.normal.z);
    // Fog fade factor.
    float2 fogFactor = 1 - (saturate((cvFogValue.x - clipPos.z) * cvFogValue.y));
    // Diffuse lighting and opacity.
    o.color = float4(ambientColor * (powerWeights.y * cvDiffuseRange.xyz + cvDiffuseMin.xyz), powerWeights.y * cvDiffuseRange.w + cvDiffuseMin.w);
    // Environment tint and luminance-driven flake term.
    o.color1 = float4(powerWeights.x * cvEnvmapRange.xyz + cvEnvmapMin.xyz, (powerWeights.y * cvFlakes.w + cvFlakes.z) * dot(float3(0.212500006, 0.715399981, 0.0720999986), ambientColor));
    o.fog = (lit(fogFactor.x, fogFactor.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = clipPos;
    // Environment reflection direction and facing mask.
    o.texcoord = float4(mul((normalize(float3(negReflectDir.xy, (cfEnvmapPullAmount * negReflectDir.z - reflectDir.z)))), (float3x3)cmWorldView), -0.75 * ((nDotV < 0) ? 1 : 0) + 1);
    // Diffuse UV with a view-dependent bias.
    o.texcoord1 = float4(i.texcoord.xyz, 0.100000001 * dot(-(eyeVec / eyeLength), i.normal.xyz) - 0.600000024);
    // Eye direction and distance-based flake fade.
    o.texcoord2 = float4(eyeVec / eyeLength, 0.0399999991 * saturate(-0.25 * eyeLength + 1.20000005) * cvFlakes.y);
    // World normal and position for volumetric sampling.
    o.texcoord3 = i.normal;
    o.texcoord4 = 20 * i.position.xyz;

    return o;
}

struct ps_car_p0_ps_2_0_PS_IN
{
    float4 color : COLOR;
    float4 color1 : COLOR1;
    half4 texcoord : TEXCOORD;
    half4 texcoord1 : TEXCOORD1;
    half3 texcoord2 : TEXCOORD2;
    half3 texcoord3 : TEXCOORD3;
};

// Techniques: car (ps_2_0)
half4 ps_car_p0_ps_2_0(ps_car_p0_ps_2_0_PS_IN i) : COLOR
{
    // Diffuse map with mip bias.
    half4 diffuseSample = tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord1);
    // Vinyl-layer mask derived from the diffuse alpha.
    half2 vinylMask = 1 - min(diffuseSample.w, (half2)max(cvVinylScales.yz, 0));
    half3 specularRange = cvSpecularRange.xyz;
    // View direction and surface normal.
    half3 viewDir = normalize(i.texcoord2);
    half3 normalDir = normalize(i.texcoord3);
    // Reflection of the view direction about the normal.
    half3 reflectionDir = normalDir * -(2 * dot(-viewDir, normalDir)) - viewDir;
    // Environment reflection plus the vinyl blend of the diffuse colour.
    half3 litColor = 2 * ((half3)((texCUBE(ENVIROMAP_SAMPLER, i.texcoord.xyz).xyz) * i.color1.xyz) * vinylMask.y) * i.texcoord.w + (half3)(diffuseSample.w * (half3)((half3)(cvVinylScales.x * ((i.color.xyz) - i.color1.w) + i.color1.w) * diffuseSample.xyz - i.color.xyz) + i.color.xyz);
    // Specular factors projected onto the local direction matrix axes.
    half3 specFactors = saturate(pow(float3((saturate(dot(transpose(cmLocalDirectionMatrix)[2].xyz, reflectionDir))), (saturate(dot(transpose(cmLocalDirectionMatrix)[1].xyz, reflectionDir))), (saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, reflectionDir)))), cvPowers.y));
    // Specular colour per axis (z, y, x).
    half3 specZ = specFactors.z * specularRange + cvSpecularMin.xyz;
    half3 specY = specFactors.y * specularRange + cvSpecularMin.xyz;
    half3 specX = specFactors.x * specularRange + cvSpecularMin.xyz;
    // Combine local colour-matrix specular with the lit colour.
    return (half4)float4((specFactors.x * (specX.x * (half)cmLocalColourMatrix[2][0])) * vinylMask.x + ((specFactors.y * (specY.x * (half)cmLocalColourMatrix[1][0])) * vinylMask.x + ((specFactors.z * (specZ.x * (half)cmLocalColourMatrix[0][0])) * vinylMask.x + litColor.x)), (specFactors.x * (specX.y * (half)cmLocalColourMatrix[2][1])) * vinylMask.x + ((specFactors.y * (specY.y * (half)cmLocalColourMatrix[1][1])) * vinylMask.x + ((specFactors.z * (specZ.y * (half)cmLocalColourMatrix[0][1])) * vinylMask.x + litColor.y)), (specFactors.x * (specX.z * (half)cmLocalColourMatrix[2][2])) * vinylMask.x + ((specFactors.y * (specY.z * (half)cmLocalColourMatrix[1][2])) * vinylMask.x + ((specFactors.z * (specZ.z * (half)cmLocalColourMatrix[0][2])) * vinylMask.x + litColor.z)), diffuseSample.w * i.color.w);
}

struct vs_car_p0_vs_1_1_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 texcoord : TEXCOORD;
};

struct vs_car_p0_vs_1_1_VS_OUT
{
    float4 color : COLOR;
    float4 color1 : COLOR1;
    float fog : FOG;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
};

// Techniques: car (vs_1_1)
// Techniques: car (vs_1_1)
vs_car_p0_vs_1_1_VS_OUT vs_car_p0_vs_1_1(vs_car_p0_vs_1_1_VS_IN i)
{
    vs_car_p0_vs_1_1_VS_OUT o;

    // Normalized view direction and N dot V.
    float3 viewDir = normalize(cvLocalEyePos - i.position.xyz);
    float nDotV = dot(viewDir, i.normal.xyz);
    // Mirrored eye direction used for the environment reflection.
    float3 reflectDir = (2 * abs(nDotV)) * -i.normal.xyz + viewDir;
    float3 negReflectDir = -reflectDir;
    float nDotVSat = saturate(nDotV);
    // Fresnel-style power weights (vs_1_1 uses lit instead of pow).
    float2 powerWeights = min(lit(nDotVSat, nDotVSat, cvPowers.z).z, cvClampAndScales.yx) * cvClampAndScales.wz;
    // Clip-space position.
    float4 clipPos = mul(i.position, WorldViewProj);
    // Normal products feeding the spherical-harmonic ambient lighting.
    float4 normalSq = i.normal.xyzx * i.normal.xyzy;
    // Ambient irradiance from the spherical-harmonic coefficients.
    float3 ambientColor = saturate(cavHarmonicCoeff[1].xyz * normalSq.x + cavHarmonicCoeff[0].xyz + cavHarmonicCoeff[2].xyz * normalSq.y + cavHarmonicCoeff[3].xyz * normalSq.z + cavHarmonicCoeff[4].xyz * normalSq.w + cavHarmonicCoeff[5].xyz * (i.normal.x * i.normal.z) + cavHarmonicCoeff[6].xyz * (i.normal.y * i.normal.z) + cavHarmonicCoeff[7].xyz * i.normal.x + cavHarmonicCoeff[8].xyz * i.normal.y + cavHarmonicCoeff[9].xyz * i.normal.z);
    // Fog fade factor.
    float2 fogFactor = 1 - (saturate((cvFogValue.x - clipPos.z) * cvFogValue.y));
    // Diffuse lighting and opacity.
    o.color = float4(ambientColor * (powerWeights.y * cvDiffuseRange.xyz + cvDiffuseMin.xyz), powerWeights.y * cvDiffuseRange.w + cvDiffuseMin.w);
    // Environment tint and luminance-driven flake term.
    o.color1 = float4(powerWeights.x * cvEnvmapRange.xyz + cvEnvmapMin.xyz, (powerWeights.y * cvFlakes.w + cvFlakes.z) * dot(float3(0.212500006, 0.715399981, 0.0720999986), ambientColor));
    o.fog = (lit(fogFactor.x, fogFactor.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = clipPos;
    // Environment reflection direction and facing mask.
    o.texcoord = float4(mul((normalize(float3(negReflectDir.xy, (cfEnvmapPullAmount * negReflectDir.z - reflectDir.z)))), (float3x3)cmWorldView), -0.75 * ((nDotV < 0) ? 1 : 0) + 1);
    o.texcoord1 = i.texcoord;

    return o;
}

struct ps_car_p0_ps_1_1_PS_IN
{
    float3 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float4 color : COLOR;
    float4 color1 : COLOR1;
};

// Techniques: car (ps_1_1)
float4 ps_car_p0_ps_1_1(ps_car_p0_ps_1_1_PS_IN i) : COLOR
{
    // Diffuse map sample.
    float4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord1);
    // Environment reflection plus a vinyl-weighted blend of the diffuse colour.
    return float4((texCUBE(ENVIROMAP_SAMPLER, i.texcoord).xyz) * i.color1.xyz + lerp(i.color.xyz, diffuseSample.xyz * ((1 - cvVinylScales.x) * i.color1.w + i.color.xyz * cvVinylScales.x), diffuseSample.w), diffuseSample.w * i.color.w);
}

technique car <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_car_p0_vs_3_0();
        PixelShader = compile ps_3_0 ps_car_p0_ps_3_0();
    }
}

technique lowlod <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_lowlod_p0();
        PixelShader = compile ps_3_0 ps_lowlod_p0();
    }
}

technique car <int shader = 2;>
{
    pass p0
    {
        FogEnable = (cfFogEnable);
        FogColor = (FogColor);
        VertexShader = compile vs_2_0 vs_car_p0_vs_2_0();
        PixelShader = compile ps_2_0 ps_car_p0_ps_2_0();
    }
}

technique car <int shader = 1;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_car_p0_vs_1_1();
        PixelShader = compile ps_1_1 ps_car_p0_ps_1_1();
    }
}
