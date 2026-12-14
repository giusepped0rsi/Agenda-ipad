import SwiftUI
import PencilKit

/// Un unico selettore strumenti Apple condiviso da tutte le aree di scrittura.
@MainActor
enum ToolPickerHub {
    static let picker: PKToolPicker = {
        let p = PKToolPicker()
        p.showsDrawingPolicyControls = false
        return p
    }()
}

/// Area di scrittura PencilKit trasparente (stessa resa delle app Apple).
struct DrawingCanvas: UIViewRepresentable {
    /// Identifica cosa si sta disegnando (giorno o settimana): quando cambia, il disegno viene ricaricato.
    let key: String
    let drawingData: Data
    let isEnabled: Bool
    let onChange: (Data) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onChange: onChange) }

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.drawingPolicy = .pencilOnly
        canvas.isScrollEnabled = false
        canvas.contentInset = .zero
        canvas.delegate = context.coordinator
        canvas.tool = ToolPickerHub.picker.selectedTool
        ToolPickerHub.picker.addObserver(canvas)
        ToolPickerHub.picker.setVisible(true, forFirstResponder: canvas)
        context.coordinator.load(drawingData, key: key, into: canvas)
        canvas.isUserInteractionEnabled = isEnabled
        return canvas
    }

    func updateUIView(_ canvas: PKCanvasView, context: Context) {
        context.coordinator.onChange = onChange
        if context.coordinator.key != key {
            context.coordinator.load(drawingData, key: key, into: canvas)
        }
        canvas.isUserInteractionEnabled = isEnabled
        if !isEnabled, canvas.isFirstResponder {
            canvas.resignFirstResponder()
        }
    }

    static func dismantleUIView(_ canvas: PKCanvasView, coordinator: Coordinator) {
        ToolPickerHub.picker.removeObserver(canvas)
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        var onChange: (Data) -> Void
        var key: String = ""
        private var isLoading = false

        init(onChange: @escaping (Data) -> Void) {
            self.onChange = onChange
        }

        func load(_ data: Data, key: String, into canvas: PKCanvasView) {
            isLoading = true
            self.key = key
            canvas.drawing = (try? PKDrawing(data: data)) ?? PKDrawing()
            canvas.undoManager?.removeAllActions()
            isLoading = false
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            guard !isLoading else { return }
            onChange(canvasView.drawing.dataRepresentation())
        }

        func canvasViewDidBeginUsingTool(_ canvasView: PKCanvasView) {
            if !canvasView.isFirstResponder {
                canvasView.becomeFirstResponder()
            }
        }
    }
}
