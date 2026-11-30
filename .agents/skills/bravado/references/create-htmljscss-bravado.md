# create-htmljscss-bravado

Deliver `index.html`, `bravado.css`, `bravado.js`, assets in use, and the shared planning/integration files. Use the shared controller contract from `storyboard-and-playback.md`.

Export `mountBravado(container, options)`. Keep instance state and element references local. Return its controller; document options such as ratio, display mode, theme, initial time, and control visibility. Default to controls visible and playback stopped. A mount may accept storyboard data directly so embedding does not require runtime fetches.

Keep the preview wrapper separate from embed styles. Prefix component classes/custom properties or use effective local scoping. Resolve asset URLs relative to the module with `new URL(..., import.meta.url)` when appropriate; do not rely on the portfolio's current route. Package the exact assets required for portable use.

Use a suitable existing engine or Motion's JavaScript sequence API: https://motion.dev/docs/animate. Verify the installed API. For no-build/offline delivery, choose native browser primitives or bundle dependencies locally; a remote CDN is not an offline solution. Do not silently add a framework.

Include an example adjusted to the generated API:

```js
import { mountBravado } from './bravado/bravado.js';
const preview = mountBravado(document.querySelector('[data-project-preview]'), {
  aspectRatio: '1 / 1'
});
// During host teardown:
preview.destroy();
```

Document CSS loading and dependency installation too. Give a local HTTP server command and URL. Only claim double-click/file URL support when packaging and actual browser checks establish it. Inspect an unrelated host with two instances and square/wide sizes, not just `index.html` alone.
