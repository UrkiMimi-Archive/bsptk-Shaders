// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "Urki/Note"
{
	Properties
	{
		[Header(Coloring)]_Color("Color", Color) = (1,1,1,1)
		_Intensity("Intensity", Float) = 0
		[Header(Lighting)]_Metallic("Metallic", Range( 0 , 1)) = 0
		_Smoothness("Smoothness", Range( 0 , 1)) = 0
		_FogScale("Fog Scale", Float) = 0
		_FogOffset("Fog Offset", Float) = 0
		[Header(Rim Fresnel)]_RimIntensity("Rim Intensity", Float) = 0
		_RimScale("Rim Scale", Float) = 1
		_RimPower("Rim Power", Float) = 1
		[Header(Cutout)]_CutoutTexScale("Cutout Texture Scale", Float) = 0
		_Cutout("Cutout", Float) = 0
		_Cutoff( "Mask Clip Value", Float ) = 0.5
		[Enum(UnityEngine.Rendering.CullMode)]_CullMode("Cull Mode", Int) = 0
		[HideInInspector]_SlicePos("_SlicePos", Vector) = (0,0,0,0)
		[HideInInspector]_TransformOffset("_TransformOffset", Vector) = (0,0,0,0)
		_SliceEdge("Slice Edge", Float) = 0
		[Header(Cut Plane)]_CutPlane("_CutPlane", Vector) = (0,0,0,0)
		[ToggleUI]_EnablePlaneCut("Enable Plane Cut", Float) = 0
		[ToggleUI]_UseGlowEdge("Use Glow Edge", Float) = 0
		[HideInInspector] __dirty( "", Int ) = 1
	}

	SubShader
	{
		Tags{ "RenderType" = "Opaque"  "Queue" = "AlphaTest+0" "DisableBatching" = "True" "IsEmissive" = "true"  }
		Cull [_CullMode]
		CGPROGRAM
		#include "UnityShaderVariables.cginc"
		#pragma target 5.0
		#pragma shader_feature ENABLE_CENTER_CUTOUT_GLOBAL
		#pragma shader_feature QUEST_CUTOUT
		#pragma shader_feature MAIN_EFFECT_ENABLED
		#include "Assets/Shaders/slice.cginc"
		#pragma surface surf Standard keepalpha noshadow noambient nolightmap  nodynlightmap nodirlightmap nofog vertex:vertexDataFunc 
		struct Input
		{
			float eyeDepth;
			float3 worldPos;
			float3 worldNormal;
			half ASEVFace : VFACE;
			float4 screenPos;
		};

		uniform float _Cutout;
		uniform float4 _Color;
		uniform float _Intensity;
		uniform float _CustomFogAttenuation;
		uniform float _FogOffset;
		uniform float _CustomFogOffset;
		uniform float _FogScale;
		uniform float _RimIntensity;
		uniform float _RimScale;
		uniform float _RimPower;
		uniform float _UseGlowEdge;
		uniform float4 _CutPlane;
		uniform half3 _SlicePos;
		uniform half3 _TransformOffset;
		uniform float _SliceEdge;
		uniform sampler3D _CutoutTex;
		uniform float4 _CutoutTexOffset;
		uniform float _CutoutTexScale;
		uniform float _CustomFogColorMultiplier;
		uniform float4 _CustomFogColor;
		uniform sampler2D _BloomPrePassTexture;
		uniform float _StereoCameraEyeOffset;
		uniform float _CustomFogGammaCorrection;
		uniform int _CullMode;
		uniform float _Metallic;
		uniform float _Smoothness;
		uniform float _EnablePlaneCut;
		uniform float _Cutoff = 0.5;


		float3 debrisSliceGlow127( half4 CutPlane, float3 SlicePos, float3 localpos, float3 TransformOffset, float SliceEdge )
		{
			return slice(CutPlane, SlicePos, localpos, TransformOffset, SliceEdge);
		}


		float2 UVCorrection26( float2 input, float offset )
		{
						#ifdef UNITY_UV_STARTS_AT_TOP
						#else
							input.y = 1 - input.y;
						#endif
						#if defined(UNITY_SINGLE_PASS_STEREO) || defined(STEREO_INSTANCING_ON) || defined(STEREO_MULTIVIEW_ON)
							if (unity_StereoEyeIndex > 0)
							{
								input.x -= 0.5;
								input.x += offset;
							}
							input.x *=2;
						#endif
						return input;
		}


		float4 GammaCorrection28( float4 input, float GammaValue )
		{
			float4 clr = input;
			clr = log2(clr);
			clr *= GammaValue;
			clr = exp2(clr);
			return clr;
		}


		float3 debrisSlice120( half4 CutPlane, float3 SlicePos, float3 localpos, float3 TransformOffset, float SliceEdge )
		{
			return slice(CutPlane, SlicePos, localpos, TransformOffset, SliceEdge);
		}


		void vertexDataFunc( inout appdata_full v, out Input o )
		{
			UNITY_INITIALIZE_OUTPUT( Input, o );
			float3 ase_vertex3Pos = v.vertex.xyz;
			#ifdef QUEST_CUTOUT
				float3 staticSwitch178 = ( ( 1.0 - _Cutout ) * ase_vertex3Pos );
			#else
				float3 staticSwitch178 = ase_vertex3Pos;
			#endif
			float3 Vertex181 = staticSwitch178;
			#ifdef ENABLE_CENTER_CUTOUT_GLOBAL
				float3 staticSwitch194 = ( Vertex181 * float3( 0,0,0 ) );
			#else
				float3 staticSwitch194 = Vertex181;
			#endif
			v.vertex.xyz = staticSwitch194;
			v.vertex.w = 1;
			o.eyeDepth = -UnityObjectToViewPos( v.vertex.xyz ).z;
		}

		void surf( Input i , inout SurfaceOutputStandard o )
		{
			float clampResult44 = clamp( ( ( ( i.eyeDepth * _CustomFogAttenuation ) - ( _FogOffset + _CustomFogOffset ) ) / _FogScale ) , 0.0 , 1.0 );
			float FogValue46 = clampResult44;
			o.Albedo = ( _Color * _Intensity * ( 1.0 - FogValue46 ) ).rgb;
			float4 Color16 = _Color;
			float3 ase_worldPos = i.worldPos;
			float3 ase_worldViewDir = normalize( UnityWorldSpaceViewDir( ase_worldPos ) );
			float3 ase_worldNormal = i.worldNormal;
			float fresnelNdotV8 = dot( ase_worldNormal, ase_worldViewDir );
			float fresnelNode8 = ( 0.0 + _RimScale * pow( 1.0 - fresnelNdotV8, _RimPower ) );
			float switchResult167 = (((i.ASEVFace>0)?(fresnelNode8):(0.2)));
			float RimFresnel11 = switchResult167;
			float4 CutPlane127 = _CutPlane;
			float3 SlicePos127 = _SlicePos;
			float3 ase_vertex3Pos = mul( unity_WorldToObject, float4( i.worldPos , 1 ) );
			float3 localpos127 = ase_vertex3Pos;
			float3 TransformOffset127 = _TransformOffset;
			float SliceEdge127 = ( _CutPlane.w - _SliceEdge );
			float3 localdebrisSliceGlow127 = debrisSliceGlow127( CutPlane127 , SlicePos127 , localpos127 , TransformOffset127 , SliceEdge127 );
			float3 Glow_DebrisSlice136 = (( _UseGlowEdge )?( ( 1.0 - localdebrisSliceGlow127 ) ):( float3( 1,1,1 ) ));
			float4 transform83 = mul(unity_ObjectToWorld,float4( ase_vertex3Pos , 0.0 ));
			float CutoutTexture89 = tex3D( _CutoutTex, ( ( transform83 + float4( 0,0,0,0 ) + _CutoutTexOffset ) * _CutoutTexScale ).xyz ).a;
			#ifdef QUEST_CUTOUT
				float3 staticSwitch173 = Glow_DebrisSlice136;
			#else
				float3 staticSwitch173 = ( Glow_DebrisSlice136 * step( _Cutout , CutoutTexture89 ) );
			#endif
			float3 Glow_Cutout102 = ( 1.0 - staticSwitch173 );
			float4 temp_cast_4 = 1;
			#ifdef MAIN_EFFECT_ENABLED
				float4 staticSwitch171 = Color16;
			#else
				float4 staticSwitch171 = temp_cast_4;
			#endif
			float4 FinalEmission108 = ( ( Color16 * _RimIntensity * RimFresnel11 * _Intensity * float4( ( 1.0 - Glow_Cutout102 ) , 0.0 ) ) + ( staticSwitch171 * float4( Glow_Cutout102 , 0.0 ) ) );
			float4 ase_screenPos = float4( i.screenPos.xyz , i.screenPos.w + 0.00000000001 );
			float4 ase_screenPosNorm = ase_screenPos / ase_screenPos.w;
			ase_screenPosNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? ase_screenPosNorm.z : ase_screenPosNorm.z * 0.5 + 0.5;
			float2 input26 = ase_screenPosNorm.xy;
			float offset26 = _StereoCameraEyeOffset;
			float2 localUVCorrection26 = UVCorrection26( input26 , offset26 );
			float4 input28 = ( ( _CustomFogColorMultiplier * _CustomFogColor ) + tex2D( _BloomPrePassTexture, localUVCorrection26 ) );
			float GammaValue28 = _CustomFogGammaCorrection;
			float4 localGammaCorrection28 = GammaCorrection28( input28 , GammaValue28 );
			float4 gameBPPT47 = localGammaCorrection28;
			o.Emission = ( ( ( FinalEmission108 * ( 1.0 - FogValue46 ) ) + ( gameBPPT47 * FogValue46 ) ) + ( 0 * _CullMode ) ).rgb;
			float Metallic73 = ( _Metallic * ( 1.0 - FogValue46 ) * ( 1.0 - RimFresnel11 ) );
			o.Metallic = Metallic73;
			float Smoothness13 = ( ( 1.0 - FogValue46 ) * ( _Smoothness * ( 1.0 - switchResult167 ) ) );
			o.Smoothness = Smoothness13;
			float fresnelNdotV189 = dot( ase_worldNormal, ase_worldViewDir );
			float fresnelNode189 = ( 0.0 + 1.0 * pow( 1.0 - fresnelNdotV189, 1.0 ) );
			float switchResult188 = (((i.ASEVFace>0)?(( 1.0 - fresnelNode189 )):(0.0)));
			o.Occlusion = switchResult188;
			o.Alpha = Glow_Cutout102.x;
			float edgeGlow129 = _SliceEdge;
			float4 CutPlane120 = _CutPlane;
			float3 SlicePos120 = _SlicePos;
			float3 localpos120 = ase_vertex3Pos;
			float3 TransformOffset120 = _TransformOffset;
			float SliceEdge120 = _CutPlane.w;
			float3 localdebrisSlice120 = debrisSlice120( CutPlane120 , SlicePos120 , localpos120 , TransformOffset120 , SliceEdge120 );
			float3 DebrisSlice135 = (( _EnablePlaneCut )?( ( 1.0 - localdebrisSlice120 ) ):( float3( 1,1,1 ) ));
			#ifdef QUEST_CUTOUT
				float3 staticSwitch177 = DebrisSlice135;
			#else
				float3 staticSwitch177 = ( step( _Cutout , ( edgeGlow129 + CutoutTexture89 ) ) * DebrisSlice135 );
			#endif
			float3 Cutout94 = staticSwitch177;
			clip( Cutout94.x - _Cutoff );
		}

		ENDCG
	}
	CustomEditor "ASEMaterialInspector"
}
/*ASEBEGIN
Version=18935
0;6;1920;1005;-604.8191;617.4068;1;True;False
Node;AmplifyShaderEditor.CommentaryNode;90;-2296.284,211.3445;Inherit;False;1353.355;448.8643;CutoutTexture;8;79;80;81;82;83;88;84;89;;1,1,1,1;0;0
Node;AmplifyShaderEditor.PosVertexDataNode;84;-2246.283,275.729;Inherit;False;0;0;5;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.CommentaryNode;165;-2337.379,1801.901;Inherit;False;1391.652;810.583;Debris;15;130;122;124;162;125;123;127;164;160;120;163;129;159;135;136;;1,1,1,1;0;0
Node;AmplifyShaderEditor.ObjectToWorldTransfNode;83;-2054.698,261.3443;Inherit;False;1;0;FLOAT4;0,0,0,1;False;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.Vector4Node;88;-2107.673,448.2083;Inherit;False;Global;_CutoutTexOffset;_CutoutTexOffset;21;0;Create;True;0;0;0;False;0;False;0,0,0,0;0,0,0,0;0;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.Vector4Node;122;-2275.444,1865.791;Inherit;False;Property;_CutPlane;_CutPlane;18;1;[Header];Create;True;1;Cut Plane;0;0;False;0;False;0,0,0,0;0,0,0,0;0;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;130;-2252.496,2486.485;Inherit;False;Property;_SliceEdge;Slice Edge;17;0;Create;True;0;0;0;False;0;False;0;0.03;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.PosVertexDataNode;125;-2273.379,2188.643;Inherit;False;0;0;5;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;82;-1910.698,471.3439;Inherit;False;Property;_CutoutTexScale;Cutout Texture Scale;9;1;[Header];Create;False;1;Cutout;0;0;False;0;False;0;0.2;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.Vector3Node;123;-2251.379,2042.641;Half;False;Property;_SlicePos;_SlicePos;15;1;[HideInInspector];Create;True;0;0;0;False;0;False;0,0,0;0,0,0;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.SimpleSubtractOpNode;162;-2073.224,2147.02;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;81;-1814.698,375.3443;Inherit;False;3;3;0;FLOAT4;0,0,0,0;False;1;FLOAT4;0,0,0,0;False;2;FLOAT4;0,0,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.Vector3Node;124;-2287.379,2325.644;Half;False;Property;_TransformOffset;_TransformOffset;16;1;[HideInInspector];Create;True;0;0;0;False;0;False;0,0,0;0,0,0;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.CustomExpressionNode;127;-1903.9,2025.429;Inherit;False;return slice(CutPlane, SlicePos, localpos, TransformOffset, SliceEdge)@;3;Create;5;True;CutPlane;FLOAT4;0,0,0,0;In;;Half;False;True;SlicePos;FLOAT3;0,0,0;In;;Inherit;False;True;localpos;FLOAT3;0,0,0;In;;Inherit;False;True;TransformOffset;FLOAT3;0,0,0;In;;Inherit;False;True;SliceEdge;FLOAT;0;In;;Inherit;False;debrisSliceGlow;True;False;0;;False;5;0;FLOAT4;0,0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT3;0,0,0;False;4;FLOAT;0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;80;-1613.698,432.3442;Inherit;False;2;2;0;FLOAT4;0,0,0,0;False;1;FLOAT;0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.OneMinusNode;164;-1604.261,2036.485;Inherit;False;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SamplerNode;79;-1453.699,384.3443;Inherit;True;Global;_CutoutTex;_CutoutTex;14;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;LockedToTexture3D;False;Object;-1;Auto;Texture3D;8;0;SAMPLER3D;;False;1;FLOAT3;0,0,0;False;2;FLOAT;0;False;3;FLOAT3;0,0,0;False;4;FLOAT3;0,0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.CommentaryNode;182;-2335.196,671.4991;Inherit;False;1393.901;589.828;Dissolve And Debris Cutout;20;91;93;151;117;156;173;118;102;131;100;153;92;155;177;94;179;180;178;181;184;;1,1,1,1;0;0
Node;AmplifyShaderEditor.ToggleSwitchNode;160;-1398.575,2020.902;Inherit;False;Property;_UseGlowEdge;Use Glow Edge;20;0;Create;True;0;0;0;False;0;False;0;False;2;0;FLOAT3;1,1,1;False;1;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;89;-1151.929,382.4227;Inherit;False;CutoutTexture;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;91;-2285.196,963.184;Inherit;False;89;CutoutTexture;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;136;-1182.727,2024.484;Inherit;False;Glow_DebrisSlice;-1;True;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RangedFloatNode;93;-2233.897,796.4844;Inherit;False;Property;_Cutout;Cutout;10;0;Create;True;0;0;0;False;0;False;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.StepOpNode;117;-1906.55,794.0701;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;151;-1992.491,721.4991;Inherit;False;136;Glow_DebrisSlice;1;0;OBJECT;;False;1;FLOAT3;0
Node;AmplifyShaderEditor.CommentaryNode;22;-927.8,216.5998;Inherit;False;1218.61;383.0226;Smoothness;12;9;10;8;4;15;11;12;13;76;77;78;167;;1,1,1,1;0;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;156;-1762.537,790.596;Inherit;False;2;2;0;FLOAT3;0,0,0;False;1;FLOAT;0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RangedFloatNode;9;-879.8,392.5998;Inherit;False;Property;_RimScale;Rim Scale;7;0;Create;True;0;0;0;False;0;False;1;2;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;45;-928,1248;Inherit;False;1058.964;406;Dumb Fog Implementation;10;35;36;37;38;39;40;41;42;43;44;;1,1,1,1;0;0
Node;AmplifyShaderEditor.RangedFloatNode;10;-863.8,472.5998;Inherit;False;Property;_RimPower;Rim Power;8;0;Create;True;0;0;0;False;0;False;1;2;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.StaticSwitch;173;-1563.952,781.5764;Inherit;False;Property;_QuestCutout;Quest Cutout;20;0;Create;True;0;0;0;False;0;False;0;0;0;False;QUEST_CUTOUT;Toggle;2;Key0;Key1;Create;False;False;All;9;1;FLOAT3;0,0,0;False;0;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT3;0,0,0;False;4;FLOAT3;0,0,0;False;5;FLOAT3;0,0,0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RangedFloatNode;37;-864,1392;Inherit;False;Global;_CustomFogAttenuation;_CustomFogAttenuation;7;0;Create;True;0;0;0;False;0;False;0;0.03;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;36;-848,1552;Inherit;False;Global;_CustomFogOffset;_CustomFogOffset;7;0;Create;True;0;0;0;False;0;False;0;1.5;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;34;-928,608;Inherit;False;1291.385;621.1249;BloomPrePass;10;25;28;29;31;30;32;26;27;33;75;;1,1,1,1;0;0
Node;AmplifyShaderEditor.RangedFloatNode;35;-784,1472;Inherit;False;Property;_FogOffset;Fog Offset;5;0;Create;True;0;0;0;False;0;False;0;-0.61;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SurfaceDepthNode;38;-864,1312;Inherit;False;0;1;0;FLOAT3;0,0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.OneMinusNode;118;-1326.404,802.0706;Inherit;False;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.FresnelNode;8;-671.8,360.5998;Inherit;False;Standard;TangentNormal;ViewDir;False;False;5;0;FLOAT3;0,0,1;False;4;FLOAT3;0,0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;5;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;1;279.8004,-674.3003;Inherit;False;Property;_Color;Color;0;1;[Header];Create;True;1;Coloring;0;0;False;0;False;1,1,1,1;1,0,0,1;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;75;-890.871,1111.159;Inherit;False;Global;_StereoCameraEyeOffset;_StereoCameraEyeOffset;7;0;Create;True;0;0;0;False;0;False;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;16;528.0543,-724.02;Inherit;False;Color;-1;True;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;39;-544,1328;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;40;-576,1440;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;102;-1165.295,787.6105;Inherit;False;Glow_Cutout;-1;True;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.ScreenPosInputsNode;27;-880,928;Float;True;0;False;0;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.CommentaryNode;145;-2138.49,1277.83;Inherit;False;1186.849;517.856;Emission;11;113;112;109;106;107;111;110;108;171;172;193;;1,1,1,1;0;0
Node;AmplifyShaderEditor.SwitchByFaceNode;167;-411.821,418.2132;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0.2;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;109;-2138.49,1322.83;Inherit;False;16;Color;1;0;OBJECT;;False;1;COLOR;0
Node;AmplifyShaderEditor.Vector4Node;31;-416,752;Inherit;False;Global;_CustomFogColor;_CustomFogColor;13;0;Create;True;0;0;0;False;0;False;0,0,0,0;1,0,0,0;0;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.GetLocalVarNode;113;-2213.49,1593.83;Inherit;False;102;Glow_Cutout;1;0;OBJECT;;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;11;-193.8,428.5998;Inherit;False;RimFresnel;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;41;-384,1440;Inherit;False;Property;_FogScale;Fog Scale;4;0;Create;True;0;0;0;False;0;False;0;0.7;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;33;-480,656;Inherit;False;Global;_CustomFogColorMultiplier;_CustomFogColorMultiplier;13;0;Create;True;0;0;0;False;0;False;0;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.IntNode;172;-2090.49,1693.83;Inherit;False;Constant;_One;One;20;0;Create;True;0;0;0;False;0;False;1;0;False;0;1;INT;0
Node;AmplifyShaderEditor.CustomExpressionNode;26;-624,927;Inherit;False;			#ifdef UNITY_UV_STARTS_AT_TOP$			#else$				input.y = 1 - input.y@$			#endif$			#if defined(UNITY_SINGLE_PASS_STEREO) || defined(STEREO_INSTANCING_ON) || defined(STEREO_MULTIVIEW_ON)$$				if (unity_StereoEyeIndex > 0)$				{$					input.x -= 0.5@$					input.x += offset@$				}$				input.x *=2@$			#endif$			return input@;2;Create;2;True;input;FLOAT2;0,0;In;;Inherit;False;True;offset;FLOAT;0;In;;Inherit;False;UV Correction;True;False;0;;False;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;42;-400,1328;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.CustomExpressionNode;120;-1908.198,1853.673;Inherit;False;return slice(CutPlane, SlicePos, localpos, TransformOffset, SliceEdge)@;3;Create;5;True;CutPlane;FLOAT4;0,0,0,0;In;;Half;False;True;SlicePos;FLOAT3;0,0,0;In;;Inherit;False;True;localpos;FLOAT3;0,0,0;In;;Inherit;False;True;TransformOffset;FLOAT3;0,0,0;In;;Inherit;False;True;SliceEdge;FLOAT;0;In;;Inherit;False;debrisSlice;True;False;0;;False;5;0;FLOAT4;0,0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT3;0,0,0;False;4;FLOAT;0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.GetLocalVarNode;107;-2149.49,1486.83;Inherit;False;11;RimFresnel;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.StaticSwitch;171;-1923.489,1668.83;Inherit;False;Property;_MainEffect;Main Effect;20;0;Create;True;0;0;0;False;0;False;0;0;0;False;MAIN_EFFECT_ENABLED;Toggle;2;Key0;Key1;Create;False;False;All;9;1;COLOR;0,0,0,0;False;0;COLOR;0,0,0,0;False;2;COLOR;0,0,0,0;False;3;COLOR;0,0,0,0;False;4;COLOR;0,0,0,0;False;5;COLOR;0,0,0,0;False;6;COLOR;0,0,0,0;False;7;COLOR;0,0,0,0;False;8;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.OneMinusNode;112;-2018.49,1580.83;Inherit;False;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;30;-192,832;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT4;0,0,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;129;-2074.496,2496.485;Inherit;False;edgeGlow;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;25;-416,928;Inherit;True;Global;_BloomPrePassTexture;_BloomPrePassTexture;11;0;Create;True;0;0;0;False;0;False;-1;None;;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;2;242.8004,-497.3002;Inherit;False;Property;_Intensity;Intensity;1;0;Create;True;0;0;0;False;0;False;0;0.25;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;106;-2124.49,1399.83;Inherit;False;Property;_RimIntensity;Rim Intensity;6;1;[Header];Create;True;1;Rim Fresnel;0;0;False;0;False;0;0.25;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleDivideOpNode;43;-208,1360;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.OneMinusNode;163;-1608.261,1871.486;Inherit;False;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.PosVertexDataNode;179;-2116.122,1077.927;Inherit;False;0;0;5;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.OneMinusNode;184;-1891.932,1079.785;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;32;-368,1120;Inherit;False;Global;_CustomFogGammaCorrection;_CustomFogGammaCorrection;7;0;Create;True;0;0;0;False;0;False;0;2.6;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;131;-2263.485,890.2047;Inherit;False;129;edgeGlow;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;29;-48,960;Inherit;False;2;2;0;FLOAT4;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.ClampOpNode;44;-32,1344;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;193;-1602.222,1357.522;Inherit;False;5;5;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;4;FLOAT3;0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;111;-1642.49,1549.83;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT3;0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.ToggleSwitchNode;159;-1434.575,1851.902;Inherit;False;Property;_EnablePlaneCut;Enable Plane Cut;19;0;Create;True;0;0;0;False;0;False;0;False;2;0;FLOAT3;1,1,1;False;1;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.CommentaryNode;71;-926.7263,1659.901;Inherit;False;673.0939;364.1194;Metallic;6;67;5;66;68;69;97;;1,1,1,1;0;0
Node;AmplifyShaderEditor.CustomExpressionNode;28;112,1040;Inherit;False;float4 clr = input@$clr = log2(clr)@$clr *= GammaValue@$clr = exp2(clr)@$return clr@;4;Create;2;True;input;FLOAT4;0,0,0,0;In;;Inherit;False;True;GammaValue;FLOAT;0;In;;Inherit;False;Gamma Correction;True;False;0;;False;2;0;FLOAT4;0,0,0,0;False;1;FLOAT;0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.SimpleAddOpNode;110;-1370.489,1389.83;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;135;-1220.501,1862.485;Inherit;False;DebrisSlice;-1;True;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SimpleAddOpNode;100;-2078.298,937.6104;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;180;-1737.321,1066.327;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;46;109.9089,1340.969;Inherit;False;FogValue;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;153;-1936.489,996.4983;Inherit;False;135;DebrisSlice;1;0;OBJECT;;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;108;-1178.49,1373.83;Inherit;False;FinalEmission;-1;True;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;50;216.1089,-207.6314;Inherit;False;46;FogValue;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;47;356.9089,1034.969;Inherit;False;gameBPPT;-1;True;1;0;FLOAT4;0,0,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.GetLocalVarNode;67;-873.724,1826.731;Inherit;False;46;FogValue;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;76;-404.4122,514.9722;Inherit;False;46;FogValue;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;97;-872.6027,1900.054;Inherit;False;11;RimFresnel;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.StepOpNode;92;-1906.991,898.7841;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.OneMinusNode;15;-368.8,337.5998;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;4;-585.8,254.5998;Inherit;False;Property;_Smoothness;Smoothness;3;0;Create;True;1;Lighting;0;0;False;0;False;0;1;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.StaticSwitch;178;-1587.321,1005.327;Inherit;False;Property;_Keyword1;Keyword 1;20;0;Create;True;0;0;0;False;0;False;0;0;0;True;;Toggle;2;Key0;Key1;Reference;173;True;True;All;9;1;FLOAT3;0,0,0;False;0;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT3;0,0,0;False;4;FLOAT3;0,0,0;False;5;FLOAT3;0,0,0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.OneMinusNode;78;-198.4122,504.9721;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.OneMinusNode;55;398.4362,-285.4211;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;5;-755.9771,1709.901;Inherit;False;Property;_Metallic;Metallic;2;1;[Header];Create;True;1;Lighting;0;0;False;0;False;0;1;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.OneMinusNode;68;-673.7263,1809.02;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;155;-1743.029,910.2783;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.OneMinusNode;69;-656.7263,1885.02;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;114;332.1864,-417.8655;Inherit;False;108;FinalEmission;1;0;OBJECT;;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;49;391.1089,-203.6314;Inherit;False;47;gameBPPT;1;0;OBJECT;;False;1;FLOAT4;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;181;-1356.321,995.3272;Inherit;False;Vertex;-1;True;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;12;-208.8,308.5998;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;77;-58.41219,297.9721;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;51;568.4361,-417.4211;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;66;-415.6324,1711.2;Inherit;False;3;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.FresnelNode;189;519.2985,-127.7555;Inherit;False;Standard;WorldNormal;ViewDir;False;False;5;0;FLOAT3;0,0,1;False;4;FLOAT3;0,0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;53;119.0361,-758.6213;Inherit;False;46;FogValue;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.StaticSwitch;177;-1588.321,906.3272;Inherit;False;Property;_Keyword0;Keyword 0;20;0;Create;True;0;0;0;False;0;False;0;0;0;True;;Toggle;2;Key0;Key1;Reference;173;True;True;All;9;1;FLOAT3;0,0,0;False;0;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT3;0,0,0;False;4;FLOAT3;0,0,0;False;5;FLOAT3;0,0,0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.IntNode;187;723.9625,-269.6952;Inherit;False;Property;_CullMode;Cull Mode;13;1;[Enum];Create;True;0;0;1;UnityEngine.Rendering.CullMode;False;0;False;0;2;False;0;1;INT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;57;576.436,-298.4211;Inherit;False;2;2;0;FLOAT4;0,0,0,0;False;1;FLOAT;0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.GetLocalVarNode;183;1114.123,61.28452;Inherit;False;181;Vertex;1;0;OBJECT;;False;1;FLOAT3;0
Node;AmplifyShaderEditor.OneMinusNode;190;789.2985,-142.7555;Inherit;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;73;-266.7045,1711.699;Inherit;False;Metallic;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;13;85.2,302.5998;Inherit;False;Smoothness;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.OneMinusNode;54;313.0365,-751.6213;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;94;-1356.476,896.585;Inherit;False;Cutout;-1;True;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;186;958.1444,-327.2129;Inherit;False;2;2;0;INT;0;False;1;INT;0;False;1;INT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;195;1265.319,106.5932;Inherit;False;2;2;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SimpleAddOpNode;58;732.4359,-405.4211;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT4;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.StaticSwitch;194;1468.319,42.59323;Inherit;False;Property;_CenterCutout;Center Cutout;20;0;Create;True;0;0;0;False;0;False;0;0;0;False;ENABLE_CENTER_CUTOUT_GLOBAL;Toggle;2;Key0;Key1;Create;False;False;All;9;1;FLOAT3;0,0,0;False;0;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT3;0,0,0;False;4;FLOAT3;0,0,0;False;5;FLOAT3;0,0,0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.GetLocalVarNode;74;1250.084,-311.303;Inherit;False;73;Metallic;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SwitchByFaceNode;188;1053.467,-168.5715;Inherit;False;2;0;FLOAT;1;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;3;560.8005,-571.3002;Inherit;False;3;3;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;95;1296.511,-53.31277;Inherit;False;94;Cutout;1;0;OBJECT;;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SimpleAddOpNode;185;1241.049,-413.7354;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;INT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;14;1221.885,-218.3156;Inherit;False;13;Smoothness;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;148;1281.842,-133.4715;Inherit;False;102;Glow_Cutout;1;0;OBJECT;;False;1;FLOAT3;0
Node;AmplifyShaderEditor.StandardSurfaceOutputNode;0;1885.277,-439.1613;Float;False;True;-1;7;ASEMaterialInspector;0;0;Standard;Urki/Note;False;False;False;False;True;False;True;True;True;True;False;False;False;True;False;False;False;False;False;False;False;Off;0;False;-1;0;False;-1;False;0;False;-1;0;False;-1;False;0;Custom;0.5;True;False;0;True;Opaque;;AlphaTest;All;18;all;True;True;True;True;0;False;-1;False;0;False;-1;255;False;-1;255;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;False;2;15;10;25;False;0.5;False;0;0;False;-1;0;False;-1;0;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;0;0,0,0,0;VertexOffset;True;False;Cylindrical;False;True;Absolute;0;;12;-1;-1;-1;0;False;0;0;True;187;-1;0;False;-1;1;Include;;True;d7496360a80f03c479a71131bd3ae284;Custom;0;0;False;0.1;False;-1;0;False;-1;False;16;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT;0;False;4;FLOAT;0;False;5;FLOAT;0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT;0;False;9;FLOAT;0;False;10;FLOAT;0;False;13;FLOAT3;0,0,0;False;11;FLOAT3;0,0,0;False;12;FLOAT3;0,0,0;False;14;FLOAT4;0,0,0,0;False;15;FLOAT3;0,0,0;False;0
WireConnection;83;0;84;0
WireConnection;162;0;122;4
WireConnection;162;1;130;0
WireConnection;81;0;83;0
WireConnection;81;2;88;0
WireConnection;127;0;122;0
WireConnection;127;1;123;0
WireConnection;127;2;125;0
WireConnection;127;3;124;0
WireConnection;127;4;162;0
WireConnection;80;0;81;0
WireConnection;80;1;82;0
WireConnection;164;0;127;0
WireConnection;79;1;80;0
WireConnection;160;1;164;0
WireConnection;89;0;79;4
WireConnection;136;0;160;0
WireConnection;117;0;93;0
WireConnection;117;1;91;0
WireConnection;156;0;151;0
WireConnection;156;1;117;0
WireConnection;173;1;156;0
WireConnection;173;0;151;0
WireConnection;118;0;173;0
WireConnection;8;2;9;0
WireConnection;8;3;10;0
WireConnection;16;0;1;0
WireConnection;39;0;38;0
WireConnection;39;1;37;0
WireConnection;40;0;35;0
WireConnection;40;1;36;0
WireConnection;102;0;118;0
WireConnection;167;0;8;0
WireConnection;11;0;167;0
WireConnection;26;0;27;0
WireConnection;26;1;75;0
WireConnection;42;0;39;0
WireConnection;42;1;40;0
WireConnection;120;0;122;0
WireConnection;120;1;123;0
WireConnection;120;2;125;0
WireConnection;120;3;124;0
WireConnection;120;4;122;4
WireConnection;171;1;172;0
WireConnection;171;0;109;0
WireConnection;112;0;113;0
WireConnection;30;0;33;0
WireConnection;30;1;31;0
WireConnection;129;0;130;0
WireConnection;25;1;26;0
WireConnection;43;0;42;0
WireConnection;43;1;41;0
WireConnection;163;0;120;0
WireConnection;184;0;93;0
WireConnection;29;0;30;0
WireConnection;29;1;25;0
WireConnection;44;0;43;0
WireConnection;193;0;109;0
WireConnection;193;1;106;0
WireConnection;193;2;107;0
WireConnection;193;3;2;0
WireConnection;193;4;112;0
WireConnection;111;0;171;0
WireConnection;111;1;113;0
WireConnection;159;1;163;0
WireConnection;28;0;29;0
WireConnection;28;1;32;0
WireConnection;110;0;193;0
WireConnection;110;1;111;0
WireConnection;135;0;159;0
WireConnection;100;0;131;0
WireConnection;100;1;91;0
WireConnection;180;0;184;0
WireConnection;180;1;179;0
WireConnection;46;0;44;0
WireConnection;108;0;110;0
WireConnection;47;0;28;0
WireConnection;92;0;93;0
WireConnection;92;1;100;0
WireConnection;15;0;167;0
WireConnection;178;1;179;0
WireConnection;178;0;180;0
WireConnection;78;0;76;0
WireConnection;55;0;50;0
WireConnection;68;0;67;0
WireConnection;155;0;92;0
WireConnection;155;1;153;0
WireConnection;69;0;97;0
WireConnection;181;0;178;0
WireConnection;12;0;4;0
WireConnection;12;1;15;0
WireConnection;77;0;78;0
WireConnection;77;1;12;0
WireConnection;51;0;114;0
WireConnection;51;1;55;0
WireConnection;66;0;5;0
WireConnection;66;1;68;0
WireConnection;66;2;69;0
WireConnection;177;1;155;0
WireConnection;177;0;153;0
WireConnection;57;0;49;0
WireConnection;57;1;50;0
WireConnection;190;0;189;0
WireConnection;73;0;66;0
WireConnection;13;0;77;0
WireConnection;54;0;53;0
WireConnection;94;0;177;0
WireConnection;186;1;187;0
WireConnection;195;0;183;0
WireConnection;58;0;51;0
WireConnection;58;1;57;0
WireConnection;194;1;183;0
WireConnection;194;0;195;0
WireConnection;188;0;190;0
WireConnection;3;0;1;0
WireConnection;3;1;2;0
WireConnection;3;2;54;0
WireConnection;185;0;58;0
WireConnection;185;1;186;0
WireConnection;0;0;3;0
WireConnection;0;2;185;0
WireConnection;0;3;74;0
WireConnection;0;4;14;0
WireConnection;0;5;188;0
WireConnection;0;9;148;0
WireConnection;0;10;95;0
WireConnection;0;11;194;0
ASEEND*/
//CHKSM=2CF7FF8E04698CB3C9185EED7DD509922E74F5B5
