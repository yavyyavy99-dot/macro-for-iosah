import SwiftUI

struct ContentView: View {
    @State private var notes = SystemRunStore.loadNotes()
    @State private var newNote = ""

    var body: some View {
        NavigationStack {
            List {
                Section("Saved notes") {
                    ForEach(notes.indices, id: \.self) { index in
                        TextEditor(text: Binding(
                            get: { notes[index] },
                            set: {
                                notes[index] = $0
                                SystemRunStore.saveNotes(notes)
                            }
                        ))
                        .frame(minHeight: 70)
                    }
                    .onDelete { offsets in
                        notes.remove(atOffsets: offsets)
                        SystemRunStore.saveNotes(notes)
                    }
                }

                Section("Add a note") {
                    TextField("Type a note", text: $newNote, axis: .vertical)
                    Button("Add note") {
                        let value = newNote.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !value.isEmpty else { return }
                        notes.append(value)
                        SystemRunStore.saveNotes(notes)
                        newNote = ""
                    }
                    .disabled(newNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                Section("Keyboard") {
                    Text("Enable System.Run in Settings → General → Keyboard → Keyboards.")
                    Text("The repeat loop types into the current draft field only. It never presses Return or sends messages.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("System.Run")
            .toolbar { EditButton() }
            .onAppear { notes = SystemRunStore.loadNotes() }
        }
    }
}
