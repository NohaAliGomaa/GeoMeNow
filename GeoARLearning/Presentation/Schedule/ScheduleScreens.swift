import SwiftUI

struct ScheduleRoute: View {
    let container: AppContainer
    let propertyID: String
    let onFinish: () -> Void
    let onCancel: () -> Void
    @StateObject private var vm: ScheduleViewModel

    init(container: AppContainer, propertyID: String, onFinish: @escaping () -> Void, onCancel: @escaping () -> Void) {
        self.container = container
        self.propertyID = propertyID
        self.onFinish = onFinish
        self.onCancel = onCancel
        _vm = StateObject(wrappedValue: ScheduleViewModel(
            propertyID: propertyID,
            propertyRepository: container.propertyRepository,
            viewingRepository: container.viewingRepository,
            draft: container.scheduleDraft
        ))
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                header
                if vm.isLoading {
                    ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            if let property = vm.property {
                                propertyCard(property)
                            }
                            dateSection
                            timesSection
                            durationSection
                            viewingTypeSection
                            noteSection
                            if let property = vm.property {
                                agentCard(property.agent)
                            }
                            reviewCard
                        }
                        .padding(16)
                        .padding(.bottom, 120)
                    }
                }
            }
            .background(GeoMeNowTheme.neutral100)

            VStack {
                Spacer()
                footer
            }

            if vm.confirmed {
                confirmationOverlay
            }
        }
        .navigationBarBackButtonHidden(true)
        .task { await vm.load() }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button(action: onCancel) {
                Image(systemName: "chevron.left")
                    .font(.headline.weight(.bold))
                    .frame(width: 40, height: 40)
                    .background(Color.white, in: Circle())
                    .overlay(Circle().stroke(GeoMeNowTheme.neutral200))
            }
            VStack(spacing: 2) {
                Text("schedule_title").font(.system(size: 18, weight: .bold))
                Text(vm.property.map { "\($0.title) · \($0.address)" } ?? "")
                    .font(.caption)
                    .foregroundStyle(GeoMeNowTheme.neutral500)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            Image(systemName: "ellipsis")
                .frame(width: 40, height: 40)
                .background(Color.white, in: Circle())
                .overlay(Circle().stroke(GeoMeNowTheme.neutral200))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.white)
    }

    private func propertyCard(_ property: Property) -> some View {
        HStack(spacing: 12) {
            PropertyImage(propertyID: property.id)
                .frame(width: 88, height: 88)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            VStack(alignment: .leading, spacing: 5) {
                Text(property.title).font(.headline)
                Text(property.address).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                Text(priceLabel(property.price)).font(.subheadline.weight(.bold)).foregroundStyle(GeoMeNowTheme.teal700)
                HStack(spacing: 6) {
                    if property.verified { GeoStatusChip(text: L10n.string("schedule_badge_verified")) }
                    if property.arReady { GeoStatusChip(text: L10n.string("schedule_badge_ar_ready"), tone: Color.purple.opacity(0.12), foreground: GeoMeNowTheme.aiPurple) }
                }
                Text("\(property.beds) · \(property.baths) · \(property.sqft)")
                    .font(.caption2)
                    .foregroundStyle(GeoMeNowTheme.neutral500)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .geoCard()
    }

    private var dateSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("schedule_choose_date").font(.title3.bold())
            DatePicker("", selection: $vm.date, in: Date()..., displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
            HStack(spacing: 14) {
                legendDot(GeoMeNowTheme.teal500, "schedule_legend_available")
                legendDot(GeoMeNowTheme.neutral300, "schedule_legend_unavailable")
                legendDot(GeoMeNowTheme.teal700, "schedule_legend_selected")
            }.font(.caption)
        }
        .padding(14)
        .geoCard()
    }

    private func legendDot(_ color: Color, _ key: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(LocalizedStringKey(key))
        }
    }

    private var timesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("schedule_available_times", systemImage: "clock")
                .font(.title3.bold())
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(vm.slots, id: \.self) { slot in
                    Button(LocalizedStringKey(slot)) { vm.selectedSlot = slot }
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(vm.selectedSlot == slot ? GeoMeNowTheme.teal500 : .white, in: RoundedRectangle(cornerRadius: 12))
                        .foregroundStyle(vm.selectedSlot == slot ? .white : GeoMeNowTheme.neutral800)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(GeoMeNowTheme.neutral200))
                }
            }
        }
        .padding(14)
        .geoCard()
    }

    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("schedule_duration", systemImage: "hourglass")
                .font(.title3.bold())
            HStack(spacing: 10) {
                ForEach(vm.durations, id: \.self) { min in
                    Button(L10n.format("schedule_duration_min", min)) { vm.durationMinutes = min }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(vm.durationMinutes == min ? GeoMeNowTheme.teal500 : .white, in: Capsule())
                        .foregroundStyle(vm.durationMinutes == min ? .white : GeoMeNowTheme.neutral800)
                        .overlay(Capsule().stroke(GeoMeNowTheme.neutral200))
                }
            }
            Text(LocalizedStringKey(vm.durationHintKey))
                .font(.caption)
                .foregroundStyle(GeoMeNowTheme.neutral500)
        }
        .padding(14)
        .geoCard()
    }

    private var viewingTypeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("schedule_viewing_type").font(.title3.bold())
            Text("schedule_viewing_type_subtitle").font(.caption).foregroundStyle(.secondary)
            viewingTypeCard(
                title: "schedule_type_in_person",
                body: "schedule_type_in_person_body",
                selected: vm.type == "in_person",
                recommended: true
            ) { vm.type = "in_person" }
            viewingTypeCard(
                title: "schedule_type_virtual",
                body: "schedule_type_virtual_body",
                selected: vm.type == "virtual",
                recommended: false
            ) { vm.type = "virtual" }
        }
    }

    private func viewingTypeCard(title: String, body: String, selected: Bool, recommended: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title3).foregroundStyle(GeoMeNowTheme.teal500)
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(LocalizedStringKey(title)).font(.headline)
                        if recommended {
                            Text("schedule_recommended")
                                .font(.caption2.bold())
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(GeoMeNowTheme.teal50, in: Capsule())
                                .foregroundStyle(GeoMeNowTheme.teal700)
                        }
                    }
                    Text(LocalizedStringKey(body)).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(16)
            .background(.white, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(selected ? GeoMeNowTheme.teal500 : GeoMeNowTheme.neutral200, lineWidth: selected ? 2 : 1))
        }
        .buttonStyle(.plain)
    }

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("schedule_note_title").font(.title3.bold())
            Text("schedule_note_subtitle").font(.caption).foregroundStyle(.secondary)
            TextField("schedule_note_placeholder", text: $vm.note, axis: .vertical)
                .lineLimit(3...5)
                .padding(14)
                .background(.white, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(GeoMeNowTheme.neutral200))
            Text(L10n.format("schedule_note_count", vm.note.count, vm.noteLimit))
                .font(.caption2)
                .foregroundStyle(GeoMeNowTheme.neutral500)
                .frame(maxWidth: .infinity, alignment: .trailing)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(["schedule_chip_parking", "schedule_chip_amenities", "schedule_chip_pets", "schedule_chip_service"], id: \.self) { key in
                        Button(LocalizedStringKey(key)) { vm.appendChip(L10n.string(key)) }
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(GeoMeNowTheme.teal50, in: Capsule())
                            .foregroundStyle(GeoMeNowTheme.teal700)
                    }
                }
            }
            aiSuggestion
        }
        .padding(14)
        .geoCard()
    }

    private var aiSuggestion: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("schedule_ai_title").font(.subheadline.bold())
                Spacer()
                Text("schedule_ai_personalized")
                    .font(.caption2.bold())
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(.white.opacity(0.7), in: Capsule())
            }
            Text("schedule_ai_agent_ready").font(.caption).foregroundStyle(GeoMeNowTheme.teal700)
            Button("schedule_add_to_note") {
                vm.appendChip(L10n.string("schedule_ai_default_note"))
            }
            .font(.caption.weight(.bold))
            .foregroundStyle(GeoMeNowTheme.teal700)
        }
        .padding(12)
        .background(
            LinearGradient(colors: [GeoMeNowTheme.teal50, Color.white], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 14)
        )
    }

    private func agentCard(_ agent: Agent?) -> some View {
        HStack(spacing: 12) {
            Circle().fill(GeoMeNowTheme.teal50).frame(width: 52, height: 52)
                .overlay(Text(String(agent?.name.prefix(1) ?? "A")).font(.headline))
            VStack(alignment: .leading, spacing: 3) {
                Text("schedule_agent_greet_title").font(.subheadline.bold())
                Text(agent?.name ?? L10n.string("schedule_your_agent")).font(.headline)
                Text("\(agent?.title ?? L10n.string("schedule_agent_default_title")) · ★ \(String(format: "%.1f", agent?.rating ?? 4.9))")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(14)
        .geoCard()
    }

    private var reviewCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("schedule_viewing_details").font(.title3.bold())
            detail("schedule_stat_date", vm.formattedDate(.full))
            detail("schedule_stat_time", vm.selectedSlot.map { L10n.string($0) } ?? L10n.string("schedule_no_slot_selected"))
            detail("schedule_stat_duration", L10n.format("schedule_duration_minutes", vm.durationMinutes))
            detail("schedule_viewing_type", L10n.string(vm.type == "virtual" ? "schedule_type_virtual" : "schedule_type_in_person"))
            if !vm.note.isEmpty { detail("schedule_note_title", vm.note) }
        }
        .padding(14)
        .geoCard()
    }

    private func detail(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(LocalizedStringKey(label)).foregroundStyle(.secondary)
            Spacer()
            Text(value).fontWeight(.semibold).multilineTextAlignment(.trailing)
        }
    }

    private var footer: some View {
        VStack(spacing: 10) {
            if let error = vm.error {
                Text(error).font(.caption.weight(.semibold)).foregroundStyle(GeoMeNowTheme.error)
            }
            HStack {
                Image(systemName: "calendar")
                Text(vm.selectedSlot == nil ? L10n.string("schedule_no_slot_selected") : "\(vm.formattedDate(.medium)) · \(L10n.string(vm.selectedSlot ?? "")) · \(L10n.format("schedule_duration_min", vm.durationMinutes))")
                    .font(.caption.weight(.semibold))
                Spacer()
            }
            .foregroundStyle(GeoMeNowTheme.neutral700)
            GeoPrimaryButton(title: vm.isSubmitting ? "schedule_confirming" : "schedule_confirm_viewing", icon: "checkmark") {
                vm.submit()
            }
            .disabled(!vm.canConfirm)
            Button(action: onCancel) {
                Label("schedule_cancel_viewing", systemImage: "xmark")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(GeoMeNowTheme.neutral600)
            }
        }
        .padding(16)
        .background(.white)
        .shadow(color: .black.opacity(0.08), radius: 12, y: -4)
    }

    private var confirmationOverlay: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "calendar.badge.checkmark")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .background(GeoMeNowTheme.teal500, in: Circle())
                Text("schedule_confirmation_title").font(.title2.bold())
                Text(confirmationBody)
                    .font(.subheadline)
                    .foregroundStyle(GeoMeNowTheme.neutral600)
                    .multilineTextAlignment(.center)
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(vm.formattedDate(.medium)) · \(L10n.string(vm.selectedSlot ?? "")) · \(L10n.format("schedule_duration_min", vm.durationMinutes))")
                        .font(.subheadline.bold())
                    Text(vm.property?.title ?? "")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(GeoMeNowTheme.neutral100, in: RoundedRectangle(cornerRadius: 14))
                GeoPrimaryButton(title: "schedule_back_to_home", icon: "house") { onFinish() }
                Button("schedule_view_in_messages", action: onFinish)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(GeoMeNowTheme.teal700)
            }
            .padding(22)
            .background(.white, in: RoundedRectangle(cornerRadius: 28))
            .padding(24)
        }
    }

    private var confirmationBody: String {
        let agent = vm.property?.agent?.name ?? L10n.string("schedule_your_agent")
        return L10n.string("schedule_confirmation_body_prefix")
            + agent
            + L10n.string("schedule_confirmation_body_mid")
            + L10n.string("schedule_confirmation_messages")
            + L10n.string("schedule_confirmation_body_suffix")
    }
}
