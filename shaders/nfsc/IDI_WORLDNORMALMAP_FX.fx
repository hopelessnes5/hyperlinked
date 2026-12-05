// Effect: IDI_WORLDNORMALMAP_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_WORLDNORMALMAP_FX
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
shared float4 cvLocalLightVec : REG_cvLocalLightVec;
shared float4x4 cmWorldMat : REG_cmWorldMat;
shared float4x4 cmWorldMatTranspose : REG_cmWorldMatTranspose;
float4 cvDiffuseColour : REG_cvDiffuseColour;
float4 cvSpecularColour : REG_cvSpecularColour;
float cfSpecularPower : REG_cfSpecularPower;
shared float3 cvLocalEyePos : REG_cvLocalEyePos;
shared float cfMipMapBias : REG_cfMipMapBias;
shared int cbIsParallexMapped;
texture DIFFUSEMAP_TEXTURE;

sampler DIFFUSEMAP_SAMPLER = sampler_state
{
    Texture = <DIFFUSEMAP_TEXTURE>;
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

struct vs_worldnormalmap_p0_vs_3_0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 tangent : TANGENT;
};

struct vs_worldnormalmap_p0_vs_3_0_VS_OUT
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float3 texcoord1 : TEXCOORD1;
    float3 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float fog : FOG;
};

// Techniques: worldnormalmap (vs_2_0, vs_3_0)
// Techniques: worldnormalmap (vs_3_0)
vs_worldnormalmap_p0_vs_3_0_VS_OUT vs_worldnormalmap_p0_vs_3_0(vs_worldnormalmap_p0_vs_3_0_VS_IN i)
{
    vs_worldnormalmap_p0_vs_3_0_VS_OUT o;

    float4 t0 = mul(i.position, WorldViewProj);
    o.position = t0;
    o.color = float4(pow(i.color.xyz, cvVertexPowerBrightness.x) * cvVertexPowerBrightness.yyy, i.color.w);
    o.texcoord = float4(i.texcoord.xy, 1, cfMipMapBias);
    o.texcoord1 = i.normal.xyz;
    o.texcoord2 = mul(i.position, (float4x3)cmWorldMat);
    o.texcoord3 = i.tangent;
    o.fog = pow(1 - saturate((cvFogValue.x - t0.z) * cvFogValue.y), cvFogValue.w) * cvFogValue.z * -cfFogEnable + 1;

    return o;
}

struct ps_worldnormalmap_p0_ps_3_0_PS_IN
{
    half4 color : COLOR;
    half4 texcoord : TEXCOORD;
    half3 texcoord1 : TEXCOORD1;
    float3 texcoord2 : TEXCOORD2;
    half4 texcoord3 : TEXCOORD3;
    half fog : FOG;
};

// Techniques: worldnormalmap (ps_3_0)
half4 ps_worldnormalmap_p0_ps_3_0(ps_worldnormalmap_p0_ps_3_0_PS_IN i) : COLOR
{
    half t0 = 2 * pow(saturate(i.texcoord1.z), 14) + 1;
    float3 t1 = cavWorldHeadlightPosition[0].xyz - i.texcoord2;
    float t2 = length(t1);
    half t3 = saturate(-0.00425531901 * (half)t2 + 1);
    float3 t4 = t1 / t2;
    float t5 = dot(cavWorldHeadlightUpDirection[0].xyz, t4);
    float t6 = 1 - abs(t5);
    float3 t8 = cavWorldHeadlightPosition[1].xyz - i.texcoord2;
    float t9 = length(t8);
    half t10 = saturate(-0.00425531901 * (half)t9 + 1);
    float3 t11 = t8 / t9;
    float t12 = dot(cavWorldHeadlightUpDirection[1].xyz, t11);
    float t13 = 1 - abs(t12);
    half t15 = 1 - abs(i.texcoord1.z);
    half4 t16 = tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord);
    half3 t18 = 2 * ((tex2Dbias(NORMALMAP_SAMPLER, float4(i.texcoord.xy, 0, -0.75)).xyz).zxy - 0.5);
    half3 t20 = mul((float3x3)cmWorldMatTranspose, (i.texcoord1 * t18.x + (i.texcoord3.xyz * t18.y + ((i.texcoord1.yzx * i.texcoord3.zxy - i.texcoord1.zxy * i.texcoord3.yzx) * i.texcoord3.w) * t18.z)));
    half3 t22 = cavWorldHeadlightDirection[1].xyz;
    return float4(i.fog * (half3)((half3)((i.color.w * (half)cfFogEnable) * min(max((half3)((t0 * clamp(dot(t4, t20), 0, 2) * (min((3.5 * (t3 * t3)) * (half)pow(saturate(dot(t4, -cavWorldHeadlightDirection[0].xyz)), 3.70000005), 2.70000005)) * (2.47000003 * (half)saturate(t6 * (t6 * t6) - 0.400000006))) * (tex2D(HEADLIGHT_SAMPLER, float2((-0.5 * (dot(t4, -(half3)(cavWorldHeadlightDirection[0].yzx * cavWorldHeadlightUpDirection[0].zxy - (cavWorldHeadlightDirection[0].zxy * cavWorldHeadlightUpDirection[0].yzx))) + 1) + 1), (0.588235319 * (t5 + 0.850000024)))).xyz) + ((tex2D(HEADLIGHT_SAMPLER, float2((-0.5 * (dot(t11, -(half3)(t22.yzx * cavWorldHeadlightUpDirection[1].zxy - (t22.zxy * cavWorldHeadlightUpDirection[1].yzx))) + 1) + 1), (0.588235319 * (t12 + 0.850000024)))).xyz) * ((min((3.5 * (t10 * t10)) * (half)pow(saturate(dot(t11, -cavWorldHeadlightDirection[1].xyz)), 3.70000005), 2.70000005)) * (clamp(dot(t11, t20), 0, 2) * t0) * (2.47000003 * (half)saturate(t13 * (t13 * t13) - 0.400000006))))), 0), 1.39999998) + (half3)(((0.699999988 * saturate(t20.z) - 0.100000001) * (t15 * t15)) * float3(0.699999988, 0.699999988, 1) + i.color.xyz)) * t16.xyz - cvFogColour.xyz) + (half3)cvFogColour.xyz, t16.w);
}

struct vs_lowlod_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_lowlod_p0_VS_OUT
{
    float4 color : COLOR;
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
};

// Techniques: lowlod (vs_1_1)
// Techniques: lowlod (vs_1_1)
vs_lowlod_p0_VS_OUT vs_lowlod_p0(vs_lowlod_p0_VS_IN i)
{
    vs_lowlod_p0_VS_OUT o;

    o.color = float4(lit(i.color.x, i.color.x, cvVertexPowerBrightness.x).zzz * cvVertexPowerBrightness.yyy, i.color.w);
    o.position = mul(i.position, WorldViewProj);
    o.texcoord = i.texcoord.xy;

    return o;
}

struct ps_lowlod_p0_PS_IN
{
    float4 color : COLOR;
    half2 texcoord : TEXCOORD;
};

// Techniques: lowlod (ps_2_0)
half4 ps_lowlod_p0(ps_lowlod_p0_PS_IN i) : COLOR
{
    return (half4)((tex2D(DIFFUSEMAP_SAMPLER, i.texcoord)) * i.color);
}

struct vs_worldnormalmap_p0_vs_2_0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 tangent : TANGENT;
};

struct vs_worldnormalmap_p0_vs_2_0_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float3 texcoord1 : TEXCOORD1;
    float3 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
};

// Techniques: worldnormalmap (vs_2_0, vs_3_0)
// Techniques: worldnormalmap (vs_2_0)
vs_worldnormalmap_p0_vs_2_0_VS_OUT vs_worldnormalmap_p0_vs_2_0(vs_worldnormalmap_p0_vs_2_0_VS_IN i)
{
    vs_worldnormalmap_p0_vs_2_0_VS_OUT o;

    float4 t0 = mul(i.position, WorldViewProj);
    float2 t2 = 1 - (saturate((cvFogValue.x - t0.z) * cvFogValue.y));
    o.color = float4(lit(i.color.x, i.color.x, cvVertexPowerBrightness.x).zzz * cvVertexPowerBrightness.yyy, i.color.w);
    o.fog = (lit(t2.x, t2.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = t0;
    o.texcoord = float4(i.texcoord.xy, 1, cfMipMapBias);
    o.texcoord1 = i.normal.xyz;
    o.texcoord2 = mul(i.position, (float4x3)cmWorldMat);
    o.texcoord3 = i.tangent;

    return o;
}

struct ps_worldnormalmap_p0_ps_2_0_PS_IN
{
    float4 color : COLOR;
    half2 texcoord : TEXCOORD;
    half3 texcoord1 : TEXCOORD1;
    float3 texcoord2 : TEXCOORD2;
    half4 texcoord3 : TEXCOORD3;
};

// Techniques: worldnormalmap (ps_2_0)
half4 ps_worldnormalmap_p0_ps_2_0(ps_worldnormalmap_p0_ps_2_0_PS_IN i) : COLOR
{
    float3 t0 = cavWorldHeadlightPosition[0].xyz - i.texcoord2;
    float t1 = length(t0);
    half t2 = saturate(-0.00425531901 * (half)t1 + 1);
    float3 t3 = t0 / t1;
    float t4 = dot(cavWorldHeadlightUpDirection[0].xyz, t3);
    float t5 = 1 - abs(t4);
    half t7 = 1 - abs(i.texcoord1.z);
    half4 t8 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    half3 t11 = 2 * ((tex2D(NORMALMAP_SAMPLER, i.texcoord).xyz).zxy - 0.5);
    half3 t13 = mul((float3x3)cmWorldMatTranspose, (i.texcoord1 * t11.x + (i.texcoord3.xyz * t11.y + ((i.texcoord1.yzx * i.texcoord3.zxy - i.texcoord1.zxy * i.texcoord3.yzx) * i.texcoord3.w) * t11.z)));
    return half4(t8.xyz * (half3)((half)(i.color.w * cfFogEnable) * min(max((half3)(((2 * pow(saturate(i.texcoord1.z), 14) + 1) * clamp(dot(t3, t13), 0, 2) * (min((3.5 * (t2 * t2)) * (half)pow(saturate(dot(t3, -cavWorldHeadlightDirection[0].xyz)), 3.70000005), 2.70000005)) * (2.47000003 * (half)saturate(t5 * (t5 * t5) - 0.400000006))) * (tex2D(HEADLIGHT_SAMPLER, float2(0, (0.588235319 * (t4 + 0.850000024)))).xyz)), 0), 1.39999998) + (half3)(((0.699999988 * saturate(t13.z) - 0.100000001) * (t7 * t7)) * float3(0.699999988, 0.699999988, 1) + i.color.xyz)), t8.w);
}

struct vs_worldnormalmap_1_1_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_worldnormalmap_1_1_p0_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
};

// Techniques: worldnormalmap_1_1 (vs_1_1)
// Techniques: worldnormalmap_1_1 (vs_1_1)
vs_worldnormalmap_1_1_p0_VS_OUT vs_worldnormalmap_1_1_p0(vs_worldnormalmap_1_1_p0_VS_IN i)
{
    vs_worldnormalmap_1_1_p0_VS_OUT o;

    float4 t0 = mul(i.position, WorldViewProj);
    float4 t2 = mul(i.position, cmHeadlight1WVP);
    float2 t3 = 1 - (saturate((cvFogValue.x - t0.z) * cvFogValue.y));
    o.color = float4(lit(i.color.x, i.color.x, cvVertexPowerBrightness.x).zzz * cvVertexPowerBrightness.yyy, i.color.w);
    o.fog = (lit(t3.x, t3.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = t0;
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = t2;
    o.texcoord2 = float4(0.00499999989 * t2.w + 0.5, 0, 1, 1);

    return o;
}

struct ps_worldnormalmap_1_1_p0_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
    float4 color : COLOR;
};

// Techniques: worldnormalmap_1_1 (ps_1_1)
float4 ps_worldnormalmap_1_1_p0(ps_worldnormalmap_1_1_p0_PS_IN i) : COLOR
{
    float4 t0 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    return float4((tex2D(HEADLIGHT_CLIP_SAMPLER, i.texcoord2).xyz) * ((tex2D(HEADLIGHT_SAMPLER_OLD, i.texcoord1).xyz) * headlight_colour_scale) + t0.xyz * i.color.xyz, t0.w * i.color.w);
}

technique worldnormalmap <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_worldnormalmap_p0_vs_3_0();
        PixelShader = compile ps_3_0 ps_worldnormalmap_p0_ps_3_0();
    }
}

technique lowlod <int shader = 2;>
{
    pass p0
    {
        VertexShader = compile vs_1_1 vs_lowlod_p0();
        PixelShader = compile ps_2_0 ps_lowlod_p0();
    }
}

technique worldnormalmap <int shader = 2;>
{
    pass p0
    {
        FogEnable = (cfFogEnable);
        FogColor = (FogColor);
        VertexShader = compile vs_2_0 vs_worldnormalmap_p0_vs_2_0();
        PixelShader = compile ps_2_0 ps_worldnormalmap_p0_ps_2_0();
    }
}

technique worldnormalmap_1_1 <int shader = 1;>
{
    pass p0
    {
        FogEnable = TRUE;
        FogColor = (FogColor);
        ColorWriteEnable = (ColorWriteMode);
        ZFunc = LessEqual;
        CullMode = (Cull_Mode);
        TextureTransformFlags[1] = 256;
        VertexShader = compile vs_1_1 vs_worldnormalmap_1_1_p0();
        PixelShader = compile ps_1_1 ps_worldnormalmap_1_1_p0();
    }
}
