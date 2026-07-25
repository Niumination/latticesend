# 10. Component Design

## 10.1 Design token strategy

Canonical tokens live in [`../ui/design-tokens.json`](../ui/design-tokens.json) and generate Flutter `ThemeExtension`s plus CSS preview variables. Tokens are semantic (`surface`, `statusVerified`) rather than page-specific. Platform adaptations may change typography/density but not semantic meaning or accessibility.

## 10.2 Core component library

| Component | Variants | Key contract |
|---|---|---|
| `LsAppShell` | bottom bar / rail / side nav | landmarks, selected route, responsive |
| `LsTopBar` | standard / search / detail | heading semantics, window drag region excludes controls |
| `LsButton` | filled / tonal / outline / text / danger | loading does not change width; 48 dp target |
| `LsIconButton` | standard / toggle / danger | tooltip + semantic label required |
| `LsDeviceCard` | online / recent / trusted / identity-changed | alias, platform, trust label, primary Send |
| `LsDeviceAvatar` | platform glyph / initials | decorative image hidden when label duplicates text |
| `LsDropZone` | idle / hover / scanning / disabled / error | button alternative; never pointer-only |
| `LsFileRow` | file / folder / clipboard / URL | safe name, size, status, remove/retry action |
| `LsTransferCard` | incoming / outgoing / compact / expanded | overall state and allowed core actions |
| `LsProgress` | linear / ring / multi-stage | received/verified/committed semantics |
| `LsTrustBadge` | new / verified / trusted / changed / revoked | icon + text; no color-only state |
| `LsSasCode` | words / digits / fingerprint | selectable, monospaced digits, screen-reader grouping |
| `LsQrPanel` | active / expiring / expired | countdown text, manual alternative, refresh |
| `LsStatusBanner` | info / success / warning / error | title, concise body, recovery action, dismiss policy |
| `LsIncomingSheet` | normal / risky / identity changed | explicit authenticated sender and safe summary |
| `LsSettingTile` | switch / select / numeric / navigation / managed | explanation, validation, managed lock |
| `LsFilterBar` | chips / date / device / search | keyboard and clear-all |
| `LsEmptyState` | no devices / no history / offline | one primary next step |
| `LsLogViewer` | live / paused | virtualized, selectable, redacted, horizontal region |
| `LsConfirmDialog` | standard / destructive / security | explicit consequence and focus return |
| `LsPreview` | image / text / PDF / video / unavailable | sandboxed, bounded, no auto-execution |

## 10.3 Component state pattern

Every interactive component defines:

- default, hover, focus-visible, pressed, selected, disabled, loading, error;
- light/dark/high-contrast and reduced-transparency variants;
- keyboard/touch/pointer behavior;
- semantic role/name/value/hint/live-region policy;
- minimum/max content constraints and text-scale behavior;
- golden test cases.

## 10.4 Device card anatomy

```text
┌──────────────────────────────────┐
│ [avatar] Maya’s Pixel   [Trusted]│
│          Android · Online        │
│                                  │
│ Last seen now          [ Send ]  │
└──────────────────────────────────┘
```

Primary click opens details except explicit Send button to avoid accidental transfer. Unknown peers display `New device`; identity-changed replaces Send with `Review identity`. Favorite is a labeled toggle in details, not an unlabeled decorative star.

## 10.5 Transfer progress model

Use one component with three counters:

1. **Received/sent over network** — throughput feedback.
2. **Verified** — authenticated/hash-checked staging content.
3. **Saved** — committed final content.

For normal fast transfers, UI may visually collapse them but accessible text remains precise. “100%” is reserved for verified/committed completion, not bytes placed on socket. Paused state freezes ETA and shows durable checkpoint.

## 10.6 Component sizing

- Spacing base 4 dp; common gaps 8/12/16/24/32.
- Touch/control height 48 dp; desktop compact opt-in 40 dp while target remains accessible.
- Card radius 20 dp; dialog 28 dp; button 14/24 pill by context.
- Content line length 45–75 characters; max app content 1280 dp.
- Device grid minimum card width 260 dp.

## 10.7 Typography

System UI font stack for platform authenticity and offline behavior. Scale:

- Display: 44/52, medium
- Headline: 32/40 and 24/32, semibold
- Title: 20/28 and 16/24, semibold
- Body: 16/24 and 14/20, regular
- Label: 14/20 and 12/16, medium
- Code/hash: platform monospace, 13/20, with selectable text

Never force fixed text height under accessibility scaling.

## 10.8 Form and validation

Validation occurs on submit and after touched fields, not on every keystroke for network addresses. Error text is adjacent and programmatically associated. Destination picker returns an opaque handle; displayed path is abbreviated middle-safe with full value on focus/accessible description when privacy mode allows.

## 10.9 Preview safety component

- Renderer process/isolate sandbox where platform supports it.
- Byte/time/dimension/page limits before decode.
- SVG scripts/external resources disabled; HTML never rendered as active content.
- PDF/video codecs use maintained platform/sandbox paths; fallback to icon/metadata.
- No network fetch for remote references, fonts, thumbnails, or URLs.
- Preview does not grant trust or imply malware safety.

## 10.10 Notifications

Notification component model contains stable transfer ID, authenticated alias, safe content summary, state, and allowed actions. Lock-screen privacy setting can hide alias/names. “Accept” from notification is allowed only for trusted peers under policy; otherwise opens the incoming screen. Android foreground notification includes progress, pause/resume, and cancel according to OS rules.

## 10.11 Design QA

- Automated contrast check against generated themes.
- Golden images at light/dark/high-contrast, 1×/1.5×/2× text, mobile/tablet/desktop.
- Semantics snapshots for critical components.
- Keyboard traversal tests and pointer/touch hit-region tests.
- Pseudolocalization and Arabic RTL golden tests.
- No component enters stable library without usage docs and failure/empty/loading states.
