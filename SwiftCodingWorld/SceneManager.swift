import SceneKit
import SwiftUI

class SceneManager: ObservableObject {
    let scene: SCNScene
    private var world: WorldModel
    
    private var characterNode: SCNNode!
    private var gemNodes: [String: SCNNode] = [:]
    private var switchNodes: [String: SCNNode] = [:]
    private var switchLightNodes: [String: SCNNode] = [:]
    
    private let tileSize: Float = 1.0
    private let tileHeight: Float = 0.3
    private let waterLevel: Float = -0.5
    
    init(world: WorldModel) {
        self.scene = SCNScene()
        self.world = world
        setupScene()
    }
    
    // MARK: - Scene Setup
    private func setupScene() {
        // Background color
        scene.background.contents = NSColor(red: 0.75, green: 0.88, blue: 0.95, alpha: 1.0)
        
        // Fog for depth
        scene.fogStartDistance = 15
        scene.fogEndDistance = 30
        scene.fogColor = NSColor(red: 0.75, green: 0.88, blue: 0.95, alpha: 1.0)
        
        setupCamera()
        setupLighting()
        setupWater()
        setupTiles()
        setupGems()
        setupSwitches()
        setupCharacter()
        setupFloatingIslands()
    }
    
    // MARK: - Camera
    private func setupCamera() {
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.usesOrthographicProjection = true
        cameraNode.camera?.orthographicScale = 4.5
        cameraNode.camera?.zNear = 0.1
        cameraNode.camera?.zFar = 100
        
        // Isometric angle
        let distance: Float = 12.0
        cameraNode.position = SCNVector3(distance * 0.7, distance * 0.8, distance * 0.7)
        cameraNode.look(at: SCNVector3(Float(world.width) / 2.0, 0, Float(world.depth) / 2.0))
        
        scene.rootNode.addChildNode(cameraNode)
    }
    
    // MARK: - Lighting
    private func setupLighting() {
        // Main directional light (sun)
        let sunNode = SCNNode()
        sunNode.light = SCNLight()
        sunNode.light?.type = .directional
        sunNode.light?.color = NSColor(white: 1.0, alpha: 1.0)
        sunNode.light?.intensity = 1000
        sunNode.light?.castsShadow = true
        sunNode.light?.shadowMapSize = CGSize(width: 2048, height: 2048)
        sunNode.light?.shadowMode = .deferred
        sunNode.light?.shadowSampleCount = 8
        sunNode.light?.shadowRadius = 3
        sunNode.light?.shadowColor = NSColor(white: 0, alpha: 0.3)
        sunNode.eulerAngles = SCNVector3(-Float.pi / 3, Float.pi / 4, 0)
        scene.rootNode.addChildNode(sunNode)
        
        // Ambient light
        let ambientNode = SCNNode()
        ambientNode.light = SCNLight()
        ambientNode.light?.type = .ambient
        ambientNode.light?.color = NSColor(red: 0.5, green: 0.55, blue: 0.65, alpha: 1.0)
        ambientNode.light?.intensity = 500
        scene.rootNode.addChildNode(ambientNode)
        
        // Fill light
        let fillNode = SCNNode()
        fillNode.light = SCNLight()
        fillNode.light?.type = .directional
        fillNode.light?.color = NSColor(red: 0.6, green: 0.7, blue: 0.9, alpha: 1.0)
        fillNode.light?.intensity = 300
        fillNode.eulerAngles = SCNVector3(-Float.pi / 6, -Float.pi / 3, 0)
        scene.rootNode.addChildNode(fillNode)
    }
    
    // MARK: - Water
    private func setupWater() {
        let waterGeometry = SCNPlane(width: 30, height: 30)
        let waterMaterial = SCNMaterial()
        waterMaterial.diffuse.contents = NSColor(red: 0.15, green: 0.45, blue: 0.75, alpha: 0.85)
        waterMaterial.transparency = 0.85
        waterMaterial.isDoubleSided = true
        waterGeometry.materials = [waterMaterial]
        
        let waterNode = SCNNode(geometry: waterGeometry)
        waterNode.eulerAngles.x = -.pi / 2
        waterNode.position = SCNVector3(Float(world.width) / 2.0, waterLevel, Float(world.depth) / 2.0)
        scene.rootNode.addChildNode(waterNode)
    }
    
    // MARK: - Tiles
    private func setupTiles() {
        for z in 0..<world.depth {
            for x in 0..<world.width {
                guard world.tiles[z][x] != .empty else { continue }
                createTile(x: x, z: z, height: world.heights[z][x])
            }
        }
    }
    
    private func createTile(x: Int, z: Int, height: Int) {
        let baseHeight = tileHeight + Float(height) * tileHeight
        
        // Main tile block
        let box = SCNBox(width: CGFloat(tileSize * 0.95),
                        height: CGFloat(baseHeight),
                        length: CGFloat(tileSize * 0.95),
                        chamferRadius: 0.02)
        
        // Tile materials - sandstone look
        let topMaterial = SCNMaterial()
        topMaterial.diffuse.contents = NSColor(red: 0.85, green: 0.78, blue: 0.65, alpha: 1.0)
        topMaterial.roughness.contents = 0.8
        
        let sideMaterial = SCNMaterial()
        sideMaterial.diffuse.contents = NSColor(red: 0.72, green: 0.62, blue: 0.48, alpha: 1.0)
        sideMaterial.roughness.contents = 0.9
        
        let bottomMaterial = SCNMaterial()
        bottomMaterial.diffuse.contents = NSColor(red: 0.55, green: 0.45, blue: 0.35, alpha: 1.0)
        
        box.materials = [sideMaterial, sideMaterial, sideMaterial, sideMaterial, topMaterial, bottomMaterial]
        
        let tileNode = SCNNode(geometry: box)
        tileNode.position = worldPosition(x: x, z: z, y: baseHeight / 2 - 0.05)
        tileNode.castsShadow = true
        
        // Add subtle edge detail
        let edgeBox = SCNBox(width: CGFloat(tileSize * 0.97),
                            height: 0.02,
                            length: CGFloat(tileSize * 0.97),
                            chamferRadius: 0.01)
        let edgeMaterial = SCNMaterial()
        edgeMaterial.diffuse.contents = NSColor(red: 0.9, green: 0.85, blue: 0.72, alpha: 1.0)
        edgeBox.materials = [edgeMaterial]
        
        let edgeNode = SCNNode(geometry: edgeBox)
        edgeNode.position = SCNVector3(0, baseHeight / 2 + 0.01, 0)
        tileNode.addChildNode(edgeNode)
        
        // Earth/dirt below
        let dirtHeight: Float = 0.6
        let dirtBox = SCNBox(width: CGFloat(tileSize * 0.92),
                            height: CGFloat(dirtHeight),
                            length: CGFloat(tileSize * 0.92),
                            chamferRadius: 0)
        let dirtMaterial = SCNMaterial()
        dirtMaterial.diffuse.contents = NSColor(red: 0.45, green: 0.35, blue: 0.25, alpha: 1.0)
        dirtBox.materials = [dirtMaterial]
        
        let dirtNode = SCNNode(geometry: dirtBox)
        dirtNode.position = SCNVector3(0, -baseHeight / 2 - dirtHeight / 2 + 0.05, 0)
        tileNode.addChildNode(dirtNode)
        
        scene.rootNode.addChildNode(tileNode)
    }
    
    // MARK: - Gems
    private func setupGems() {
        for (index, gem) in world.gems.enumerated() {
            let gemNode = createGemNode()
            let pos = worldPosition(x: gem.x, z: gem.z, y: tileHeight + 0.2)
            gemNode.position = pos
            gemNode.name = "gem_\(index)"
            scene.rootNode.addChildNode(gemNode)
            gemNodes["gem_\(index)"] = gemNode
            
            // Floating animation
            let hover = SCNAction.sequence([
                SCNAction.moveBy(x: 0, y: 0.1, z: 0, duration: 1.0),
                SCNAction.moveBy(x: 0, y: -0.1, z: 0, duration: 1.0),
            ])
            gemNode.runAction(SCNAction.repeatForever(hover))
            
            // Rotation
            let spin = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 4.0)
            gemNode.runAction(SCNAction.repeatForever(spin))
        }
    }
    
    private func createGemNode() -> SCNNode {
        let container = SCNNode()
        
        // Diamond shape (two pyramids)
        let topPyramid = SCNPyramid(width: 0.2, height: 0.15, length: 0.2)
        let gemMaterial = SCNMaterial()
        gemMaterial.diffuse.contents = NSColor(red: 0.9, green: 0.2, blue: 0.3, alpha: 1.0)
        gemMaterial.specular.contents = NSColor.white
        gemMaterial.shininess = 0.9
        gemMaterial.transparency = 0.8
        gemMaterial.emission.contents = NSColor(red: 0.3, green: 0.05, blue: 0.08, alpha: 1.0)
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
        
        // Glow light
        let lightNode = SCNNode()
        lightNode.light = SCNLight()
        lightNode.light?.type = .omni
        lightNode.light?.color = NSColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1.0)
        lightNode.light?.intensity = 100
        lightNode.light?.attenuationStartDistance = 0
        lightNode.light?.attenuationEndDistance = 1.5
        lightNode.position = SCNVector3(0, 0.1, 0)
        container.addChildNode(lightNode)
        
        container.castsShadow = true
        return container
    }
    
    // MARK: - Switches
    private func setupSwitches() {
        for (index, sw) in world.switches.enumerated() {
            let switchNode = createSwitchNode(isOpen: sw.isOpen)
            let pos = worldPosition(x: sw.x, z: sw.z, y: tileHeight + 0.01)
            switchNode.position = pos
            switchNode.name = "switch_\(index)"
            scene.rootNode.addChildNode(switchNode)
            switchNodes["switch_\(index)"] = switchNode
        }
    }
    
    private func createSwitchNode(isOpen: Bool) -> SCNNode {
        let container = SCNNode()
        
        // Switch base (circular plate)
        let base = SCNCylinder(radius: 0.25, height: 0.05)
        let baseMaterial = SCNMaterial()
        baseMaterial.diffuse.contents = NSColor(red: 0.5, green: 0.5, blue: 0.55, alpha: 1.0)
        baseMaterial.metalness.contents = 0.7
        base.materials = [baseMaterial]
        
        let baseNode = SCNNode(geometry: base)
        baseNode.position = SCNVector3(0, 0.025, 0)
        container.addChildNode(baseNode)
        
        // Switch lever
        let lever = SCNCylinder(radius: 0.03, height: 0.15)
        let leverMaterial = SCNMaterial()
        leverMaterial.diffuse.contents = isOpen ?
            NSColor(red: 0.3, green: 0.8, blue: 0.4, alpha: 1.0) :
            NSColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)
        leverMaterial.metalness.contents = 0.5
        lever.materials = [leverMaterial]
        
        let leverNode = SCNNode(geometry: lever)
        leverNode.name = "lever"
        leverNode.position = SCNVector3(0, 0.1, 0)
        container.addChildNode(leverNode)
        
        // Switch knob
        let knob = SCNSphere(radius: 0.05)
        let knobMaterial = SCNMaterial()
        knobMaterial.diffuse.contents = isOpen ?
            NSColor(red: 0.2, green: 0.9, blue: 0.3, alpha: 1.0) :
            NSColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1.0)
        knobMaterial.emission.contents = isOpen ?
            NSColor(red: 0.1, green: 0.4, blue: 0.1, alpha: 1.0) : NSColor.clear
        knob.materials = [knobMaterial]
        
        let knobNode = SCNNode(geometry: knob)
        knobNode.name = "knob"
        knobNode.position = SCNVector3(0, 0.18, 0)
        container.addChildNode(knobNode)
        
        return container
    }
    
    // MARK: - Character (Byte)
    private func setupCharacter() {
        characterNode = createCharacterNode()
        let pos = worldPosition(x: world.characterX, z: world.characterZ, y: tileHeight + 0.22)
        characterNode.position = pos
        characterNode.eulerAngles.y = world.characterDirection.angle
        scene.rootNode.addChildNode(characterNode)
        
        // Idle bounce animation
        let bounce = SCNAction.sequence([
            SCNAction.moveBy(x: 0, y: 0.03, z: 0, duration: 0.6),
            SCNAction.moveBy(x: 0, y: -0.03, z: 0, duration: 0.6),
        ])
        bounce.timingMode = .easeInEaseOut
        characterNode.runAction(SCNAction.repeatForever(bounce), forKey: "idle")
    }
    
    private func createCharacterNode() -> SCNNode {
        let container = SCNNode()
        
        // Body (rounded cube)
        let body = SCNBox(width: 0.3, height: 0.35, length: 0.25, chamferRadius: 0.08)
        let bodyMaterial = SCNMaterial()
        bodyMaterial.diffuse.contents = NSColor(red: 0.3, green: 0.7, blue: 0.95, alpha: 1.0)
        bodyMaterial.roughness.contents = 0.3
        body.materials = [bodyMaterial]
        
        let bodyNode = SCNNode(geometry: body)
        bodyNode.position = SCNVector3(0, 0, 0)
        bodyNode.castsShadow = true
        container.addChildNode(bodyNode)
        
        // Eyes
        let eyeGeometry = SCNSphere(radius: 0.04)
        let eyeMaterial = SCNMaterial()
        eyeMaterial.diffuse.contents = NSColor.white
        eyeGeometry.materials = [eyeMaterial]
        
        let pupilGeometry = SCNSphere(radius: 0.025)
        let pupilMaterial = SCNMaterial()
        pupilMaterial.diffuse.contents = NSColor(red: 0.1, green: 0.1, blue: 0.2, alpha: 1.0)
        pupilGeometry.materials = [pupilMaterial]
        
        // Left eye
        let leftEye = SCNNode(geometry: eyeGeometry)
        leftEye.position = SCNVector3(-0.07, 0.06, 0.12)
        container.addChildNode(leftEye)
        
        let leftPupil = SCNNode(geometry: pupilGeometry)
        leftPupil.position = SCNVector3(0, 0, 0.02)
        leftEye.addChildNode(leftPupil)
        
        // Right eye
        let rightEye = SCNNode(geometry: eyeGeometry)
        rightEye.position = SCNVector3(0.07, 0.06, 0.12)
        container.addChildNode(rightEye)
        
        let rightPupil = SCNNode(geometry: pupilGeometry)
        rightPupil.position = SCNVector3(0, 0, 0.02)
        rightEye.addChildNode(rightPupil)
        
        // Antenna
        let antenna = SCNCylinder(radius: 0.015, height: 0.12)
        let antennaMaterial = SCNMaterial()
        antennaMaterial.diffuse.contents = NSColor(red: 0.3, green: 0.7, blue: 0.95, alpha: 1.0)
        antenna.materials = [antennaMaterial]
        
        let antennaNode = SCNNode(geometry: antenna)
        antennaNode.position = SCNVector3(0, 0.24, 0)
        container.addChildNode(antennaNode)
        
        // Antenna tip
        let tip = SCNSphere(radius: 0.035)
        let tipMaterial = SCNMaterial()
        tipMaterial.diffuse.contents = NSColor(red: 0.95, green: 0.3, blue: 0.3, alpha: 1.0)
        tipMaterial.emission.contents = NSColor(red: 0.3, green: 0.05, blue: 0.05, alpha: 1.0)
        tip.materials = [tipMaterial]
        
        let tipNode = SCNNode(geometry: tip)
        tipNode.position = SCNVector3(0, 0.32, 0)
        container.addChildNode(tipNode)
        
        // Feet
        let footGeometry = SCNBox(width: 0.1, height: 0.06, length: 0.12, chamferRadius: 0.02)
        let footMaterial = SCNMaterial()
        footMaterial.diffuse.contents = NSColor(red: 0.25, green: 0.55, blue: 0.8, alpha: 1.0)
        footGeometry.materials = [footMaterial]
        
        let leftFoot = SCNNode(geometry: footGeometry)
        leftFoot.position = SCNVector3(-0.08, -0.2, 0.02)
        container.addChildNode(leftFoot)
        
        let rightFoot = SCNNode(geometry: footGeometry)
        rightFoot.position = SCNVector3(0.08, -0.2, 0.02)
        container.addChildNode(rightFoot)
        
        return container
    }
    
    // MARK: - Floating Islands (decoration)
    private func setupFloatingIslands() {
        let positions: [(Float, Float, Float)] = [
            (-2.0, 1.5, -2.0),
            (Float(world.width) + 2.0, 2.0, -1.0),
            (Float(world.width) + 1.5, 0.8, Float(world.depth) + 1.0),
        ]
        
        for pos in positions {
            let island = createFloatingIsland()
            island.position = SCNVector3(pos.0, pos.1, pos.2)
            island.scale = SCNVector3(0.4, 0.4, 0.4)
            scene.rootNode.addChildNode(island)
            
            // Float animation
            let floatAnim = SCNAction.sequence([
                SCNAction.moveBy(x: 0, y: 0.15, z: 0, duration: Double.random(in: 2.0...3.5)),
                SCNAction.moveBy(x: 0, y: -0.15, z: 0, duration: Double.random(in: 2.0...3.5)),
            ])
            floatAnim.timingMode = .easeInEaseOut
            island.runAction(SCNAction.repeatForever(floatAnim))
        }
    }
    
    private func createFloatingIsland() -> SCNNode {
        let container = SCNNode()
        
        // Top grass
        let top = SCNCylinder(radius: 0.6, height: 0.15)
        let grassMaterial = SCNMaterial()
        grassMaterial.diffuse.contents = NSColor(red: 0.4, green: 0.7, blue: 0.3, alpha: 1.0)
        top.materials = [grassMaterial]
        
        let topNode = SCNNode(geometry: top)
        topNode.position = SCNVector3(0, 0.3, 0)
        container.addChildNode(topNode)
        
        // Rock body
        let rockBody = SCNCylinder(radius: 0.5, height: 0.5)
        let rockMaterial = SCNMaterial()
        rockMaterial.diffuse.contents = NSColor(red: 0.55, green: 0.45, blue: 0.35, alpha: 1.0)
        rockBody.materials = [rockMaterial]
        
        let rockNode = SCNNode(geometry: rockBody)
        rockNode.position = SCNVector3(0, 0, 0)
        container.addChildNode(rockNode)
        
        // Bottom point
        let cone = SCNCone(topRadius: 0.45, bottomRadius: 0.1, height: 0.4)
        let coneMaterial = SCNMaterial()
        coneMaterial.diffuse.contents = NSColor(red: 0.5, green: 0.4, blue: 0.3, alpha: 1.0)
        cone.materials = [coneMaterial]
        
        let coneNode = SCNNode(geometry: cone)
        coneNode.position = SCNVector3(0, -0.45, 0)
        container.addChildNode(coneNode)
        
        // Small tree
        let trunkGeom = SCNCylinder(radius: 0.05, height: 0.3)
        let trunkMat = SCNMaterial()
        trunkMat.diffuse.contents = NSColor(red: 0.45, green: 0.3, blue: 0.2, alpha: 1.0)
        trunkGeom.materials = [trunkMat]
        
        let trunkNode = SCNNode(geometry: trunkGeom)
        trunkNode.position = SCNVector3(0.15, 0.55, 0)
        container.addChildNode(trunkNode)
        
        let foliage = SCNSphere(radius: 0.2)
        let foliageMat = SCNMaterial()
        foliageMat.diffuse.contents = NSColor(red: 0.25, green: 0.6, blue: 0.2, alpha: 1.0)
        foliage.materials = [foliageMat]
        
        let foliageNode = SCNNode(geometry: foliage)
        foliageNode.position = SCNVector3(0.15, 0.8, 0)
        container.addChildNode(foliageNode)
        
        container.castsShadow = true
        return container
    }
    
    // MARK: - Helper
    func worldPosition(x: Int, z: Int, y: Float) -> SCNVector3 {
        SCNVector3(
            Float(x) * tileSize + tileSize / 2,
            y,
            Float(z) * tileSize + tileSize / 2
        )
    }
    
    // MARK: - Animations
    func resetCharacterPosition() {
        let pos = worldPosition(x: world.startX, z: world.startZ, y: tileHeight + 0.22)
        characterNode.removeAllActions()
        
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.3
        characterNode.position = pos
        characterNode.eulerAngles.y = world.startDirection.angle
        SCNTransaction.commit()
        
        // Restart idle
        let bounce = SCNAction.sequence([
            SCNAction.moveBy(x: 0, y: 0.03, z: 0, duration: 0.6),
            SCNAction.moveBy(x: 0, y: -0.03, z: 0, duration: 0.6),
        ])
        bounce.timingMode = .easeInEaseOut
        characterNode.runAction(SCNAction.repeatForever(bounce), forKey: "idle")
        
        // Reset gems visibility
        for (key, node) in gemNodes {
            node.isHidden = false
            node.opacity = 1.0
        }
        
        // Reset switches
        for (key, node) in switchNodes {
            if let knob = node.childNode(withName: "knob", recursively: true) {
                if let mat = knob.geometry?.firstMaterial {
                    mat.diffuse.contents = NSColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1.0)
                    mat.emission.contents = NSColor.clear
                }
            }
            if let lever = node.childNode(withName: "lever", recursively: true) {
                if let mat = lever.geometry?.firstMaterial {
                    mat.diffuse.contents = NSColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)
                }
            }
        }
    }
    
    @MainActor
    func animateMove(toX x: Int, toZ z: Int) async {
        let targetPos = worldPosition(x: x, z: z, y: tileHeight + 0.22)
        
        characterNode.removeAction(forKey: "idle")
        
        await withCheckedContinuation { continuation in
            let moveAction = SCNAction.move(to: targetPos, duration: 0.4)
            moveAction.timingMode = .easeInEaseOut
            
            // Add hop
            let hopUp = SCNAction.moveBy(x: 0, y: 0.08, z: 0, duration: 0.15)
            let hopDown = SCNAction.moveBy(x: 0, y: -0.08, z: 0, duration: 0.15)
            hopUp.timingMode = .easeOut
            hopDown.timingMode = .easeIn
            
            let hop = SCNAction.sequence([hopUp, hopDown])
            
            let group = SCNAction.group([moveAction, hop])
            
            characterNode.runAction(group) {
                // Restart idle
                let bounce = SCNAction.sequence([
                    SCNAction.moveBy(x: 0, y: 0.03, z: 0, duration: 0.6),
                    SCNAction.moveBy(x: 0, y: -0.03, z: 0, duration: 0.6),
                ])
                bounce.timingMode = .easeInEaseOut
                self.characterNode.runAction(SCNAction.repeatForever(bounce), forKey: "idle")
                continuation.resume()
            }
        }
    }
    
    @MainActor
    func animateTurn(to direction: Direction) async {
        await withCheckedContinuation { continuation in
            SCNTransaction.begin()
            SCNTransaction.animationDuration = 0.3
            SCNTransaction.completionBlock = {
                continuation.resume()
            }
            characterNode.eulerAngles.y = direction.angle
            SCNTransaction.commit()
        }
    }
    
    @MainActor
    func animateCollectGem(at x: Int, z: Int) async {
        // Find gem node at this position
        for (index, gem) in world.gems.enumerated() {
            if gem.x == x && gem.z == z {
                print("🎨 Animating gem collection at index \(index)")
                if let node = gemNodes["gem_\(index)"] {
                    await withCheckedContinuation { continuation in
                        node.removeAllActions()

                        let scaleUp = SCNAction.scale(to: 1.5, duration: 0.2)
                        let fadeOut = SCNAction.fadeOut(duration: 0.3)
                        let moveUp = SCNAction.moveBy(x: 0, y: 0.5, z: 0, duration: 0.4)

                        let group = SCNAction.group([
                            SCNAction.sequence([scaleUp, fadeOut]),
                            moveUp
                        ])

                        node.runAction(group) {
                            node.isHidden = true
                            continuation.resume()
                        }
                    }
                    print("✅ Gem animation completed")
                } else {
                    print("⚠️ Warning: Gem node not found for index \(index)")
                }
                break
            }
        }
    }
    
    @MainActor
    func animateToggleSwitch(at x: Int, z: Int, isOpen: Bool) async {
        for (index, sw) in world.switches.enumerated() {
            if sw.x == x && sw.z == z {
                if let node = switchNodes["switch_\(index)"] {
                    await withCheckedContinuation { continuation in
                        SCNTransaction.begin()
                        SCNTransaction.animationDuration = 0.3
                        SCNTransaction.completionBlock = {
                            continuation.resume()
                        }
                        
                        if let knob = node.childNode(withName: "knob", recursively: true) {
                            if let mat = knob.geometry?.firstMaterial {
                                mat.diffuse.contents = isOpen ?
                                    NSColor(red: 0.2, green: 0.9, blue: 0.3, alpha: 1.0) :
                                    NSColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1.0)
                                mat.emission.contents = isOpen ?
                                    NSColor(red: 0.1, green: 0.4, blue: 0.1, alpha: 1.0) :
                                    NSColor.clear
                            }
                        }
                        
                        if let lever = node.childNode(withName: "lever", recursively: true) {
                            if let mat = lever.geometry?.firstMaterial {
                                mat.diffuse.contents = isOpen ?
                                    NSColor(red: 0.3, green: 0.8, blue: 0.4, alpha: 1.0) :
                                    NSColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)
                            }
                        }
                        
                        SCNTransaction.commit()
                    }
                }
                break
            }
        }
    }
    
    @MainActor
    func animateBump(direction: Direction) async {
        let (dx, dz) = direction.vector
        let bumpDist: Float = 0.1
        
        await withCheckedContinuation { continuation in
            let bumpForward = SCNAction.moveBy(
                x: CGFloat(Float(dx) * bumpDist),
                y: 0,
                z: CGFloat(Float(dz) * bumpDist),
                duration: 0.1
            )
            let bumpBack = SCNAction.moveBy(
                x: CGFloat(Float(-dx) * bumpDist),
                y: 0,
                z: CGFloat(Float(-dz) * bumpDist),
                duration: 0.1
            )
            
            // Shake
            let shake1 = SCNAction.rotateBy(x: 0.1, y: 0, z: 0, duration: 0.05)
            let shake2 = SCNAction.rotateBy(x: -0.2, y: 0, z: 0, duration: 0.05)
            let shake3 = SCNAction.rotateBy(x: 0.1, y: 0, z: 0, duration: 0.05)
            
            let sequence = SCNAction.sequence([bumpForward, shake1, shake2, shake3, bumpBack])
            characterNode.runAction(sequence) {
                continuation.resume()
            }
        }
    }
}
