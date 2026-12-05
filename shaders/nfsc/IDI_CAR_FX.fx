// Effect: IDI_CAR_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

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

    float3 t0 = cvLocalEyePos - i.position.xyz;
    float t1 = length(t0);
    float t2 = dot(t0 / t1, i.normal.xyz);
    float3 t4 = (abs(t2) + abs(t2)) * -i.normal.xyz + t0 / t1;
    float3 t5 = -t4;
    float2 t8 = min(pow((saturate(t2)), cvPowers.xz), cvClampAndScales.xy) * cvClampAndScales.zw;
    float4 t10 = mul(i.position, WorldViewProj);
    float4 t11 = i.normal.xyzx * i.normal.xyzy;
    float3 t12 = saturate(cavHarmonicCoeff[1].xyz * t11.x + cavHarmonicCoeff[0].xyz + cavHarmonicCoeff[2].xyz * t11.y + cavHarmonicCoeff[3].xyz * t11.z + cavHarmonicCoeff[4].xyz * t11.w + cavHarmonicCoeff[5].xyz * (i.normal.x * i.normal.z) + cavHarmonicCoeff[6].xyz * (i.normal.y * i.normal.z) + cavHarmonicCoeff[7].xyz * i.normal.x + cavHarmonicCoeff[8].xyz * i.normal.y + cavHarmonicCoeff[9].xyz * i.normal.z);
    o.position = t10;
    o.color = float4(t12 * (t8.x * cvDiffuseRange.xyz + cvDiffuseMin.xyz), t8.x * cvDiffuseRange.w + cvDiffuseMin.w);
    o.color1 = float4(t8.y * cvEnvmapRange.xyz + cvEnvmapMin.xyz, dot(float3(0.212500006, 0.715399981, 0.0720999986), t12) * (t8.x * cvFlakes.w + cvFlakes.z));
    o.texcoord = float4(mul((normalize(float3(t5.xy, (cfEnvmapPullAmount * t5.z - t4.z)))), (float3x3)cmWorldView), -0.75 * ((t2 < 0) ? 1 : 0) + 1);
    o.texcoord1 = float4(i.texcoord.xyz, 0.100000001 * dot(-(t0 / t1), i.normal.xyz) - 0.600000024);
    o.texcoord2 = float4(t0 / t1, 0.0399999991 * saturate(-0.25 * t1 + 1.20000005) * cvFlakes.y);
    o.texcoord3 = i.normal;
    o.texcoord4 = 20 * i.position.xyz;
    o.fog = pow(1 - saturate((cvFogValue.x - t10.z) * cvFogValue.y), cvFogValue.w) * cvFogValue.z * -cfFogEnable + 1;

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
    half4 t1 = tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord1);
    half2 t2 = 1 - min(t1.w, (half2)max(cvVinylScales.yz, 0));
    half3 t3 = cvSpecularRange.xyz;
    half3 t4 = normalize(i.texcoord2.xyz);
    half3 t9 = normalize((i.texcoord3 * (rsqrt(dot(i.texcoord3, i.texcoord3))) + 2 * ((tex3Dbias(VOLUMEMAP_SAMPLER, half4(i.texcoord4, -3)).xyz) - 0.5) * i.texcoord2.w));
    half3 t11 = t9 * -(2 * dot(-t4, t9)) - t4;
    half3 t12 = 2 * (((texCUBE(ENVIROMAP_SAMPLER, i.texcoord.xyz).xyz) * i.color1.xyz) * t2.y) * i.texcoord.w + (t1.w * (((cvVinylScales.x) * (i.color.xyz - i.color1.w) + i.color1.w) * t1.xyz - i.color.xyz) + i.color.xyz);
    half3 t16 = saturate(pow(float3((saturate(dot(transpose(cmLocalDirectionMatrix)[2].xyz, t11))), (saturate(dot(transpose(cmLocalDirectionMatrix)[1].xyz, t11))), (saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, t11)))), cvPowers.y));
    half3 t17 = t16.z * t3 + cvSpecularMin.xyz;
    half3 t18 = t16.y * t3 + cvSpecularMin.xyz;
    half3 t19 = t16.x * t3 + cvSpecularMin.xyz;
    return float4(i.fog * (half3)((float3((t16.x * (t19.x * (half)cmLocalColourMatrix[2][0])) * t2.x + ((t16.y * (t18.x * (half)cmLocalColourMatrix[1][0])) * t2.x + ((t16.z * (t17.x * (half)cmLocalColourMatrix[0][0])) * t2.x + t12.x)), (t16.x * (t19.y * (half)cmLocalColourMatrix[2][1])) * t2.x + ((t16.y * (t18.y * (half)cmLocalColourMatrix[1][1])) * t2.x + ((t16.z * (t17.y * (half)cmLocalColourMatrix[0][1])) * t2.x + t12.y)), (t16.x * (t19.z * (half)cmLocalColourMatrix[2][2])) * t2.x + ((t16.y * (t18.z * (half)cmLocalColourMatrix[1][2])) * t2.x + ((t16.z * (t17.z * (half)cmLocalColourMatrix[0][2])) * t2.x + t12.z)))) - cvFogColour.xyz) + (half3)cvFogColour.xyz, t1.w * i.color.w);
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

    float3 t0 = normalize(cvLocalEyePos - i.position.xyz);
    float t2 = saturate(dot(t0, i.normal.xyz));
    float2 t3 = min(pow(t2, cvPowers.xz), cvClampAndScales.xy) * cvClampAndScales.zw;
    float4 t5 = i.normal.xyzx * i.normal.xyzy;
    float3 t6 = saturate(cavHarmonicCoeff[1].xyz * t5.x + cavHarmonicCoeff[0].xyz + cavHarmonicCoeff[2].xyz * t5.y + cavHarmonicCoeff[3].xyz * t5.z + cavHarmonicCoeff[4].xyz * t5.w + cavHarmonicCoeff[5].xyz * (i.normal.x * i.normal.z) + cavHarmonicCoeff[6].xyz * (i.normal.y * i.normal.z) + cavHarmonicCoeff[7].xyz * i.normal.x + cavHarmonicCoeff[8].xyz * i.normal.y + cavHarmonicCoeff[9].xyz * i.normal.z);
    o.position = mul(i.position, WorldViewProj);
    o.color = float4(t6 * (t3.x * cvDiffuseRange.xyz + cvDiffuseMin.xyz), t3.x * cvDiffuseRange.w + cvDiffuseMin.w);
    o.color1 = float4(t3.y * cvEnvmapRange.xyz + cvEnvmapMin.xyz, dot(float3(0.212500006, 0.715399981, 0.0720999986), t6) * (t3.x * cvFlakes.w + cvFlakes.z));
    o.texcoord = float4(i.texcoord.xy, -0.75 * ((t2 < 0.150000006) ? 1 : 0) + 1, i.texcoord.w);
    o.texcoord1 = float4(mul(reflect(-t0, i.normal.xyz), (float3x3)cmWorldView), pow(dot((normalize(float3(t0.xy, (t0.z + 1)))), i.normal.xyz), cvPowers.y));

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
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord.xy);
    return float4(float3(0.200000003, 0.150000006, 0.150000006) * ((i.texcoord1.w * (half3)cvSpecularRange.xyz + (half3)cvSpecularMin.xyz) * i.texcoord1.w) + (2 * (((texCUBE(ENVIROMAP_SAMPLER, i.texcoord1.xyz).xyz) * i.color1.xyz) * i.texcoord.z) + (t0.w * (((half)cvVinylScales.x * (i.color.xyz - i.color1.w) + i.color1.w) * t0.xyz - i.color.xyz) + i.color.xyz)), t0.w * i.color.w);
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

    float3 t0 = cvLocalEyePos - i.position.xyz;
    float t1 = length(t0);
    float t2 = dot(t0 / t1, i.normal.xyz);
    float3 t4 = (2 * abs(t2)) * -i.normal.xyz + t0 / t1;
    float3 t5 = -t4;
    float t7 = saturate(t2);
    float2 t8 = min(lit(t7, t7, cvPowers.z).z, cvClampAndScales.yx) * cvClampAndScales.wz;
    float4 t10 = mul(i.position, WorldViewProj);
    float4 t12 = i.normal.xyzx * i.normal.xyzy;
    float3 t13 = saturate(cavHarmonicCoeff[1].xyz * t12.x + cavHarmonicCoeff[0].xyz + cavHarmonicCoeff[2].xyz * t12.y + cavHarmonicCoeff[3].xyz * t12.z + cavHarmonicCoeff[4].xyz * t12.w + cavHarmonicCoeff[5].xyz * (i.normal.x * i.normal.z) + cavHarmonicCoeff[6].xyz * (i.normal.y * i.normal.z) + cavHarmonicCoeff[7].xyz * i.normal.x + cavHarmonicCoeff[8].xyz * i.normal.y + cavHarmonicCoeff[9].xyz * i.normal.z);
    float2 t14 = 1 - (saturate((cvFogValue.x - t10.z) * cvFogValue.y));
    o.color = float4(t13 * (t8.y * cvDiffuseRange.xyz + cvDiffuseMin.xyz), t8.y * cvDiffuseRange.w + cvDiffuseMin.w);
    o.color1 = float4(t8.x * cvEnvmapRange.xyz + cvEnvmapMin.xyz, (t8.y * cvFlakes.w + cvFlakes.z) * dot(float3(0.212500006, 0.715399981, 0.0720999986), t13));
    o.fog = (lit(t14.x, t14.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = t10;
    o.texcoord = float4(mul((normalize(float3(t5.xy, (cfEnvmapPullAmount * t5.z - t4.z)))), (float3x3)cmWorldView), -0.75 * ((t2 < 0) ? 1 : 0) + 1);
    o.texcoord1 = float4(i.texcoord.xyz, 0.100000001 * dot(-(t0 / t1), i.normal.xyz) - 0.600000024);
    o.texcoord2 = float4(t0 / t1, 0.0399999991 * saturate(-0.25 * t1 + 1.20000005) * cvFlakes.y);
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
    half4 t0 = tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord1);
    half2 t1 = 1 - min(t0.w, (half2)max(cvVinylScales.yz, 0));
    half3 t2 = cvSpecularRange.xyz;
    half3 t3 = normalize(i.texcoord2);
    half3 t4 = normalize(i.texcoord3);
    half3 t6 = t4 * -(2 * dot(-t3, t4)) - t3;
    half3 t10 = 2 * ((half3)((texCUBE(ENVIROMAP_SAMPLER, i.texcoord.xyz).xyz) * i.color1.xyz) * t1.y) * i.texcoord.w + (half3)(t0.w * (half3)((half3)(cvVinylScales.x * ((i.color.xyz) - i.color1.w) + i.color1.w) * t0.xyz - i.color.xyz) + i.color.xyz);
    half3 t14 = saturate(pow(float3((saturate(dot(transpose(cmLocalDirectionMatrix)[2].xyz, t6))), (saturate(dot(transpose(cmLocalDirectionMatrix)[1].xyz, t6))), (saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, t6)))), cvPowers.y));
    half3 t15 = t14.z * t2 + cvSpecularMin.xyz;
    half3 t16 = t14.y * t2 + cvSpecularMin.xyz;
    half3 t17 = t14.x * t2 + cvSpecularMin.xyz;
    return (half4)float4((t14.x * (t17.x * (half)cmLocalColourMatrix[2][0])) * t1.x + ((t14.y * (t16.x * (half)cmLocalColourMatrix[1][0])) * t1.x + ((t14.z * (t15.x * (half)cmLocalColourMatrix[0][0])) * t1.x + t10.x)), (t14.x * (t17.y * (half)cmLocalColourMatrix[2][1])) * t1.x + ((t14.y * (t16.y * (half)cmLocalColourMatrix[1][1])) * t1.x + ((t14.z * (t15.y * (half)cmLocalColourMatrix[0][1])) * t1.x + t10.y)), (t14.x * (t17.z * (half)cmLocalColourMatrix[2][2])) * t1.x + ((t14.y * (t16.z * (half)cmLocalColourMatrix[1][2])) * t1.x + ((t14.z * (t15.z * (half)cmLocalColourMatrix[0][2])) * t1.x + t10.z)), t0.w * i.color.w);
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

    float3 t0 = normalize(cvLocalEyePos - i.position.xyz);
    float t1 = dot(t0, i.normal.xyz);
    float3 t3 = (2 * abs(t1)) * -i.normal.xyz + t0;
    float3 t4 = -t3;
    float t6 = saturate(t1);
    float2 t7 = min(lit(t6, t6, cvPowers.z).z, cvClampAndScales.yx) * cvClampAndScales.wz;
    float4 t9 = mul(i.position, WorldViewProj);
    float4 t11 = i.normal.xyzx * i.normal.xyzy;
    float3 t12 = saturate(cavHarmonicCoeff[1].xyz * t11.x + cavHarmonicCoeff[0].xyz + cavHarmonicCoeff[2].xyz * t11.y + cavHarmonicCoeff[3].xyz * t11.z + cavHarmonicCoeff[4].xyz * t11.w + cavHarmonicCoeff[5].xyz * (i.normal.x * i.normal.z) + cavHarmonicCoeff[6].xyz * (i.normal.y * i.normal.z) + cavHarmonicCoeff[7].xyz * i.normal.x + cavHarmonicCoeff[8].xyz * i.normal.y + cavHarmonicCoeff[9].xyz * i.normal.z);
    float2 t13 = 1 - (saturate((cvFogValue.x - t9.z) * cvFogValue.y));
    o.color = float4(t12 * (t7.y * cvDiffuseRange.xyz + cvDiffuseMin.xyz), t7.y * cvDiffuseRange.w + cvDiffuseMin.w);
    o.color1 = float4(t7.x * cvEnvmapRange.xyz + cvEnvmapMin.xyz, (t7.y * cvFlakes.w + cvFlakes.z) * dot(float3(0.212500006, 0.715399981, 0.0720999986), t12));
    o.fog = (lit(t13.x, t13.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = t9;
    o.texcoord = float4(mul((normalize(float3(t4.xy, (cfEnvmapPullAmount * t4.z - t3.z)))), (float3x3)cmWorldView), -0.75 * ((t1 < 0) ? 1 : 0) + 1);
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
    float4 t0 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord1);
    return float4((texCUBE(ENVIROMAP_SAMPLER, i.texcoord).xyz) * i.color1.xyz + lerp(i.color.xyz, t0.xyz * ((1 - cvVinylScales.x) * i.color1.w + i.color.xyz * cvVinylScales.x), t0.w), t0.w * i.color.w);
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
