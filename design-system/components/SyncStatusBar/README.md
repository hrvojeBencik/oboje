A slim bar under the header that says where your changes are.

- Hidden when everything is synced. It never blocks input.
- **Waiting:** how many changes are queued. **Offline:** reassurance that changes are kept on the phone. **Problem:** a change the server refused, with a Review action that shows what it was.
- `surface-alt` fill (or `negative-soft` for a problem), `radius-sm`, 40px high, `caption` text at weight 600.
- Signing out while changes are waiting shows a ConfirmDialog first.
- **Motion:** slides down in `duration-base`; when the queue empties it shows "Synced" with a tick for one second, then slides away.
