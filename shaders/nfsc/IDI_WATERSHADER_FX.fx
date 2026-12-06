// Effect: IDI_WATERSHADER_FX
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
shared float3 cvLocalEyePos : REG_cvLocalEyePos;
float cfSpecularPower : REG_cfSpecularPower;
float4 cvTextureOffset : REG_cvTextureOffset;
shared float4 cavPcaWeightsR[2] : REG_cavPcaWeightsR;
shared float4 cavPcaWeightsG[2] : REG_cavPcaWeightsG;
shared float4 cavPcaWeightsB[2] : REG_cavPcaWeightsB;
shared float cfTimeTicker : REG_cfTimeTicker;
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

texture PCA_COMPONENTS0_TEXTURE;

sampler PCA_COMPONENTS0_SAMPLER = sampler_state
{
    Texture = <PCA_COMPONENTS0_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture PCA_COMPONENTS1_TEXTURE;

sampler PCA_COMPONENTS1_SAMPLER = sampler_state
{
    Texture = <PCA_COMPONENTS1_TEXTURE>;
    AddressU = Wrap;
    AddressV = Wrap;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

texture MISCMAP1_TEXTURE;

sampler MISCMAP1_SAMPLER = sampler_state
{
    Texture = <MISCMAP1_TEXTURE>;
    AddressU = Clamp;
    AddressV = Clamp;
    MipFilter = Linear;
    MinFilter = Linear;
    MagFilter = Linear;
};

struct vs_water_p_VS_IN
{
    float4 position : POSITION;
    float4 color : COLOR;
    float4 normal : NORMAL;
};

struct vs_water_p_VS_OUT
{
    float4 color : COLOR;
    float fog : FOG;
    float4 position : POSITION;
    float4 texcoord : TEXCOORD;
    float3 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float3 texcoord5 : TEXCOORD5;
};

// Techniques: water (vs_1_1)
// Techniques: water (vs_1_1)
vs_water_p_VS_OUT vs_water_p(vs_water_p_VS_IN i)
{
    vs_water_p_VS_OUT o;

    // Project the vertex and derive the fog term from view depth.
    float4 clipPos = mul(i.position, WorldViewProj);
    float2 fogFactor = 1 - (saturate((cvFogValue.x - clipPos.z) * cvFogValue.y));
    o.color = i.color;
    o.fog = (lit(fogFactor.x, fogFactor.y, cvFogValue.w).z * cvFogValue.z) * -cfFogEnable + 1;
    o.position = clipPos;
    // Scrolling wave UVs, world position, and projected reflection coords.
    o.texcoord = float4(0.00789999962 * i.position.xy + float2(-0.5, 1.10000002) * cfTimeTicker + cvTextureOffset.xy, 0, -8);
    o.texcoord1 = i.position.xyz;
    o.texcoord2 = float4(0.5 * (clipPos.x + clipPos.w), 0.5 * (clipPos.w - clipPos.y), clipPos.zw);
    o.texcoord5 = i.normal.xyz;

    return o;
}

struct ps_water_p_PS_IN
{
    float3 texcoord5 : TEXCOORD5;
    float2 texcoord : TEXCOORD;
    float3 texcoord1 : TEXCOORD1;
    float4 texcoord2 : TEXCOORD2;
    float3 color : COLOR;
};

// Techniques: water (ps_2_0)
// Water shading: reconstruct wave normals from two PCA maps, then combine
// fresnel, reflection and specular terms.
float4 ps_water_p(ps_water_p_PS_IN i) : COLOR
{
    float3 toEye = i.texcoord1 - cvLocalEyePos;
    float eyeDistance = length(toEye);
    float3 eyeDir = toEye / eyeDistance;
    // Decode the two PCA component maps into [-1, 1].
    float4 pcaSample0 = 2 * (tex2D(PCA_COMPONENTS0_SAMPLER, i.texcoord)) - 1;
    float4 pcaSample1 = 2 * (tex2D(PCA_COMPONENTS1_SAMPLER, i.texcoord)) - 1;
    // Blend the PCA weights and expand the packed normal.
    float3 waveNormal = 0.0078125 * (float3(dot(cavPcaWeightsR[0], pcaSample0) + dot(cavPcaWeightsR[1], pcaSample1), dot(cavPcaWeightsB[0], pcaSample0) + dot(cavPcaWeightsB[1], pcaSample1), dot(cavPcaWeightsG[0], pcaSample0) + dot(cavPcaWeightsG[1], pcaSample1))
    + float3(127.550003, 127.540001, 251.830002)) - 1;
    float4 perturbedNormal = float4(0.797770023, 0.797770023, 0.797770023, 1.19777000) * waveNormal.xyzx + i.texcoord5.xyzx;
    // Fresnel from the view/normal angle, attenuated with distance.
    float fresnel = saturate(1000 / eyeDistance) * (1 - pow(dot(-eyeDir, normalize(perturbedNormal.xyz)), 0.699999988));
    // Sun reflection lobe.
    float specular = saturate(dot((reflect((normalize(float3(-50000, 60000, 30000) - i.texcoord1)), normalize(float3(perturbedNormal.w, (1.19777000 * waveNormal.yz + i.texcoord5.yz))))), eyeDir));
    float4 projCoord = normalize(i.texcoord2);
    // Sharpen the two specular lobes into one additive highlight term.
    float specularTerm = 0.200000003 * pow(specular, 90) + pow(specular, 770);
    return float4(i.color * fresnel + (tex2Dproj(MISCMAP1_SAMPLER, (normalize(float4((0.0170000009 * waveNormal.xy + projCoord.xy), projCoord.zw)))).xyz) * fresnel + specularTerm, 1);
}

// Techniques: water (ps_1_1)
// Low-end fallback: returns a constant colour (flat black).
float4 ps_water_p_() : COLOR
{
    return float4(0, 0, 0, 1);
}

technique water <int shader = 2;>
{
    pass p
    {
        CullMode = None;
        FogEnable = FALSE;
        VertexShader = compile vs_1_1 vs_water_p();
        PixelShader = compile ps_2_0 ps_water_p();
    }
}

technique water <int shader = 1;>
{
    pass p
    {
        CullMode = None;
        FogEnable = (cfFogEnable);
        FogColor = (FogColor);
        VertexShader = compile vs_1_1 vs_water_p();
        PixelShader = compile ps_1_1 ps_water_p_();
    }
}
