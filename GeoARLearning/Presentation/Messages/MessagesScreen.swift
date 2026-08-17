import SwiftUI

struct MessagesRoute: View {
    let container: AppContainer
    let navigate: (AppScreen) -> Void
    @EnvironmentObject private var session: GeoMeNowSession
    @StateObject private var vm: MessagesViewModel
    @State private var showGuestScheduleAlert = false

    init(container: AppContainer, navigate: @escaping (AppScreen) -> Void) {
        self.container = container
        self.navigate = navigate
        _vm = StateObject(wrappedValue: MessagesViewModel(
            repository: container.messagingRepository,
            viewingRepository: container.viewingRepository
        ))
    }

    private func requestSchedule(_ propertyID: String) {
        if session.canSchedule {
            navigate(.schedule(propertyID))
        } else {
            showGuestScheduleAlert = true
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            MessagesHeader(activeCount: vm.conversations.count, query: $vm.searchQuery)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    GeoChatBanner {
                        navigate(.aiChat)
                    }
                    if vm.isLoading {
                        ProgressView().frame(maxWidth: .infinity).padding(30)
                    } else if let error = vm.error {
                        ErrorCard(message: error) { vm.load() }
                    } else if vm.filteredConversations.isEmpty {
                        MessagesEmptyBlock(
                            onAskAI: { navigate(.aiChat) },
                            onExplore: { navigate(.explore) }
                        )
                    } else {
                        HStack {
                            Text(L10n.string("messages_property_conversations"))
                                .font(.system(size: 18, weight: .heavy))
                            Spacer()
                            if vm.unreadTotal > 0 {
                                Text(L10n.format("messages_unread_count", vm.unreadTotal))
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(GeoMeNowTheme.teal700)
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(GeoMeNowTheme.teal50, in: Capsule())
                            }
                        }
                        ForEach(vm.filteredConversations) { conversation in
                            ConversationRow(conversation: conversation) {
                                navigate(.agentChat(conversation.id))
                            }
                        }
                        if !vm.upcoming.isEmpty {
                            HStack {
                                Text(L10n.string("messages_upcoming_viewings"))
                                    .font(.system(size: 18, weight: .heavy))
                                Spacer()
                                Text(L10n.string("messages_see_all"))
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(GeoMeNowTheme.teal500)
                            }
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(vm.upcoming) { viewing in
                                        UpcomingViewingTile(viewing: viewing) {
                                            requestSchedule(viewing.property.id)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    QuickActionsRow(
                        onAskAI: { navigate(.aiChat) },
                        onSaved: { navigate(.saved) },
                        onBook: {
                            if let id = vm.conversations.first?.property.id {
                                requestSchedule(id)
                            }
                        },
                        onHistory: { navigate(.arHistory) }
                    )
                }
                .padding(16)
                .padding(.bottom, 24)
            }
            .background(GeoMeNowTheme.neutral100)
        }
        .task { vm.load() }
        .alert(L10n.string("guest_schedule_title"), isPresented: $showGuestScheduleAlert) {
            Button(L10n.string("auth_sign_in")) { session.signOut() }
            Button(L10n.string("ar_dismiss"), role: .cancel) {}
        } message: {
            Text(L10n.string("guest_schedule_body"))
        }
    }
}

private struct MessagesHeader: View {
    let activeCount: Int
    @Binding var query: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.string("messages_title"))
                .font(.system(size: 30, weight: .heavy))
                .foregroundStyle(.white)
            Text(L10n.format("messages_subtitle", activeCount))
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.88))
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(GeoMeNowTheme.teal500)
                TextField("", text: $query, prompt: Text(L10n.string("messages_search_hint")).foregroundStyle(GeoMeNowTheme.neutral400))
                Image(systemName: "mic.fill").foregroundStyle(GeoMeNowTheme.teal500)
            }
            .padding(.horizontal, 14)
            .frame(height: 46)
            .background(.white, in: Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [GeoMeNowTheme.teal500, GeoMeNowTheme.teal700], startPoint: .top, endPoint: .bottom)
        )
    }
}

private struct GeoChatBanner: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: "brain.head.profile")
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(GeoMeNowTheme.aiPurple, in: RoundedRectangle(cornerRadius: 12))
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text(L10n.string("messages_ai")).font(.headline).foregroundStyle(.white)
                            Text(L10n.string("messages_live"))
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Color(red: 0.18, green: 0.49, blue: 0.20), in: Capsule())
                        }
                        Text(L10n.string("messages_ai_subtitle"))
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                            .multilineTextAlignment(.leading)
                    }
                    Spacer()
                    Image(systemName: "arrow.right")
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(GeoMeNowTheme.teal500, in: Circle())
                }
                HStack(spacing: 8) {
                    bannerChip("chart.line.uptrend.xyaxis", "messages_ai_trends")
                    bannerChip("mappin.and.ellipse", "messages_ai_neighbourhood")
                }
            }
            .padding(16)
            .background(
                LinearGradient(colors: [Color(red: 0.23, green: 0.10, blue: 0.48), Color(red: 0.18, green: 0.09, blue: 0.44)], startPoint: .top, endPoint: .bottom),
                in: RoundedRectangle(cornerRadius: 20)
            )
        }
        .buttonStyle(.plain)
    }

    private func bannerChip(_ icon: String, _ key: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).foregroundStyle(GeoMeNowTheme.teal500).font(.caption)
            Text(L10n.string(key)).font(.system(size: 12, weight: .semibold)).foregroundStyle(GeoMeNowTheme.teal700)
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(.white, in: Capsule())
    }
}

private struct MessagesEmptyBlock: View {
    let onAskAI: () -> Void
    let onExplore: () -> Void
    var body: some View {
        VStack(spacing: 10) {
            Text(L10n.string("messages_empty")).font(.system(size: 22, weight: .heavy))
            Text(L10n.string("messages_empty_body"))
                .font(.system(size: 14))
                .foregroundStyle(GeoMeNowTheme.neutral500)
                .multilineTextAlignment(.center)
            if let image = bundledImage(named: "messages_empty_art") {
                Image(uiImage: image).resizable().scaledToFit().frame(height: 180)
            } else {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(GeoMeNowTheme.teal100)
                    .padding(.vertical, 24)
            }
            Button(action: onAskAI) {
                Label(L10n.string("messages_ask_ai"), systemImage: "brain.head.profile")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity).frame(height: 48)
                    .background(GeoMeNowTheme.teal500, in: RoundedRectangle(cornerRadius: 14))
            }
            Button(action: onExplore) {
                Label(L10n.string("messages_explore_properties"), systemImage: "magnifyingglass")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(GeoMeNowTheme.teal700)
                    .frame(maxWidth: .infinity).frame(height: 48)
                    .background(.white, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(GeoMeNowTheme.teal500))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

private struct QuickActionsRow: View {
    let onAskAI: () -> Void
    let onSaved: () -> Void
    let onBook: () -> Void
    let onHistory: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.string("messages_quick_actions")).font(.system(size: 18, weight: .heavy))
            HStack(spacing: 8) {
                tile("brain.head.profile", "messages_ask_ai_short", GeoMeNowTheme.aiPurple, onAskAI)
                tile("heart.fill", "messages_saved", GeoMeNowTheme.teal500, onSaved)
                tile("calendar", "messages_book_viewing", GeoMeNowTheme.teal500, onBook)
                tile("camera.viewfinder", "messages_ar_history", GeoMeNowTheme.teal500, onHistory)
            }
        }
    }

    private func tile(_ icon: String, _ key: String, _ tint: Color, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon).foregroundStyle(tint).font(.system(size: 18))
                Text(L10n.string(key))
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(GeoMeNowTheme.neutral700)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(.white, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

private struct ConversationRow: View {
    let conversation: Conversation
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                PropertyImage(propertyID: conversation.property.id)
                    .frame(width: 58, height: 58)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(conversation.property.title).font(.system(size: 14, weight: .bold)).lineLimit(1)
                        Spacer()
                        Text(conversation.lastMessage.sentAt.prefix(10))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Text(conversation.property.priceLabel)
                        .font(.caption)
                        .foregroundStyle(GeoMeNowTheme.neutral500)
                    HStack(spacing: 6) {
                        Text(conversation.agent.name).font(.caption.weight(.semibold))
                        Text(L10n.string("messages_verified_agent"))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(GeoMeNowTheme.teal500)
                    }
                    statusChip
                    HStack {
                        Text(conversation.lastMessage.preview)
                            .font(.caption)
                            .foregroundStyle(GeoMeNowTheme.neutral600)
                            .lineLimit(1)
                        Spacer()
                        if conversation.lastMessage.unreadCount > 0 {
                            Text("\(conversation.lastMessage.unreadCount)")
                                .font(.caption2.bold())
                                .foregroundStyle(.white)
                                .frame(width: 20, height: 20)
                                .background(GeoMeNowTheme.teal500, in: Circle())
                        }
                    }
                }
            }
            .padding(12)
            .background(.white, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(GeoMeNowTheme.neutral200))
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var statusChip: some View {
        let key: String? = {
            switch conversation.statusPill {
            case "viewing_confirmed": return "messages_status_viewing_confirmed"
            case "ar_tour_ready": return "messages_status_ar_tour_ready"
            case "offer_pending": return "messages_status_offer_pending"
            default: return nil
            }
        }()
        if let key {
            Text(L10n.string(key))
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(conversation.statusPill == "offer_pending" ? Color.orange : GeoMeNowTheme.teal700)
                .padding(.horizontal, 8).padding(.vertical, 3)
                .background(
                    (conversation.statusPill == "offer_pending" ? Color.orange.opacity(0.12) : GeoMeNowTheme.teal50),
                    in: Capsule()
                )
        }
    }
}

private struct UpcomingViewingTile: View {
    let viewing: ViewingAppointment
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .topLeading) {
                    PropertyImage(propertyID: viewing.property.id)
                        .frame(width: 180, height: 92)
                        .clipped()
                    Text(viewing.status.capitalized)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(viewing.status.lowercased().contains("confirm") ? Color.green : Color.orange, in: Capsule())
                        .padding(8)
                }
                Text(viewing.property.title)
                    .font(.system(size: 13, weight: .bold))
                    .lineLimit(1)
                    .padding(.horizontal, 10)
                    .padding(.top, 6)
                HStack {
                    Image(systemName: "calendar").foregroundStyle(GeoMeNowTheme.teal500).font(.caption)
                    Text(String(viewing.slotStart.prefix(16)))
                        .font(.system(size: 11))
                        .foregroundStyle(GeoMeNowTheme.neutral600)
                    Spacer()
                    Text(L10n.string("messages_view"))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(GeoMeNowTheme.teal500)
                }
                .padding(10)
            }
            .frame(width: 180)
            .background(.white, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

struct AgentChatRoute: View {
    let conversationID: String
    let container: AppContainer
    let navigate: (AppScreen) -> Void
    @StateObject private var vm: MessagesViewModel
    @State private var text = ""

    init(conversationID: String, container: AppContainer, navigate: @escaping (AppScreen) -> Void) {
        self.conversationID = conversationID
        self.container = container
        self.navigate = navigate
        _vm = StateObject(wrappedValue: MessagesViewModel(
            repository: container.messagingRepository,
            viewingRepository: container.viewingRepository
        ))
    }

    private var conversation: Conversation? {
        vm.conversations.first { $0.id == conversationID }
    }

    var body: some View {
        VStack(spacing: 0) {
            AgentHeader(conversation: conversation)
            if let conversation {
                PropertyPinnedCard(property: conversation.property) {
                    navigate(.property(conversation.property.id))
                } onAR: {
                    navigate(.propertyAR(conversation.property.id))
                } onNavigate: {
                    navigate(.navigation(conversation.property.id))
                }
                if conversation.statusPill == "viewing_confirmed" {
                    HStack {
                        Image(systemName: "calendar").foregroundStyle(Color.green)
                        Text(L10n.string("messages_status_viewing_confirmed")).font(.subheadline.weight(.semibold))
                        Spacer()
                        Button(L10n.string("agent_chat_reschedule")) {
                            navigate(.schedule(conversation.property.id))
                        }
                        .font(.caption.weight(.bold))
                        .foregroundStyle(GeoMeNowTheme.teal700)
                    }
                    .padding(12)
                    .background(Color.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal, 12)
                    .padding(.top, 8)
                }
            }
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 10) {
                        ForEach(vm.messages) { message in
                            ChatBubble(text: message.text ?? "", isMine: message.sender == "user").id(message.id)
                        }
                    }
                    .padding(16)
                }
                .onChange(of: vm.messages.count) { _, _ in
                    if let id = vm.messages.last?.id {
                        withAnimation { proxy.scrollTo(id, anchor: .bottom) }
                    }
                }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    chip("calendar", "agent_chat_quick_schedule") {
                        if let id = conversation?.property.id { navigate(.schedule(id)) }
                    }
                    chip("camera.viewfinder", "agent_chat_quick_launch_ar") {
                        if let id = conversation?.property.id { navigate(.propertyAR(id)) }
                    }
                    chip("doc.text", "agent_chat_quick_floor_plan") {}
                }
                .padding(.horizontal, 12)
            }
            ChatComposer(text: $text, placeholder: L10n.string("agent_chat_placeholder")) {
                let value = text
                text = ""
                vm.send(conversationID: conversationID, text: value)
            }
        }
        .task {
            vm.load()
            vm.loadMessages(conversationID: conversationID)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func chip(_ icon: String, _ key: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(L10n.string(key), systemImage: icon)
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(.white, in: Capsule())
                .overlay(Capsule().stroke(GeoMeNowTheme.neutral200))
        }
        .buttonStyle(.plain)
    }
}

private struct AgentHeader: View {
    let conversation: Conversation?
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        HStack(spacing: 10) {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .foregroundStyle(GeoMeNowTheme.teal500)
                    .frame(width: 36, height: 36)
                    .background(.white, in: RoundedRectangle(cornerRadius: 10))
            }
            Circle().fill(GeoMeNowTheme.teal50).frame(width: 40, height: 40)
                .overlay(Image(systemName: "person.fill").foregroundStyle(GeoMeNowTheme.teal700))
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(conversation?.agent.name ?? L10n.string("agent_chat_title"))
                        .font(.headline).foregroundStyle(.white)
                    if conversation?.agent.verified == true {
                        Image(systemName: "checkmark.seal.fill").foregroundStyle(.cyan).font(.caption)
                    }
                }
                Text("\(conversation?.property.title ?? "") • \(L10n.string("agent_chat_online"))")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.85))
            }
            Spacer()
            Image(systemName: "phone.fill")
                .foregroundStyle(GeoMeNowTheme.teal700)
                .frame(width: 36, height: 36)
                .background(.white, in: Circle())
        }
        .padding(12)
        .background(GeoMeNowTheme.teal700)
    }
}

private struct PropertyPinnedCard: View {
    let property: ConversationProperty
    let onDetails: () -> Void
    let onAR: () -> Void
    let onNavigate: () -> Void
    var body: some View {
        HStack(spacing: 10) {
            PropertyImage(propertyID: property.id).frame(width: 56, height: 56).clipShape(RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 4) {
                Text(property.title).font(.subheadline.weight(.bold))
                Text(property.priceLabel).font(.caption).foregroundStyle(GeoMeNowTheme.neutral600)
                HStack(spacing: 8) {
                    mini("agent_chat_details", onDetails)
                    mini("agent_chat_ar_short", onAR)
                    mini("property_details_navigate", onNavigate)
                }
            }
            Spacer()
        }
        .padding(12)
        .background(Color(red: 0.90, green: 0.96, blue: 0.98), in: RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    private func mini(_ key: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(L10n.string(key))
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(GeoMeNowTheme.teal700)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity)
    }
}

struct AiChatRoute: View {
    let container: AppContainer
    let navigate: (AppScreen) -> Void
    @StateObject private var vm: AIChatViewModel
    @State private var text = ""
    @Environment(\.dismiss) private var dismiss

    init(container: AppContainer, navigate: @escaping (AppScreen) -> Void) {
        self.container = container
        self.navigate = navigate
        _vm = StateObject(wrappedValue: AIChatViewModel(repository: container.aiChatRepository))
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .foregroundStyle(GeoMeNowTheme.teal500)
                            .frame(width: 36, height: 36)
                            .background(.white, in: RoundedRectangle(cornerRadius: 10))
                    }
                    Circle().fill(Color(red: 0.48, green: 0.25, blue: 0.89)).frame(width: 40, height: 40)
                        .overlay(Image(systemName: "brain.head.profile").foregroundStyle(.white))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.string("ai_assistant_name")).font(.headline).foregroundStyle(.white)
                        Text(L10n.string("ai_online_premium")).font(.caption).foregroundStyle(Color(red: 0.75, green: 0.97, blue: 0.84))
                    }
                    Spacer()
                }
                HStack {
                    Image(systemName: "wand.and.stars").foregroundStyle(.white)
                    Text(L10n.string("ai_analyzing")).font(.caption).foregroundStyle(.white)
                    Spacer()
                    Circle().fill(Color(red: 0.51, green: 0.85, blue: 0.90)).frame(width: 8, height: 8)
                }
                .padding(12)
                .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 16))
            }
            .padding(14)
            .background(Color(red: 0.18, green: 0.09, blue: 0.44))

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        if vm.messages.isEmpty {
                            VStack(spacing: 10) {
                                Text(L10n.string("ai_empty_title")).font(.system(size: 22, weight: .heavy))
                                Text(L10n.string("ai_empty_body"))
                                    .font(.subheadline)
                                    .foregroundStyle(GeoMeNowTheme.neutral500)
                                    .multilineTextAlignment(.center)
                                if let image = bundledImage(named: "messages_empty_art") {
                                    Image(uiImage: image).resizable().scaledToFit().frame(height: 160)
                                }
                                Text(L10n.string("ai_intro"))
                                    .font(.caption)
                                    .foregroundStyle(GeoMeNowTheme.neutral500)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 16)
                        } else {
                            HStack {
                                Rectangle().fill(GeoMeNowTheme.neutral200).frame(height: 1)
                                Text(L10n.string("ai_today")).font(.system(size: 11, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral400)
                                Rectangle().fill(GeoMeNowTheme.neutral200).frame(height: 1)
                            }
                            Text(L10n.string("ai_welcome"))
                                .font(.subheadline)
                                .foregroundStyle(GeoMeNowTheme.neutral500)
                                .frame(maxWidth: .infinity)
                                .multilineTextAlignment(.center)
                            ForEach(vm.messages) { message in
                                ChatBubble(text: message.text, isMine: message.sender == "user").id(message.id)
                            }
                        }
                        if vm.isSending {
                            Text(L10n.string("ai_thinking")).font(.caption).foregroundStyle(GeoMeNowTheme.neutral500)
                        }
                    }
                    .padding(16)
                }
                .onChange(of: vm.messages.count) { _, _ in
                    if let id = vm.messages.last?.id {
                        withAnimation { proxy.scrollTo(id, anchor: .bottom) }
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    chip("slider.horizontal.3", "ai_chip_budget") {
                        let value = L10n.string("ai_chip_budget")
                        text = ""
                        vm.send(value)
                    }
                    chip("map", "ai_chip_map") { navigate(.explore) }
                    chip("calendar", "ai_chip_schedule") {
                        let value = L10n.string("ai_chip_schedule")
                        text = ""
                        vm.send(value)
                    }
                }
                .padding(.horizontal, 12)
            }
            ChatComposer(text: $text, placeholder: L10n.string("ai_placeholder")) {
                let value = text
                text = ""
                vm.send(value)
            }
            Text(L10n.string("ai_disclaimer"))
                .font(.system(size: 11))
                .foregroundStyle(GeoMeNowTheme.neutral400)
                .padding(.bottom, 8)
        }
        .task { vm.load() }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func chip(_ icon: String, _ key: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(L10n.string(key), systemImage: icon)
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(.white, in: Capsule())
                .overlay(Capsule().stroke(GeoMeNowTheme.neutral200))
        }
        .buttonStyle(.plain)
    }
}

private struct ChatComposer: View {
    @Binding var text: String
    let placeholder: String
    let send: () -> Void
    var body: some View {
        HStack(spacing: 8) {
            HStack {
                Image(systemName: "paperclip").foregroundStyle(GeoMeNowTheme.neutral400)
                TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(GeoMeNowTheme.neutral400))
                Image(systemName: "mic.fill").foregroundStyle(GeoMeNowTheme.neutral400)
            }
            .padding(.horizontal, 12)
            .frame(height: 48)
            .background(.white, in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(GeoMeNowTheme.neutral200))
            Button(action: send) {
                Image(systemName: "paperplane.fill")
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(GeoMeNowTheme.teal500, in: RoundedRectangle(cornerRadius: 14))
            }
            .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}
