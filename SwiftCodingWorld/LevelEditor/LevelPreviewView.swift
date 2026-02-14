import SwiftUI
import SceneKit
import Combine

// MARK: - Level Preview View
struct LevelPreviewView: View {
    @ObservedObject var viewModel: LevelEditorViewModel
    @StateObject private var previewManager = PreviewSceneManager()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("3D 미리보기")
                    .font(.system(size: 13, weight: .medium))
                Spacer()

                Button(action: {
                    previewManager.rebuild(from: viewModel)
                }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 12))
                }
                .buttonStyle(.borderless)
                .help("미리보기 새로고침")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(nsColor: .controlBackgroundColor))

            SceneView(
                scene: previewManager.scene,
                options: [.allowsCameraControl, .autoenablesDefaultLighting]
            )
            .background(Color(red: 0.75, green: 0.88, blue: 0.95))
        }
        .cornerRadius(8)
        .onAppear {
            previewManager.rebuild(from: viewModel)
        }
        .onReceive(viewModel.previewUpdatePublisher) { _ in
            previewManager.rebuild(from: viewModel)
        }
    }
}

// MARK: - Preview Scene Manager
class PreviewSceneManager: ObservableObject {
    let scene = SCNScene()

    private let tileSize: Float = 1.0
    private let tileHeight: Float = 0.3

    func rebuild(from viewModel: LevelEditorViewModel) {
        // Clear existing nodes
        scene.rootNode.childNodes.forEach { $0.removeFromParentNode() }

        // Background
        scene.background.contents = NSColor(red: 0.75, green: 0.88, blue: 0.95, alpha: 1.0)

        setupCamera(width: viewModel.width, depth: viewModel.depth)
        setupLighting()
        setupWater(width: viewModel.width, depth: viewModel.depth)
        setupTiles(viewModel: viewModel)
        setupGems(viewModel: viewModel)
        setupSwitches(viewModel: viewModel)
        setupCharacter(viewModel: viewModel)
    }

    private func setupCamera(width: Int, depth: Int) {
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.usesOrthographicProjection = true
        cameraNode.camera?.orthographicScale = Double(max(width, depth)) * 0.9
        cameraNode.camera?.zNear = 0.1
        cameraNode.camera?.zFar = 100

        let distance: Float = 12.0
        cameraNode.position = SCNVector3(distance * 0.7, distance * 0.8, distance * 0.7)
        cameraNode.look(at: SCNVector3(Float(width) / 2.0, 0, Float(depth) / 2.0))
        scene.rootNode.addChildNode(cameraNode)
    }

    private func setupLighting() {
        let sunNode = SCNNode()
        sunNode.light = SCNLight()
        sunNode.light?.type = .directional
        sunNode.light?.intensity = 1000
        sunNode.light?.castsShadow = true
        sunNode.eulerAngles = SCNVector3(-Float.pi / 3, Float.pi / 4, 0)
        scene.rootNode.addChildNode(sunNode)

        let ambientNode = SCNNode()
        ambientNode.light = SCNLight()
        ambientNode.light?.type = .ambient
        ambientNode.light?.intensity = 500
        scene.rootNode.addChildNode(ambientNode)
    }

    private func setupWater(width: Int, depth: Int) {
        let waterGeometry = SCNPlane(width: 30, height: 30)
        let waterMaterial = SCNMaterial()
        waterMaterial.diffuse.contents = NSColor(red: 0.15, green: 0.45, blue: 0.75, alpha: 0.85)
        waterMaterial.transparency = 0.85
        waterMaterial.isDoubleSided = true
        waterGeometry.materials = [waterMaterial]

        let waterNode = SCNNode(geometry: waterGeometry)
        waterNode.eulerAngles.x = -.pi / 2
        waterNode.position = SCNVector3(Float(width) / 2.0, -0.5, Float(depth) / 2.0)
        scene.rootNode.addChildNode(waterNode)
    }

    private func setupTiles(viewModel: LevelEditorViewModel) {
        for z in 0..<viewModel.depth {
            for x in 0..<viewModel.width {
                guard viewModel.tiles[z][x] != .empty else { continue }
                let height = viewModel.heights[z][x]
                let baseHeight = tileHeight + Float(height) * tileHeight

                let box = SCNBox(
                    width: CGFloat(tileSize * 0.95),
                    height: CGFloat(baseHeight),
                    length: CGFloat(tileSize * 0.95),
                    chamferRadius: 0.02
                )

                let topMaterial = SCNMaterial()
                topMaterial.diffuse.contents = NSColor(red: 0.85, green: 0.78, blue: 0.65, alpha: 1.0)
                let sideMaterial = SCNMaterial()
                sideMaterial.diffuse.contents = NSColor(red: 0.72, green: 0.62, blue: 0.48, alpha: 1.0)
                let bottomMaterial = SCNMaterial()
                bottomMaterial.diffuse.contents = NSColor(red: 0.55, green: 0.45, blue: 0.35, alpha: 1.0)
                box.materials = [sideMaterial, sideMaterial, sideMaterial, sideMaterial, topMaterial, bottomMaterial]

                let tileNode = SCNNode(geometry: box)
                tileNode.position = worldPosition(x: x, z: z, y: baseHeight / 2 - 0.05)
                scene.rootNode.addChildNode(tileNode)
            }
        }
    }

    private func setupGems(viewModel: LevelEditorViewModel) {
        for gem in viewModel.gems {
            let container = SCNNode()
            let topPyramid = SCNPyramid(width: 0.2, height: 0.15, length: 0.2)
            let gemMaterial = SCNMaterial()
            gemMaterial.diffuse.contents = NSColor(red: 0.9, green: 0.2, blue: 0.3, alpha: 1.0)
            gemMaterial.specular.contents = NSColor.white
            gemMaterial.transparency = 0.8
            topPyramid.materials = [gemMaterial]

            let topNode = SCNNode(geometry: topPyramid)
            topNode.position = SCNVector3(0, 0.05, 0)
            container.addChildNode(topNode)

            let bottomPyramid = SCNPyramid(width: 0.2, height: 0.1, length: 0.2)
            bottomPyramid.materials = [gemMaterial]
            let bottomNode = SCNNode(geometry: bottomPyramid)
            bottomNode.eulerAngles.z = .pi
            bottomNode.position = SCNVector3(0, 0.05, 0)
            container.addChildNode(bottomNode)

            container.position = worldPosition(x: gem.x, z: gem.z, y: tileHeight + 0.2)

            let hover = SCNAction.sequence([
                SCNAction.moveBy(x: 0, y: 0.1, z: 0, duration: 1.0),
                SCNAction.moveBy(x: 0, y: -0.1, z: 0, duration: 1.0),
            ])
            container.runAction(SCNAction.repeatForever(hover))
            let spin = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 4.0)
            container.runAction(SCNAction.repeatForever(spin))

            scene.rootNode.addChildNode(container)
        }
    }

    private func setupSwitches(viewModel: LevelEditorViewModel) {
        for sw in viewModel.switches {
            let container = SCNNode()

            let base = SCNCylinder(radius: 0.25, height: 0.05)
            let baseMaterial = SCNMaterial()
            baseMaterial.diffuse.contents = NSColor(red: 0.5, green: 0.5, blue: 0.55, alpha: 1.0)
            base.materials = [baseMaterial]
            let baseNode = SCNNode(geometry: base)
            baseNode.position = SCNVector3(0, 0.025, 0)
            container.addChildNode(baseNode)

            let lever = SCNCylinder(radius: 0.03, height: 0.15)
            let leverMaterial = SCNMaterial()
            leverMaterial.diffuse.contents = NSColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)
            lever.materials = [leverMaterial]
            let leverNode = SCNNode(geometry: lever)
            leverNode.position = SCNVector3(0, 0.1, 0)
            container.addChildNode(leverNode)

            let knob = SCNSphere(radius: 0.05)
            let knobMaterial = SCNMaterial()
            knobMaterial.diffuse.contents = NSColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1.0)
            knob.materials = [knobMaterial]
            let knobNode = SCNNode(geometry: knob)
            knobNode.position = SCNVector3(0, 0.18, 0)
            container.addChildNode(knobNode)

            container.position = worldPosition(x: sw.x, z: sw.z, y: tileHeight + 0.01)
            scene.rootNode.addChildNode(container)
        }
    }

    private func setupCharacter(viewModel: LevelEditorViewModel) {
        // Only show if character position is on a ground tile
        guard viewModel.startX < viewModel.width,
              viewModel.startZ < viewModel.depth,
              viewModel.tiles[viewModel.startZ][viewModel.startX] != .empty else { return }

        let container = SCNNode()

        // Body
        let body = SCNBox(width: 0.3, height: 0.35, length: 0.25, chamferRadius: 0.08)
        let bodyMaterial = SCNMaterial()
        bodyMaterial.diffuse.contents = NSColor(red: 0.3, green: 0.7, blue: 0.95, alpha: 1.0)
        body.materials = [bodyMaterial]
        let bodyNode = SCNNode(geometry: body)
        container.addChildNode(bodyNode)

        // Eyes
        let eyeGeometry = SCNSphere(radius: 0.04)
        let eyeMaterial = SCNMaterial()
        eyeMaterial.diffuse.contents = NSColor.white
        eyeGeometry.materials = [eyeMaterial]

        let leftEye = SCNNode(geometry: eyeGeometry)
        leftEye.position = SCNVector3(-0.07, 0.06, 0.12)
        container.addChildNode(leftEye)

        let rightEye = SCNNode(geometry: eyeGeometry)
        rightEye.position = SCNVector3(0.07, 0.06, 0.12)
        container.addChildNode(rightEye)

        // Antenna tip
        let tip = SCNSphere(radius: 0.035)
        let tipMaterial = SCNMaterial()
        tipMaterial.diffuse.contents = NSColor(red: 0.95, green: 0.3, blue: 0.3, alpha: 1.0)
        tip.materials = [tipMaterial]
        let tipNode = SCNNode(geometry: tip)
        tipNode.position = SCNVector3(0, 0.32, 0)
        container.addChildNode(tipNode)

        container.position = worldPosition(x: viewModel.startX, z: viewModel.startZ, y: tileHeight + 0.22)
        container.eulerAngles.y = viewModel.startDirection.angle

        let bounce = SCNAction.sequence([
            SCNAction.moveBy(x: 0, y: 0.03, z: 0, duration: 0.6),
            SCNAction.moveBy(x: 0, y: -0.03, z: 0, duration: 0.6),
        ])
        container.runAction(SCNAction.repeatForever(bounce))

        scene.rootNode.addChildNode(container)
    }

    private func worldPosition(x: Int, z: Int, y: Float) -> SCNVector3 {
        SCNVector3(
            Float(x) * tileSize + tileSize / 2,
            y,
            Float(z) * tileSize + tileSize / 2
        )
    }
}
