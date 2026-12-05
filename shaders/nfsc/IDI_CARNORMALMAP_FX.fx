// Effect: IDI_CARNORMALMAP_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_CARNORMALMAP_FX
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
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture NORMALMAP_TEXTURE;

sampler NORMALMAP_SAMPLER = sampler_state
{
    Texture = <NORMALMAP_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = Linear;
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
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

struct vs_car_normalmap_p0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 texcoord : TEXCOORD;
    float4 tangent : TANGENT;
};

struct vs_car_normalmap_p0_VS_OUT
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 color1 : COLOR1;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float3 texcoord4 : TEXCOORD4;
    float4 texcoord5 : TEXCOORD5;
    float fog : FOG;
};

// Techniques: car_normalmap (vs_3_0)
// Techniques: car_normalmap (vs_3_0)
vs_car_normalmap_p0_VS_OUT vs_car_normalmap_p0(vs_car_normalmap_p0_VS_IN i)
{
    vs_car_normalmap_p0_VS_OUT o;

    float3 t0 = cvLocalEyePos - i.position.xyz;
    float2 t2 = min(pow((saturate(dot(normalize(t0), i.normal.xyz))), cvPowers.xz), cvClampAndScales.xy) * cvClampAndScales.zw;
    float3 t3 = -normalize(t0);
    float4 t6 = mul(i.position, WorldViewProj);
    float4 t7 = i.normal.xyzx * i.normal.xyzy;
    float3 t8 = cavHarmonicCoeff[1].xyz * t7.x + cavHarmonicCoeff[0].xyz + cavHarmonicCoeff[2].xyz * t7.y + cavHarmonicCoeff[3].xyz * t7.z + cavHarmonicCoeff[4].xyz * t7.w + cavHarmonicCoeff[5].xyz * (i.normal.x * i.normal.z) + cavHarmonicCoeff[6].xyz * (i.normal.y * i.normal.z) + cavHarmonicCoeff[7].xyz * i.normal.x + cavHarmonicCoeff[8].xyz * i.normal.y + cavHarmonicCoeff[9].xyz * i.normal.z;
    o.position = t6;
    o.color = float4(t8 * (t2.x * cvDiffuseRange.xyz + cvDiffuseMin.xyz), t2.x * cvDiffuseRange.w + cvDiffuseMin.w);
    o.color1 = float4(t2.y * cvEnvmapRange.xyz + cvEnvmapMin.xyz, dot(float3(0.212500006, 0.715399981, 0.0720999986), t8) * (t2.x * cvFlakes.w + cvFlakes.z));
    o.texcoord = float4(mul(normalize(float3((reflect(t3, i.normal.xyz).xy), (lerp(reflect(t3, i.normal.xyz).z, 0, cfEnvmapPullAmount)))), (float3x3)cmWorldView), 0);
    o.texcoord1 = float4(i.texcoord.xyz, 0.100000001 * dot(t3, i.normal.xyz) - 1.20000005);
    o.texcoord2 = float4(normalize(t0), 0.0399999991 * saturate(-0.25 * length(normalize(t0)) + 1.20000005) * cvFlakes.y);
    o.texcoord3 = i.normal;
    o.texcoord4 = 20 * i.position.xyz;
    o.texcoord5 = i.tangent;
    o.fog = pow(1 - saturate((cvFogValue.x - t6.z) * cvFogValue.y), cvFogValue.w) * cvFogValue.z * -cfFogEnable + 1;

    return o;
}

struct ps_car_normalmap_p0_PS_IN
{
    float4 color : COLOR;
    half4 color1 : COLOR1;
    half3 texcoord : TEXCOORD;
    half4 texcoord1 : TEXCOORD1;
    half4 texcoord2 : TEXCOORD2;
    half3 texcoord3 : TEXCOORD3;
    half3 texcoord4 : TEXCOORD4;
    half4 texcoord5 : TEXCOORD5;
    half fog : FOG;
};

// Techniques: car_normalmap (ps_3_0)
half4 ps_car_normalmap_p0(ps_car_normalmap_p0_PS_IN i) : COLOR
{
    float4 t0 = tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord1);
    half2 t1 = 1 - clamp(cvVinylScales.yz, 0, t0.w);
    half3 t3 = cvSpecularRange.xyz;
    half3 t4 = normalize(i.texcoord2.xyz);
    half3 t7 = normalize(i.texcoord5.xyz);
    half3 t8 = normalize(i.texcoord3);
    half2 t10 = 4 * ((tex2Dbias(NORMALMAP_SAMPLER, i.texcoord1).xy) - 0.5);
    half3 t14 = normalize((2 * ((tex3Dbias(VOLUMEMAP_SAMPLER, half4(i.texcoord4, -3)).xyz) - 0.5) * i.texcoord2.w + (t8 * (0.5 * (1 / rsqrt((dot(t10, -t10) + 1)))) + (t7 * t10.x + t10.y * ((t8.yzx * t7.zxy - t8.zxy * t7.yzx) * i.texcoord5.w)))));
    half3 t16 = t14 * -(2 * dot(-t4, t14)) - t4;
    half3 t17 = 0.5 * i.color.xyz;
    half3 t20 = t1.y * ((texCUBE(ENVIROMAP_SAMPLER, (normalize(i.texcoord))).xyz) * i.color1.xyz) + (half3)(t0.w * (((cvVinylScales.x) * (half3)(i.color.xyz - i.color1.w) + i.color1.w) * t0.xyz - t17) + t17);
    half3 t24 = pow(float3((saturate(dot(transpose(cmLocalDirectionMatrix)[2].xyz, t16))), (saturate(dot(transpose(cmLocalDirectionMatrix)[1].xyz, t16))), (saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, t16)))), cvPowers.y);
    half3 t25 = t24.z * t3 + cvSpecularMin.xyz;
    half3 t26 = t24.y * t3 + cvSpecularMin.xyz;
    half3 t27 = t24.x * t3 + cvSpecularMin.xyz;
    return float4(i.fog * (half3)((float3((t24.x * (t27.x * (half)cmLocalColourMatrix[2][0])) * t1.x + ((t24.y * (t26.x * (half)cmLocalColourMatrix[1][0])) * t1.x + ((t24.z * (t25.x * (half)cmLocalColourMatrix[0][0])) * t1.x + t20.x)), (t24.x * (t27.y * (half)cmLocalColourMatrix[2][1])) * t1.x + ((t24.y * (t26.y * (half)cmLocalColourMatrix[1][1])) * t1.x + ((t24.z * (t25.y * (half)cmLocalColourMatrix[0][1])) * t1.x + t20.y)), (t24.x * (t27.z * (half)cmLocalColourMatrix[2][2])) * t1.x + ((t24.y * (t26.z * (half)cmLocalColourMatrix[1][2])) * t1.x + ((t24.z * (t25.z * (half)cmLocalColourMatrix[0][2])) * t1.x + t20.z)))) - cvFogColour.xyz) + (half3)cvFogColour.xyz, t0.w * i.color.w);
}

struct vs_car_normalmap_p0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 texcoord : TEXCOORD;
};

struct vs_car_normalmap_p0_VS_OUT
{
    float4 color : COLOR;
    float4 color1 : COLOR1;
    float fog : FOG;
    float4 position : POSITION;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord3 : TEXCOORD3;
};

// Techniques: car_normalmap (vs_1_1, vs_2_0)
// Techniques: car_normalmap (vs_1_1)
vs_car_normalmap_p0_VS_OUT vs_car_normalmap_p0__vs_1_1(vs_car_normalmap_p0_VS_IN i)
{
    vs_car_normalmap_p0_VS_OUT o;

    float t1 = saturate(dot((normalize(cvLocalEyePos - i.position.xyz)), i.normal.xyz));
    float2 t2 = min(lit(t1, t1, cvPowers.z).z, cvClampAndScales.yx) * cvClampAndScales.wz;
    float4 t3 = mul(i.position, WorldViewProj);
    float4 t5 = i.normal.xyzx * i.normal.xyzy;
    float3 t6 = cavHarmonicCoeff[1].xyz * t5.x + cavHarmonicCoeff[0].xyz + cavHarmonicCoeff[2].xyz * t5.y + cavHarmonicCoeff[3].xyz * t5.z + cavHarmonicCoeff[4].xyz * t5.w + cavHarmonicCoeff[5].xyz * (i.normal.x * i.normal.z) + cavHarmonicCoeff[6].xyz * (i.normal.y * i.normal.z) + cavHarmonicCoeff[7].xyz * i.normal.x + cavHarmonicCoeff[8].xyz * i.normal.y + cavHarmonicCoeff[9].xyz * i.normal.z;
    float2 t7 = 1 - (saturate((cvFogValue.x - t3.z) * cvFogValue.y));
    o.color = float4(t6 * (t2.y * cvDiffuseRange.xyz + cvDiffuseMin.xyz), t2.y * cvDiffuseRange.w + cvDiffuseMin.w);
    o.color1 = float4(t2.x * cvEnvmapRange.xyz + cvEnvmapMin.xyz, (t2.y * cvFlakes.w + cvFlakes.z) * dot(float3(0.212500006, 0.715399981, 0.0720999986), t6));
    o.fog = (lit(t7.x, t7.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = t3;
    o.texcoord1 = i.texcoord;
    o.texcoord3 = i.normal;

    return o;
}

struct ps_car_normalmap_p0_PS_IN
{
    float2 texcoord1 : TEXCOORD1;
    float4 color : COLOR;
    float4 color1 : COLOR1;
};

// Techniques: car_normalmap (ps_1_1)
float4 ps_car_normalmap_p0__ps_1_1(ps_car_normalmap_p0_PS_IN i) : COLOR
{
    float4 t0 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord1);
    return float4(lerp(0.5 * i.color.xyz, t0.xyz * ((1 - cvVinylScales.x) * i.color1.w + i.color.xyz * cvVinylScales.x), t0.w), t0.w * i.color.w);
}

struct vs_car_normalmap_p0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 texcoord : TEXCOORD;
    float4 tangent : TANGENT;
};

struct vs_car_normalmap_p0_VS_OUT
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
    float4 texcoord5 : TEXCOORD5;
};

// Techniques: car_normalmap (vs_1_1, vs_2_0)
// Techniques: car_normalmap (vs_2_0)
vs_car_normalmap_p0_VS_OUT vs_car_normalmap_p0__vs_2_0(vs_car_normalmap_p0_VS_IN i)
{
    vs_car_normalmap_p0_VS_OUT o;

    float3 t0 = cvLocalEyePos - i.position.xyz;
    float t1 = saturate(dot(normalize(t0), i.normal.xyz));
    float2 t2 = min(lit(t1, t1, cvPowers.z).z, cvClampAndScales.yx) * cvClampAndScales.wz;
    float3 t3 = -normalize(t0);
    float4 t6 = mul(i.position, WorldViewProj);
    float4 t8 = i.normal.xyzx * i.normal.xyzy;
    float3 t9 = cavHarmonicCoeff[1].xyz * t8.x + cavHarmonicCoeff[0].xyz + cavHarmonicCoeff[2].xyz * t8.y + cavHarmonicCoeff[3].xyz * t8.z + cavHarmonicCoeff[4].xyz * t8.w + cavHarmonicCoeff[5].xyz * (i.normal.x * i.normal.z) + cavHarmonicCoeff[6].xyz * (i.normal.y * i.normal.z) + cavHarmonicCoeff[7].xyz * i.normal.x + cavHarmonicCoeff[8].xyz * i.normal.y + cavHarmonicCoeff[9].xyz * i.normal.z;
    float2 t10 = 1 - (saturate((cvFogValue.x - t6.z) * cvFogValue.y));
    o.color = float4(t9 * (t2.y * cvDiffuseRange.xyz + cvDiffuseMin.xyz), t2.y * cvDiffuseRange.w + cvDiffuseMin.w);
    o.color1 = float4(t2.x * cvEnvmapRange.xyz + cvEnvmapMin.xyz, (t2.y * cvFlakes.w + cvFlakes.z) * dot(float3(0.212500006, 0.715399981, 0.0720999986), t9));
    o.fog = (lit(t10.x, t10.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = t6;
    o.texcoord = float4(mul(normalize(float3((reflect(t3, i.normal.xyz).xy), (lerp(reflect(t3, i.normal.xyz).z, 0, cfEnvmapPullAmount)))), (float3x3)cmWorldView), 0);
    o.texcoord1 = float4(i.texcoord.xyz, 0.100000001 * dot(t3, i.normal.xyz) - 1.20000005);
    o.texcoord2 = float4(normalize(t0), 0.0399999991 * saturate(-0.25 * length(normalize(t0)) + 1.20000005) * cvFlakes.y);
    o.texcoord3 = i.normal;
    o.texcoord4 = 20 * i.position.xyz;
    o.texcoord5 = i.tangent;

    return o;
}

struct ps_car_normalmap_p0_PS_IN
{
    float4 color : COLOR;
    float4 color1 : COLOR1;
    half3 texcoord : TEXCOORD;
    half4 texcoord1 : TEXCOORD1;
    half3 texcoord2 : TEXCOORD2;
    half3 texcoord3 : TEXCOORD3;
    half4 texcoord5 : TEXCOORD5;
};

// Techniques: car_normalmap (ps_2_0)
half4 ps_car_normalmap_p0__ps_2_0(ps_car_normalmap_p0_PS_IN i) : COLOR
{
    half4 t0 = tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord1);
    half2 t1 = 1 - min(t0.w, (half2)max(cvVinylScales.yz, 0));
    half3 t3 = normalize(i.texcoord2);
    half3 t5 = normalize(i.texcoord5.xyz);
    half3 t6 = normalize(i.texcoord3);
    half2 t8 = 4 * ((tex2Dbias(NORMALMAP_SAMPLER, i.texcoord1).xy) - 0.5);
    half3 t10 = t6 * (0.5 * (1 / rsqrt((dot(t8, -t8) + 1)))) + (t5 * t8.x + t8.y * ((t6.yzx * t5.zxy - t6.zxy * t5.yzx) * i.texcoord5.w));
    half3 t12 = 0.5 * i.color.xyz;
    half3 t14 = t1.y * (half3)((texCUBE(ENVIROMAP_SAMPLER, (normalize(i.texcoord))).xyz) * i.color1.xyz) + (t0.w * ((half3)(cvVinylScales.x * (i.color.xyz - i.color1.w) + i.color1.w) * t0.xyz - t12) + t12);
    half t17 = pow((saturate(dot(transpose(cmLocalDirectionMatrix)[0].xyz, (t10 * -(2 * dot(-t3, t10)) - t3)))), cvPowers.y);
    half3 t18 = t17 * (half3)cvSpecularRange.xyz + cvSpecularMin.xyz;
    return (half4)float4((t17 * (t18.x * (half)cmLocalColourMatrix[0][0])) * t1.x + t14.x, (t17 * (t18.y * (half)cmLocalColourMatrix[0][1])) * t1.x + t14.y, (t17 * (t18.z * (half)cmLocalColourMatrix[0][2])) * t1.x + t14.z, t0.w * i.color.w);
}

technique car_normalmap <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_car_normalmap_p0();
        PixelShader = compile ps_3_0 ps_car_normalmap_p0();
    }
}

technique car_normalmap <int shader = 1;>
{
    pass p0
    {
        FogEnable = (cfFogEnable);
        FogColor = (FogColor);
        VertexShader = compile vs_1_1 vs_car_normalmap_p0__vs_1_1();
        PixelShader = compile ps_1_1 ps_car_normalmap_p0__ps_1_1();
    }
}

technique car_normalmap <int shader = 2;>
{
    pass p0
    {
        FogEnable = (cfFogEnable);
        FogColor = (FogColor);
        VertexShader = compile vs_2_0 vs_car_normalmap_p0__vs_2_0();
        PixelShader = compile ps_2_0 ps_car_normalmap_p0__ps_2_0();
    }
}
