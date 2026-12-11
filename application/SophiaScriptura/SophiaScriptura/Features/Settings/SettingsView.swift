import SwiftUI

struct SettingsView: View {
    @Bindable var reader: ReaderSession
    @Bindable var narration: ScriptureNarrationSession
    var notes: NotesSession
    var annotations: AnnotationSession
    @ObservedObject var collections: CollectionsStore
    @ObservedObject var companion: CompanionSession
    @ObservedObject var activity: ActivityStore
    @ObservedObject var music: MusicSession
    @ObservedObject var shellPreferences: ShellPreferencesSession
    @ObservedObject var userProfile: UserProfileSession
    @ObservedObject var sophy: SophySession
    @Binding var showMusicLibrary: Bool
    @Environment(\.appTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var showTranslationDownloads = false
    /// The section index stays hidden until the Settings title is tapped; the choice is remembered.
    @AppStorage("settings.sectionIndexVisible") private var showSectionIndex = false
    @StateObject private var settingsToast = SettingsToastCenter()

    private func preference<Value>(_ path: WritableKeyPath<ReaderPreferences, Value>) -> Binding<Value> {
        Binding(get: { reader.preferences[keyPath: path] }, set: { value in
            var preferences = reader.preferences
            preferences[keyPath: path] = value
            reader.updatePreferences(preferences)
        })
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
            HStack(alignment: .top, spacing: 0) {
                if horizontalSizeClass == .regular && showSectionIndex {
                    sectionIndex(proxy)
                        .transition(.move(edge: .leading).combined(with: .opacity))
                }
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    LibraryHeaderTitle(title: "Settings")
                        .contentShape(Rectangle())
                        .onTapGesture {
                            guard horizontalSizeClass == .regular else { return }
                            withAnimation(.easeInOut(duration: 0.25)) { showSectionIndex.toggle() }
                        }
                        .accessibilityAddTraits(horizontalSizeClass == .regular ? .isButton : [])
                        .accessibilityHint(horizontalSizeClass == .regular ? (showSectionIndex ? "Hides the section list" : "Shows the section list") : "")
                        .accessibilityIdentifier("settings.title")

                    if !collections.studyMutationBlocked {
                    profileSection.id(Landmark.profile)
                    ladyWisdomSection.id(Landmark.companion)
                    appearanceSection.id(Landmark.appearance)
                    readingSection.id(Landmark.reading)
                    offlineSection.id(Landmark.offline)
                    scriptureAudioSection.id(Landmark.audio)
                    translationsSection.id(Landmark.translations)
                    providerSection.id(Landmark.provider)
                    musicSection.id(Landmark.music)
                    pictureInPictureSection.id(Landmark.floatingPlayer)
                    shellSection.id(Landmark.tabShortcuts)
                    protectionSection.id(Landmark.protection)
                    archiveSection.id(Landmark.archive)
                    trashSection.id(Landmark.trash)
                    deleteDataSection.id(Landmark.deleteData)
                    } else {
                        Text("Complete study recovery below before changing study data.")
                            .font(.footnote)
                    }
                    backupSection.id(Landmark.backup)
                    aboutSection.id(Landmark.about)
                    if let notice = reader.notice {
                        settingsCard {
                            Text(notice)
                                .font(.footnote)
                                .foregroundStyle(Color(theme.palette.secondary))
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 32)
                // Keep cards at a comfortable reading measure on large iPads.
                .frame(maxWidth: 860, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .accessibilityIdentifier("settings.content")
            }
            }
            .appSurface()
            .toolbar(.hidden, for: .navigationBar)
        }
        .environmentObject(settingsToast)
        .overlay(alignment: .topTrailing) {
            SettingsTransientToast(message: settingsToast.message)
                .animation(.easeOut(duration: 0.2), value: settingsToast.message)
        }
        .sheet(isPresented: $showTranslationDownloads) {
            NavigationStack {
                ScriptureTranslationDownloadsView(session: reader, narration: narration)
            }
        }
    }

    private var profileSection: some View {
        settingsCard {
            NavigationLink {
                SettingsUserProfileView(userProfile: userProfile)
            } label: {
                HStack(spacing: 14) {
                    settingsProfileAvatar(size: 52)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(profileSectionTitle)
                            .font(.headline)
                            .foregroundStyle(Color(theme.palette.ink))
                        Text("Name, birthday, church, and photo")
                            .font(.footnote)
                            .foregroundStyle(Color(theme.palette.secondary))
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color(theme.palette.secondary))
                }
                .padding(.vertical, 4)
            }
            .accessibilityIdentifier("settings.profile")
        }
    }

    private var profileSectionTitle: String {
        let name = userProfile.profile.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? "Your profile" : name
    }

    @ViewBuilder
    private func settingsProfileAvatar(size: CGFloat) -> some View {
        Group {
            if let image = userProfile.profilePhoto {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(Color(theme.palette.secondary))
                    .padding(size * 0.12)
                    .background(Color(theme.palette.paper))
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(Circle().stroke(Color(theme.palette.rule), lineWidth: 1))
        .accessibilityHidden(true)
    }

    private var shellSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeading("Tab shortcuts")
                Text("Add Collection, Add Note, Start Conversation, and Start Activity appear above the tab bar on their tabs.")
                    .font(.footnote)
                    .foregroundStyle(Color(theme.palette.secondary))
                Toggle("Show Add and Start buttons", isOn: Binding(
                    get: { shellPreferences.preferences.showTabActionButtons },
                    set: { shellPreferences.setShowTabActionButtons($0) }
                ))
                .accessibilityIdentifier("settings.shellTabActionsVisible")
            }
        }
    }

    private var protectionSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeading("Protection")
                ProtectionSettingsSection(
                    notesProtected: notes.snapshot.notes.contains { $0.protectionID != nil || !$0.access.notesCredentialIDs.isEmpty },
                    collectionsProtected: collections.hasCollectionsAccessRequirements
                )
            }
        }
    }

    private var pictureInPictureSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeading("Floating Player")
                Toggle("Allow Picture in Picture", isOn: Binding(
                    get: { shellPreferences.preferences.allowPictureInPicture },
                    set: { shellPreferences.setAllowPictureInPicture($0) }
                ))
                .accessibilityIdentifier("settings.allowPictureInPicture")
                Text("Show music and Activity in a floating player when you open PiP. Turning this off closes the floating player; music and Activity continue.")
                    .font(.footnote)
                    .foregroundStyle(Color(theme.palette.secondary))
            }
        }
    }

    private var musicSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeading("Background music")
                Text("Instrumental study tracks play only after you press Play. They continue across tabs and while the iPad is locked.")
                    .font(.footnote)
                    .foregroundStyle(Color(theme.palette.secondary))
                Toggle("Show music button", isOn: Binding(
                    get: { music.preferences.showFloatingControl },
                    set: { music.setShowFloatingControl($0) }
                ))
                .accessibilityIdentifier("settings.musicFabVisible")
                if !music.preferences.showFloatingControl {
                    BackgroundMusicInlineControls(session: music) { showMusicLibrary = true }
                }
                NavigationLink {
                    BackgroundMusicLibraryView(session: music)
                } label: {
                    settingsLinkRow("Choose track")
                }
                .accessibilityIdentifier("settings.musicLibrary")
                if let error = music.loadError {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            }
        }
    }

    private var archiveSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeading("Archive")
                Text("Browse archived notes, collections, and Companion conversations. Unarchive to return them to your library.")
                    .font(.footnote)
                    .foregroundStyle(Color(theme.palette.secondary))
                NavigationLink {
                    SettingsArchiveHubView(notes: notes, collections: collections, companion: companion)
                } label: {
                    settingsLinkRow("Open archive")
                }
                .accessibilityIdentifier("settings.archive")
            }
        }
    }

    private var trashSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeading("Trash")
                Text("Deleted items stay for \(TrashRetention.dayCount) days. Restore them or delete permanently before auto-removal.")
                    .font(.footnote)
                    .foregroundStyle(Color(theme.palette.secondary))
                NavigationLink {
                    SettingsTrashHubView(notes: notes, collections: collections, companion: companion)
                } label: {
                    settingsLinkRow("Open trash")
                }
                .accessibilityIdentifier("settings.trash")
            }
        }
    }

    private var deleteDataSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Delete data")
                    .font(.system(.title3, design: .serif).weight(.semibold))
                    .foregroundStyle(.red)
                Text("Permanently clear notes, collections, conversations, quiz history, reminders, activity history, bookmarks, gleanings, and links on this iPad.")
                    .font(.footnote)
                    .foregroundStyle(Color(theme.palette.secondary))
                NavigationLink {
                    SettingsDeleteDataHubView(
                        notes: notes,
                        collections: collections,
                        companion: companion,
                        activity: activity,
                        sophy: sophy
                    )
                } label: {
                    HStack {
                        Text("Open delete data")
                            .foregroundStyle(.red)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color(theme.palette.secondary))
                    }
                    .padding(.vertical, 4)
                }
                .accessibilityIdentifier("settings.delete")
            }
        }
    }

    private var backupSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeading("Backup data")
                SettingsStudyBackupSection(
                    reader: reader,
                    notes: notes,
                    annotations: annotations,
                    activity: activity,
                    collections: collections,
                    companion: companion,
                    sophy: sophy
                )
            }
        }
    }

    private var ladyWisdomSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 14) {
                sectionHeading("Companion character")
                Toggle("Turn on Companion Character", isOn: Binding(
                    get: { sophy.preferences.enabled },
                    set: { sophy.setEnabled($0) }
                ))
                .accessibilityIdentifier("settings.sophy.enabled")
                Text("Your study companion stays off until you turn this on. They use the same default provider and model as new Companion chats.")
                    .font(.footnote)
                    .foregroundStyle(Color(theme.palette.secondary))
                Picker("Companion", selection: Binding(
                    get: { sophy.preferences.character },
                    set: { sophy.setCharacter($0) }
                )) {
                    ForEach(StudyCompanionCharacter.allCases) { character in
                        Text("\(character.displayName) · \(character.subtitle)").tag(character)
                    }
                }
                .accessibilityIdentifier("settings.sophy.character")
                Toggle("Show idle scripture quotes", isOn: Binding(
                    get: { sophy.preferences.idleScriptureQuotesEnabled },
                    set: { sophy.setIdleScriptureQuotesEnabled($0) }
                ))
                .accessibilityIdentifier("settings.sophy.idleQuotes")
                Picker("Show verse after idling for", selection: Binding(
                    get: { sophy.preferences.idleDelayBeforeQuoteSeconds },
                    set: { sophy.setIdleDelayBeforeQuoteSeconds($0) }
                )) {
                    ForEach(SophyPreferencesStore.idleDelayChoices, id: \.self) { seconds in
                        Text(SophyPreferencesStore.label(for: seconds)).tag(seconds)
                    }
                }
                .disabled(!sophy.preferences.idleScriptureQuotesEnabled)
                .accessibilityIdentifier("settings.sophy.quoteInterval")
                Text("After you idle long enough, one verse from \(sophy.preferences.character.subtitle) stays on screen until you scroll, tap, or move the companion. Quotes pause during active Notes and Scripture annotation.")
                    .font(.footnote)
                    .foregroundStyle(Color(theme.palette.secondary))
            }
        }
    }

    private var appearanceSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 14) {
                sectionHeading("Appearance presets")
                ForEach(ScriptureAppearance.allCases) { appearance in
                    let palette = reader.preferences.palette(for: appearance, colorScheme: colorScheme)
                    let selected = reader.preferences.appearance == appearance
                    Button {
                        var preferences = reader.preferences
                        preferences.appearancePreset = appearance.rawValue
                        reader.updatePreferences(preferences)
                    } label: {
                        let accent = Color(palette.accent)
                        let selectionFill = colorScheme == .dark ? 0.16 : 0.24
                        let selectionStroke = colorScheme == .dark ? 0.62 : 0.92
                        HStack(spacing: 16) {
                            Text("Aa")
                                .font(Font(ScriptureFonts.font(appearance.readingFamily, size: 28)))
                                .frame(width: 54, height: 54)
                                .background(Color(palette.paper), in: RoundedRectangle(cornerRadius: 12))
                                .foregroundStyle(Color(palette.ink))
                                .overlay(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(accent)
                                        .frame(width: 5)
                                }
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(palette.rule)))
                            VStack(alignment: .leading, spacing: 5) {
                                Text(appearance.title).font(.headline)
                                    .foregroundStyle(Color(theme.palette.ink))
                                Text(appearance.readingFamily + " · " + appearance.interfaceFamily)
                                    .font(.caption)
                                    .foregroundStyle(Color(theme.palette.secondary))
                            }
                            Spacer()
                            if selected {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(accent)
                                    .accessibilityHidden(true)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(selected ? accent.opacity(selectionFill) : Color.clear)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(selected ? accent.opacity(selectionStroke) : Color.clear, lineWidth: 2)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("preset." + appearance.rawValue)
                    .accessibilityAddTraits(reader.preferences.appearance == appearance ? [.isSelected] : [])
                }
                backgroundLightControl
            }
        }
    }

    /// Strength and reach of the soft light behind textured presets; lower either when light text feels hard to read.
    private var backgroundLightControl: some View {
        let textured = reader.preferences.appearance.isTextured
        let level = reader.preferences.backgroundLightLevel
        let reach = reader.preferences.backgroundLightReachLevel
        return VStack(alignment: .leading, spacing: 8) {
            Divider().overlay(Color(theme.palette.rule))
            lightSlider(
                title: "Background light",
                valueText: level == 0 ? "Off" : "\(Int((level * 100).rounded()))%",
                accessibilityValue: level == 0 ? "Off" : "\(Int((level * 100).rounded())) percent",
                identifier: "settings.backgroundLight",
                lowIcon: "sun.min", highIcon: "sun.max",
                value: level, range: ReaderPreferences.backgroundLightRange
            ) { preferences, value in
                // Snap near the default so 100% is easy to return to.
                preferences.backgroundLight = abs(value - 1) < 0.05 ? 1 : value
            }
            lightSlider(
                title: "Light reach",
                valueText: reach >= 1 ? "Full page" : "\(Int((reach * 100).rounded()))%",
                accessibilityValue: reach >= 1 ? "Full page" : "\(Int((reach * 100).rounded())) percent",
                identifier: "settings.backgroundLightReach",
                lowIcon: "arrow.up.right.circle", highIcon: "rectangle.expand.vertical",
                value: reach, range: ReaderPreferences.backgroundLightReachRange
            ) { preferences, value in
                preferences.backgroundLightReach = value > 0.97 ? 1 : value
            }
            .padding(.top, 6)
            .disabled(level == 0)
            .opacity(level == 0 ? 0.55 : 1)
            Text(textured
                 ? "Lower the light, or pull it back toward the top-right corner, if text is hard to read. 100% and Full page match the preset’s design."
                 : "Old Paper keeps a plain page, so these have no effect until you choose another preset.")
                .font(.footnote)
                .foregroundStyle(Color(theme.palette.secondary))
        }
        .disabled(!textured)
        .opacity(textured ? 1 : 0.55)
        .padding(.top, 4)
    }

    private func lightSlider(
        title: String, valueText: String, accessibilityValue: String, identifier: String,
        lowIcon: String, highIcon: String, value: Double, range: ClosedRange<Double>,
        update: @escaping (inout ReaderPreferences, Double) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color(theme.palette.ink))
                Spacer()
                Text(valueText)
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(Color(theme.palette.secondary))
            }
            HStack(spacing: 12) {
                Image(systemName: lowIcon)
                    .foregroundStyle(Color(theme.palette.secondary))
                    .accessibilityHidden(true)
                Slider(value: Binding(
                    get: { value },
                    set: { newValue in
                        var preferences = reader.preferences
                        update(&preferences, newValue)
                        reader.updatePreferences(preferences)
                    }
                ), in: range, step: 0.05)
                .tint(Color(theme.palette.accent))
                .accessibilityLabel(title)
                .accessibilityValue(accessibilityValue)
                .accessibilityIdentifier(identifier)
                Image(systemName: highIcon)
                    .foregroundStyle(Color(theme.palette.secondary))
                    .accessibilityHidden(true)
            }
        }
    }

    private var readingSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 14) {
                sectionHeading("Reading")
                Stepper("Text size: \(reader.preferences.sizeStep + 1)", value: preference(\.sizeStep), in: 0...8)
                    .foregroundStyle(Color(theme.palette.ink))
                    .controlSize(.large)
                Picker("Appearance", selection: preference(\.theme)) {
                    Text("System").tag("system")
                    Text("Light").tag("light")
                    Text("Dark").tag("dark")
                }
                .pickerStyle(.segmented)
                .controlSize(.large)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .center)
                .accessibilityIdentifier("settings.theme")
            }
        }
    }

    private var scriptureAudioSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 14) {
                sectionHeading("Scripture audio (BSB)")
                Text("Berean Standard Bible narration from AO Lab. Saved files on this iPad are always used when available.")
                    .font(.footnote)
                    .foregroundStyle(Color(theme.palette.secondary))
                Picker("Playback", selection: Binding(
                    get: { narration.preferences.deliveryMode },
                    set: { narration.setDeliveryMode($0) }
                )) {
                    ForEach(ScriptureNarrationDeliveryMode.allCases, id: \.self) { mode in
                        Text(mode.settingsLabel).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("settings.narration.delivery")
                if narration.preferences.deliveryMode == .streaming {
                    Text("Streams chapter audio over the network when you have not downloaded that chapter.")
                        .font(.footnote)
                        .foregroundStyle(Color(theme.palette.secondary))
                } else {
                    Text("Downloads each chapter to this iPad when you play or use Download all BSB audio in Translation downloads.")
                        .font(.footnote)
                        .foregroundStyle(Color(theme.palette.secondary))
                }
            }
        }
    }

    private var offlineSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 8) {
                sectionHeading("Offline Bible")
                Text("World English Bible (WEB)")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color(theme.palette.ink))
                Text("American English, Protestant edition · eBible.org · Public domain.")
                    .font(.footnote)
                    .foregroundStyle(Color(theme.palette.secondary))
                Link("Edition and public-domain notice", destination: URL(string: "https://ebible.org/engwebp/")!)
                    .font(.subheadline)
            }
        }
    }

    private var translationsSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 8) {
                sectionHeading("Translations")
                Text("Download or sync AO Lab and API.Bible editions. Choosing what you read stays in the Scripture reader.")
                    .font(.footnote)
                    .foregroundStyle(Color(theme.palette.secondary))
                Button("Translation downloads") { showTranslationDownloads = true }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color(theme.palette.accent))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var providerSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeading("Provider keys")
                NavigationLink {
                    CompanionProviderSettingsView(session: companion)
                } label: {
                    settingsLinkRow("Companion providers and models")
                }
                .accessibilityIdentifier("settings.companionProviders")
                NavigationLink {
                    CompanionQuizSettingsView(session: companion)
                } label: {
                    settingsLinkRow("Quiz Me defaults")
                }
                .accessibilityIdentifier("settings.quizDefaults")
                Toggle("Exam mode in Quiz Me", isOn: Binding(
                    get: { companion.examModeEnabled },
                    set: { companion.setExamModeEnabled($0) }
                ))
                .accessibilityIdentifier("settings.quizExamMode")
                Text("When on, Companion opens Exam setup (25, 50, or 100 random questions from the prepared pool) instead of the usual Quiz Me chooser.")
                    .font(.footnote)
                    .foregroundStyle(Color(theme.palette.secondary))
            }
        }
    }

    private var aboutSection: some View {
        settingsCard {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeading("About")
                Text("Version, developer, and open-source licenses.")
                    .font(.footnote)
                    .foregroundStyle(Color(theme.palette.secondary))
                NavigationLink {
                    SettingsAboutView()
                } label: {
                    settingsLinkRow("About Sophia Scriptura")
                }
                .accessibilityIdentifier("settings.about.link")
            }
        }
    }

    private func sectionHeading(_ title: String) -> some View {
        HStack(spacing: 10) {
            if let symbol = Self.sectionSymbols[title] {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color(theme.palette.accent))
                    .frame(width: 30, height: 30)
                    .background(Color(theme.palette.accent).opacity(0.12), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .accessibilityHidden(true)
            }
            Text(title)
                .font(.system(.title3, design: .serif).weight(.semibold))
                .foregroundStyle(Color(theme.palette.ink))
        }
    }

    /// Leading glyphs give the long settings scroll recognizable landmarks.
    private static let sectionSymbols: [String: String] = Dictionary(
        uniqueKeysWithValues: Landmark.allCases.map { ($0.heading, $0.symbol) }
    )

    /// Every Settings card in scroll order; the iPad index jumps between them.
    private enum Landmark: String, CaseIterable, Identifiable {
        case profile, companion, appearance, reading, offline, audio, translations, provider
        case music, floatingPlayer, tabShortcuts, protection, archive, trash, deleteData, backup, about
        var id: String { rawValue }
        /// Matches the card's `sectionHeading` so headings and the index share one glyph.
        var heading: String {
            switch self {
            case .profile: "Profile"
            case .companion: "Companion character"
            case .appearance: "Appearance presets"
            case .reading: "Reading"
            case .offline: "Offline Bible"
            case .audio: "Scripture audio (BSB)"
            case .translations: "Translations"
            case .provider: "Provider keys"
            case .music: "Background music"
            case .floatingPlayer: "Floating Player"
            case .tabShortcuts: "Tab shortcuts"
            case .protection: "Protection"
            case .archive: "Archive"
            case .trash: "Trash"
            case .deleteData: "Delete data"
            case .backup: "Backup data"
            case .about: "About"
            }
        }
        var indexTitle: String {
            switch self {
            case .companion: "Companion"
            case .appearance: "Appearance"
            case .audio: "Scripture audio"
            case .provider: "Provider keys"
            case .music: "Music"
            case .backup: "Backup"
            default: heading
            }
        }
        var symbol: String {
            switch self {
            case .profile: "person.crop.circle"
            case .companion: "sparkles"
            case .appearance: "paintpalette"
            case .reading: "textformat.size"
            case .offline: "arrow.down.circle"
            case .audio: "headphones"
            case .translations: "character.book.closed"
            case .provider: "key"
            case .music: "music.note"
            case .floatingPlayer: "pip"
            case .tabShortcuts: "rectangle.bottomthird.inset.filled"
            case .protection: "lock"
            case .archive: "archivebox"
            case .trash: "trash"
            case .deleteData: "exclamationmark.triangle"
            case .backup: "externaldrive"
            case .about: "info.circle"
            }
        }
    }

    private var visibleLandmarks: [Landmark] {
        collections.studyMutationBlocked ? [.backup, .about] : Landmark.allCases
    }

    private func sectionIndex(_ proxy: ScrollViewProxy) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 2) {
                ForEach(visibleLandmarks) { landmark in
                    Button {
                        withAnimation(.easeInOut(duration: 0.3)) { proxy.scrollTo(landmark, anchor: .top) }
                    } label: {
                        Label {
                            Text(landmark.indexTitle)
                                .foregroundStyle(Color(theme.palette.ink))
                        } icon: {
                            Image(systemName: landmark.symbol)
                                .foregroundStyle(Color(theme.palette.accent))
                                .frame(width: 22)
                        }
                        .font(.subheadline)
                        .frame(maxWidth: .infinity, minHeight: 36, alignment: .leading)
                        .padding(.horizontal, 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("settings.index.\(landmark.rawValue)")
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 64)
            .padding(.bottom, 32)
        }
        .frame(width: 210)
        .background(Color(theme.palette.card).ignoresSafeArea())
        .overlay(alignment: .trailing) {
            Rectangle().fill(Color(theme.palette.rule)).frame(width: 1).ignoresSafeArea()
        }
        .accessibilityLabel("Settings sections")
    }
    private func settingsLinkRow(_ title: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(Color(theme.palette.ink))
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color(theme.palette.secondary))
        }
        .padding(.vertical, 4)
    }

    private func settingsCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .studyCard()
    }
}
