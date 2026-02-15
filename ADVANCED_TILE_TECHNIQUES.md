# 🎨 고급 바닥 타일 제작 기법

## 현재 vs 고급 비교

### 현재 구현 (Procedural Shader)

```glsl
// 간단한 노이즈 기반
float grassNoise = fract(sin(dot(uv * 100.0, ...)) * 43758.5453);
_surface.diffuse.rgb *= 0.9 + grassNoise * 0.2;
```

**결과**: 균일한 랜덤 노이즈

---

### 고급 기법 1: 노멀 맵 시뮬레이션

```glsl
// 풀잎 방향성 추가
float2 uv = _surface.diffuseTexcoord;

// 풀잎 패턴 (수직 스트라이프)
float bladePattern = fract(uv.x * 200.0 + sin(uv.y * 50.0) * 0.3);
bladePattern = smoothstep(0.4, 0.5, bladePattern) * smoothstep(0.6, 0.5, bladePattern);

// 법선 벡터 조작으로 입체감
float3 normalOffset = float3(
    (bladePattern - 0.5) * 0.3,
    1.0,
    sin(uv.y * 100.0) * 0.2
);
_surface.normal = normalize(_surface.normal + normalOffset);

// 조명 계산에 의해 자동으로 음영 생성
```

**효과**: 풀잎이 튀어나온 듯한 입체감

---

### 고급 기법 2: 바람 애니메이션

```glsl
float time = scn_frame.time;
float2 uv = _surface.diffuseTexcoord;

// 바람 웨이브
float windSpeed = 2.0;
float windStrength = 0.02;
float windWave = sin(time * windSpeed + uv.x * 10.0) * windStrength;

// 풀잎 흔들림 (높이에 따라 더 많이)
float3 windOffset = float3(
    windWave * uv.y,  // x축 흔들림
    0.0,
    windWave * 0.5 * uv.y  // z축 흔들림
);

_surface.position += windOffset;
```

**효과**: 풀이 바람에 흔들림

---

### 고급 기법 3: 계절 변화

```glsl
uniform float season; // 0=봄, 1=여름, 2=가을, 3=겨울

float3 springGrass = float3(0.4, 0.7, 0.3);  // 연두
float3 summerGrass = float3(0.25, 0.6, 0.25); // 진한 초록
float3 autumnGrass = float3(0.6, 0.5, 0.2);  // 황갈색
float3 winterGrass = float3(0.8, 0.85, 0.9); // 서리 낀 흰색

float3 grassColor;
if (season < 1.0) {
    grassColor = mix(springGrass, summerGrass, season);
} else if (season < 2.0) {
    grassColor = mix(summerGrass, autumnGrass, season - 1.0);
} else {
    grassColor = mix(autumnGrass, winterGrass, season - 2.0);
}

_surface.diffuse.rgb = grassColor;
```

**효과**: 계절별 자동 색상 변화

---

### 고급 기법 4: 습도/젖은 효과

```glsl
float wetness = 0.5; // 0=건조, 1=완전히 젖음

// 젖은 부분은 어둡고 반짝임
float3 dryColor = float3(0.35, 0.65, 0.3);
float3 wetColor = float3(0.2, 0.45, 0.2);  // 더 어두움

_surface.diffuse.rgb = mix(dryColor, wetColor, wetness);
_surface.roughness = mix(0.9, 0.3, wetness);  // 젖으면 매끄러움
_surface.metalness = wetness * 0.2;  // 약간 반사
```

**효과**: 비 온 뒤 젖은 잔디

---

### 고급 기법 5: 디테일 레이어링

```glsl
// Layer 1: 베이스 색상
float3 baseGrass = float3(0.35, 0.65, 0.3);

// Layer 2: 큰 패치 (밝고 어두운 영역)
float largePatch = fract(sin(dot(floor(uv * 5.0), ...)));
float3 patchColor = baseGrass * (0.8 + largePatch * 0.4);

// Layer 3: 중간 노이즈 (풀 뭉치)
float mediumNoise = fract(sin(dot(uv * 50.0, ...)));
patchColor *= 0.9 + mediumNoise * 0.2;

// Layer 4: 미세 노이즈 (개별 풀잎)
float fineNoise = fract(sin(dot(uv * 200.0, ...)));
patchColor *= 0.95 + fineNoise * 0.1;

// Layer 5: 풀 사이 그림자
float shadowPattern = smoothstep(0.3, 0.5, fract(uv.x * 100.0));
patchColor *= 1.0 - shadowPattern * 0.2;

_surface.diffuse.rgb = patchColor;
```

**효과**: 사진처럼 리얼한 디테일

---

## 🎮 실제 게임 스타일 비교

### 스타일 1: Minecraft (복셀 스타일)
```glsl
// 단순 색상 블록
_surface.diffuse.rgb = float3(0.5, 0.8, 0.3);
// 텍스처 없음, 명확한 경계
```

### 스타일 2: Clash of Clans (저폴리 + 텍스처)
```glsl
// 손그림 느낌의 단순화된 패턴
float cartoon = step(0.5, fract(uv.x * 20.0));
_surface.diffuse.rgb = mix(darkGreen, brightGreen, cartoon);
```

### 스타일 3: Genshin Impact (셀 셰이딩)
```glsl
// 단계별 조명
float lightLevel = floor(dot(_surface.normal, lightDir) * 3.0) / 3.0;
_surface.diffuse.rgb = baseColor * lightLevel;
```

### 스타일 4: Unreal Engine (포토리얼)
```glsl
// PBR + 노멀맵 + 디스플레이스먼트 + AO + 러프니스 맵
// 복잡한 텍스처 조합
```

---

## 💰 리소스 비용 비교

| 방법 | 메모리 | GPU 부하 | 개발 시간 | 품질 |
|------|--------|----------|-----------|------|
| 단색 | 0KB | ★☆☆☆☆ | 1분 | ★☆☆☆☆ |
| 간단한 셰이더 (현재) | 0KB | ★★☆☆☆ | 10분 | ★★★☆☆ |
| 고급 셰이더 | 0KB | ★★★☆☆ | 1시간 | ★★★★☆ |
| 텍스처 이미지 | 1-5MB | ★★☆☆☆ | 30분 | ★★★☆☆ |
| PBR 텍스처 | 5-20MB | ★★★★☆ | 2시간 | ★★★★★ |
| 하이브리드 | 5-20MB | ★★★★★ | 3시간+ | ★★★★★ |

---

## 🚀 추천 접근법

### 교육용 게임 (SwiftCodingWorld)
```
✅ 현재 방식 (간단한 셰이더)
✅ 다양한 변형으로 개념 학습
✅ 빠른 로딩, 낮은 메모리
✅ 코드로 이해 가능
```

### AAA 게임
```
✅ PBR 텍스처 + 복잡한 셰이더
✅ 노멀맵, AO맵, 러프니스맵 등
✅ 디스플레이스먼트 매핑
✅ 실시간 반사/굴절
```

### 모바일 게임
```
✅ 단순한 텍스처 + 가벼운 셰이더
✅ 저해상도 텍스처
✅ 배터리 효율 중요
```

---

## 🎯 SwiftCodingWorld에 적용 가능한 기법

### 1. 즉시 적용 가능 (쉬움)
- ✅ 더 많은 색상 변형
- ✅ 스트라이프/체크 패턴
- ✅ 랜덤 스팟
- ✅ 그라데이션 효과

### 2. 중간 난이도
- 🔶 바람 애니메이션
- 🔶 계절 변화
- 🔶 노멀 맵 시뮬레이션
- 🔶 습도 효과

### 3. 고급 (시간 필요)
- 🔴 PBR 텍스처 파이프라인
- 🔴 실제 이미지 기반 텍스처
- 🔴 디스플레이스먼트 매핑
- 🔴 고급 입자 시스템

---

## 💡 결론

**질문: 다양하고 자연스러운 바닥 타일 만들기 어려운가?**

**답변**: **전혀 어렵지 않습니다!**

### 난이도별 요약

| 레벨 | 방법 | 시간 | 결과 |
|------|------|------|------|
| 초급 | 단색 → 노이즈 추가 | 10분 | ★★★☆☆ |
| 중급 | 패턴 + 그라데이션 | 30분 | ★★★★☆ |
| 고급 | 애니메이션 + 효과 | 2시간 | ★★★★★ |
| 프로 | PBR + 텍스처 | 1일+ | ★★★★★ |

### 현재 SwiftCodingWorld
- ✅ **중급 레벨** 달성
- ✅ 6가지 잔디 변형 구현
- ✅ 코드만으로 생성 (효율적)
- ✅ 확장 가능한 구조

### 더 나아가려면?
1. **더 많은 변형** 추가 (20가지+)
2. **애니메이션** 효과
3. **PBR 텍스처** (선택사항)
4. **계절/날씨** 효과

원하시면 지금 바로 더 고급 효과를 추가해드릴 수 있어요! 🚀

---

**마지막 업데이트**: 2026-02-15
