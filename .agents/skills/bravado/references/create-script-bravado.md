# create-script-bravado

Create narration and TTS instructions, not audio. Support any TTS provider by separating spoken text, delivery instructions, and timing. Do not assume SSML or bracketed emotional tags work everywhere.

When a storyboard exists, read it and match its scene IDs, revision, and timing. Do not invent a parallel story. Without an animation, create the brief and storyboard first and label timing estimated. Write conversational lines that add meaning to visuals; avoid narrating every visible label. Ground names and capabilities in source evidence.

Deliver:

- `voiceover.txt`: spoken words only, in scene order, paragraph breaks between segments.
- `voiceover-direction.md`: tone, audience, language, pace guidance, emphasis, pause intentions, and pronunciation. State target durations are estimates.
- `voiceover-cues.json`: `schemaVersion`, `storyboardRevision`, `timingStatus`, and `segments` containing `sceneId`, `segmentId`, `startMs`, `durationMs`, and `spokenText`. Match the storyboard; update both together.

Keep exact narration in each storyboard scene's optional `narration` object. Put acting notes outside `spokenText`. Allow breathing room; shorten copy or extend holds before proposing speech speed changes. Do not insert empty placeholder narration to cover silent scenes.

Default to provider-neutral prose. If a provider is named, consult its current official documentation and add a separate provider handoff containing only supported instructions. Explain unsupported requests instead of inventing universal syntax. No credentials or API requests are needed for text delivery. Actual synthesis, voice selection, or paid calls require a request covering that additional work.

If measured audio is supplied later, record the asset and timing method in `audioTimingEvidence`, fit scene/segment windows, increment the revision, and update cues/captions. Word-level sync needs timestamps or an alignment pass; prose directions cannot guarantee it. Keep `estimated` when audio has not been measured.
