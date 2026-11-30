# Sophia Scriptura — integration

## Deliverables

- `showcase.html`: self-contained edition with fonts, icon, CSS and JS embedded. Open directly in a browser; file-URL playback was tested in Chromium. Keep THIRD-PARTY-NOTICES.md and the font notices when distributing it.
- `index.html`: HTTP test page showing a direct large 16:9 embed and an independent compact 16:10 listing embed beside sample host text.
- `embed.html`: borderless iframe entry; append `?mode=compact` for a 16:10 stage.
- `bravado.js`, `bravado.css`, `assets/`: portable module edition, no runtime packages or remote network dependencies.
- `preview.png`: exported Scripture/annotation scene poster.
- `presentation-script.md`, `project-brief.md`, `storyboard.json`, `quality-review.md`, `verification.json`: creative handoff and verification evidence.

This is a 59-second silent animation with nine scenes. Native iPad screens are reconstructed and simplified. Interactions, chat, quiz and activity history use fictional fixtures. There are no live provider calls, audio playback, production persistence or access to app data. See project-brief.md for source evidence, coverage and omissions.

## Run the module preview

From this folder:

```sh
python3 -m http.server 4188 --bind 127.0.0.1
```

Open http://127.0.0.1:4188/. The current session has this server running. Module pages need HTTP; use showcase.html when opening from disk. Nothing is published or deployed.

## Direct mounting (preferred)

Copy bravado.js, bravado.css and assets/ together into the host's public directory. Fonts resolve relative to the stylesheet and the icon resolves relative to the module, independent of host routes.

```html
<link rel="stylesheet" href="/sophia/bravado.css">
<div data-sophia-card>
  <p>Sophia Scriptura brings Scripture, handwriting and personal study together.</p>
</div>
<div data-sophia-detail></div>
<script type="module">
  import { mountBravado } from '/sophia/bravado.js';
  const card = mountBravado(document.querySelector('[data-sophia-card]'), {
    aspectRatio: '16 / 10', displayMode: 'compact'
  });
  const detail = mountBravado(document.querySelector('[data-sophia-detail]'), {
    aspectRatio: '16 / 9', displayMode: 'detail'
  });
  // When the host unmounts these regions:
  // card.destroy(); detail.destroy();
</script>
```

The supplied portfolio screenshots informed these ratios; they were not measured from the portfolio CSS. Place the card beside the host's title/description and the detail in its larger preview region. No portfolio entry point has been changed. Test the actual host once integrated. Give the regions a definite width; the animation adapts through container queries. Important compact content is simplified (including an explicitly truncated Canvas quotation), rather than fitting an entire native screen at tiny scale.

## Iframe mounting

An iframe provides an additional isolation boundary. Its height must include controls and summary below the stage:

```html
<div style="container-type:inline-size">
  <iframe src="/sophia/embed.html"
    title="Sophia Scriptura animated project showcase"
    style="display:block;width:100%;height:calc(56.25cqw + 140px);border:0"
    loading="lazy"></iframe>
</div>
```

For compact mode use `embed.html?mode=compact` and `height:calc(62.5cqw + 140px)`. The extra space allows wrapped controls, summary text and reduced-motion navigation. An iframe can also point to the self-contained showcase.html; that edition uses the detail ratio. Direct mounting avoids reserving iframe chrome height.

## API and playback

`mountBravado(container, options)` replaces the container's children. Options:

| Option | Default | Behavior |
| --- | --- | --- |
| aspectRatio | `16 / 9` | Stage ratio; controls and summary are outside it. |
| initialTimeMs | `0` | Initial timeline position, clamped to 0–59000. |
| controls | `true` | Show playback controls. Use `false` only with accessible host controls wired to the controller. |
| displayMode | `detail` | Marks detail/compact placement; container width determines the adaptive composition. |

The returned controller exposes `play()`, `pause()`, `replay()`, `seek(ms)`, `getState()` and `destroy()`. State is `{timeMs, durationMs, playing}`. Seeking rejects nonfinite input and clamps to the timeline. End stops playback; Play after the end restarts. Replay starts at zero. All animated properties are derived from time, so reverse seeking restores previous selections, text reveals, ink, positions, chart bars and palettes.

Each instance owns one requestAnimationFrame clock. Playback starts paused, is silent and does not loop. Hidden/offscreen instances suspend and resume only while user playback intent remains active. Reduced motion displays the settled final summary, disables animated playback, and offers keyboard-operable scene buttons and timeline seeking. Controls have visible focus; no animated frames are pushed into live regions.

Expand moves the same instance into a labeled native dialog. Time and playback intent are preserved; Close/Escape return it and restore focus. A directly mounted large detail view works independently of expansion. Destroy is idempotent and releases frames, observers, event listeners, dialog and mounted DOM. Styles are scoped to ss- classes except the isolated preview-page wrappers. Embed host titles/navigation/links remain outside the animation.

## Technology and verification

Built with native browser APIs, no Motion dependency, no package manager or build step. Authoring/testing used Bravado v0.2.0 and Playwright 1.62.1 with Chromium. Font and asset notices are in THIRD-PARTY-NOTICES.md and assets/.

See verification.json and quality-review.md for performed checks and limitations. The native app, physical Pencil behavior, live AI, audio timing and the real portfolio host were not executed in this run. The self-contained HTML was opened via file URL and generated no HTTP asset requests.
