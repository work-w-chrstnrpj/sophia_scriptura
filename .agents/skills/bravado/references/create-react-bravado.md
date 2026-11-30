# create-react-bravado

Deliver `BravadoShowcase.jsx` or `.tsx` matching the host, scoped CSS, local assets, a preview entry, and shared planning/integration files. Include a minimal runnable preview package when no compatible host exists; do not scaffold an unrelated application around it.

Expose a component with configurable ratio and preview/expanded presentation. Use a ref controller or controlled time/state consistent with the shared contract. Explain the exact interface in `integration.md` rather than promising props not implemented. Include the stylesheet import and dependency versions in the example.

Prefer the host's engine; otherwise Motion via `motion/react` or scoped imperative animation is suitable: https://motion.dev/docs/react-use-animate. Do not call hooks conditionally, create browser objects during server rendering, or set React state on every frame when a ref/motion value/DOM update suffices. Use the framework's client boundary where required. Confirm peer-version requirements against the actual host; reuse its package manager and lockfile.

Use refs and effects for the timeline. Cleanup cancels every timeline/frame/observer/listener. Verify a React Strict Mode mount → cleanup → remount cycle. Keep one source of truth for scene data and controller state. Prop changes must not leave old timelines running.

Reuse source UI only across a portable presentation boundary. Replace app stores, production network calls, router assumptions, and authentication with local fixtures or an explicit adapter. Do not invent missing behavior to make a scene look functional.

Make expansion preserve time and playing state using the shared controller or explicit state transfer. Use the host dialog when appropriate; do not require a router or global provider solely for animation. Validate an unrelated React host, two simultaneous instances, responsive sizes, replay/seek, and unmount behavior. Run the relevant build/typecheck and record unperformed checks honestly.
