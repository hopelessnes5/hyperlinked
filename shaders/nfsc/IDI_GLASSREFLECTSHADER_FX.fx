// Effect: IDI_GLASSREFLECTSHADER_FX
// Decompiled from the RCData resources of NFSC.exe (SHA-256 5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc)
// with HlslDecompiler, then normalized mechanically (single-use temporaries
// inlined, shader functions renamed, technique annotations added).
// This is reconstructed HLSL, not the original source.

// Effect: IDI_GLASSREFLECTSHADER_FX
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
shared float4x4 cmWorldMat : REG_cmWorldMat;
shared float4x4 cmWorldMatTranspose : REG_cmWorldMatTranspose;
shared float4 cvDiffuseColour : REG_cvDiffuseColour;
shared float3 cvLocalEyePos : REG_cvLocalEyePos;
shared float4 cvLocalLightVec : REG_cvLocalLightVec;
float4x4 cmLocalDirectionMatrix : REG_cmLocalDirectionMatrix;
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

struct vs_glassreflect_p0_vs_3_0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_glassreflect_p0_vs_3_0_VS_OUT
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float3 texcoord1 : TEXCOORD1;
    float3 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
    float fog : FOG;
};

// Techniques: glassreflect (vs_2_0, vs_3_0)
// Techniques: glassreflect (vs_3_0)
vs_glassreflect_p0_vs_3_0_VS_OUT vs_glassreflect_p0_vs_3_0(vs_glassreflect_p0_vs_3_0_VS_IN i)
{
    vs_glassreflect_p0_vs_3_0_VS_OUT o;

    float3 t0 = normalize(float3(cmWorldMat[0][0], cmWorldMat[0][2], cmWorldMat[0][1]));
    float3 t1 = normalize(float3(cmWorldMat[1][0], cmWorldMat[1][2], cmWorldMat[1][1]));
    float3 t3 = reflect(i.normal.xyz / length(i.normal), (normalize(cvLocalEyePos - i.position.xyz)));
    float4 t4 = mul(i.position, WorldViewProj);
    o.position = t4;
    o.color = float4(pow(i.color.xyz, cvVertexPowerBrightness.x) * cvVertexPowerBrightness.yyy, i.color.w);
    o.texcoord = i.texcoord.xyxy;
    o.texcoord1 = t0 * t3.x + t1 * t3.y + cross(t1, t0) * t3.z;
    o.texcoord2 = i.normal.xyz;
    o.texcoord3 = mul(i.position, cmWorldMat);
    o.fog = pow(1 - saturate((cvFogValue.x - t4.z) * cvFogValue.y), cvFogValue.w) * cvFogValue.z * -cfFogEnable + 1;

    return o;
}

struct ps_glassreflect_p0_ps_3_0_PS_IN
{
    half3 color : COLOR;
    half2 texcoord : TEXCOORD;
    half3 texcoord1 : TEXCOORD1;
    half3 texcoord2 : TEXCOORD2;
    float3 texcoord3 : TEXCOORD3;
    half fog : FOG;
};

// Techniques: glassreflect (ps_3_0)
half4 ps_glassreflect_p0_ps_3_0(ps_glassreflect_p0_ps_3_0_PS_IN i) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    float3 t1 = cavWorldHeadlightPosition[0].xyz - i.texcoord3;
    float t2 = length(t1);
    float t3 = saturate(-0.00425531901 * t2 + 1);
    float3 t4 = t1 / t2;
    float t5 = dot(cavWorldHeadlightUpDirection[0].xyz, t4);
    float t6 = 1 - abs(t5);
    float3 t8 = cavWorldHeadlightPosition[1].xyz - i.texcoord3;
    float t9 = length(t8);
    float t10 = saturate(-0.00425531901 * t9 + 1);
    float3 t11 = t8 / t9;
    float t12 = dot(cavWorldHeadlightUpDirection[0].xyz, t11);
    float t13 = 1 - abs(t12);
    half3 t27 = ((half3)transpose(cmWorldMatTranspose)[0].xyz * i.texcoord2.x + (half3)transpose(cmWorldMatTranspose)[1].xyz * i.texcoord2.y + (half3)transpose(cmWorldMatTranspose)[2].xyz * i.texcoord2.z);
    half4 t31 = lerp(half4(((half)cfFogEnable * min(max((half3)(((min((half)(3.5 * t3 * t3) * (half)pow(saturate(dot(t4, -cavWorldHeadlightDirection[0].xyz)), 5.69999981), 2.70000005)) * saturate(abs(dot(t4, t27))) * (2.47000003 * (half)saturate(t6 * (t6 * t6) - 0.400000006))) * (tex2D(HEADLIGHT_SAMPLER, float2((0.5 * (dot(t4, -(half3)(cavWorldHeadlightDirection[0].yzx * cavWorldHeadlightUpDirection[0].zxy - (cavWorldHeadlightUpDirection[0].yzx * cavWorldHeadlightDirection[0].zxy))) + 1)), (0.5 * (t5 + 1)))).xyz) + ((tex2D(HEADLIGHT_SAMPLER, float2((0.5 * (dot(t11, -(half3)(cavWorldHeadlightDirection[1].yzx * cavWorldHeadlightUpDirection[0].zxy - (cavWorldHeadlightUpDirection[0].yzx * cavWorldHeadlightDirection[1].zxy))) + 1)), (0.5 * (t12 + 1)))).xyz) * ((min((half)(3.5 * t10 * t10) * (half)pow(saturate(dot(t11, -cavWorldHeadlightDirection[1].xyz)), 5.69999981), 2.70000005)) * saturate(abs(dot(t11, t27))) * (2.47000003 * (half)saturate(t13 * (t13 * t13) - 0.400000006))))), 0), 2) + i.color) * t0.xyz, t0.w), (texCUBE(ENVIROMAP_SAMPLER, i.texcoord1)), saturate(t0.w));
    return half4(i.fog * (half3)(t31.xyz - cvFogColour.xyz) + (half3)cvFogColour.xyz, t31.w);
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
    float3 color : COLOR;
    half2 texcoord : TEXCOORD;
};

// Techniques: lowlod (ps_2_0)
half4 ps_lowlod_p0(ps_lowlod_p0_PS_IN i) : COLOR
{
    return (half4)float4((tex2D(DIFFUSEMAP_SAMPLER, i.texcoord).xyz) * i.color, 1);
}

struct vs_glassreflect_p0_vs_2_0_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_glassreflect_p0_vs_2_0_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float3 texcoord1 : TEXCOORD1;
    float3 texcoord2 : TEXCOORD2;
    float4 texcoord3 : TEXCOORD3;
};

// Techniques: glassreflect (vs_2_0, vs_3_0)
// Techniques: glassreflect (vs_2_0)
vs_glassreflect_p0_vs_2_0_VS_OUT vs_glassreflect_p0_vs_2_0(vs_glassreflect_p0_vs_2_0_VS_IN i)
{
    vs_glassreflect_p0_vs_2_0_VS_OUT o;

    float3 t0 = normalize(float3(cmWorldMat[0][0], cmWorldMat[0][2], cmWorldMat[0][1]));
    float3 t1 = normalize(float3(cmWorldMat[1][0], cmWorldMat[1][2], cmWorldMat[1][1]));
    float3 t3 = reflect(i.normal.xyz / length(i.normal), (normalize(cvLocalEyePos - i.position.xyz)));
    float4 t4 = mul(i.position, WorldViewProj);
    float2 t6 = 1 - (saturate((cvFogValue.x - t4.z) * cvFogValue.y));
    o.color = float4(lit(i.color.x, i.color.x, cvVertexPowerBrightness.x).zzz * cvVertexPowerBrightness.yyy, i.color.w);
    o.fog = (lit(t6.x, t6.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = t4;
    o.texcoord = i.texcoord.xyxy;
    o.texcoord1 = t0 * t3.x + t1 * t3.y + cross(t1, t0) * t3.z;
    o.texcoord2 = i.normal.xyz;
    o.texcoord3 = mul(i.position, cmWorldMat);

    return o;
}

struct ps_glassreflect_p0_ps_2_0_PS_IN
{
    float3 color : COLOR;
    half2 texcoord : TEXCOORD;
    half3 texcoord1 : TEXCOORD1;
    half3 texcoord2 : TEXCOORD2;
    float3 texcoord3 : TEXCOORD3;
};

// Techniques: glassreflect (ps_2_0)
half4 ps_glassreflect_p0_ps_2_0(ps_glassreflect_p0_ps_2_0_PS_IN i) : COLOR
{
    half4 t0 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    float3 t1 = cavWorldHeadlightPosition[0].xyz - i.texcoord3;
    float t2 = length(t1);
    float t3 = saturate(-0.00425531901 * t2 + 1);
    float3 t4 = t1 / t2;
    float t5 = dot(cavWorldHeadlightUpDirection[0].xyz, t4);
    float t6 = 1 - abs(t5);
    half3 t10 = cavWorldHeadlightDirection[0].xyz;
    return lerp(half4(t0.xyz * (half3)(cfFogEnable * (min(max((half3)(((min((half)(3.5 * t3 * t3) * (half)pow(saturate(dot(t4, -cavWorldHeadlightDirection[0].xyz)), 5.69999981), 2.70000005)) * saturate(abs(dot(t4, ((half3)transpose(cmWorldMatTranspose)[0].xyz * i.texcoord2.x + (half3)transpose(cmWorldMatTranspose)[1].xyz * i.texcoord2.y + (half3)transpose(cmWorldMatTranspose)[2].xyz * i.texcoord2.z)))) * (2.47000003 * (half)saturate(t6 * (t6 * t6) - 0.400000006))) * (tex2D(HEADLIGHT_SAMPLER, float2((0.5 * (dot(t4, -(half3)(t10.yzx * cavWorldHeadlightUpDirection[0].zxy - (t10.zxy * cavWorldHeadlightUpDirection[0].yzx))) + 1)), (0.5 * (t5 + 1)))).xyz)), 0), 2)) + i.color), t0.w), (texCUBE(ENVIROMAP_SAMPLER, i.texcoord1)), saturate(t0.w));
}

struct vs_glassreflect_p0_vs_1_1_VS_IN
{
    float4 position : POSITION;
    float4 normal : NORMAL;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_glassreflect_p0_vs_1_1_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float3 texcoord1 : TEXCOORD1;
};

// Techniques: glassreflect (vs_1_1)
// Techniques: glassreflect (vs_1_1)
vs_glassreflect_p0_vs_1_1_VS_OUT vs_glassreflect_p0_vs_1_1(vs_glassreflect_p0_vs_1_1_VS_IN i)
{
    vs_glassreflect_p0_vs_1_1_VS_OUT o;

    float3 t0 = normalize(cvLocalEyePos - i.position.xyz);
    float4 t1 = mul(i.position, WorldViewProj);
    float2 t3 = 1 - (saturate((cvFogValue.x - t1.z) * cvFogValue.y));
    o.color = float4(lit(i.color.x, i.color.x, cvVertexPowerBrightness.x).zzz * cvVertexPowerBrightness.yyy, i.color.w);
    o.fog = (lit(t3.x, t3.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = t1;
    o.texcoord = i.texcoord.xy;
    o.texcoord1 = float3(reflect(t0, i.normal.xyz).x, -reflect(t0, i.normal.xyz).z, reflect(t0, i.normal.xyz).y);

    return o;
}

struct ps_glassreflect_p0_ps_1_1_PS_IN
{
    float2 texcoord : TEXCOORD;
    float3 texcoord1 : TEXCOORD1;
    float4 color : COLOR;
};

// Techniques: glassreflect (ps_1_1)
float4 ps_glassreflect_p0_ps_1_1(ps_glassreflect_p0_ps_1_1_PS_IN i) : COLOR
{
    float4 t0 = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    return lerp(float4(t0.xyz * i.color.xyz, t0.w), (texCUBE(ENVIROMAP_SAMPLER, i.texcoord1)), saturate(t0.w));
}

technique glassreflect <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_glassreflect_p0_vs_3_0();
        PixelShader = compile ps_3_0 ps_glassreflect_p0_ps_3_0();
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

technique glassreflect <int shader = 2;>
{
    pass p0
    {
        FogEnable = (cfFogEnable);
        FogColor = (FogColor);
        VertexShader = compile vs_2_0 vs_glassreflect_p0_vs_2_0();
        PixelShader = compile ps_2_0 ps_glassreflect_p0_ps_2_0();
    }
}

technique glassreflect <int shader = 1;>
{
    pass p0
    {
        FogEnable = (cfFogEnable);
        FogColor = (FogColor);
        CullMode = (Cull_Mode);
        VertexShader = compile vs_1_1 vs_glassreflect_p0_vs_1_1();
        PixelShader = compile ps_1_1 ps_glassreflect_p0_ps_1_1();
    }
}
