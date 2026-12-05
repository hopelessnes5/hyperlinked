// Effect: IDI_WORLDREFLECT_FX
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
shared float4x4 cmWorldView : REG_cmWorldView;
shared float cfSurfaceReflection : REG_cfSurfaceReflection;
shared float cfRainIntensity : REG_cfRainIntensity;
shared float4 cvLocalLightVec : REG_cvLocalLightVec;
float4 cvDiffuseColour : REG_cvDiffuseColour;
float4 cvSpecularColour : REG_cvSpecularColour;
float cfSpecularPower : REG_cfSpecularPower;
shared float3 cvLocalEyePos : REG_cvLocalEyePos;
shared float cfMipMapBias : REG_cfMipMapBias;
texture DIFFUSEMAP_TEXTURE;

sampler DIFFUSEMAP_SAMPLER = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
};

texture MISCMAP1_TEXTURE;

sampler MISCMAP1_SAMPLER = sampler_state
{
    Texture = <MISCMAP1_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
};

texture MISCMAP2_TEXTURE;

sampler MISCMAP2_SAMPLER = sampler_state
{
    Texture = <MISCMAP2_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
};

texture NORMALMAP_TEXTURE;

sampler NORMALMAP_SAMPLER = sampler_state
{
    Texture = <NORMALMAP_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = (BaseMipTextureFilter);
    MinFilter = (BaseMinTextureFilter);
    MagFilter = (BaseMagTextureFilter);
    MaxAnisotropy = (BaseTextureFilterParam);
};

shared float4 cvHeadlight1Colour;
shared float4 cvHeadlight2Colour;
shared float4 cavWorldHeadlightDirection[2] : REG_cavWorldHeadlightDirection;
shared float4 cavWorldHeadlightUpDirection[2] : REG_cavWorldHeadlightUpDirection;
shared float4 cavWorldHeadlightPosition[2] : REG_cavWorldHeadlightPosition;
shared texture HEADLIGHT_TEXTURE;
shared texture HEADLIGHT_CLIP_TEXTURE;
float4x4 cmHeadlight1WVP : REG_cmHeadlight1WVP;

sampler HEADLIGHT_SAMPLER = sampler_state
{
    Texture = <HEADLIGHT_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture HEADLIGHT_TEXTURE_OLD;

sampler HEADLIGHT_SAMPLER_OLD = sampler_state
{
    Texture = <HEADLIGHT_TEXTURE_OLD>;
    MagFilter = Linear;
    MipFilter = None;
    MinFilter = Linear;
    AddressU = Clamp;
    AddressV = Clamp;
};

sampler HEADLIGHT_CLIP_SAMPLER = sampler_state
{
    Texture = <HEADLIGHT_CLIP_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = None;
    MinFilter = Linear;
    MagFilter = Linear;
};

float headlight_colour_scale = 0.4;

struct vs_dryroad_p0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 tangent : TANGENT;
};

struct vs_dryroad_p0_VS_OUT
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float3 texcoord4 : TEXCOORD4;
    float fog : FOG;
    float3 texcoord5 : TEXCOORD5;
};

// Techniques: dryroad (vs_1_1, vs_3_0), raining_on_road (vs_1_1, vs_3_0), lowlod (vs_3_0)
vs_dryroad_p0_VS_OUT vs_dryroad_p0(vs_dryroad_p0_VS_IN i)
{
    vs_dryroad_p0_VS_OUT o;

    float2 t0 = 0.5 * step(-0.25 * i.position.xy, 0.25 * i.position.xy) - 0.25;
    float4 t1 = mul(i.position, WorldViewProj);
    float2 t2 = t0 * frac(i.position.xy / t0) + 3;
    float t3 = frac(exp2(2.83257604 * t2.y) * exp2(3.20367098 * t2.x));
    o.position = t1;
    o.color = float4(2, 2, 2, 3) * float4(pow(i.color.xyz, 1.29999995), t3 * t3);
    o.texcoord = float4(i.texcoord.xy, 0.200000003 * i.position.xy);
    o.texcoord1 = float4(0.5 * (t1.x + t1.w), 0.5 * (t1.w - t1.y), t1.zw);
    o.texcoord2 = i.tangent;
    o.texcoord3 = i.position;
    o.texcoord4 = i.normal.xyz;
    o.fog = pow(1 - saturate((cvFogValue.x - t1.z) * cvFogValue.y), cvFogValue.w) * cvFogValue.z * -cfFogEnable + 1;
    o.texcoord5 = cvLocalEyePos;

    return o;
}

struct ps_dryroad_p0_PS_IN
{
    half4 color : COLOR;
    half2 texcoord : TEXCOORD;
    half4 texcoord1 : TEXCOORD1;
    half4 texcoord2 : TEXCOORD2;
    float3 texcoord3 : TEXCOORD3;
    half3 texcoord4 : TEXCOORD4;
    half fog : FOG;
    float3 texcoord5 : TEXCOORD5;
};

half4 ps_dryroad_p0(ps_dryroad_p0_PS_IN i) : COLOR
{
    half2 t0 = ddy(i.texcoord);
    half2 t1 = ddx(i.texcoord);
    half2 t2 = 0.25 * half2(max(abs(t0.x), abs(t1.x)), max(abs(t1.y), abs(t0.y)));
    float4 t3 = half4(0, 0, 0, 0);
    for (int i_ = 0; i_ < 4; i_++) {
        half3 t4 = tex2Dbias(NORMALMAP_SAMPLER, half4((half2)((t3.w - 2) * t2 + i.texcoord), 0, -2.17000008)).xyz;
        t3 = float4((half3)(t3.xyz + t4), t3.w + 1);
    }
    half3 t5 = 2 * (half3)(0.25 * t3.zxy - 0.5);
    half3 t6 = i.texcoord4 * t5.x + (i.texcoord2.xyz * t5.y + t5.z * ((i.texcoord4.yzx * i.texcoord2.zxy - i.texcoord4.zxy * i.texcoord2.yzx) * i.texcoord2.w));
    half t7 = pow(abs(t6.z), 0.200000003);
    half t8 = abs(t6.z) * t6.y;
    float3 t9 = normalize(i.texcoord5 - i.texcoord3);
    float3 t10 = float3(cavWorldHeadlightPosition[0].xy - i.texcoord3.xy, cavWorldHeadlightPosition[0].z - i.texcoord3.z + 1);
    float t11 = length(t10);
    float t12 = saturate(-0.00425531901 * t11 + 1);
    float3 t13 = t10 / t11;
    half t14 = 0.588235319 * (dot(cavWorldHeadlightUpDirection[0].xyz, t13) + 0.850000024);
    half t15 = (half)(7.69999981 * t12 * t12) * (half)pow(saturate(dot(t13, -cavWorldHeadlightDirection[0].xyz)), 3.70000005);
    float t16 = t15 * (saturate(dot(t13, t6)) + 0.0700000003);
    float3 t17 = t9 + t13;
    float3 t18 = float3(cavWorldHeadlightPosition[1].xy - i.texcoord3.xy, cavWorldHeadlightPosition[1].z - i.texcoord3.z + 1);
    float t19 = length(t18);
    float t20 = saturate(-0.00425531901 * t19 + 1);
    float3 t21 = t18 / t19;
    half t22 = 0.588235319 * (dot(cavWorldHeadlightUpDirection[1].xyz, t21) + 0.850000024);
    half t23 = (half)(7.69999981 * t20 * t20) * (half)pow(saturate(dot(t21, -cavWorldHeadlightDirection[1].xyz)), 3.70000005);
    float t24 = t23 * (saturate(dot(t21, t6)) + 0.0700000003);
    float3 t25 = t9 + t21;
    half t26 = saturate(t15 * (0.100000001 * pow(dot(t6, (half3)(normalize(t17))), 20)) + t23 * (0.100000001 * pow(dot(t6, (half3)(normalize(t25))), 20)));
    half4 t27 = tex2Dbias(DIFFUSEMAP_SAMPLER, float4(i.texcoord, 0, -1.29999995));
    half t28 = (i.color.w * (half)cfSurfaceReflection) * t27.w;
    half t29 = 1 / i.texcoord1.w;
    half t30 = (0.5 * t6.x + i.texcoord1.x) * t29;
    half t31 = i.texcoord1.y * t29;
    half4 t32 = tex2D(MISCMAP1_SAMPLER, float2(t30, t31));
    half3 t33 = t28 * t32.xyz;
    half t34 = t32.w * (t27.w + 0.400000006);
    half3 t35 = cavWorldHeadlightDirection[1].xyz;
    half3 t36 = t35.zxy * cavWorldHeadlightUpDirection[1].yzx;
    half t37 = 0.5 * (dot(t21, -(half3)(t35.yzx * cavWorldHeadlightUpDirection[1].zxy - t36)) + 1);
    float3 t38 = tex2D(HEADLIGHT_SAMPLER, float2(t37, t22)).xyz;
    half3 t39 = cavWorldHeadlightDirection[0].zxy * cavWorldHeadlightUpDirection[0].yzx;
    half t40 = 0.5 * (dot(t13, -(half3)(cavWorldHeadlightDirection[0].yzx * cavWorldHeadlightUpDirection[0].zxy - t39)) + 1);
    float3 t41 = tex2D(HEADLIGHT_SAMPLER, float2(t40, t14)).xyz;
    half3 t42 = t24 * t38;
    half3 t43 = 1.5 * t34 + (((half3)(t16 * t41 + t42) * t7) * (1.70000005 * t33 + 1) + (t8 * (0.5 * i.color.xyz + 0.400000006) + i.color.xyz));
    half t44 = dot(float3(0.212500006, 0.715399981, 0.0720999986), t43);
    half t45 = (1 / t44) * min(max(t44, 0), 1.79999995);
    half3 t46 = ((t43 * t45) * t27.xyz + t33) + t26;
    return float4(i.fog * (half3)(t46 - cvFogColour.xyz) + (half3)cvFogColour.xyz, 1);
}

struct ps_raining_on_road_p0_PS_IN
{
    half4 color : COLOR;
    half4 texcoord : TEXCOORD;
    half4 texcoord1 : TEXCOORD1;
    half4 texcoord2 : TEXCOORD2;
    float3 texcoord3 : TEXCOORD3;
    half3 texcoord4 : TEXCOORD4;
    half fog : FOG;
    float3 texcoord5 : TEXCOORD5;
};

half4 ps_raining_on_road_p0(ps_raining_on_road_p0_PS_IN i) : COLOR
{
    half t0 = tex2D(MISCMAP2_SAMPLER, 1.5 * i.texcoord.zw).x;
    half t1 = tex2D(MISCMAP2_SAMPLER, i.texcoord.zw).x;
    half2 t2 = ddy(i.texcoord.xy);
    half2 t3 = ddx(i.texcoord.xy);
    half t4 = t1 + t0;
    float4 t5 = half4(0, 0, 0, 0);
    half3 t6 = float3(0.25 * max(abs(t2.x), abs(t3.x)), 0.25 * max(abs(t3.y), abs(t2.y)), t4 * cfRainIntensity);
    for (int i_ = 0; i_ < 4; i_++) {
        half3 t7 = tex2Dbias(NORMALMAP_SAMPLER, half4((half2)((t5.w - 2) * t6.xy + i.texcoord.xy), 0, -2.17000008)).xyz;
        t5 = float4((half3)(t5.xyz + t7), t5.w + 1);
    }
    half3 t8 = 2 * (0.25 * (half3)t5.zxy - 0.5);
    half3 t9 = i.texcoord4 * t8.x + (i.texcoord2.xyz * t8.y + t8.z * ((i.texcoord4.yzx * i.texcoord2.zxy - i.texcoord4.zxy * i.texcoord2.yzx) * i.texcoord2.w));
    half t10 = pow(abs(t9.z), 0.200000003);
    half t11 = abs(t9.z) * t9.y;
    float3 t12 = normalize(i.texcoord5 - i.texcoord3);
    float3 t13 = float3(cavWorldHeadlightPosition[0].xy - i.texcoord3.xy, cavWorldHeadlightPosition[0].z - i.texcoord3.z + 1);
    float t14 = length(t13);
    float t15 = saturate(-0.00425531901 * t14 + 1);
    float3 t16 = t13 / t14;
    half t17 = 0.588235319 * (dot(cavWorldHeadlightUpDirection[0].xyz, t16) + 0.850000024);
    half t18 = (half)(7.69999981 * t15 * t15) * (half)pow(saturate(dot(t16, -cavWorldHeadlightDirection[0].xyz)), 3.70000005);
    float t19 = t18 * (saturate(dot(t16, t9)) + 0.0700000003);
    float3 t20 = t12 + t16;
    float3 t21 = float3(cavWorldHeadlightPosition[1].xy - i.texcoord3.xy, cavWorldHeadlightPosition[1].z - i.texcoord3.z + 1);
    float t22 = length(t21);
    float t23 = saturate(-0.00425531901 * t22 + 1);
    float3 t24 = t21 / t22;
    half t25 = 0.588235319 * (dot(cavWorldHeadlightUpDirection[1].xyz, t24) + 0.850000024);
    half t26 = (half)(7.69999981 * t23 * t23) * (half)pow(saturate(dot(t24, -cavWorldHeadlightDirection[1].xyz)), 3.70000005);
    float t27 = t26 * (saturate(dot(t24, t9)) + 0.0700000003);
    float3 t28 = t12 + t24;
    half t29 = saturate(t18 * (0.100000001 * pow(dot(t9, (half3)(normalize(t20))), 20)) + t26 * (0.100000001 * pow(dot(t9, (half3)(normalize(t28))), 20)));
    half4 t30 = tex2Dbias(DIFFUSEMAP_SAMPLER, float4(i.texcoord.xy, 0, -1.29999995));
    half t31 = (i.color.w * (half)cfSurfaceReflection) * t30.w;
    half t32 = 1 / 0.5 * t6.z + i.texcoord1.w;
    half t33 = (0.5 * t9.x + (0.5 * t6.z + i.texcoord1.x)) * t32;
    half t34 = (0.5 * t6.z + i.texcoord1.y) * t32;
    half4 t35 = tex2D(MISCMAP1_SAMPLER, float2(t33, t34));
    half3 t36 = t31 * t35.xyz;
    half t37 = t35.w * (t30.w + 0.400000006);
    half3 t38 = cavWorldHeadlightDirection[1].xyz;
    half3 t39 = t38.zxy * cavWorldHeadlightUpDirection[1].yzx;
    half t40 = 0.5 * (dot(t24, -(half3)(t38.yzx * cavWorldHeadlightUpDirection[1].zxy - t39)) + 1);
    float3 t41 = tex2D(HEADLIGHT_SAMPLER, float2(t40, t25)).xyz;
    half3 t42 = cavWorldHeadlightDirection[0].zxy * cavWorldHeadlightUpDirection[0].yzx;
    half t43 = 0.5 * (dot(t16, -(half3)(cavWorldHeadlightDirection[0].yzx * cavWorldHeadlightUpDirection[0].zxy - t42)) + 1);
    float3 t44 = tex2D(HEADLIGHT_SAMPLER, float2(t43, t17)).xyz;
    half3 t45 = t27 * t41;
    half3 t46 = 1.5 * t37 + (((half3)(t19 * t44 + t45) * t10) * (1.70000005 * t36 + 1) + (t11 * (0.5 * i.color.xyz + 0.400000006) + i.color.xyz));
    half t47 = dot(float3(0.212500006, 0.715399981, 0.0720999986), t46);
    half t48 = (1 / t47) * min(max(t47, 0), 1.79999995);
    half3 t49 = ((t46 * t48) * t30.xyz + t36) + t29;
    return float4(i.fog * (half3)(t49 - cvFogColour.xyz) + (half3)cvFogColour.xyz, 1);
}

struct vs_raining_on_road_p0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 tangent : TANGENT;
};

struct vs_raining_on_road_p0_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float3 texcoord4 : TEXCOORD4;
    float3 texcoord5 : TEXCOORD5;
};

// Techniques: raining_on_road (vs_2_0), dryroad (vs_2_0)
vs_raining_on_road_p0_VS_OUT vs_raining_on_road_p0(vs_raining_on_road_p0_VS_IN i)
{
    vs_raining_on_road_p0_VS_OUT o;

    float2 t0 = 0.5 * step(-0.25 * i.position.xy, 0.25 * i.position.xy) - 0.25;
    float4 t1 = mul(i.position, WorldViewProj);
    float2 t3 = 1 - (saturate((cvFogValue.x - t1.z) * cvFogValue.y));
    float2 t5 = t0 * frac(i.position.xy / t0) + 3;
    float t6 = frac(exp2(2.83257604 * t5.y) * exp2(3.20367098 * t5.x));
    o.color = float4(2, 2, 2, 3) * float4(lit(i.color.x, i.color.x, 1.29999995).zzz, t6 * t6);
    o.fog = (lit(t3.x, t3.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = t1;
    o.texcoord = float4(i.texcoord.xy, 0.200000003 * i.position.xy);
    o.texcoord1 = float4(0.5 * (t1.x + t1.w), 0.5 * (t1.w - t1.y), t1.zw);
    o.texcoord2 = i.tangent;
    o.texcoord3 = i.position;
    o.texcoord4 = i.normal.xyz;
    o.texcoord5 = cvLocalEyePos;

    return o;
}

struct ps_raining_on_road_p0_PS_IN
{
    float4 color : COLOR;
    half2 texcoord : TEXCOORD;
    half4 texcoord1 : TEXCOORD1;
    half4 texcoord2 : TEXCOORD2;
    float3 texcoord3 : TEXCOORD3;
    half3 texcoord4 : TEXCOORD4;
};

half4 ps_raining_on_road_p0_(ps_raining_on_road_p0_PS_IN i) : COLOR
{
    float3 t0 = cavWorldHeadlightPosition[0].xyz + float3(0, 0, 1) - i.texcoord3;
    float t1 = length(t0);
    float t2 = saturate(-0.00425531901 * t1 + 1);
    float3 t3 = t0 / t1;
    half t4 = 0.588235319 * (dot(cavWorldHeadlightUpDirection[0].xyz, t3) + 0.850000024);
    half4 t5 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    half t6 = t5.w * (half)(i.color.w * cfSurfaceReflection);
    half t7 = 1 / i.texcoord1.w;
    half t8 = i.texcoord1.y * t7;
    half3 t9 = tex2D(NORMALMAP_SAMPLER, i.texcoord).xyz;
    half3 t10 = 2 * (t9.zxy - 0.5);
    half3 t11 = i.texcoord4.yzx * t10.x + (i.texcoord2.yzx * t10.y + ((i.texcoord4.zxy * i.texcoord2.xyz - i.texcoord4 * i.texcoord2.zxy) * i.texcoord2.w) * t10.z);
    half t12 = abs(t11.y);
    half t13 = pow(t12, 0.200000003);
    half t14 = t11.x * t12;
    half t15 = (0.5 * t11.z + i.texcoord1.x) * t7;
    half4 t16 = tex2D(MISCMAP1_SAMPLER, float2(t15, t8));
    half t17 = t16.w * (t5.w + 0.400000006);
    half3 t18 = cavWorldHeadlightDirection[0].xyz;
    half3 t19 = t18.zxy * cavWorldHeadlightUpDirection[0].yzx;
    half t20 = 0.5 * (dot(t3, -(half3)(t18.yzx * cavWorldHeadlightUpDirection[0].zxy - t19)) + 1);
    float3 t21 = tex2D(HEADLIGHT_SAMPLER, float2(t20, t4)).xyz;
    half t22 = (half)(7.69999981 * t2 * t2) * (half)pow(saturate(dot(t3, -cavWorldHeadlightDirection[0].xyz)), 3.70000005);
    float t23 = t22 * (saturate(dot(t3, t11.zxy)) + 0.0700000003);
    half3 t24 = 1.5 * t17 + (t13 * (half3)(t23 * t21) + (half3)(t14 * (half3)(0.5 * i.color.xyz + 0.400000006) + i.color.xyz));
    half t25 = dot(float3(0.212500006, 0.715399981, 0.0720999986), t24);
    half t26 = (1 / t25) * min(max(t25, 0), 1.79999995);
    return half4((t24 * t26) * t5.xyz + t16.xyz * t6, 1);
}

struct vs_dryroad_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_dryroad_p0_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
};

// Techniques: dryroad (vs_1_1, vs_3_0), raining_on_road (vs_1_1, vs_3_0), lowlod (vs_3_0)
vs_dryroad_p0_VS_OUT vs_dryroad_p0(vs_dryroad_p0_VS_IN i)
{
    vs_dryroad_p0_VS_OUT o;

    float4 t0 = mul(i.position, WorldViewProj);
    float4 t2 = mul(i.position, cmHeadlight1WVP);
    float2 t3 = 1 - (saturate((cvFogValue.x - t0.z) * cvFogValue.y));
    o.color = float4(2, 2, 2, 3) * float4(lit(i.color.x, i.color.x, 1.29999995).zzz, i.color.w * i.color.w);
    o.fog = (lit(t3.x, t3.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = t0;
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = t2;
    o.texcoord2 = float4(0.00499999989 * t2.w + 0.5, 0, 1, 1);

    return o;
}

struct ps_dryroad_p0_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
    float4 color : COLOR;
};

float4 ps_dryroad_p0(ps_dryroad_p0_PS_IN i) : COLOR
{
    float4 t0 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    float3 t1 = tex2D(HEADLIGHT_CLIP_SAMPLER, i.texcoord2).xyz;
    float3 t2 = tex2D(HEADLIGHT_SAMPLER_OLD, i.texcoord1).xyz;
    return float4(t1 * (t2 * headlight_colour_scale) + t0.xyz * i.color.xyz, t0.w * i.color.w);
}

technique dryroad <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_dryroad_p0();
        PixelShader = compile ps_3_0 ps_dryroad_p0();
    }
}

technique raining_on_road <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_dryroad_p0();
        PixelShader = compile ps_3_0 ps_raining_on_road_p0();
    }
}

technique lowlod <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_dryroad_p0();
        PixelShader = compile ps_3_0 ps_dryroad_p0();
    }
}

technique raining_on_road <int shader = 2;>
{
    pass p0
    {
        FogEnable = TRUE;
        FogColor = (FogColor);
        VertexShader = compile vs_2_0 vs_raining_on_road_p0();
        PixelShader = compile ps_2_0 ps_raining_on_road_p0_();
    }
}

technique dryroad <int shader = 2;>
{
    pass p0
    {
        FogEnable = (cfFogEnable);
        FogColor = (FogColor);
        VertexShader = compile vs_2_0 vs_raining_on_road_p0();
        PixelShader = compile ps_2_0 ps_raining_on_road_p0_();
    }
}

technique dryroad <int shader = 1;>
{
    pass p0
    {
        FogEnable = TRUE;
        CullMode = None;
        TextureTransformFlags[1] = 256;
        FogColor = (FogColor);
        VertexShader = compile vs_1_1 vs_dryroad_p0();
        PixelShader = compile ps_1_1 ps_dryroad_p0();
    }
}

technique raining_on_road <int shader = 1;>
{
    pass p0
    {
        CullMode = None;
        FogEnable = TRUE;
        FogColor = (FogColor);
        TextureTransformFlags[1] = 256;
        VertexShader = compile vs_1_1 vs_dryroad_p0();
        PixelShader = compile ps_1_1 ps_dryroad_p0();
    }
}
