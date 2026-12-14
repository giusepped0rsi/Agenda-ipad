import SwiftUI

struct MiniCalendar: View {
    @Environment(AgendaStore.self) private var store
    @State private var month: Date = Date()

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                navButton("chevron.left") { month = Cal.add(months: -1, to: month) }
                Text(Cal.format(month, "MMMM yyyy").capitalized)
                    .font(.system(size: 22, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Spacer()
                navButton("chevron.right") { month = Cal.add(months: 1, to: month) }
            }

            Grid(horizontalSpacing: 2, verticalSpacing: 2) {
                GridRow {
                    ForEach(0..<7, id: \.self) { i in
                        Text(Cal.gridLetters[i])
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                ForEach(weeks, id: \.self) { week in
                    GridRow {
                        ForEach(week, id: \.self) { day in
                            dayCell(day)
                        }
                    }
                }
            }
        }
        .padding(12)
        .card()
        .onAppear { month = store.weekStart }
        .onChange(of: store.weekStart) { _, newValue in
            month = Cal.add(days: 3, to: newValue)
        }
    }

    private var weeks: [[Date]] {
        let comps = Cal.calendar.dateComponents([.year, .month], from: month)
        guard let first = Cal.calendar.date(from: comps) else { return [] }
        var start = Cal.startOfWeek(first)
        var result: [[Date]] = []
        for _ in 0..<6 {
            result.append(Cal.days(ofWeekStarting: start))
            start = Cal.add(days: 7, to: start)
        }
        return result
    }

    @ViewBuilder
    private func dayCell(_ day: Date) -> some View {
        let inMonth = Cal.calendar.isDate(day, equalTo: month, toGranularity: .month)
        let inWeek = Cal.startOfWeek(day) == store.weekStart
        let today = Cal.isToday(day)
        let red = Cal.isHoliday(day) || Cal.calendar.component(.weekday, from: day) == 1

        Button {
            store.goToWeek(containing: day)
        } label: {
            VStack(spacing: 1) {
                Text("\(Cal.calendar.component(.day, from: day))")
                    .font(.system(size: 15, weight: red && inMonth ? .semibold : .regular))
                    .foregroundStyle(today ? Color.white : (red ? Color.red : Color.primary))
                    .opacity(inMonth ? 1 : 0.35)
                Circle()
                    .fill(store.hasEvents(day) ? Theme.eventColors[0] : .clear)
                    .frame(width: 4, height: 4)
            }
            .frame(maxWidth: .infinity, minHeight: 26)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(today ? Theme.accent : (inWeek ? Color(white: 0.93) : .clear))
            )
        }
        .buttonStyle(.plain)
    }

    private func navButton(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .frame(width: 32, height: 32)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.line))
        }
        .buttonStyle(.plain)
    }
}
