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

float4 vs_world_p0(float4 position : POSITION) : POSITION
{
	return mul(position, WorldViewProj);
}

float4 ps_world_p0() : COLOR
{
	return float4(0, 1, 0, 1);
}

technique world <int shader = 1;>
{
	pass p0
	{
		AlphaTestEnable = FALSE;
		AlphaBlendEnable = FALSE;
		ColorWriteEnable = (ColorWriteMode);
		ZWriteEnable = TRUE;
		ZFunc = LessEqual;
		CullMode = None;
		VertexShader = compile vs_1_1 vs_world_p0();
		PixelShader = compile ps_1_1 ps_world_p0();
	}
}
