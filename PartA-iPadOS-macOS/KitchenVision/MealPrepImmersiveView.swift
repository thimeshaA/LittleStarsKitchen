// MealPrepImmersiveView.swift
// KitchenVision – Scene 2: Immersive meal prep space (visionOS 26.2).
//
// Architecture: no RealityView attachments (crashes Reality Launcher).
// Dish names added via ImageRenderer → TextureResource on a thin ModelEntity
// plane parented to each box. No SwiftUI attachment pipeline used.

import SwiftUI
import RealityKit

@MainActor
struct MealPrepImmersiveView: View {

    @Environment(PrepSessionManager.self) private var prepSession
    private let dishes = KitchenSharedMockData.dishes

    var body: some View {
        // Read dishStatuses so SwiftUI tracks it as a dependency — any advance() call
        // mutates this dictionary and triggers the update: closure automatically.
        let _ = prepSession.dishStatuses
        return RealityView { content in
            buildScene(content: content)
        } update: { content in
            refreshColors(in: content)
        }
        .gesture(
            SpatialTapGesture()
                .targetedToAnyEntity()
                .onEnded { value in
                    handleTap(on: value.entity)
                }
        )
        .persistentSystemOverlays(.hidden)
    }

    // MARK: - Scene construction

    private func buildScene(content: RealityViewContent) {
        let halfCount  = dishes.count / 2
        let frontCount = halfCount
        let backCount  = dishes.count - halfCount

        for idx in 0..<frontCount {
            let x: Float = -1.2 + Float(idx) / Float(max(frontCount - 1, 1)) * 2.4
            content.add(makeBox(index: idx, position: SIMD3<Float>(x, 1.4, -1.4)))
        }
        for idx in 0..<backCount {
            let global = halfCount + idx
            let x: Float = -0.9 + Float(idx) / Float(max(backCount - 1, 1)) * 1.8
            content.add(makeBox(index: global, position: SIMD3<Float>(x, 1.4, -2.4)))
        }
    }

    private func makeBox(index: Int, position: SIMD3<Float>) -> ModelEntity {
        let dish   = dishes[index]
        let status = prepSession.status(for: dish.name)
        let w: Float = 0.15 + Float(dish.ingredientCount) * 0.02
        let h: Float = 0.18
        let d: Float = 0.05

        let box = ModelEntity(
            mesh: .generateBox(size: [w, h, d]),
            materials: [SimpleMaterial(color: uiColor(for: status), roughness: 0.5, isMetallic: false)]
        )
        box.name     = "dish-\(index)"
        box.position = position
        box.components.set(InputTargetComponent())
        box.components.set(CollisionComponent(shapes: [.generateBox(size: [w, h, d])]))

        // Attach name label as a child plane rendered from ImageRenderer.
        attachLabel(to: box, name: "\(index + 1). \(dish.name)", boxWidth: w, boxDepth: d)
        return box
    }

    // MARK: - Label: thin box + ImageRenderer texture applied asynchronously

    private func attachLabel(to parent: ModelEntity, name: String,
                             boxWidth: Float, boxDepth: Float) {
        // Dark placeholder plane positioned just in front of the coloured box face.
        let lw: Float = boxWidth
        let lh: Float = 0.055
        let plane = ModelEntity(
            mesh: .generateBox(size: [lw, lh, 0.002]),
            materials: [SimpleMaterial(color: .init(white: 0.12, alpha: 1),
                                       roughness: 1, isMetallic: false)]
        )
        // Front face of the parent box is at +boxDepth/2 along its local Z axis.
        plane.position = SIMD3<Float>(0, 0, boxDepth / 2 + 0.002)
        parent.addChild(plane)

        // Render text to a texture off the main-thread work queue, then swap material.
        Task { @MainActor in
            await applyTextTexture(to: plane, text: name)
        }
    }

    private func applyTextTexture(to entity: ModelEntity, text: String) async {
        // Build a simple SwiftUI label view and rasterise it with ImageRenderer.
        let labelView = ZStack {
            Color(white: 0.12)
            Text(text)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
        }
        .frame(width: 256, height: 64)

        let renderer = ImageRenderer(content: labelView)
        renderer.scale = 1.0
        guard let cgImage = renderer.cgImage else { return }

        let options = TextureResource.CreateOptions(semantic: .color)
        guard let texture = try? await TextureResource(image: cgImage, options: options) else { return }

        var mat = UnlitMaterial()
        mat.color = .init(tint: .white, texture: .init(texture))
        if var model = entity.model {
            model.materials = [mat]
            entity.model = model
        }
    }

    // MARK: - Status colour refresh (update: closure)

    private func refreshColors(in content: RealityViewContent) {
        for (index, dish) in dishes.enumerated() {
            guard let box = content.entities.first(
                where: { $0.name == "dish-\(index)" }
            ) as? ModelEntity else { continue }

            let status = prepSession.status(for: dish.name)
            if var model = box.model {
                model.materials = [
                    SimpleMaterial(color: uiColor(for: status), roughness: 0.5, isMetallic: false)
                ]
                box.model = model
            }
        }
    }

    // MARK: - Tap

    private func handleTap(on entity: Entity) {
        guard entity.name.hasPrefix("dish-"),
              let indexStr = entity.name.split(separator: "-").last,
              let index    = Int(indexStr),
              index < dishes.count else { return }
        prepSession.advance(for: dishes[index].name)
        // No local state to update — the @Observable change to dishStatuses
        // triggers a SwiftUI re-render which calls the update: closure automatically.
    }

    // MARK: - Colour map

    private func uiColor(for status: PreparationStatus) -> UIColor {
        switch status {
        case .notStarted: return .systemGray
        case .inProgress:  return .systemOrange
        case .completed:   return .systemGreen
        }
    }
}
