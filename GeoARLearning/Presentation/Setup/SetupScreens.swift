import SwiftUI

struct SetupStepRoute: View {
    let onComplete: () -> Void
    @EnvironmentObject private var session: GeoMeNowSession
    @State private var page = 0
    @State private var intent = "rent"
    @State private var buyMode = true
    @State private var minBudget = 0.0
    @State private var maxBudget = 500_000.0
    @State private var selectedAreas: Set<String> = ["setup_area_downtown_dubai"]
    @State private var query = ""
    @State private var useLocation = false

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    hero
                    progress
                    card
                        .padding(16)
                }
            }
            footer
        }
        .background(GeoMeNowTheme.neutral100)
        .id(session.locale.identifier)
    }

    private var header: some View {
        HStack {
            if let logo = bundledImage(named: "geomenow_logo") {
                Image(uiImage: logo).resizable().scaledToFit().frame(height: 44)
            }
            Spacer()
            if page == 0 {
                Button(L10n.string("setup_skip_for_now")) { onComplete() }
                    .font(.system(size: 13))
                    .foregroundStyle(GeoMeNowTheme.neutral500)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.white)
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.string(page == 2 ? "setup_search_almost" : "setup_quick_setup"))
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white.opacity(0.85))
            HStack(spacing: 12) {
                Image(systemName: "wand.and.stars")
                    .foregroundStyle(GeoMeNowTheme.teal500)
                    .frame(width: 44, height: 44)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.string(page == 2 ? "setup_search_where" : "setup_personalize_title"))
                        .font(.system(size: 22, weight: .heavy))
                        .foregroundStyle(.white)
                    Text(L10n.string(page == 2 ? "setup_search_where_sub" : "setup_personalize_subtitle"))
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.9))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(GeoMeNowTheme.teal500, in: UnevenRoundedRectangle(bottomLeadingRadius: 28, bottomTrailingRadius: 28))
    }

    private var progress: some View {
        VStack(spacing: 8) {
            HStack {
                Text(L10n.format("setup_step_of_3", page + 1)).font(.system(size: 11, weight: .bold)).foregroundStyle(GeoMeNowTheme.teal700)
                Spacer()
                Text(L10n.format("setup_step_percent", (page + 1) * 33 + (page == 2 ? 1 : 0)))
                    .font(.system(size: 11, weight: .bold)).foregroundStyle(GeoMeNowTheme.teal700)
            }
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { index in
                    Capsule().fill(index <= page ? GeoMeNowTheme.teal500 : GeoMeNowTheme.neutral200).frame(height: 5)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }

    @ViewBuilder
    private var card: some View {
        VStack(alignment: .leading, spacing: 16) {
            switch page {
            case 0: intentCard
            case 1: budgetCard
            default: areasCard
            }
        }
        .padding(16)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 22))
    }

    private var intentCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            cardHeader(icon: "house.fill", title: "setup_looking_for", subtitle: "setup_looking_for_sub")
            HStack(spacing: 10) {
                intentOption("buy", "setup_intent_buy", "key.fill")
                intentOption("rent", "setup_intent_rent", "building.2.fill")
                intentOption("both", "setup_intent_both", "square.stack.3d.up.fill")
            }
        }
    }

    private func intentOption(_ key: String, _ title: String, _ icon: String) -> some View {
        let selected = intent == key
        return Button {
            intent = key
            buyMode = key != "rent"
            applyDefaultBudget()
        } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundStyle(selected ? .white : GeoMeNowTheme.neutral600)
                    .frame(width: 40, height: 40)
                    .background(selected ? GeoMeNowTheme.teal500 : GeoMeNowTheme.neutral100, in: Circle())
                Text(L10n.string(title)).font(.system(size: 14, weight: selected ? .bold : .medium)).foregroundStyle(GeoMeNowTheme.neutral900)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(selected ? GeoMeNowTheme.teal50 : .white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(selected ? GeoMeNowTheme.teal500 : GeoMeNowTheme.neutral200, lineWidth: 1.5))
        }
    }

    private var budgetCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                cardHeader(icon: "creditcard.fill", title: "setup_budget_title", subtitle: "setup_budget_sub")
                Spacer()
                HStack(spacing: 0) {
                    modePill(L10n.string("setup_intent_rent"), !buyMode) {
                        buyMode = false
                        applyDefaultBudget()
                    }
                    modePill(L10n.string("setup_intent_buy"), buyMode) {
                        buyMode = true
                        applyDefaultBudget()
                    }
                }
                .padding(4)
                .background(GeoMeNowTheme.neutral100, in: Capsule())
            }
            Text(L10n.string("setup_quick_presets")).font(.system(size: 11, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral500)
            FlexibleChips(items: currentPresets.map(\.label), selected: currentPresets.first { $0.min == minBudget && $0.max == maxBudget }?.label) { label in
                if let preset = currentPresets.first(where: { $0.label == label }) {
                    minBudget = preset.min
                    maxBudget = preset.max
                }
            }
            HStack {
                Rectangle().fill(GeoMeNowTheme.neutral200).frame(height: 1)
                Text(L10n.string("setup_or_manual")).font(.system(size: 11, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral500)
                Rectangle().fill(GeoMeNowTheme.neutral200).frame(height: 1)
            }
            HStack(spacing: 10) {
                budgetField(L10n.string("setup_min_budget"), minBudget) { minBudget = $0 }
                budgetField(L10n.string("setup_max_budget"), maxBudget) { maxBudget = $0 }
            }
            aiBanner(L10n.format("setup_ai_matches", matchCount))
        }
    }

    private var areasCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            cardHeader(icon: "map.fill", title: "setup_search_where", subtitle: "setup_search_hint")
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(GeoMeNowTheme.neutral500)
                TextField(L10n.string("setup_search_placeholder"), text: $query)
                Image(systemName: "mic.fill").foregroundStyle(GeoMeNowTheme.neutral500)
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .background(GeoMeNowTheme.neutral100, in: RoundedRectangle(cornerRadius: 14))
            HStack {
                Image(systemName: "location.fill").foregroundStyle(GeoMeNowTheme.teal500)
                    .frame(width: 36, height: 36).background(GeoMeNowTheme.teal50, in: Circle())
                VStack(alignment: .leading) {
                    Text(L10n.string("setup_use_location")).font(.system(size: 14, weight: .semibold))
                    Text(L10n.string("setup_use_location_sub")).font(.system(size: 12)).foregroundStyle(GeoMeNowTheme.neutral500)
                }
                Spacer()
                Toggle("", isOn: $useLocation).labelsHidden().tint(GeoMeNowTheme.teal500)
            }
            .padding(10)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(GeoMeNowTheme.neutral200))
            FlexibleChips(items: filteredAreas, selectedSet: selectedAreas) { key in
                if selectedAreas.contains(key) { selectedAreas.remove(key) } else { selectedAreas.insert(key) }
            }
            aiBanner(L10n.format("setup_ai_area_matches", 120 + selectedAreas.count * 90))
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "lightbulb.fill").foregroundStyle(GeoMeNowTheme.warning)
                Text(L10n.string(page == 1 ? "setup_budget_tip" : page == 2 ? "setup_areas_tip" : "setup_change_later"))
                    .font(.system(size: 12)).foregroundStyle(GeoMeNowTheme.neutral500)
            }
            HStack(spacing: 10) {
                if page > 0 {
                    Button { page -= 1 } label: {
                        Image(systemName: "chevron.left")
                            .foregroundStyle(GeoMeNowTheme.teal500)
                            .frame(width: 52, height: 52)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(GeoMeNowTheme.neutral200))
                    }
                }
                Button(action: advance) {
                    HStack {
                        Text(L10n.string(page == 2 ? "setup_start_exploring" : "setup_continue")).font(.headline.bold())
                        Spacer()
                        Image(systemName: "arrow.right")
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .frame(height: 52)
                    .background(GeoMeNowTheme.teal500, in: Capsule())
                }
            }
            if page == 2 {
                Text(L10n.string("setup_prefs_footer")).font(.system(size: 11)).foregroundStyle(GeoMeNowTheme.neutral500)
            }
        }
        .padding(16)
        .background(Color.white)
    }

    private func cardHeader(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundStyle(GeoMeNowTheme.teal500)
                .frame(width: 36, height: 36).background(GeoMeNowTheme.teal50, in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.string(title)).font(.system(size: 16, weight: .bold))
                Text(L10n.string(subtitle)).font(.system(size: 12)).foregroundStyle(GeoMeNowTheme.neutral500)
            }
        }
    }

    private func modePill(_ title: String, _ selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.system(size: 13, weight: .bold))
                .foregroundStyle(selected ? .white : GeoMeNowTheme.neutral600)
                .padding(.horizontal, 14).padding(.vertical, 6)
                .background(selected ? GeoMeNowTheme.teal500 : .white, in: Capsule())
        }
    }

    private func budgetField(_ label: String, _ value: Double, onChange: @escaping (Double) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.system(size: 11, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral500)
            Text(formatBudget(value)).font(.system(size: 15, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(GeoMeNowTheme.neutral300))
        }
    }

    private func aiBanner(_ text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "sparkles").foregroundStyle(.white)
                .frame(width: 28, height: 28).background(GeoMeNowTheme.aiPurple, in: Circle())
            Text(text).font(.system(size: 13, weight: .semibold)).foregroundStyle(Color(red: 0.29, green: 0.08, blue: 0.55))
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(red: 0.95, green: 0.90, blue: 0.96), in: RoundedRectangle(cornerRadius: 14))
    }

    private var currentPresets: [BudgetPreset] { buyMode ? BudgetPreset.buy : BudgetPreset.rent }
    private var matchCount: Int { max(18, min(480, 142 + Int((maxBudget - minBudget) / 50_000))) }
    private var areaKeys: [String] {
        ["setup_area_downtown_dubai", "setup_area_business_bay", "setup_area_jvc", "setup_area_palm", "setup_area_difc", "setup_area_ranches", "setup_area_city_walk", "setup_area_al_barsha", "setup_area_mirdif", "setup_area_dubai_hills"]
    }
    private var filteredAreas: [String] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return areaKeys }
        return areaKeys.filter { L10n.string($0).localizedCaseInsensitiveContains(q) }
    }

    private func applyDefaultBudget() {
        let preset = currentPresets[0]
        minBudget = preset.min
        maxBudget = preset.max
    }

    private func advance() {
        if page < 2 {
            page += 1
            return
        }
        let modes: [TransactionMode]
        switch intent {
        case "buy": modes = [.buy]
        case "both": modes = [.buy, .rent]
        default: modes = [.rent]
        }
        session.mode = buyMode ? .buy : .rent
        session.preferences = UserPreferences(
            transactionModes: modes,
            budget: PreferenceBudget(min: minBudget, max: maxBudget, currency: "USD", period: buyMode ? nil : "month"),
            preferredAreas: selectedAreas.map { L10n.string($0) },
            propertyTypes: [.apartment],
            bedsMin: 0,
            bathsMin: 0,
            interests: []
        )
        onComplete()
    }

    private func formatBudget(_ value: Double) -> String {
        if value >= 1_000_000 { return String(format: "$ %.1fM", value / 1_000_000) }
        if value >= 1_000 { return "$ \(Int(value / 1000))k" }
        return "$ \(Int(value))"
    }
}

private struct BudgetPreset {
    let label: String
    let min: Double
    let max: Double
    static let buy = [
        BudgetPreset(label: "setup_preset_under_500k", min: 0, max: 500_000),
        BudgetPreset(label: "setup_preset_500k_1m", min: 500_000, max: 1_000_000),
        BudgetPreset(label: "setup_preset_1m_2m", min: 1_000_000, max: 2_000_000),
        BudgetPreset(label: "setup_preset_2m_plus", min: 2_000_000, max: 10_000_000)
    ]
    static let rent = [
        BudgetPreset(label: "setup_preset_under_2k", min: 0, max: 2_000),
        BudgetPreset(label: "setup_preset_2k_4k", min: 2_000, max: 4_000),
        BudgetPreset(label: "setup_preset_4k_8k", min: 4_000, max: 8_000),
        BudgetPreset(label: "setup_preset_8k_plus", min: 8_000, max: 20_000)
    ]
}

private struct FlexibleChips: View {
    let items: [String]
    var selected: String? = nil
    var selectedSet: Set<String>? = nil
    let onTap: (String) -> Void

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(items, id: \.self) { item in
                let isOn = selectedSet?.contains(item) == true || selected == item
                Button { onTap(item) } label: {
                    HStack(spacing: 6) {
                        Text(L10n.string(item)).font(.system(size: 13, weight: .semibold))
                        if isOn { Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)) }
                    }
                    .foregroundStyle(isOn ? .white : GeoMeNowTheme.neutral700)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(isOn ? GeoMeNowTheme.teal500 : .white, in: Capsule())
                    .overlay(Capsule().stroke(isOn ? GeoMeNowTheme.teal500 : GeoMeNowTheme.neutral300))
                }
            }
        }
    }
}

private struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, point) in result.origins.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), proposal: .unspecified)
        }
    }
    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, origins: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowH: CGFloat = 0
        var origins: [CGPoint] = []
        for sub in subviews {
            let size = sub.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowH + spacing
                rowH = 0
            }
            origins.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            rowH = max(rowH, size.height)
        }
        return (CGSize(width: maxWidth.isFinite ? maxWidth : x, height: y + rowH), origins)
    }
}

struct LocationGateRoute: View {
    let onContinue: () -> Void
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "location.fill.viewfinder").font(.system(size: 56)).foregroundStyle(GeoMeNowTheme.teal500)
            Text(L10n.string("location_gate_title")).font(.largeTitle.bold())
            Text(L10n.string("location_gate_body"))
                .multilineTextAlignment(.center).foregroundStyle(GeoMeNowTheme.neutral600)
            GeoPrimaryButton(title: "location_gate_allow") { onContinue() }
        }.padding(24)
    }
}
