# UI prototype

The UI branch of `prototype.md` (beside this file). Render **several radically different UI variants** on one route, switchable from a floating bottom bar. The user flips between them in the browser, picks one (or takes parts from each), and the rest are thrown away. It fits "what should this page look like?", "show me options for this dashboard", "try another layout for this screen". For questions about logic or state, use `prototype-logic.md` beside this file instead.

## Pick the host: strongly prefer an existing page

A variant is much easier to judge **against the rest of the app**: real header, real sidebar, real data, real density. A route on its own is a vacuum where every variant looks fine.

- **Host page (default).** The route exists, or the thing would naturally live inside one (a new dashboard section, a new settings card, a new step in a flow). Render the variants on that route, gated by a `?variant=` URL search param. The existing data fetching, params, and auth stay; only the rendered subtree swaps.
- **New route (last resort).** Only when nothing exists to embed it in (an entirely new top-level surface). Create a throwaway route following the project's routing convention, with `prototype` in its path or filename, and the same `?variant=` pattern. First check again that no existing page could host it: an empty route hides problems a populated one exposes.

Either way the work happens in the throwaway worktree from `prototype.md`, so the host page on the work branch stays untouched.

## Steps

1. **State the plan and pick N.** Default to **3 variants**, at most 5; past that they stop being radically different and become noise. Write the plan in one line at the top of the switcher file, for example: "Three variants of the settings page, switchable via `?variant=`, on the existing `/settings` route."
2. **Draft structurally different variants.** Each uses the page's purpose and data, the project's component library and styling, and a clear exported name (`VariantA`, `VariantB`, `VariantC`). Variants differ in **structure**: layout, information hierarchy, primary affordance. Colour or copy changes alone are a tweak, not a variant; when two drafts come out similar, redo one with an explicit constraint ("no card grid"). Share small pieces like a header at most; each variant owns its layout. Point any mutation at a stub: the question is what it looks like, not whether the backend works. Done when no two variants share a layout.
3. **Wire one switcher** on the route, below the existing data fetching:

   ```tsx
   // pseudo-code, adapt to the project's framework
   const variant = searchParams.get('variant') ?? 'A';
   return (
     <>
       {variant === 'A' && <VariantA {...data} />}
       {variant === 'B' && <VariantB {...data} />}
       {variant === 'C' && <VariantC {...data} />}
       <PrototypeSwitcher variants={['A','B','C']} current={variant} />
     </>
   );
   ```

4. **Build the floating switcher** as one shared component where the project keeps shared UI: a fixed pill at the bottom centre with a left arrow, the variant label (key plus name, e.g. `B (Sidebar layout)`), and a right arrow, both arrows wrapping around.
   - Arrows update the URL search param through the framework's router, so a variant is shareable and survives reload.
   - `←` and `→` also cycle, except while an `<input>`, `<textarea>`, or `[contenteditable]` has focus.
   - Styled visibly apart from the page (high-contrast pill, subtle shadow), so it is not mistaken for the design under evaluation.
   - Hidden in production builds (gate on `process.env.NODE_ENV !== 'production'` or the equivalent), so a stray merge cannot ship it.
5. **Hand it over** with the start command and the URL with its `?variant=` keys. The useful feedback is usually "the header from B with the sidebar from C", which is the design the user actually wants.
6. **Capture** per `prototype.md`: the full set of variants and the switcher stay on the throwaway branch. The winner is rewritten properly through `feature.md` (prototype code has no tests and minimal error handling): folded into the host page, or promoted to a real route for a new page.
