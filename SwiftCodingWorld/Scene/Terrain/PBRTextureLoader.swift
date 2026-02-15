import SceneKit
import AppKit

/// PBR (Physically Based Rendering) 텍스처 로딩 및 캐싱 관리
class PBRTextureLoader {

    // MARK: - Texture Set

    /// PBR 텍스처 세트
    struct PBRTextureSet {
        var color: NSImage?
        var normal: NSImage?
        var roughness: NSImage?
        var metalness: NSImage?
        var ao: NSImage?
    }

    // MARK: - Cache

    private var textureCache: [String: NSImage] = [:]
    private var pbrTextureCache: [String: PBRTextureSet] = [:]

    // MARK: - Singleton

    static let shared = PBRTextureLoader()

    private init() {}

    // MARK: - Public Methods

    /// PBR 텍스처 세트 로딩 (캐시 지원)
    func loadPBRTextureSet(named name: String) -> PBRTextureSet {
        // 캐시 확인
        if let cached = pbrTextureCache[name] {
            return cached
        }

        var textureSet = PBRTextureSet()
        let prefix = name.lowercased()

        // 번들에서 텍스처 로딩
        // 파일명 형식: {material}-{type}.png (예: stone-color.png)
        textureSet.color = loadTextureFromBundle(named: "\(prefix)-color")
        textureSet.normal = loadTextureFromBundle(named: "\(prefix)-normal")
        textureSet.roughness = loadTextureFromBundle(named: "\(prefix)-roughness")
        textureSet.metalness = loadTextureFromBundle(named: "\(prefix)-metalness")
        textureSet.ao = loadTextureFromBundle(named: "\(prefix)-ao")

        // 캐시에 저장
        pbrTextureCache[name] = textureSet

        print("📦 Loaded PBR textures for '\(name)': color=\(textureSet.color != nil), normal=\(textureSet.normal != nil), roughness=\(textureSet.roughness != nil)")

        return textureSet
    }

    /// PBR 텍스처 기반 재질 생성
    func createPBRMaterial(for groundType: GroundType) -> SCNMaterial {
        let material = SCNMaterial()
        material.lightingModel = .physicallyBased

        guard let textureName = groundType.pbrTextureName else {
            material.diffuse.contents = groundType.color
            return material
        }

        let textureSet = loadPBRTextureSet(named: textureName)

        // Color (Diffuse/Albedo)
        if let colorTex = textureSet.color {
            material.diffuse.contents = colorTex
            material.diffuse.wrapS = .repeat
            material.diffuse.wrapT = .repeat
            // 타일링을 위한 스케일 (작은 타일에 텍스처가 잘 보이도록)
            material.diffuse.contentsTransform = SCNMatrix4MakeScale(2, 2, 1)
        } else {
            material.diffuse.contents = groundType.color
        }

        // Normal Map (입체감)
        if let normalTex = textureSet.normal {
            material.normal.contents = normalTex
            material.normal.wrapS = .repeat
            material.normal.wrapT = .repeat
            material.normal.contentsTransform = SCNMatrix4MakeScale(2, 2, 1)
            material.normal.intensity = 1.0
        }

        // Roughness (표면 거칠기)
        if let roughnessTex = textureSet.roughness {
            material.roughness.contents = roughnessTex
            material.roughness.wrapS = .repeat
            material.roughness.wrapT = .repeat
            material.roughness.contentsTransform = SCNMatrix4MakeScale(2, 2, 1)
        } else {
            // 기본값 설정
            switch groundType {
            case .metalTile:
                material.roughness.contents = 0.25  // 금속은 매끈
            case .leatherTile:
                material.roughness.contents = 0.65  // 가죽은 약간 거침
            case .stonePBR:
                material.roughness.contents = 0.7   // 돌은 거침
            case .woodPBR:
                material.roughness.contents = 0.55  // 나무는 중간
            default:
                material.roughness.contents = 0.5
            }
        }

        // Metalness (금속성)
        if let metalnessTex = textureSet.metalness {
            material.metalness.contents = metalnessTex
            material.metalness.wrapS = .repeat
            material.metalness.wrapT = .repeat
            material.metalness.contentsTransform = SCNMatrix4MakeScale(2, 2, 1)
        } else {
            // 기본값 설정
            switch groundType {
            case .metalTile:
                material.metalness.contents = 0.9   // 금속은 높음
            case .leatherTile:
                material.metalness.contents = 0.0   // 가죽은 비금속
            case .stonePBR:
                material.metalness.contents = 0.05  // 돌은 약간
            case .woodPBR:
                material.metalness.contents = 0.0   // 나무는 비금속
            default:
                material.metalness.contents = 0.0
            }
        }

        // AO (Ambient Occlusion - 주변광 차폐)
        if let aoTex = textureSet.ao {
            material.ambientOcclusion.contents = aoTex
            material.ambientOcclusion.wrapS = .repeat
            material.ambientOcclusion.wrapT = .repeat
            material.ambientOcclusion.contentsTransform = SCNMatrix4MakeScale(2, 2, 1)
        }

        return material
    }

    // MARK: - Private Methods

    /// 번들에서 텍스처 이미지 로딩
    private func loadTextureFromBundle(named name: String) -> NSImage? {
        // 1. 먼저 번들에서 찾기
        if let url = Bundle.main.url(forResource: name, withExtension: "png") {
            return NSImage(contentsOf: url)
        }

        // 2. Textures 서브디렉토리에서 찾기
        if let url = Bundle.main.url(forResource: name, withExtension: "png", subdirectory: "Textures") {
            return NSImage(contentsOf: url)
        }

        // 3. jpg 확장자 시도
        if let url = Bundle.main.url(forResource: name, withExtension: "jpg") {
            return NSImage(contentsOf: url)
        }

        return nil
    }
}
