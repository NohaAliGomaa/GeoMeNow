import Foundation
import Combine

@MainActor
final class ScheduleViewModel: ObservableObject {
    @Published var date = Date()
    @Published var selectedSlot: String?
    @Published var durationMinutes = 45
    @Published var type = "in_person"
    @Published var note = ""
    @Published var property: Property?
    @Published var isLoading = true
    @Published var isSubmitting = false
    @Published var error: String?
    @Published var confirmed = false
    @Published var confirmedAppointment: ViewingAppointment?

    let slots = ["10:00 AM", "12:30 PM", "4:00 PM"]
    let durations = [30, 45, 60]
    let noteLimit = 300
    let propertyID: String
    private let propertyRepository: PropertyRepository
    private let viewingRepository: ViewingRepository
    private let draft: ScheduleDraftStore

    init(propertyID: String, propertyRepository: PropertyRepository, viewingRepository: ViewingRepository, draft: ScheduleDraftStore) {
        self.propertyID = propertyID
        self.propertyRepository = propertyRepository
        self.viewingRepository = viewingRepository
        self.draft = draft
        draft.reset(for: propertyID)
    }

    var canConfirm: Bool {
        selectedSlot != nil && property != nil && !isSubmitting && note.count <= noteLimit
    }

    var durationHintKey: String {
        switch durationMinutes {
        case 30: return "schedule_duration_hint_30"
        case 45: return "schedule_duration_hint_45"
        case 60: return "schedule_duration_hint_60"
        default: return "schedule_duration_hint_generic"
        }
    }

    func load() async {
        isLoading = true
        error = nil
        property = try? await propertyRepository.getProperty(id: propertyID)
        isLoading = false
    }

    func persistDraft() {
        draft.propertyID = propertyID
        draft.date = date
        draft.selectedSlot = selectedSlot ?? ""
        draft.durationMinutes = durationMinutes
        draft.type = type
        draft.note = note
    }

    func appendChip(_ text: String) {
        if note.isEmpty {
            note = text
        } else if !note.contains(text) {
            note += note.hasSuffix(" ") || note.hasSuffix("?") ? text : " \(text)"
        }
        if note.count > noteLimit {
            note = String(note.prefix(noteLimit))
        }
    }

    func formattedDate(_ style: DateFormatter.Style = .medium) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = style
        return formatter.string(from: date)
    }

    func submit() {
        guard let selectedSlot, canConfirm else { return }
        persistDraft()
        isSubmitting = true
        error = nil
        Task {
            do {
                let iso = ViewingSlotParser.iso8601(from: selectedSlot, on: date)
                let appointment = try await viewingRepository.createViewing(
                    propertyID: propertyID,
                    slotStart: iso,
                    durationMinutes: durationMinutes,
                    type: type,
                    note: note.isEmpty ? nil : note
                )
                confirmedAppointment = appointment
                confirmed = true
            } catch {
                self.error = error.localizedDescription
            }
            isSubmitting = false
        }
    }
}
