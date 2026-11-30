# Shared storyboard and playback contract

## Story data

Keep this JSON alongside the output. Times are finite milliseconds. Version one has sequential, contiguous scenes; transition animation belongs inside scene windows. Increment `storyboardRevision` whenever script, scene order, content, or timing changes.

```json
{
  "schemaVersion": 1,
  "storyboardRevision": "1",
  "project": "Example editor",
  "targetDurationMs": 8000,
  "timingStatus": "estimated",
  "scenes": [
    {
      "id": "edit-result",
      "startMs": 0,
      "durationMs": 8000,
      "headline": "From original to finished",
      "visualAction": "Move the adjustment control, then reveal the edited image.",
      "sourceReferences": ["src/editor/Adjustments.tsx"],
      "sourcing": "reconstruct",
      "readingHoldMs": 2400,
      "cues": [{"id": "result-visible", "offsetMs": 4000, "meaning": "Edited image is settled"}],
      "narration": {
        "segmentId": "edit-result-voice",
        "spokenText": "Bring your next image into focus.",
        "delivery": "Warm, clear, restrained",
        "pronunciation": []
      }
    }
  ]
}
```

`narration` is optional. `timingStatus` is `estimated` until fitted to measured audio; `audio-fitted` requires a nonempty `audioTimingEvidence` description of the asset and measurement/alignment method. This label records evidence, not a guarantee enforced by JSON validation. A semantic cue does not claim word-level speech alignment.

Scene IDs and cue IDs are unique within the storyboard; narration segment IDs are also unique. `readingHoldMs` is a settled interval within the scene, excluding entry/exit motion. Estimate reading time from actual text length, then inspect; do not solve excess copy by flashing it faster. Source references can point to supplied documentation or screenshots for non-web projects.

The validator checks structure, IDs, finite timing, contiguous windows, cue bounds, narration shape, and total duration. It does not prove truthfulness, readability, or synchronization.

## Controller behavior

Provide `play()`, `pause()`, `replay()`, `seek(ms)`, `getState()` and `destroy()` in vanilla. React can expose the same methods through a ref. `getState()` returns `{timeMs, durationMs, playing}`. Clamp seeking to `[0, durationMs]`. At completion set `playing=false`. Play after completion restarts; replay starts from zero. No callbacks or DOM mutations may depend only on earlier visits to a scene.

Visual state must be derivable from time: seeking from the end back to the middle restores text, counters, cursor positions, visibility, and other scene state. Bounded timeline animations or a render-at-time function are suitable. Avoid independent timeouts, free-running CSS loops for semantic action, and accumulating counters.

Use element references scoped to each root. Do not use global IDs, global animation selectors, host-wide CSS resets, or changes to host `body` as baseline embed behavior. Keep DOM text insertion safe; use text nodes for arbitrary source text. Clean up animations, frames, observers, media listeners, and subscriptions on destroy/unmount. Destroy should be safe to call twice.

## Card and expanded layouts

Use CSS container queries or element size observation. Default preview ratio is 1:1, configurable by the caller; expanded can use a wider ratio. Adapt type, spacing, crop, and visible supporting details. Preserve key actions/results rather than uniformly shrinking text.

Expansion uses the same controller or transfers its state to the expanded instance and pauses the old instance. Closing restores state without duplicate playback. A modal uses a labeled dialog, initial focus, Escape handling, and focus restoration; use the host's accessible dialog if available. A new page can receive an explicit time/state snapshot instead.

Pause when hidden/offscreen and remember whether suspension interrupted active playback; resume only if the user had been playing and has not since paused. Under reduced motion, present a useful static summary or manual scene navigation rather than a blank first frame or inaccessible final logo. Provide an accessible name, controls with visible focus, and a text summary/transcript. Do not announce animated frames through a live region. Include readable content if JavaScript fails.

## Optional audio

Silent output uses an animation clock. With supplied continuous narration, derive visual time from the media position and handle seeking, buffering, replay, errors, and pause/resume together. A rejected `play()` must leave a recoverable state and no falsely playing controller. Do not use a separate unsynchronized visual timer. Keep captions estimated until audio alignment is measured. Audio synthesis is outside the initial script workflow.
