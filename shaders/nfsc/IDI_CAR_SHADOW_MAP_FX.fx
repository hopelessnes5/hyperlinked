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

struct vs_car_p0_VS_IN
{
	float4 position : POSITION;
	float4 texcoord : TEXCOORD;
};

struct vs_car_p0_VS_OUT
{
	float4 position : POSITION;
	float4 texcoord : TEXCOORD;
};

vs_car_p0_VS_OUT vs_car_p0(vs_car_p0_VS_IN i)
{
	vs_car_p0_VS_OUT o;

	o.position = mul(i.position, WorldViewProj);
	o.texcoord = i.texcoord;

	return o;
}

float4 ps_car_p0() : COLOR
{
	return 0;
}

technique car <int shader = 1;>
{
	pass p0
	{
		FogEnable = FALSE;
		ColorWriteEnable = (ColorWriteMode);
		ZFunc = LessEqual;
		CullMode = (Cull_Mode);
		VertexShader = compile vs_1_1 vs_car_p0();
		PixelShader = compile ps_1_1 ps_car_p0();
	}
}
