// Effect: IDI_WORLD_FX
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
float4 cvTextureOffset : REG_cvTextureOffset;
shared float4 cvDiffuseColour : REG_cvDiffuseColour;
shared float3 cvLocalEyePos : REG_cvLocalEyePos;
shared float cfMipMapBias : REG_cfMipMapBias;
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

float headlight_colour_scale = 0.5;

struct vs_world_sm3_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 normal : NORMAL;
};

struct vs_world_sm3_VS_OUT
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float3 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float fog : FOG;
};

// Techniques: world (vs_3_0)
vs_world_sm3_VS_OUT vs_world_sm3(vs_world_sm3_VS_IN i)
{
    vs_world_sm3_VS_OUT o;

    float4 clip_position = mul(i.position, WorldViewProj);
    float4 world_position = mul(i.position, cmWorldMat);

    // Vertex color uses cvVertexPowerBrightness: x = power, y = brightness.
    o.color = float4(pow(i.color.xyz, cvVertexPowerBrightness.x) * cvVertexPowerBrightness.yyy, i.color.w);
    o.position = clip_position;
    // Texture coordinates: xyz offset by cvTextureOffset, w carries cfMipMapBias.
    o.texcoord = float4(i.texcoord.xyz + cvTextureOffset.xyz, cfMipMapBias);
    // Object-space normal passed through; it is transformed to world space in the pixel shader.
    o.texcoord1 = i.normal.xyz;
    o.texcoord2 = world_position;
    // Fog factor from cvFogValue (x = start/depth base, y = scale, z = intensity, w = power).
    // SM3 uses pow(1 - saturate(...), w); cfFogEnable toggles fog contribution.
    o.fog = pow(1 - saturate((cvFogValue.x - clip_position.z) * cvFogValue.y), cvFogValue.w) * cvFogValue.z * -cfFogEnable + 1;

    return o;
}

struct ps_world_sm3_PS_IN
{
    half4 color : COLOR;
    half4 texcoord : TEXCOORD;
    half3 texcoord1 : TEXCOORD1;
    float3 texcoord2 : TEXCOORD2;
    half fog : FOG;
};

half4 ps_world_sm3(ps_world_sm3_PS_IN i) : COLOR
{
    // Facing factor from object-space normal Z (biases headlight contribution toward top-facing surfaces).
    half top_facing = 2 * pow(saturate(i.texcoord1.z), 14) + 1;

    // Headlight 0: distance, attenuation, direction, and up-axis alignment.
    float3 to_light_0 = cavWorldHeadlightPosition[0].xyz - i.texcoord2;
    float distance_0 = length(to_light_0);
    half attenuation_0 = saturate(-0.00425531901 * (half)distance_0 + 1);
    float3 light_dir_0 = to_light_0 / distance_0;
    float up_alignment_0 = 1 - abs(dot(cavWorldHeadlightUpDirection[0].xyz, light_dir_0));

    // Headlight 1: distance, attenuation, direction, and up-axis alignment.
    float3 to_light_1 = cavWorldHeadlightPosition[1].xyz - i.texcoord2;
    float distance_1 = length(to_light_1);
    half attenuation_1 = saturate(-0.00425531901 * (half)distance_1 + 1);
    float3 light_dir_1 = to_light_1 / distance_1;
    float up_alignment_1 = 1 - abs(dot(cavWorldHeadlightUpDirection[1].xyz, light_dir_1));

    half4 diffuse = tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord);

    // Transform the mesh normal by the transposed world matrix.
    half3 world_normal = (half3)transpose(cmWorldMatTranspose)[0].xyz * i.texcoord1.x + (half3)transpose(cmWorldMatTranspose)[1].xyz * i.texcoord1.y + (half3)transpose(cmWorldMatTranspose)[2].xyz * i.texcoord1.z;

    // Headlight 1 cone and spread.
    half spread_1 = 2.47000003 * (half)saturate(up_alignment_1 * (up_alignment_1 * up_alignment_1) - 0.400000006);
    half cone_1 = min((3.5 * (attenuation_1 * attenuation_1)) * (half)pow(saturate(dot(light_dir_1, -cavWorldHeadlightDirection[1].xyz)), 3.70000005), 2.70000005);

    // Headlight 0 cone and spread.
    half spread_0 = 2.47000003 * (half)saturate(up_alignment_0 * (up_alignment_0 * up_alignment_0) - 0.400000006);
    half cone_0 = min((3.5 * (attenuation_0 * attenuation_0)) * (half)pow(saturate(dot(light_dir_0, -cavWorldHeadlightDirection[0].xyz)), 3.70000005), 2.70000005);

    // Combined headlight contribution (both headlights), clamped.
    half headlight_1 = cone_1 * (saturate(abs(dot(light_dir_1, world_normal))) * top_facing) * spread_1;
    half headlight = min((half)(top_facing * saturate(abs(dot(light_dir_0, world_normal))) * cone_0 * spread_0 + headlight_1), 2);

    // Final color: fog blends between lit diffuse and fog color; alpha from diffuse * vertex color.
    return float4(i.fog * (half3)(((half)cfFogEnable * headlight + i.color.xyz) * diffuse.xyz - cvFogColour.xyz) + (half3)cvFogColour.xyz, diffuse.w * i.color.w);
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
vs_lowlod_p0_VS_OUT vs_lowlod_p0(vs_lowlod_p0_VS_IN i)
{
    vs_lowlod_p0_VS_OUT o;

    // Low-LOD vertex colour: lit() applies the power curve, brightness scales RGB.
    o.color = float4(lit(i.color.x, i.color.x, cvVertexPowerBrightness.x).zzz * cvVertexPowerBrightness.yyy, i.color.w);
    o.position = mul(i.position, WorldViewProj);
    o.texcoord = i.texcoord.xy + cvTextureOffset.xy;

    return o;
}

struct ps_lowlod_p0_PS_IN
{
    float4 color : COLOR;
    half2 texcoord : TEXCOORD;
};

half4 ps_lowlod_p0(ps_lowlod_p0_PS_IN i) : COLOR
{
    half4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    return (half4)(diffuseSample * i.color);
}

struct vs_world_sm2_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
    float4 normal : NORMAL;
};

struct vs_world_sm2_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float3 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
};

// Techniques: world (vs_2_0)
vs_world_sm2_VS_OUT vs_world_sm2(vs_world_sm2_VS_IN i)
{
    vs_world_sm2_VS_OUT o;

    float4 clip_position = mul(i.position, WorldViewProj);
    float2 fog_input = 1 - (saturate((cvFogValue.x - clip_position.z) * cvFogValue.y));

    // Vertex color uses cvVertexPowerBrightness via lit() (SM2 path): x = power, y = brightness.
    o.color = float4(lit(i.color.x, i.color.x, cvVertexPowerBrightness.x).zzz * cvVertexPowerBrightness.yyy, i.color.w);
    // Fog factor from cvFogValue (x = start/depth base, y = scale, z = intensity, w = power).
    // SM2 uses lit(); cfFogEnable toggles fog contribution.
    o.fog = (lit(fog_input.x, fog_input.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = clip_position;
    // Texture coordinates: xyz offset by cvTextureOffset, w carries cfMipMapBias.
    o.texcoord = float4(i.texcoord.xyz + cvTextureOffset.xyz, cfMipMapBias);
    // Object-space normal passed through; it is transformed to world space in the pixel shader.
    o.texcoord1 = i.normal.xyz;
    o.texcoord2 = mul(i.position, cmWorldMat);

    return o;
}

struct ps_world_sm2_PS_IN
{
    float4 color : COLOR;
    half4 texcoord : TEXCOORD;
    half3 texcoord1 : TEXCOORD1;
    float3 texcoord2 : TEXCOORD2;
};

half4 ps_world_sm2(ps_world_sm2_PS_IN i) : COLOR
{
    // Headlight 0 only (SM2 path): distance, attenuation, direction, and up-axis alignment.
    float3 to_light = cavWorldHeadlightPosition[0].xyz - i.texcoord2;
    float distance_to_light = length(to_light);
    half attenuation = saturate(-0.00425531901 * (half)distance_to_light + 1);
    float3 light_dir = to_light / distance_to_light;
    float up_alignment = 1 - abs(dot(cavWorldHeadlightUpDirection[0].xyz, light_dir));

    half4 diffuse = tex2Dbias(DIFFUSEMAP_SAMPLER, i.texcoord);

    // Transform the mesh normal by the transposed world matrix.
    half3 world_normal = (half3)transpose(cmWorldMatTranspose)[0].xyz * i.texcoord1.x + (half3)transpose(cmWorldMatTranspose)[1].xyz * i.texcoord1.y + (half3)transpose(cmWorldMatTranspose)[2].xyz * i.texcoord1.z;

    half spread = 2.47000003 * (half)saturate(up_alignment * (up_alignment * up_alignment) - 0.400000006);
    // Facing factor from object-space normal Z.
    half top_facing = 2 * pow(saturate(i.texcoord1.z), 14) + 1;
    half cone = min((3.5 * (attenuation * attenuation)) * (half)pow(saturate(dot(light_dir, -cavWorldHeadlightDirection[0].xyz)), 3.70000005), 2.70000005);
    half headlight = min((half)(cone * (saturate(abs(dot(light_dir, world_normal))) * top_facing) * spread), 2);

    // Simpler SM2 fog/color path: no explicit fog-color blend in the pixel shader.
    return (half4)(diffuse * float4((half3)(cfFogEnable * headlight + i.color.xyz), i.color.w));
}

struct vs_world_1_1_p0_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 texcoord : TEXCOORD;
};

struct vs_world_1_1_p0_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float2 texcoord : TEXCOORD;
    float4 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
};

// Techniques: world_1_1 (vs_1_1)
vs_world_1_1_p0_VS_OUT vs_world_1_1_p0(vs_world_1_1_p0_VS_IN i)
{
    vs_world_1_1_p0_VS_OUT o;

    float4 clip_position = mul(i.position, WorldViewProj);
    float4 headlight_clip_position = mul(i.position, cmHeadlight1WVP);
    float2 fog_input = 1 - (saturate((cvFogValue.x - clip_position.z) * cvFogValue.y));
    // Vertex colour through lit(), then the fog factor.
    o.color = float4(lit(i.color.x, i.color.x, cvVertexPowerBrightness.x).zzz * cvVertexPowerBrightness.yyy, i.color.w);
    o.fog = (lit(fog_input.x, fog_input.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = clip_position;
    o.texcoord = i.texcoord.xy + cvTextureOffset.xy;
    // Headlight clip-space position and its normalized depth packed into texcoord2.
    o.texcoord1 = headlight_clip_position;
    o.texcoord2 = float4(0.00499999989 * headlight_clip_position.w + 0.5, 0, 1, 1);

    return o;
}

struct ps_world_1_1_p0_PS_IN
{
    float2 texcoord : TEXCOORD;
    float2 texcoord1 : TEXCOORD1;
    float2 texcoord2 : TEXCOORD2;
    float4 color : COLOR;
};

float4 ps_world_1_1_p0(ps_world_1_1_p0_PS_IN i) : COLOR
{
    float4 diffuseSample = tex2D(DIFFUSEMAP_SAMPLER, i.texcoord);
    float3 headlightClipSample = tex2D(HEADLIGHT_CLIP_SAMPLER, i.texcoord2).xyz;
    float3 headlightSample = tex2D(HEADLIGHT_SAMPLER_OLD, i.texcoord1).xyz;
    // Modulated headlight term plus the vertex-coloured diffuse, original alpha.
    return float4(headlightClipSample * (headlightSample * headlight_colour_scale) + diffuseSample.xyz * i.color.xyz, diffuseSample.w * i.color.w);
}

technique world <int shader = 3;>
{
    pass p0
    {
        VertexShader = compile vs_3_0 vs_world_sm3();
        PixelShader = compile ps_3_0 ps_world_sm3();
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

technique world <int shader = 2;>
{
    pass p0
    {
        FogEnable = (cfFogEnable);
        FogColor = (FogColor);
        VertexShader = compile vs_2_0 vs_world_sm2();
        PixelShader = compile ps_2_0 ps_world_sm2();
    }
}

technique world_1_1 <int shader = 1;>
{
    pass p0
    {
        FogEnable = TRUE;
        FogColor = (FogColor);
        ColorWriteEnable = (ColorWriteMode);
        ZFunc = LessEqual;
        CullMode = (Cull_Mode);
        TextureTransformFlags[1] = 256;
        VertexShader = compile vs_1_1 vs_world_1_1_p0();
        PixelShader = compile ps_1_1 ps_world_1_1_p0();
    }
}
