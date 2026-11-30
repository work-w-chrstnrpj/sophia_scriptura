# Sophia Scriptura — A verse is only the beginning

Bravado v0.2.0. Source root: `/Users/chrixcrusher/Documents/Projects/Sophia App`. Source checkpoint: v1.3.2/build 27, README and release notes dated 2026-10-18. Output is a silent 59-second animated portfolio embed and HTML test preview, not a native app port or a video. No native code is changed.

## Audience and creative choice

Audience: portfolio visitors who need to understand the app’s breadth and distinctive value. Promise: Scripture, handwriting, reflection, contextual questions, review and habits can belong to one study workspace.

Directions considered: (1) “Your study, connected” — a capability montage; (2) “A quiet daily ritual” — a habit-led story; (3) “A verse is only the beginning” — follow one passage through the product. Selected (3): it provides an emotional opening and a concrete thread across major capabilities without a navigation tour. Tone: thoughtful, assured, editorial; an advertisement for the work, not a claim of public distribution.

## Documentation discovery and drift

Read README.md, docs/product-specification/product-specification.md, docs/releases/v1.3.2.md, and relevant design specs for Notes, Companion, Collections, Activity and UX. Several older design-spec opening status lines still describe unimplemented proposals or abandoned audio. The reconciled README/product map and owning implementation are more current. Source was inspected before selecting capabilities. All feature evidence in this showcase is **source-supported**, not native runtime observation.

## Capability map

| ID | Capability / user benefit | Implementation evidence | Story coverage |
| --- | --- | --- | --- |
| read | Scripture reading | `application/SophiaScriptura/SophiaScriptura/Features/Scripture/ScriptureView.swift` | mark, end |
| ink | Apple Pencil annotation layers | `application/SophiaScriptura/SophiaScriptura/Features/Scripture/Annotations/AnnotationControls.swift` | mark, end |
| notes | Canvas, Page, Prayer and Journal | `application/SophiaScriptura/SophiaScriptura/Features/Notes/Editor/NoteEditorView.swift` | grow, end |
| companion | Contextual BYOK study conversations | `application/SophiaScriptura/SophiaScriptura/Features/Companion/CompanionView.swift` | ask, end |
| quiz | Quiz Me: Bible or False | `application/SophiaScriptura/SophiaScriptura/Features/Companion/QuizSessionView.swift` | remember, end |
| collections | Connected study collections | `application/SophiaScriptura/SophiaScriptura/Features/Collections/CollectionsStore.swift` | connect, end |
| activity | Timers and local reading analytics | `application/SophiaScriptura/SophiaScriptura/Features/Activity/ActivityStore.swift` | return, end |
| appearance | Reader appearance presets | `application/SophiaScriptura/SophiaScriptura/DesignSystem/ScriptureAppearance.swift` | tone |
| audio | Scripture narration controls | `application/SophiaScriptura/SophiaScriptura/Features/Scripture/ScriptureNarrationPlayerSheet.swift` | tone |

Additional implementation checks: `Core/Notes/NoteDocument.swift` declares all four note kinds; `Features/Notes/NotesView.swift` creates them; `Features/Collections/CollectionDetailView.swift` filters linked artifacts; `Features/Collections/CollectionsStore.swift` persists membership commands; `Features/Scripture/ScriptureView.swift` wires selection and annotation actions. Design documentation provides intent rather than independent runtime proof.

## Omissions and boundaries

Settings is represented through appearance; credential and backup screens are omitted for pacing. Sophy/Lady Wisdom, protection, system PiP/Live Activity placement, provider catalog, translation downloads, original-language analysis, detailed Prayer/Journal editing and exam-bank internals are not demonstrated. They are not absent from the app; they would dilute this story or need additional device/provider context. Canvas is demonstrated; all four note formats are identified without pretending each editor is shown.

Every UI is a source-grounded, simplified browser reconstruction. The displayed conversation, quiz, note, collection and activity records are authored demo fixtures. No request reaches an AI provider, no app data is read or saved, and no physical Pencil behavior is claimed. Source is not runtime verification. Quiz/response text is illustrative and never shown as an observed model response. Time is deliberately condensed; example history is not an outcome or performance metric. Narration depends on edition/recording availability; the showcase has no audio asset and stays silent.

## Art direction and assets

Use Quiet Sage light/dark tokens from DesignSystem/ScriptureAppearance.swift: #e9f0ee, #253535, #287066; dark stage #1e2828 with #a0cfca accents. Lora and Manrope are the preset’s bundled fonts. Caveat is bundled and used for illustrative handwriting. Theme scene additionally shows Sepia Notes (#f5e5c6/#382b1d/#9f5317) and Firmament’s Library dark (#202633/#eff1f4/#bac6d4), using their bundled EB Garamond and Cormorant Garamond fonts. Original app icon is reused unchanged. Copy each font’s OFL notice; source asset notices remain applicable. Psalm 119:105 is public-domain World English Bible text.

Sourcing: reconstruct all scenes from native source; reuse fonts and app icon. No external images, external runtime dependencies, or fabricated screenshots. Animation engine: native deterministic render-at-time with one requestAnimationFrame clock per instance.

## Placements

The supplied portfolio screenshots show a wide compact project preview beside text and a larger project detail preview. Use 16:10 compact and 16:9 detail as inferred proportions, not measured host CSS. At narrow widths, preserve key content and adapt compositions. Deliver direct JS mounting plus a borderless iframe HTML entry and separate HTML QA page. No portfolio entry points are modified.
