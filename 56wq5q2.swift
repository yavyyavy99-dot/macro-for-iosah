import SwiftUI

struct KeyboardRootView: View {
    let notesProvider: () -> [String]
    let onInsert: (String) -> Void
    let onStartLoop: (String) -> Void
    let onStop: () -> Void
    let onKey: (String) -> Void

    @State private var notes: [String] = []
    @State private var selected = 0
    @State private var loopActive = false
    @State private var showKeys = false

    private var currentNote: String {
        guard notes.indices.contains(selected) else { return "" }
        return notes[selected]
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("System.Run").font(.headline)
                Spacer()
                Button("Reload") { reload() }
                    .font(.caption)
                Button("ABC") { showKeys.toggle() }
                    .font(.caption)
            }

            if showKeys {
                keyRows
            } else {
                if notes.isEmpty {
                    Text("Open System.Run and add a note.")
                        .font(.footnote)
                } else {
                    Picker("Saved note", selection: $selected) {
                        ForEach(notes.indices, id: \.self) { index in
                            Text("Note \(index + 1): " + notes[index].prefix(24))
                                .tag(index)
                        }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()

                    ScrollView {
                        Text(currentNote)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(8)
                    }
                    .frame(maxHeight: 70)
                    .background(.white.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                    HStack {
                        Button("Type once") { onInsert(currentNote) }
                            .buttonStyle(.borderedProminent)
                            .disabled(currentNote.isEmpty)
                        Button(loopActive ? "Loop running" : "Start loop") {
                            guard !currentNote.isEmpty else { return }
                            loopActive = true
                            onStartLoop(currentNote)
                        }
                        .buttonStyle(.bordered)
                        .disabled(currentNote.isEmpty || loopActive)
                        Button("Stop") {
                            loopActive = false
                            onStop()
                        }
                        .buttonStyle(.bordered)
                    }
                    .font(.caption)
                }
            }

            HStack {
                Button("Space") { onKey(" ") }
                Button("Delete") { onKey("\u{7F}") }
                Button("Return") { onKey("\n") }
                Spacer()
                Button("Hide") {
                    // The host keyboard controls dismissal through the globe/keyboard UI.
                }
                .disabled(true)
            }
            .font(.caption2)
        }
        .padding(10)
        .onAppear { reload() }
    }

    private var keyRows: some View {
        VStack(spacing: 6) {
            ForEach(["qwertyuiop", "asdfghjkl", "zxcvbnm"], id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(Array(row), id: \.self) { character in
                        Button(String(character)) { onKey(String(character)) }
                            .frame(maxWidth: .infinity, minHeight: 34)
                            .background(.white.opacity(0.16))
                            .clipShape(RoundedRectangle(cornerRadius: 5))
                    }
                }
            }
        }
    }

    private func reload() {
        notes = notesProvider()
        selected = min(selected, max(0, notes.count - 1))
    }
}
