// Effect: IDI_UCAP_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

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

    float4 t6 = normalize(float3((dot(cavPcaWeightsNX[0], i.texcoord1) + dot(cavPcaWeightsNX[1], i.texcoord2) + dot(cavPcaWeightsNX[2], i.texcoord3) + dot(cavPcaWeightsNX[3], i.texcoord4) + dot(cavPcaWeightsNX[4], i.texcoord5) + dot(cavPcaWeightsNX[5], i.texcoord6) + dot(cavPcaWeightsNX[6], i.texcoord7) + dot(cavPcaWeightsNX[7], i.texcoord8)), (dot(cavPcaWeightsNY[0], i.texcoord1) + dot(cavPcaWeightsNY[1], i.texcoord2) + dot(cavPcaWeightsNY[2], i.texcoord3) + dot(cavPcaWeightsNY[3], i.texcoord4) + dot(cavPcaWeightsNY[4], i.texcoord5) + dot(cavPcaWeightsNY[5], i.texcoord6) + dot(cavPcaWeightsNY[6], i.texcoord7) + dot(cavPcaWeightsNY[7], i.texcoord8)), (dot(cavPcaWeightsNZ[0], i.texcoord1) + dot(cavPcaWeightsNZ[1], i.texcoord2) + dot(cavPcaWeightsNZ[2], i.texcoord3) + dot(cavPcaWeightsNZ[3], i.texcoord4) + dot(cavPcaWeightsNZ[4], i.texcoord5) + dot(cavPcaWeightsNZ[5], i.texcoord6) + dot(cavPcaWeightsNZ[6], i.texcoord7) + dot(cavPcaWeightsNZ[7], i.texcoord8)))).xyzw;
    float4x4 t7 = camBlendMatrices[i.blendindices.x] * i.blendweight.x + camBlendMatrices[i.blendindices.y] * i.blendweight.y + camBlendMatrices[i.blendindices.z] * i.blendweight.z;
    float3 t8 = normalize(cvLocalEyePos.xyz - i.position.xyz);
    o.position = mul(mul(float4((dot(cavPcaWeightsX[0], i.texcoord1) + dot(cavPcaWeightsX[1], i.texcoord2) + dot(cavPcaWeightsX[2], i.texcoord3) + dot(cavPcaWeightsX[3], i.texcoord4) + dot(cavPcaWeightsX[4], i.texcoord5) + dot(cavPcaWeightsX[5], i.texcoord6) + dot(cavPcaWeightsX[6], i.texcoord7) + dot(cavPcaWeightsX[7], i.texcoord8)), (dot(cavPcaWeightsY[0], i.texcoord1) + dot(cavPcaWeightsY[1], i.texcoord2) + dot(cavPcaWeightsY[2], i.texcoord3) + dot(cavPcaWeightsY[3], i.texcoord4) + dot(cavPcaWeightsY[4], i.texcoord5) + dot(cavPcaWeightsY[5], i.texcoord6) + dot(cavPcaWeightsY[6], i.texcoord7) + dot(cavPcaWeightsY[7], i.texcoord8)), (dot(cavPcaWeightsZ[0], i.texcoord1) + dot(cavPcaWeightsZ[1], i.texcoord2) + dot(cavPcaWeightsZ[2], i.texcoord3) + dot(cavPcaWeightsZ[3], i.texcoord4) + dot(cavPcaWeightsZ[4], i.texcoord5) + dot(cavPcaWeightsZ[5], i.texcoord6) + dot(cavPcaWeightsZ[6], i.texcoord7) + dot(cavPcaWeightsZ[7], i.texcoord8)), 1), t7), WorldViewProj);
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = float4(-(reflect(t8, mul(t6, (float4x3)t7))), 0);
    o.texcoord2 = (min(saturate(dot(t8, mul(t6, (float4x3)t7))), cvClampAndScales.x) * cvClampAndScales.z) * cvDiffuseRange + cvDiffuseMin;
    o.texcoord3 = mul(t6, (float4x3)t7);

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
    half4 t0 = tex2D(SPECULARMAP_SAMPLER, i.texcoord);
    half t1 = 0.300000012 * t0.w + 0.699999988;
    half t2 = -0.001953125 * cavFeatureHeights.x + 0.5 + i.texcoord.y;
    half2 t3 = 0.5 * t2;
    half2 t4 = 0.5 * t2 + 0.25;
    half3 t5 = normalize(i.texcoord3);
    half2 t6 = saturate(float2(dot(transpose(cmLocalDirectionMatrix)[2].xyz, t5), dot(transpose(cmLocalDirectionMatrix)[1].xyz, t5)));
    half t7 = pow((half)saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, t5)), 1.5);
    half t8 = t6.y * t6.y;
    half4 t9 = transpose(cmLocalColourMatrix)[0];
    half t10 = t9.z * t6.x + (t9.x * t7 + (t8 * t9.y) * t0.z);
    half4 t11 = transpose(cmLocalColourMatrix)[1];
    half t12 = t11.z * t6.x + (t11.x * t7 + (t8 * t11.y) * t0.z);
    half3 t13 = normalize(i.texcoord1);
    half4 t14 = transpose(cmLocalColourMatrix)[2];
    half t15 = t14.z * t6.x + (t14.x * t7 + (t8 * t14.y) * t0.z);
    half t16 = 0.212500006 * (0.100000001 * t10) + 0.715399981 * (0.100000001 * t12) + 0.0720999986 * (0.100000001 * t15);
    half2 t17 = half2(0.75, 0.5) - i.texcoord;
    half t18 = t17.y >= 0 ? 1 - t0.y : 0;
    half t19 = min(max(t17.y >= 0 ? 0 : 1 - t0.y, 0), 0.100000001);
    half t20 = 40 * t19;
    half t21 = (1 - t18) * (-10 * t19 + 1);
    half t22 = i.texcoord.x - 0.25;
    half t23 = t22;
    half4 t25 = 2 * (tex2D(DIFFUSEMAP_SAMPLER, half2(t23 + 0.5, t3.x))) - 1;
    half4 t27 = 2 * (tex2D(DIFFUSEMAP_SAMPLER, half2(t23 + 0.5, t4.x))) - 1;
    half4 t29 = 2 * (tex2D(DIFFUSEMAP_SAMPLER, half2(t23, t3.y))) - 1;
    half4 t31 = 2 * (tex2D(DIFFUSEMAP_SAMPLER, half2(t23, t4.y))) - 1;
    half2 t32 = 0.5 * i.texcoord;
    half2 t37 = i.texcoord - half2(0.75, 0.0625);
    half2 t38 = float2(t37.x, i.texcoord.y - 0.625);
    half2 t39 = float2(t22, t38.y);
    float t40 = (t39.x >= 0 ? 1 : 0) * (t17.x >= 0 ? 1 : 0) * (-0.001953125 * (half)(cavFeatureHeights.x - 256) + i.texcoord.y >= 0 ? 1 : 0) * (0.001953125 * (half)cavFeatureHeights.x - i.texcoord.y >= 0 ? 1 : 0);
    half2 t41 = float2(i.texcoord.x - 0.125, t39.y);
    half4 t48 = 2 * (tex2D(DIFFUSEMAP_SAMPLER, float2((t39.x >= 0 ? (t38.x >= 0 ? (0.5 * t38.x + 0.625) : t41.x) : t32.x), (0.5 * (i.texcoord.y - 0.125 >= 0 ? t41.y >= 0 ? (0.5 * t41.y + 0.5625) : t37.y : t32.y) + 0.625)))) - 1;
    half t49 = dot(cavPcaWeightsR[0], t48);
    half t50 = dot(cavPcaWeightsG[0], t48);
    half t51 = dot(cavPcaWeightsB[0], t48);
    half2 t54 = pow(float2((saturate(dot(transpose(cmLocalDirectionMatrix)[3].xyz, t13))), (saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, t13)))), cvPowers.y);
    half3 t58 = half3(exp2(2.20000005 * log2((half)saturate(-t40 >= 0 ? t49 : ((((t49 + (half)dot(cavPcaWeightsR[1], t31)) + (half)dot(cavPcaWeightsR[2], t29)) + (half)dot(cavPcaWeightsR[3], t27)) + (half)dot(cavPcaWeightsR[4], t25))))), exp2(2.20000005 * log2((half)saturate(-t40 >= 0 ? t50 : ((((t50 + (half)dot(cavPcaWeightsG[1], t31)) + (half)dot(cavPcaWeightsG[2], t29)) + (half)dot(cavPcaWeightsG[3], t27)) + (half)dot(cavPcaWeightsG[4], t25))))), exp2(2.20000005 * log2((half)saturate(-t40 >= 0 ? t51 : ((half)dot(cavPcaWeightsB[4], t25) + ((half)dot(cavPcaWeightsB[3], t27) + ((half)dot(cavPcaWeightsB[2], t29) + (t51 + (half)dot(cavPcaWeightsB[1], t31))))))))) * ((cvSpecularMin.xyz) + cvSpecularRange.xyz);
    half3 t59 = t58 * cvEnvmapMin.xyz;
    half3 t60 = t0.x * (t58 * (half3)((cvEnvmapMin.xyz) + cvEnvmapRange.xyz));
    half3 t62 = (t0.x * t58) * cvPowers.z;
    half3 t63 = 10 * (t0.x * (t58 * ((half3)(cvVinylScales.x * (0.100000001 * float3(t10, t12, t15) - t16) + t16) * i.texcoord2)));
    half t64 = t20 * t60.x + (t18 * t59.x + (((t0.y * (t0.x * (t0.w * (t54.x * (half)(t9.w * cvSpecularMin.x))))) * t0.x + (t63.x * t1 + t0.y * (t0.x * (t0.w * ((half)(t9.x * cvSpecularMin.x) * t54.y))))) * t21 + t62.x));
    half t65 = t20 * t60.y + (t18 * t59.y + (((t0.y * (t0.x * (t0.w * (t54.x * (half)(t11.w * cvSpecularMin.y))))) * t0.x + (t63.y * t1 + t0.y * (t0.x * (t0.w * ((half)(t11.x * cvSpecularMin.y) * t54.y))))) * t21 + t62.y));
    half t66 = t20 * t60.z + (t18 * t59.z + (((t0.y * (t0.x * (t0.w * (t54.x * (half)(t14.w * cvSpecularMin.z))))) * t0.x + (t63.z * t1 + t0.y * (t0.x * (t0.w * ((half)(t14.x * cvSpecularMin.z) * t54.y))))) * t21 + t62.z));
    half t67 = 0.212500006 * t64 + 0.715399981 * t65 + 0.0720999986 * t66;
    return float4(exp2(0.588235319 * log2((half)lerp(t67, t64, cvClampAndScales.y))), exp2(0.588235319 * log2((half)lerp(t67, t65, cvClampAndScales.y))), exp2(0.588235319 * log2((half)lerp(t67, t66, cvClampAndScales.y))), 1);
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

    float4 t6 = normalize(float3((dot(cavPcaWeightsNX[0], i.texcoord1) + dot(cavPcaWeightsNX[1], i.texcoord2) + dot(cavPcaWeightsNX[2], i.texcoord3) + dot(cavPcaWeightsNX[3], i.texcoord4) + dot(cavPcaWeightsNX[4], i.texcoord5) + dot(cavPcaWeightsNX[5], i.texcoord6) + dot(cavPcaWeightsNX[6], i.texcoord7) + dot(cavPcaWeightsNX[7], i.texcoord8)), (dot(cavPcaWeightsNY[0], i.texcoord1) + dot(cavPcaWeightsNY[1], i.texcoord2) + dot(cavPcaWeightsNY[2], i.texcoord3) + dot(cavPcaWeightsNY[3], i.texcoord4) + dot(cavPcaWeightsNY[4], i.texcoord5) + dot(cavPcaWeightsNY[5], i.texcoord6) + dot(cavPcaWeightsNY[6], i.texcoord7) + dot(cavPcaWeightsNY[7], i.texcoord8)), (dot(cavPcaWeightsNZ[0], i.texcoord1) + dot(cavPcaWeightsNZ[1], i.texcoord2) + dot(cavPcaWeightsNZ[2], i.texcoord3) + dot(cavPcaWeightsNZ[3], i.texcoord4) + dot(cavPcaWeightsNZ[4], i.texcoord5) + dot(cavPcaWeightsNZ[5], i.texcoord6) + dot(cavPcaWeightsNZ[6], i.texcoord7) + dot(cavPcaWeightsNZ[7], i.texcoord8)))).xyzw;
    float4x4 t7 = camBlendMatrices[i.blendindices.x] * i.blendweight.x + camBlendMatrices[i.blendindices.y] * i.blendweight.y + camBlendMatrices[i.blendindices.z] * i.blendweight.z;
    float3 t8 = normalize(cvLocalEyePos.xyz - i.position.xyz);
    o.position = mul(mul(float4((dot(cavPcaWeightsX[0], i.texcoord1) + dot(cavPcaWeightsX[1], i.texcoord2) + dot(cavPcaWeightsX[2], i.texcoord3) + dot(cavPcaWeightsX[3], i.texcoord4) + dot(cavPcaWeightsX[4], i.texcoord5) + dot(cavPcaWeightsX[5], i.texcoord6) + dot(cavPcaWeightsX[6], i.texcoord7) + dot(cavPcaWeightsX[7], i.texcoord8)), (dot(cavPcaWeightsY[0], i.texcoord1) + dot(cavPcaWeightsY[1], i.texcoord2) + dot(cavPcaWeightsY[2], i.texcoord3) + dot(cavPcaWeightsY[3], i.texcoord4) + dot(cavPcaWeightsY[4], i.texcoord5) + dot(cavPcaWeightsY[5], i.texcoord6) + dot(cavPcaWeightsY[6], i.texcoord7) + dot(cavPcaWeightsY[7], i.texcoord8)), (dot(cavPcaWeightsZ[0], i.texcoord1) + dot(cavPcaWeightsZ[1], i.texcoord2) + dot(cavPcaWeightsZ[2], i.texcoord3) + dot(cavPcaWeightsZ[3], i.texcoord4) + dot(cavPcaWeightsZ[4], i.texcoord5) + dot(cavPcaWeightsZ[5], i.texcoord6) + dot(cavPcaWeightsZ[6], i.texcoord7) + dot(cavPcaWeightsZ[7], i.texcoord8)), 1), t7), WorldViewProj);
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = float4(-(reflect(t8, mul(t6, (float4x3)t7))), 0);
    o.texcoord2 = (min(saturate(dot(t8, mul(t6, (float4x3)t7))), cvClampAndScales.x) * cvClampAndScales.z) * cvDiffuseRange + cvDiffuseMin;
    o.texcoord3 = mul(t6, (float4x3)t7);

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
    half2 t0 = tex2D(SPECULARMAP_SAMPLER, i.texcoord).zw;
    half t1 = 0.300000012 * t0.y + 0.699999988;
    half3 t2 = normalize(i.texcoord3);
    half t3 = saturate(dot(transpose(cmLocalDirectionMatrix)[1].xyz, t2));
    half t4 = (half)saturate(dot(transpose(cmLocalDirectionMatrix)[2].xyz, t2)) + (t0.x * (t3 * t3) + pow((half)saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, t2)), 1.5));
    half t6 = dot(float3(0.212500006, 0.715399981, 0.0720999986), (float3)(0.100000001 * t4));
    half3 t7 = normalize(i.texcoord1);
    half2 t13 = pow(float2((saturate(dot(transpose(cmLocalDirectionMatrix)[3].xyz, t7))), (saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, t7)))), cvPowers.y);
    half3 t15 = exp2(2.20000005 * log2((tex2D(HEIGHTMAP_SAMPLER, i.texcoord).xyz))) * (half3)((cvSpecularMin.xyz) + cvSpecularRange.xyz);
    half3 t16 = 10 * (t15 * ((cvVinylScales.x * (0.100000001 * t4 - t6) + t6) * i.texcoord2));
    half2 t17 = transpose(cmLocalColourMatrix)[2].xw;
    half2 t18 = transpose(cmLocalColourMatrix)[1].xw;
    half2 t19 = transpose(cmLocalColourMatrix)[0].xw;
    return half4(exp2(0.588235319 * log2((half3)(t15 * cvPowers.z + (float3((t13.x * (half)(t19.y * cvSpecularMin.x)) * t0.y + (t16.x * t1 + t0.y * ((half)(t19.x * cvSpecularMin.x) * t13.y)), (t13.x * (half)(t18.y * cvSpecularMin.y)) * t0.y + (t16.y * t1 + t0.y * ((half)(t18.x * cvSpecularMin.y) * t13.y)), (t13.x * (half)(t17.y * cvSpecularMin.z)) * t0.y + (t16.z * t1 + t0.y * ((half)(t17.x * cvSpecularMin.z) * t13.y))))))), 1);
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

    float3 t3 = normalize(cvLocalEyePos.xyz - i.position.xyz);
    float t4 = dot(cavPcaWeightsNX[0], i.texcoord1) + dot(cavPcaWeightsNX[1], i.texcoord2) + dot(cavPcaWeightsNX[2], i.texcoord3) + dot(cavPcaWeightsNX[3], i.texcoord4);
    float t5 = dot(cavPcaWeightsNY[0], i.texcoord1) + dot(cavPcaWeightsNY[1], i.texcoord2) + dot(cavPcaWeightsNY[2], i.texcoord3) + dot(cavPcaWeightsNY[3], i.texcoord4);
    float t6 = dot(cavPcaWeightsNZ[0], i.texcoord1) + dot(cavPcaWeightsNZ[1], i.texcoord2) + dot(cavPcaWeightsNZ[2], i.texcoord3) + dot(cavPcaWeightsNZ[3], i.texcoord4);
    float4 t8 = float4(t4, t5, t6, 0) / (length(float3(t4, t5, t6)));
    float4x4 t9 = camBlendMatrices[i.blendindices.x] * i.blendweight.x + camBlendMatrices[i.blendindices.y] * i.blendweight.y + camBlendMatrices[i.blendindices.z] * i.blendweight.z;
    float t10 = t3.x * (dot(t8.xyz, transpose(t9)[0].xyz) + t8.w * transpose(t9)[0].w) + t3.y * (dot(t8.xyz, transpose(t9)[1].xyz) + t8.w * transpose(t9)[1].w) + t3.z * (dot(t8.xyz, transpose(t9)[2].xyz) + t8.w * transpose(t9)[2].w);
    o.position = mul(mul(float4((dot(cavPcaWeightsX[0], i.texcoord1) + dot(cavPcaWeightsX[1], i.texcoord2) + dot(cavPcaWeightsX[2], i.texcoord3) + dot(cavPcaWeightsX[3], i.texcoord4)), (dot(cavPcaWeightsY[0], i.texcoord1) + dot(cavPcaWeightsY[1], i.texcoord2) + dot(cavPcaWeightsY[2], i.texcoord3) + dot(cavPcaWeightsY[3], i.texcoord4)), (dot(cavPcaWeightsZ[0], i.texcoord1) + dot(cavPcaWeightsZ[1], i.texcoord2) + dot(cavPcaWeightsZ[2], i.texcoord3) + dot(cavPcaWeightsZ[3], i.texcoord4)), 1), t9), WorldViewProj);
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = float4(-((mul(t8.xyz, (float3x3)t9) + t8.w * t9[3].xyz) * -(2 * t10) + t3), 0);
    o.texcoord2 = 10 * (min(saturate(t10), cvClampAndScales.x) * cvClampAndScales.z);
    o.texcoord3 = mul(t8.xyz, (float3x3)t9) + t8.w * t9[3].xyz;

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
