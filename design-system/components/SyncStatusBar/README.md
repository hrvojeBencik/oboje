SyncStatusBar
A small pill that floats over the content, just below the status bar / Dynamic Island, and says where your changes are. It is an overlay, never a row in the layout: showing, changing or hiding it moves nothing. Only the pill takes touches; everything around it passes them through to the screen underneath.

- Hidden when everything is synced.
- **Waiting:** only shown when an operation is still running after 800 ms (a quick sync never shows anything), and then stays at least 1.2 s so it never flashes. **Offline:** reassurance that changes are kept on the phone; shows at once and stays until the connection is back. **Problem:** a change the server refused, with a Review action that shows what it was; stays until resolved.
- `surface-alt` fill (or `negative-soft` for a problem), `radius-pill`, `shadow-float`, `space-4` horizontal and `space-2` vertical padding, `caption` text at weight 600 with a 16px icon. Placed `space-2` below the top safe-area inset.
- Signing out while changes are waiting shows a ConfirmDialog first.
- **Motion:** the pill slides down from just above its place and fades in over `duration-base` (`ease-standard`), and leaves the same way on `ease-exit`; with Reduce Motion it only fades. Between states the text and icon cross-fade while the pill's width animates, so it never jumps. When the queue empties the pill turns into "Synced" with a `positive` tick for one second, then leaves. A new change while "Synced" is showing turns it straight back into "Waiting" instead of flickering out and in.
