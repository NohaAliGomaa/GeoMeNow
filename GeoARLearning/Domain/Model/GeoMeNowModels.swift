
import Foundation
import CoreLocation

enum TransactionMode: String, Codable, CaseIterable {
    case rent, buy
}

struct GeoLocation: Codable, Hashable {
    var latitude: Double
    var longitude: Double
}

struct Money: Codable, Hashable {
    var amount: Double
    var currency: String
    var period: String?
}

struct PropertyBadge: Codable, Hashable {
    var value: String
    init(_ value: String) { self.value = value }
}

enum PropertyType: String, Codable, CaseIterable {
    case apartment, townhouse, villa, penthouse, studio, condo, loft, unknown
}

struct PropertySummary: Identifiable, Codable, Hashable {
    let id: String
    var title: String
    var address: String
    var lat: Double
    var lng: Double
    var distanceM: Double
    var price: Money
    var beds: Int
    var baths: Int
    var sqft: Int
    var floor: Int?
    var propertyType: PropertyType
    var badges: [String]
    var aiMatchPercent: Int?
    var thumbnailURL: String?
    var isSaved: Bool

    enum CodingKeys: String, CodingKey {
        case id,title,address,lat,lng
        case distanceM = "distance_m"
        case price,beds,baths,sqft,floor
        case propertyType = "property_type"
        case badges
        case aiMatchPercent = "ai_match_percent"
        case thumbnailURL = "thumbnail_url"
        case isSaved = "is_saved"
    }

    init(id: String, title: String, address: String, lat: Double, lng: Double, distanceM: Double = 0,
         price: Money = Money(amount: 0, currency: "USD", period: nil), beds: Int = 0, baths: Int = 0,
         sqft: Int = 0, floor: Int? = nil, propertyType: PropertyType = .unknown, badges: [String] = [],
         aiMatchPercent: Int? = nil, thumbnailURL: String? = nil, isSaved: Bool = false) {
        self.id=id; self.title=title; self.address=address; self.lat=lat; self.lng=lng; self.distanceM=distanceM
        self.price=price; self.beds=beds; self.baths=baths; self.sqft=sqft; self.floor=floor
        self.propertyType=propertyType; self.badges=badges; self.aiMatchPercent=aiMatchPercent
        self.thumbnailURL=thumbnailURL; self.isSaved=isSaved
    }
}

struct PropertyMedia: Codable, Hashable {
    var id: String
    var url: String
    var label: String?
}

struct PropertyAIMetric: Codable, Hashable {
    var key: String
    var label: String
}
struct PropertyAI: Codable, Hashable {
    var matchPercent: Int?
    var summary: String?
    var deepDive: String?
    var metrics: [PropertyAIMetric]
    enum CodingKeys: String, CodingKey {
        case matchPercent = "match_percent"
        case summary
        case deepDive = "deep_dive"
        case metrics
    }
}

struct Agent: Codable, Hashable, Identifiable {
    var id: String
    var name: String
    var avatarURL: String?
    var title: String
    var rating: Double
    var reviewCount: Int
    var verified: Bool
    var online: Bool

    enum CodingKeys: String, CodingKey {
        case id,name
        case avatarURL = "avatar_url"
        case title,rating
        case reviewCount = "review_count"
        case verified,online
    }

    init(id: String, name: String, avatarURL: String? = nil, title: String = "Verified Agent",
         rating: Double = 4.9, reviewCount: Int = 0, verified: Bool = true, online: Bool = true) {
        self.id=id; self.name=name; self.avatarURL=avatarURL; self.title=title; self.rating=rating
        self.reviewCount=reviewCount; self.verified=verified; self.online=online
    }
}

struct Property: Identifiable, Codable, Hashable {
    let id: String
    var title: String
    var address: String
    var lat: Double
    var lng: Double
    var distanceM: Double
    var price: Money
    var beds: Int
    var baths: Int
    var sqft: Int
    var floor: Int?
    var isSaved: Bool
    var verified: Bool
    var arReady: Bool
    var priceVsAvgPercent: Double?
    var description: String
    var amenities: [String]
    var buildingAmenities: [String]
    var media: [PropertyMedia]
    var ai: PropertyAI?
    var agent: Agent?
    var badges: [String]

    enum CodingKeys: String, CodingKey {
        case id,title,address,lat,lng
        case distanceM = "distance_m"
        case price,beds,baths,sqft,floor
        case isSaved = "is_saved"
        case verified
        case arReady = "ar_ready"
        case priceVsAvgPercent = "price_vs_avg_percent"
        case description,amenities
        case buildingAmenities = "building_amenities"
        case media,ai,agent,badges
    }

    private struct MediaContainer: Codable {
        let images: [PropertyMedia]
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        address = try c.decode(String.self, forKey: .address)
        lat = try c.decode(Double.self, forKey: .lat)
        lng = try c.decode(Double.self, forKey: .lng)
        distanceM = try c.decodeIfPresent(Double.self, forKey: .distanceM) ?? 0
        price = try c.decode(Money.self, forKey: .price)
        beds = try c.decodeIfPresent(Int.self, forKey: .beds) ?? 0
        baths = try c.decodeIfPresent(Int.self, forKey: .baths) ?? 0
        sqft = try c.decodeIfPresent(Int.self, forKey: .sqft) ?? 0
        floor = try c.decodeIfPresent(Int.self, forKey: .floor)
        isSaved = try c.decodeIfPresent(Bool.self, forKey: .isSaved) ?? false
        verified = try c.decodeIfPresent(Bool.self, forKey: .verified) ?? false
        arReady = try c.decodeIfPresent(Bool.self, forKey: .arReady) ?? false
        priceVsAvgPercent = try c.decodeIfPresent(Double.self, forKey: .priceVsAvgPercent)
        description = try c.decodeIfPresent(String.self, forKey: .description) ?? ""
        amenities = try c.decodeIfPresent([String].self, forKey: .amenities) ?? []
        buildingAmenities = try c.decodeIfPresent([String].self, forKey: .buildingAmenities) ?? []
        if let mediaContainer = try? c.decode(MediaContainer.self, forKey: .media) {
            media = mediaContainer.images
        } else {
            media = (try? c.decode([PropertyMedia].self, forKey: .media)) ?? []
        }
        ai = try c.decodeIfPresent(PropertyAI.self, forKey: .ai)
        agent = try c.decodeIfPresent(Agent.self, forKey: .agent)
        badges = try c.decodeIfPresent([String].self, forKey: .badges) ?? []
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id); try c.encode(title, forKey: .title); try c.encode(address, forKey: .address)
        try c.encode(lat, forKey: .lat); try c.encode(lng, forKey: .lng); try c.encode(distanceM, forKey: .distanceM)
        try c.encode(price, forKey: .price); try c.encode(beds, forKey: .beds); try c.encode(baths, forKey: .baths); try c.encode(sqft, forKey: .sqft)
        try c.encodeIfPresent(floor, forKey: .floor); try c.encode(isSaved, forKey: .isSaved); try c.encode(verified, forKey: .verified)
        try c.encode(arReady, forKey: .arReady); try c.encodeIfPresent(priceVsAvgPercent, forKey: .priceVsAvgPercent)
        try c.encode(description, forKey: .description); try c.encode(amenities, forKey: .amenities); try c.encode(buildingAmenities, forKey: .buildingAmenities)
        try c.encode(MediaContainer(images: media), forKey: .media); try c.encodeIfPresent(ai, forKey: .ai); try c.encodeIfPresent(agent, forKey: .agent); try c.encode(badges, forKey: .badges)
    }
}

struct ChatMessage: Identifiable, Codable, Hashable {
    let id: String
    var conversationID: String
    var sender: String
    var type: String
    var text: String?
    var createdAt: String
    enum CodingKeys: String, CodingKey {
        case id; case conversationID = "conversation_id"; case sender,type,text; case createdAt = "created_at"
    }
}

struct AIChatMessage: Identifiable, Codable, Hashable {
    let id: String
    var sender: String
    var text: String
    var createdAt: String
    enum CodingKeys: String, CodingKey { case id,sender,text; case createdAt = "created_at" }
}

struct HomeGreeting: Codable {
    var timeOfDay: String
    var displayName: String
    enum CodingKeys: String, CodingKey { case timeOfDay = "time_of_day"; case displayName = "display_name" }
}

struct HomeArLaunchCard: Codable {
    var nearbyCount: Int
    var radiusM: Int
    var scanReady: Bool
    enum CodingKeys: String, CodingKey { case nearbyCount="nearby_count"; case radiusM="radius_m"; case scanReady="scan_ready" }
}

struct HomeAiCard: Codable {
    var headline: String
    var badges: [String]
    var cta: String
}

struct PreferenceChip: Codable, Identifiable {
    var id: String
    var label: String
    var matched: Bool
}

struct HomeFeed: Codable {
    var greeting: HomeGreeting
    var gpsStatus: String
    var arLaunch: HomeArLaunchCard
    var aiCard: HomeAiCard
    var preferenceChips: [PreferenceChip]
    var activeMode: TransactionMode
    enum CodingKeys: String, CodingKey {
        case greeting
        case gpsStatus="gps_status"
        case arLaunch="ar_launch"
        case aiCard="ai_card"
        case preferenceChips="preference_chips"
        case activeMode="active_mode"
    }
}

struct Conversation: Identifiable, Codable, Hashable {
    let id: String
    var property: ConversationProperty
    var agent: Agent
    var lastMessage: LastMessage
    var statusPill: String
    enum CodingKeys: String, CodingKey { case id,property,agent; case lastMessage="last_message"; case statusPill="status_pill" }
}
struct ConversationProperty: Codable, Hashable {
    var id: String
    var title: String
    var priceLabel: String
    var thumbnailURL: String?
    enum CodingKeys: String, CodingKey { case id,title; case priceLabel="price_label"; case thumbnailURL="thumbnail_url" }
}
struct LastMessage: Codable, Hashable {
    var preview: String
    var sentAt: String
    var unreadCount: Int
    var read: Bool
    enum CodingKeys: String, CodingKey { case preview; case sentAt="sent_at"; case unreadCount="unread_count"; case read }
}

struct ViewingAppointment: Identifiable, Codable, Hashable {
    var id: String
    var property: PropertySummary
    var slotStart: String
    var durationMinutes: Int
    var type: String
    var status: String
    var note: String?
    var agent: Agent
    enum CodingKeys: String, CodingKey { case id,property; case slotStart="slot_start"; case durationMinutes="duration_minutes"; case type,status,note,agent }
    init(id: String, property: PropertySummary, slotStart: String, durationMinutes: Int, type: String, status: String, note: String?, agent: Agent) {
        self.id = id
        self.property = property
        self.slotStart = slotStart
        self.durationMinutes = durationMinutes
        self.type = type
        self.status = status
        self.note = note
        self.agent = agent
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        let raw = try c.decode(ViewingProperty.self, forKey: .property)
        property = PropertySummary(id: raw.id, title: raw.title, address: raw.address, lat: raw.lat ?? 0, lng: raw.lng ?? 0,
                                   distanceM: raw.distanceM ?? 0, price: raw.price, beds: raw.beds ?? 0, baths: raw.baths ?? 0,
                                   sqft: raw.sqft ?? 0, propertyType: .unknown, badges: raw.badges ?? [], thumbnailURL: raw.thumbnailURL)
        slotStart = try c.decode(String.self, forKey: .slotStart)
        durationMinutes = try c.decode(Int.self, forKey: .durationMinutes)
        type = try c.decode(String.self, forKey: .type)
        status = try c.decode(String.self, forKey: .status)
        note = try c.decodeIfPresent(String.self, forKey: .note)
        agent = try c.decode(Agent.self, forKey: .agent)
    }
    private struct ViewingProperty: Codable {
        let id: String; let title: String; let address: String
        let lat: Double?; let lng: Double?; let distanceM: Double?
        let price: Money; let beds: Int?; let baths: Int?; let sqft: Int?
        let badges: [String]?; let thumbnailURL: String?
        enum CodingKeys: String, CodingKey {
            case id,title,address,lat,lng; case distanceM="distance_m"; case price,beds,baths,sqft,badges; case thumbnailURL="thumbnail_url"
        }
    }
}

struct ArOverlay: Identifiable, Codable, Hashable {
    let id: String
    let priceLabel: String
    let subtitle: String
    let lat: Double
    let lng: Double
    let distanceM: Double
    enum CodingKeys: String, CodingKey {
        case id = "property_id"
        case priceLabel = "price_label"
        case subtitle,lat,lng
        case distanceM = "distance_m"
    }
}

struct NavigationStep: Codable, Hashable {
    var instruction: String
    var distanceM: Double
    var maneuver: String
    enum CodingKeys: String, CodingKey { case instruction; case distanceM="distance_m"; case maneuver }
}
struct NavigationRoute: Codable, Hashable {
    var distanceM: Double
    var durationS: Double
    var polyline: String
    var mode: String
    var percentComplete: Double
    var steps: [NavigationStep]
    enum CodingKeys: String, CodingKey {
        case distanceM="distance_m"; case durationS="duration_s"; case polyline,mode
        case progress,steps
    }
    enum ProgressKeys: String, CodingKey { case percentComplete="percent_complete" }
    init(distanceM: Double, durationS: Double, polyline: String = "", mode: String = "walk",
         percentComplete: Double = 0, steps: [NavigationStep] = []) {
        self.distanceM=distanceM; self.durationS=durationS; self.polyline=polyline; self.mode=mode; self.percentComplete=percentComplete; self.steps=steps
    }
    init(from decoder: Decoder) throws {
        let c=try decoder.container(keyedBy: CodingKeys.self)
        distanceM=try c.decode(Double.self, forKey:.distanceM)
        durationS=try c.decode(Double.self, forKey:.durationS)
        polyline=try c.decodeIfPresent(String.self, forKey:.polyline) ?? ""
        mode=try c.decodeIfPresent(String.self, forKey:.mode) ?? "walk"
        steps=try c.decodeIfPresent([NavigationStep].self, forKey:.steps) ?? []
        let p=try c.nestedContainer(keyedBy: ProgressKeys.self, forKey:.progress)
        percentComplete=try p.decodeIfPresent(Double.self, forKey:.percentComplete) ?? 0
    }
    func encode(to encoder: Encoder) throws {
        var c = try encoder.container(keyedBy: CodingKeys.self)
        try c.encode(distanceM, forKey: .distanceM)
        try c.encode(durationS, forKey: .durationS)
        try c.encode(polyline, forKey: .polyline)
        try c.encode(mode, forKey: .mode)
        try c.encode(steps, forKey: .steps)
        var p = try c.nestedContainer(keyedBy: ProgressKeys.self, forKey: .progress)
        try p.encode(percentComplete, forKey: .percentComplete)
    }
}

struct AppUser: Codable, Hashable {
    var id: String
    var fullName: String
    var email: String
    var avatarURL: String?
    var membershipTier: String
    var memberSince: String
    var locale: String
    enum CodingKeys: String, CodingKey {
        case id; case fullName="full_name"; case email; case avatarURL="avatar_url"
        case membership; case locale
    }
    enum MembershipKeys: String, CodingKey { case tier, memberSince="member_since" }
    init(id: String, fullName: String, email: String, avatarURL: String? = nil, membershipTier: String = "standard", memberSince: String = "", locale: String = "en-US") {
        self.id = id; self.fullName = fullName; self.email = email; self.avatarURL = avatarURL
        self.membershipTier = membershipTier; self.memberSince = memberSince; self.locale = locale
    }
    init(from decoder: Decoder) throws {
        let c=try decoder.container(keyedBy:CodingKeys.self)
        id=try c.decode(String.self,forKey:.id); fullName=try c.decode(String.self,forKey:.fullName)
        email=try c.decode(String.self,forKey:.email); avatarURL=try c.decodeIfPresent(String.self,forKey:.avatarURL)
        locale=try c.decodeIfPresent(String.self,forKey:.locale) ?? "en-US"
        let m=try c.nestedContainer(keyedBy:MembershipKeys.self,forKey:.membership)
        membershipTier=try m.decodeIfPresent(String.self,forKey:.tier) ?? "standard"
        memberSince=try m.decodeIfPresent(String.self,forKey:.memberSince) ?? ""
    }
    func encode(to encoder: Encoder) throws {
        var c = try encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(fullName, forKey: .fullName)
        try c.encode(email, forKey: .email)
        try c.encodeIfPresent(avatarURL, forKey: .avatarURL)
        try c.encode(locale, forKey: .locale)
        var m = try c.nestedContainer(keyedBy: MembershipKeys.self, forKey: .membership)
        try m.encode(membershipTier, forKey: .tier)
        try m.encode(memberSince, forKey: .memberSince)
    }
}


struct UserPreferences: Codable, Hashable {
    var transactionModes: [TransactionMode]
    var budget: PreferenceBudget
    var preferredAreas: [String]
    var propertyTypes: [PropertyType]
    var bedsMin: Int
    var bathsMin: Int
    var interests: [String]

    enum CodingKeys: String, CodingKey {
        case transactionModes = "transaction_modes"
        case budget
        case preferredAreas = "preferred_areas"
        case propertyTypes = "property_types"
        case bedsMin = "beds_min"
        case bathsMin = "baths_min"
        case interests
    }
}

struct PreferenceBudget: Codable, Hashable {
    var min: Double
    var max: Double
    var currency: String
    var period: String?
}

struct PermissionStatus: Codable, Hashable {
    var camera: String
    var location: String
    var notifications: String
    var visualPositioning: String
    var arEngine: String
}

struct MockEnvelope<T: Codable>: Codable { let data: T }

enum AppScreen: Hashable {
    case home, explore, ar, messages, profile
    case property(String), saved, arHistory, agentChat(String), aiChat
    case navigation(String), propertyAR(String)
    case schedule(String)
    case profileEdit(String), preferences, permissions
    case cameraAccess, gpsAccess, locationAccess, vpsAccess

    var isFlowDestination: Bool {
        switch self {
        case .schedule, .navigation, .propertyAR:
            return true
        default:
            return false
        }
    }
}

extension Array where Element == AppScreen {
    mutating func navigate(to screen: AppScreen) {
        if screen.isFlowDestination, last?.isFlowDestination == true {
            self[count - 1] = screen
            return
        }
        append(screen)
    }
}

enum BottomTab: CaseIterable, Hashable {
    case home, explore, ar, messages, profile
}
