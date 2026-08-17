import SwiftUI

private enum FilterSection: String, Identifiable {
    case full, type, price, beds, area, sort
    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .full: return "search_filters_title"
        case .type: return "search_filter_type"
        case .price: return "search_filter_price"
        case .beds: return "search_filter_beds_baths"
        case .area: return "search_filter_area"
        case .sort: return "search_sort_title"
        }
    }
}

struct SearchRoute: View {
    let container: AppContainer
    let navigate: (AppScreen) -> Void
    @StateObject private var vm: SearchViewModel
    @State private var selectedFilter = "search_filter_type"
    @State private var filterSection: FilterSection?

    init(container: AppContainer, navigate: @escaping (AppScreen) -> Void) {
        self.container = container; self.navigate = navigate
        _vm = StateObject(wrappedValue: SearchViewModel(repository: container.searchRepository, userRepository: container.userRepository))
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 10) {
                    GeoSearchField(text: $vm.query, placeholder: "home_search_placeholder")
                    Button { filterSection = .full } label: {
                        Image(systemName: "slider.horizontal.3")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: 46, height: 46)
                            .background(GeoMeNowTheme.teal500, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .onSubmit(of: .search) { vm.search() }

                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.string("search_recent_searches")).font(.system(size: 11, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral500)
                    HStack(spacing: 8) {
                        Button(L10n.string("search_recent_searches_value")) { vm.query = "Downtown"; vm.search() }.buttonStyle(.plain).geoChip()
                    }
                }

                HStack {
                    Image(systemName: "heart.fill").foregroundStyle(GeoMeNowTheme.teal500)
                    Text(L10n.string("search_saved_searches")).font(.system(size: 11, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral500)
                    Spacer()
                    Text(L10n.format("search_saved_searches_count", 3)).foregroundStyle(GeoMeNowTheme.teal700)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        filterChip("search_filter_type", .type)
                        filterChip("search_filter_price", .price)
                        filterChip("search_filter_beds_baths", .beds)
                        filterChip("search_filter_area", .area)
                    }
                }

                HStack {
                    Text(L10n.format("search_results_count", vm.properties.count)).font(.system(size: 20, weight: .heavy))
                    Spacer()
                    if vm.isLoading { ProgressView() }
                    Button(L10n.string("search_sort")) { filterSection = .sort }
                        .font(.subheadline).foregroundStyle(GeoMeNowTheme.neutral600)
                }

                if let error = vm.error {
                    ErrorCard(message: error) { vm.search() }
                } else if vm.properties.isEmpty && !vm.isLoading {
                    VStack(spacing: 12) {
                        if let image = bundledImage(named: "search_empty_art") {
                            Image(uiImage: image).resizable().scaledToFit().frame(height: 160)
                        }
                        Text(L10n.string("search_empty_title")).font(.title2.bold())
                        Text(L10n.string("search_empty_body")).font(.subheadline).foregroundStyle(GeoMeNowTheme.neutral600).multilineTextAlignment(.center)
                        Button(L10n.string("search_reset_filters")) { resetFilters() }
                            .font(.headline).foregroundStyle(.white)
                            .frame(maxWidth: .infinity).frame(height: 48)
                            .background(GeoMeNowTheme.teal500, in: Capsule())
                        Button(L10n.string("search_explore_nearby")) { navigate(.ar) }
                            .font(.headline).foregroundStyle(GeoMeNowTheme.teal700)
                            .frame(maxWidth: .infinity).frame(height: 48)
                            .overlay(Capsule().stroke(GeoMeNowTheme.teal500))
                    }.frame(maxWidth: .infinity).padding(.vertical, 20)
                } else {
                    ForEach(vm.properties) { property in
                        SearchPropertyCard(property: property,
                                           onOpen: { navigate(.property(property.id)) },
                                           onAR: { navigate(.propertyAR(property.id)) },
                                           onNavigate: { navigate(.navigation(property.id)) },
                                           onSave: { vm.toggleSaved(property.id) })
                    }
                }
            }
            .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 24)
        }
        .background(Color.white)
        .task { if vm.properties.isEmpty { vm.load() } }
        .onChange(of: vm.query) { _, _ in vm.search() }
        .sheet(item: $filterSection) { section in
            SearchFilterSheet(vm: vm, section: section) { filterSection = nil }
                .presentationDetents(section == .full ? [.large] : [.medium, .large])
        }
    }

    private func filterChip(_ key: String, _ section: FilterSection) -> some View {
        Button(L10n.string(key)) {
            selectedFilter = key
            filterSection = section
        }
        .font(.system(size: 12, weight: .semibold))
        .foregroundStyle(selectedFilter == key ? .white : GeoMeNowTheme.neutral700)
        .padding(.horizontal, 15).padding(.vertical, 10)
        .background(selectedFilter == key ? GeoMeNowTheme.teal500 : GeoMeNowTheme.neutral100, in: Capsule())
    }

    private func resetFilters() {
        vm.query = ""; vm.selectedType = nil; vm.maxPrice = 10000; vm.minBeds = 0; vm.minBaths = 0; vm.arOnly = false; vm.search()
    }
}

private struct SearchFilterSheet: View {
    @ObservedObject var vm: SearchViewModel
    let section: FilterSection
    let dismiss: () -> Void

    private let types: [PropertyType] = [.apartment, .townhouse, .condo, .loft, .penthouse]
    private let sortOptions: [(key: String, ascending: Bool?)] = [
        ("search_sort_best_match", nil),
        ("search_sort_distance", nil),
        ("search_sort_price_asc", true),
        ("search_sort_price_desc", false)
    ]

    var body: some View {
        NavigationStack {
            Form {
                if section == .full {
                    Section(L10n.string("search_recent_searches")) {
                        Text(L10n.string("search_recent_searches_value"))
                        Text(L10n.format("search_saved_searches_count", 2))
                    }
                }
                if section == .full || section == .type {
                    Section(L10n.string("search_property_type")) {
                        FlowChipsView {
                            ForEach(types, id: \.rawValue) { type in
                                filterChip(label: localizedType(type), selected: vm.selectedType == type, action: {
                                    vm.setType(vm.selectedType == type ? nil : type)
                                })
                            }
                        }
                    }
                }
                if section == .full || section == .price {
                    Section(L10n.string("search_filter_price")) {
                        Text(L10n.format("search_max_price", Int(vm.maxPrice)))
                        Slider(value: $vm.maxPrice, in: 1000...10000, step: 250)
                    }
                }
                if section == .full || section == .beds {
                    Section(L10n.string("search_filter_beds_baths")) {
                        Text(L10n.format("search_min_beds", vm.minBeds == 0 ? L10n.string("search_any") : "\(vm.minBeds)"))
                        HStack {
                            ForEach(0..<5, id: \.self) { count in
                                filterChip(label: count == 0 ? L10n.string("search_any") : "\(count)+", selected: vm.minBeds == count, action: { vm.minBeds = count })
                            }
                        }
                    }
                }
                if section == .full || section == .area {
                    Section(L10n.string("search_filter_area")) {
                        Text(L10n.format("search_radius", 500))
                        Slider(value: .constant(500), in: 100...5000)
                    }
                }
                if section == .full || section == .sort {
                    Section(L10n.string("search_sort_title")) {
                        FlowChipsView {
                            ForEach(sortOptions, id: \.key) { option in
                                filterChip(label: L10n.string(option.key), selected: isSortSelected(option), action: {
                                    if let ascending = option.ascending {
                                        vm.sortAscendingPrice = ascending
                                        vm.applyFilters()
                                    } else if option.key == "search_sort_best_match" {
                                        vm.sortAscendingPrice = false
                                        vm.applyFilters()
                                    }
                                })
                            }
                        }
                    }
                }
                if section == .full {
                    Section {
                        Toggle(L10n.string("search_ar_ready_only"), isOn: $vm.arOnly)
                    }
                }
            }
            .navigationTitle(L10n.string(section.titleKey))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.string("search_cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.string("search_apply")) {
                        vm.applyFilters()
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
        }
    }

    private func isSortSelected(_ option: (key: String, ascending: Bool?)) -> Bool {
        switch option.key {
        case "search_sort_price_asc": return vm.sortAscendingPrice
        case "search_sort_price_desc": return !vm.sortAscendingPrice
        case "search_sort_best_match": return !vm.sortAscendingPrice
        default: return false
        }
    }

    private func localizedType(_ type: PropertyType) -> String {
        switch type {
        case .apartment: return L10n.string("search_type_apartment")
        case .townhouse: return L10n.string("search_type_townhouse")
        case .condo: return L10n.string("search_type_condo")
        case .loft: return L10n.string("search_type_loft")
        case .penthouse: return L10n.string("search_type_penthouse")
        default: return type.rawValue.capitalized
        }
    }

    private func filterChip(label: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(label, action: action)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(selected ? .white : GeoMeNowTheme.neutral700)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(selected ? GeoMeNowTheme.teal500 : GeoMeNowTheme.neutral100, in: Capsule())
    }
}

private struct FlowChipsView<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 8) { content }
    }
}

struct SearchPropertyCard: View {
    let property: PropertySummary
    let onOpen: () -> Void
    let onAR: () -> Void
    let onNavigate: () -> Void
    let onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .top) {
                Button(action: onOpen) {
                    PropertyImage(propertyID: property.id)
                        .frame(height: 250)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                }.buttonStyle(.plain)
                HStack(alignment: .top) {
                    GeoStatusChip(text: property.badges.contains(where: { $0 == "ar_ready" }) ? "AR Ready" : (property.badges.first?.replacingOccurrences(of: "_", with: " ").capitalized ?? "New"), tone: Color.white.opacity(0.92), foreground: GeoMeNowTheme.teal700)
                    Spacer()
                    Button(action: onSave) {
                        Image(systemName: property.isSaved ? "heart.fill" : "heart")
                            .font(.system(size: 19, weight: .bold))
                            .foregroundStyle(property.isSaved ? .red : .white)
                            .frame(width: 40, height: 40)
                            .background(.black.opacity(0.25), in: Circle())
                    }
                }.padding(14)
            }
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 8) {
                    Text(property.title).font(.system(size: 22, weight: .heavy)).lineLimit(1)
                    Spacer()
                    if let m = property.aiMatchPercent {
                        Text("\(m)% AI Match").font(.system(size: 11, weight: .bold)).foregroundStyle(GeoMeNowTheme.aiPurple).padding(.horizontal, 10).padding(.vertical, 7).background(Color.purple.opacity(0.10), in: Capsule())
                    }
                }
                Text(property.address).font(.system(size: 14)).foregroundStyle(GeoMeNowTheme.neutral500)
                Text(priceLabel(property.price)).font(.system(size: 25, weight: .heavy)).foregroundStyle(GeoMeNowTheme.teal700)
                PropertySpecs(property: property).font(.system(size: 15))
                HStack(spacing: 10) {
                    Button(action: onAR) { Label(L10n.string("search_explore_ar"), systemImage: "viewfinder") }
                        .font(.system(size: 15, weight: .bold)).foregroundStyle(.white).frame(maxWidth: .infinity).frame(height: 48).background(GeoMeNowTheme.teal500, in: Capsule())
                    Button(action: onNavigate) { Label(L10n.string("search_navigate"), systemImage: "location.fill") }
                        .font(.system(size: 15, weight: .bold)).foregroundStyle(GeoMeNowTheme.teal700).frame(maxWidth: .infinity).frame(height: 48).background(.white, in: Capsule()).overlay(Capsule().stroke(GeoMeNowTheme.neutral200, lineWidth: 1.5))
                }
            }.padding(14)
        }
        .background(.white, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(GeoMeNowTheme.neutral200, lineWidth: 1))
        .shadow(color: .black.opacity(0.04), radius: 8, y: 3)
    }
}

private extension View {
    func geoChip() -> some View {
        self.font(.system(size: 14, weight: .semibold)).foregroundStyle(GeoMeNowTheme.teal700).padding(.horizontal, 16).padding(.vertical, 10).background(GeoMeNowTheme.teal50, in: Capsule())
    }
}
