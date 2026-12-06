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

    // World-space basis vectors (rows of the world matrix, rearranged).
    float3 basisX = normalize(float3(cmWorldMat[0][0], cmWorldMat[0][2], cmWorldMat[0][1]));
    float3 basisY = normalize(float3(cmWorldMat[1][0], cmWorldMat[1][2], cmWorldMat[1][1]));
    // Reflection of the normal about the view direction.
    float3 reflectDir = reflect(i.normal.xyz / length(i.normal), (normalize(cvLocalEyePos - i.position.xyz)));
    // Clip-space position.
    float4 clipPos = mul(i.position, WorldViewProj);
    o.position = clipPos;
    // Vertex colour with a power/brightness adjustment.
    o.color = float4(pow(i.color.xyz, cvVertexPowerBrightness.x) * cvVertexPowerBrightness.yyy, i.color.w);
    o.texcoord = i.texcoord.xyxy;
    // Reflection expressed in the world basis for cube-map lookup.
    o.texcoord1 = basisX * reflectDir.x + basisY * reflectDir.y + cross(basisY, basisX) * reflectDir.z;
    o.texcoord2 = i.normal.xyz;
    // World-space position for the headlight lights.
    o.texcoord3 = mul(i.position, cmWorldMat);
    // Exponential fog.
    o.fog = pow(1 - saturate((cvFogValue.x - clipPos.z) * cvFogValue.y), cvFogValue.w) * cvFogValue.z * -cfFogEnable + 1;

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
    // Diffuse map sample.
    half4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    // Headlight 0: vector, distance, attenuation, direction, and up-vector fade.
    float3 lightVec0 = cavWorldHeadlightPosition[0].xyz - i.texcoord3;
    float lightDist0 = length(lightVec0);
    float lightAtten0 = saturate(-0.00425531901 * lightDist0 + 1);
    float3 lightDir0 = lightVec0 / lightDist0;
    float upDot0 = dot(cavWorldHeadlightUpDirection[0].xyz, lightDir0);
    float upFade0 = 1 - abs(upDot0);
    // Headlight 1 (the up direction is indexed with 0, matching the original).
    float3 lightVec1 = cavWorldHeadlightPosition[1].xyz - i.texcoord3;
    float lightDist1 = length(lightVec1);
    float lightAtten1 = saturate(-0.00425531901 * lightDist1 + 1);
    float3 lightDir1 = lightVec1 / lightDist1;
    float upDot1 = dot(cavWorldHeadlightUpDirection[0].xyz, lightDir1);
    float upFade1 = 1 - abs(upDot1);
    // World normal transformed into world space.
    half3 worldNormal = ((half3)transpose(cmWorldMatTranspose)[0].xyz * i.texcoord2.x + (half3)transpose(cmWorldMatTranspose)[1].xyz * i.texcoord2.y + (half3)transpose(cmWorldMatTranspose)[2].xyz * i.texcoord2.z);
    // Combine the two headlight cone contributions with the diffuse and envmap.
    float4 envSample = texCUBE(ENVIROMAP_SAMPLER, i.texcoord1);
    half4 composite = lerp(half4(((half)cfFogEnable * min(max((half3)(((min((half)(3.5 * lightAtten0 * lightAtten0) * (half)pow(saturate(dot(lightDir0, -cavWorldHeadlightDirection[0].xyz)), 5.69999981), 2.70000005)) * saturate(abs(dot(lightDir0, worldNormal))) * (2.47000003 * (half)saturate(upFade0 * (upFade0 * upFade0) - 0.400000006))) * (tex2D(HEADLIGHT_SAMPLER, float2((0.5 * (dot(lightDir0, -(half3)(cavWorldHeadlightDirection[0].yzx * cavWorldHeadlightUpDirection[0].zxy - (cavWorldHeadlightUpDirection[0].yzx * cavWorldHeadlightDirection[0].zxy))) + 1)), (0.5 * (upDot0 + 1)))).xyz) + ((tex2D(HEADLIGHT_SAMPLER, float2((0.5 * (dot(lightDir1, -(half3)(cavWorldHeadlightDirection[1].yzx * cavWorldHeadlightUpDirection[0].zxy - (cavWorldHeadlightUpDirection[0].yzx * cavWorldHeadlightDirection[1].zxy))) + 1)), (0.5 * (upDot1 + 1)))).xyz) * ((min((half)(3.5 * lightAtten1 * lightAtten1) * (half)pow(saturate(dot(lightDir1, -cavWorldHeadlightDirection[1].xyz)), 5.69999981), 2.70000005)) * saturate(abs(dot(lightDir1, worldNormal))) * (2.47000003 * (half)saturate(upFade1 * (upFade1 * upFade1) - 0.400000006))))), 0), 2) + i.color) * diffuseSample.xyz, diffuseSample.w), envSample, saturate(diffuseSample.w));
    return half4(i.fog * (half3)(composite.xyz - cvFogColour.xyz) + (half3)cvFogColour.xyz, composite.w);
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

    // World-space basis vectors (rows of the world matrix, rearranged).
    float3 basisX = normalize(float3(cmWorldMat[0][0], cmWorldMat[0][2], cmWorldMat[0][1]));
    float3 basisY = normalize(float3(cmWorldMat[1][0], cmWorldMat[1][2], cmWorldMat[1][1]));
    // Reflection of the normal about the view direction.
    float3 reflectDir = reflect(i.normal.xyz / length(i.normal), (normalize(cvLocalEyePos - i.position.xyz)));
    // Clip-space position.
    float4 clipPos = mul(i.position, WorldViewProj);
    // Fog fade factor.
    float2 fogFactor = 1 - (saturate((cvFogValue.x - clipPos.z) * cvFogValue.y));
    // Vertex colour with a power/brightness adjustment.
    o.color = float4(lit(i.color.x, i.color.x, cvVertexPowerBrightness.x).zzz * cvVertexPowerBrightness.yyy, i.color.w);
    o.fog = (lit(fogFactor.x, fogFactor.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = clipPos;
    o.texcoord = i.texcoord.xyxy;
    // Reflection expressed in the world basis for cube-map lookup.
    o.texcoord1 = basisX * reflectDir.x + basisY * reflectDir.y + cross(basisY, basisX) * reflectDir.z;
    o.texcoord2 = i.normal.xyz;
    // World-space position for the headlight lights.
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
    // Diffuse map sample.
    half4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    // Headlight 0: vector, distance, attenuation, direction, and up-vector fade.
    float3 lightVec0 = cavWorldHeadlightPosition[0].xyz - i.texcoord3;
    float lightDist0 = length(lightVec0);
    float lightAtten0 = saturate(-0.00425531901 * lightDist0 + 1);
    float3 lightDir0 = lightVec0 / lightDist0;
    float upDot0 = dot(cavWorldHeadlightUpDirection[0].xyz, lightDir0);
    float upFade0 = 1 - abs(upDot0);
    // Cached headlight direction.
    half3 headlightDir0 = cavWorldHeadlightDirection[0].xyz;
    // Headlight cone contribution blended over the diffuse and envmap.
    float4 envSample = texCUBE(ENVIROMAP_SAMPLER, i.texcoord1);
    return lerp(half4(diffuseSample.xyz * (half3)(cfFogEnable * (min(max((half3)(((min((half)(3.5 * lightAtten0 * lightAtten0) * (half)pow(saturate(dot(lightDir0, -cavWorldHeadlightDirection[0].xyz)), 5.69999981), 2.70000005)) * saturate(abs(dot(lightDir0, ((half3)transpose(cmWorldMatTranspose)[0].xyz * i.texcoord2.x + (half3)transpose(cmWorldMatTranspose)[1].xyz * i.texcoord2.y + (half3)transpose(cmWorldMatTranspose)[2].xyz * i.texcoord2.z)))) * (2.47000003 * (half)saturate(upFade0 * (upFade0 * upFade0) - 0.400000006))) * (tex2D(HEADLIGHT_SAMPLER, float2((0.5 * (dot(lightDir0, -(half3)(headlightDir0.yzx * cavWorldHeadlightUpDirection[0].zxy - (headlightDir0.zxy * cavWorldHeadlightUpDirection[0].yzx))) + 1)), (0.5 * (upDot0 + 1)))).xyz)), 0), 2)) + i.color), diffuseSample.w), envSample, saturate(diffuseSample.w));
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

    // Normalized view direction.
    float3 viewDir = normalize(cvLocalEyePos - i.position.xyz);
    // Clip-space position.
    float4 clipPos = mul(i.position, WorldViewProj);
    // Fog fade factor.
    float2 fogFactor = 1 - (saturate((cvFogValue.x - clipPos.z) * cvFogValue.y));
    // Vertex colour with a power/brightness adjustment.
    o.color = float4(lit(i.color.x, i.color.x, cvVertexPowerBrightness.x).zzz * cvVertexPowerBrightness.yyy, i.color.w);
    o.fog = (lit(fogFactor.x, fogFactor.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = clipPos;
    o.texcoord = i.texcoord.xy;
    // Reflection vector, swizzled into cube-map space.
    o.texcoord1 = float3(reflect(viewDir, i.normal.xyz).x, -reflect(viewDir, i.normal.xyz).z, reflect(viewDir, i.normal.xyz).y);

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
    // Diffuse map sample.
    float4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    // Blend the envmap reflection over the tinted diffuse colour.
    return lerp(float4(diffuseSample.xyz * i.color.xyz, diffuseSample.w), (texCUBE(ENVIROMAP_SAMPLER, i.texcoord1)), saturate(diffuseSample.w));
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
