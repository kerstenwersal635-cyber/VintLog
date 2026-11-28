import SwiftUI
import SwiftData

struct TasksView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Task.dueOn) private var tasks: [Task]
    @Query private var batches: [Batch]

    @State private var showingNew = false

    private var upcoming: [Task] { tasks.filter { !$0.isDone } }
    private var done: [Task] { tasks.filter { $0.isDone } }

    private func batchName(_ id: UUID) -> String {
        batches.first { $0.id == id }?.name ?? "Batch"
    }

    var body: some View {
        NavigationStack {
            List {
                if upcoming.isEmpty && done.isEmpty {
                    ContentUnavailableView("No tasks", systemImage: "checklist",
                                           description: Text("Plan racking, nutrient adds and bottling here."))
                }

                if !upcoming.isEmpty {
                    Section("Upcoming") {
                        ForEach(upcoming) { task in
                            row(task)
                        }
                        .onDelete { offsets in
                            for index in offsets { context.delete(upcoming[index]) }
                        }
                    }
                }

                if !done.isEmpty {
                    Section("Done") {
                        ForEach(done) { task in
                            row(task)
                        }
                        .onDelete { offsets in
                            for index in offsets { context.delete(done[index]) }
                        }
                    }
                }
            }
            .navigationTitle("Tasks")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingNew = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .disabled(batches.isEmpty)
                }
            }
            .sheet(isPresented: $showingNew) { NewTaskView() }
        }
    }

    private func row(_ task: Task) -> some View {
        HStack(spacing: 12) {
            Button {
                task.isDone.toggle()
            } label: {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(task.isDone ? .green : .secondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .strikethrough(task.isDone)
                HStack(spacing: 6) {
                    Text(batchName(task.batchID))
                    Text("|")
                    Text(task.dueOn.formatted(date: .abbreviated, time: .omitted))
                }
                .font(.caption)
                .foregroundStyle(task.isDue && !task.isDone ? .orange : .secondary)
            }
        }
    }
}

struct NewTaskView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Batch.startedOn, order: .reverse) private var batches: [Batch]

    @State private var title = ""
    @State private var dueOn = Date().addingTimeInterval(86400 * 7)
    @State private var note = ""
    @State private var batchID: UUID?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Task", text: $title)
                    DatePicker("Due", selection: $dueOn, displayedComponents: .date)
                    Picker("Batch", selection: Binding(
                        get: { batchID ?? batches.first?.id },
                        set: { batchID = $0 }
                    )) {
                        ForEach(batches) { batch in
                            Text(batch.name).tag(Optional(batch.id))
                        }
                    }
                }
                Section("Note") {
                    TextField("Optional", text: $note, axis: .vertical)
                }
            }
            .navigationTitle("New task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let id = batchID ?? batches.first?.id ?? UUID()
                        context.insert(Task(batchID: id, title: title, dueOn: dueOn, note: note))
                        dismiss()
                    }
                    .disabled(title.isEmpty || batches.isEmpty)
                }
            }
        }
    }
}
