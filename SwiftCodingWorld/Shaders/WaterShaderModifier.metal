// WaterShaderModifier.metal
// SceneKit shaderModifiers용 Metal 코드 조각들

// ========================================
// GEOMETRY MODIFIER - 정점 변형 (파도)
// ========================================
// Entry point: SCNShaderModifierEntryPointGeometry
/*
 float2 uv = _geometry.texcoords[0];
 float time = scn_frame.time;
 
 // Gerstner 파도 효과
 float wave1 = sin(uv.x * 8.0 + time * 2.0) * 0.03;
 float wave2 = sin(uv.y * 6.0 + time * 1.5) * 0.02;
 float wave3 = sin((uv.x + uv.y) * 4.0 + time * 1.8) * 0.015;
 
 _geometry.position.y += wave1 + wave2 + wave3;
 
 // 노말 업데이트
 float3 tangent = float3(1.0, cos(uv.x * 8.0 + time * 2.0) * 0.24, 0.0);
 float3 bitangent = float3(0.0, cos(uv.y * 6.0 + time * 1.5) * 0.12, 1.0);
 _geometry.normal = normalize(cross(bitangent, tangent));
*/

// ========================================
// SURFACE MODIFIER - 표면 색상/반사
// ========================================
// Entry point: SCNShaderModifierEntryPointSurface
/*
 float time = scn_frame.time;
 float2 uv = _surface.diffuseTexcoord;
 
 // Fresnel 효과 (가장자리가 더 반사됨)
 float3 viewDir = normalize(scn_frame.viewTransform[3].xyz - _surface.position);
 float fresnel = pow(1.0 - max(dot(_surface.normal, viewDir), 0.0), 3.0);
 
 // 물 색상
 float3 deepColor = float3(0.05, 0.2, 0.4);
 float3 shallowColor = float3(0.1, 0.5, 0.7);
 float3 waterColor = mix(deepColor, shallowColor, fresnel);
 
 // 하이라이트
 float3 lightDir = normalize(float3(0.5, 1.0, 0.3));
 float spec = pow(max(dot(reflect(-lightDir, _surface.normal), viewDir), 0.0), 64.0);
 
 // 거품 노이즈
 float foam = fract(sin(dot(uv * 10.0 + time * 0.5, float2(12.9898, 78.233))) * 43758.5453);
 foam = smoothstep(0.7, 0.9, foam) * 0.3;
 
 _surface.diffuse.rgb = waterColor + spec * 0.4 + foam;
 _surface.transparent = float4(0.0, 0.0, 0.0, mix(0.3, 0.1, fresnel));
*/

// ========================================
// FRAGMENT MODIFIER - 최종 색상 조정
// ========================================
// Entry point: SCNShaderModifierEntryPointFragment
/*
 // 색상 보정
 _output.color.rgb = pow(_output.color.rgb, float3(1.0/2.2)); // 감마 보정
*/
