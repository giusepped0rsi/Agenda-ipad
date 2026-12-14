import SwiftUI

struct PointsPanel: View {
    @Environment(AgendaStore.self) private var store

    var body: some View {
        let points = store.points
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text("PUNTI")
                    .font(.system(size: 13, weight: .semibold))
                    .kerning(2)
                    .foregroundStyle(.secondary)
                Text("Settimana \(Cal.weekNumber(store.weekStart))")
                    .font(.system(size: 26, weight: .light))
                Spacer()
                Button("COPIA PRECEDENTE") { store.copyPreviousPoints() }
                    .font(.system(size: 13, weight: .semibold))
                    .kerning(1)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(.primary, lineWidth: 1.5))
                    .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)

            Rectangle().fill(Theme.line).frame(height: 1)

            ZStack {
                DotGrid()
                GeometryReader { geo in
                    let rowH = geo.size.height / CGFloat(WeekPoints.count)
                    VStack(spacing: 0) {
                        ForEach(0..<WeekPoints.count, id: \.self) { i in
                            PointRow(
                                number: i + 1,
                                text: Binding(
                                    get: { i < store.points.items.count ? store.points.items[i] : "" },
                                    set: { store.setPoint($0, at: i) }
                                ),
                                isEnabled: store.inputMode == .keyboard
                            )
                            .frame(height: rowH)
                        }
                    }
                }
                DrawingCanvas(
                    key: "\(store.revision)-\(Cal.weekKey(store.weekStart))",
                    drawingData: points.drawing,
                    isEnabled: store.inputMode == .pen,
                    onChange: { store.setPointsDrawing($0) }
                )
                .allowsHitTesting(store.inputMode == .pen)
            }
        }
        .card()
    }
}

private struct PointRow: View {
    let number: Int
    @Binding var text: String
    let isEnabled: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                Text("\(number)")
                    .font(.system(size: 16))
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Theme.card))
                    .overlay(Circle().stroke(Color(white: 0.75), lineWidth: 1.5))
                TextField("", text: $text)
                    .font(.system(size: 18))
                    .disabled(!isEnabled)
            }
            .padding(.horizontal, 20)
            .frame(maxHeight: .infinity)
            Rectangle().fill(Theme.line).frame(height: 1).padding(.horizontal, 20)
        }
    }
}
