# 9. UI Design

## 9.1 Experience goals

- A first transfer is understandable without onboarding.
- Device identity/trust is visible at the decision point, not hidden in settings.
- Progress distinguishes sent/received, verified, and safely saved.
- Error recovery is action-oriented and preserves work.
- Desktop feels at home with mouse/keyboard and drag/drop; Android feels touch-native.
- Privacy is calm and explicit, not fear-based.

Open the self-contained [high-fidelity screen gallery](../ui/wireframes.html). It includes every requested screen and responsive states with no network assets.

## 9.2 Information architecture

```mermaid
flowchart TB
  SPLASH[Splash / startup checks] --> HOME[Home / Discover]
  HOME --> COMPOSE[Send / transfer composer]
  HOME --> PAIR[Pair device]
  HOME --> INCOMING[Incoming request]
  HOME --> DETAIL[Transfer progress/detail]
  DETAIL --> COMPLETE[Completed]
  DETAIL --> ERROR[Error / recovery]
  HOME --> HISTORY[History]
  HOME --> SETTINGS[Settings]
  SETTINGS --> TRUST[Trusted devices]
  SETTINGS --> LOGS[Logs & diagnostics]
  SETTINGS --> ABOUT[About / licenses]
```

Desktop primary navigation: Home, History, Settings, with Logs/About nested. Mobile bottom navigation: Home, History, Settings. Pair and Send are task actions, not permanent nav destinations.

## 9.3 Primary flow: send

1. Home shows online devices and a large drag/drop/select surface.
2. User adds files/folders; composer shows safe summary, size, collision/compression options.
3. User selects an authenticated device; unknown device opens pairing verification.
4. Preparing shows manifest/hash work separately from network transfer and can be canceled.
5. Progress card shows overall percent, current items, speed, verified/saved status, pause/cancel.
6. Completed page confirms integrity and destination actions.

Target: trusted-device send in ≤3 user actions after selection; unknown peer adds one clear verification step.

## 9.4 Primary flow: receive

Incoming sheet/modal includes:

- authenticated alias and platform;
- trusted/new/key-changed status with fingerprint suffix;
- content class, item count, total logical bytes;
- optional safe preview after metadata acceptance policy;
- destination and free-space status;
- `Reject` and `Accept` with non-destructive default;
- auto-accept controls only via a separate scoped-policy flow.

Never auto-open received content. New/key-changed peers cannot use auto-accept.

## 9.5 Screen specifications

### Splash

Logo, product name, concise private-transfer line, indeterminate progress with text such as “Starting secure transfer engine.” If startup takes >3 s, show the current stage and “Open diagnostics.” No fake percentage.

### Home / Discover

Responsive device cards grouped Online, Trusted, and Recent. Each card has avatar, alias, platform, connection/trust status, and Send action. Discovery status, manual connect, pair QR, and permission/firewall banner are visible. Drag/drop zone is the main desktop affordance; mobile uses “Choose files” and “Choose folder.”

### Transfer composer

Selected-item list, aggregate size/count, remove controls, destination peer, compression (`Automatic`), bandwidth, and send button. Selection does not expose full paths unnecessarily. Extremely large manifests show incremental scanning and allow review.

### History

Search, filters (direction/status/device/date), summary statistics, paginated records, export, and local-retention notice. Filenames are hidden when privacy mode is enabled. Destructive clear actions explain that destination files are unaffected.

### Settings

Sections: General, Transfer, Privacy & trust, Network, Notifications, Appearance, Language, Accessibility, Storage/history, Advanced/developer. Managed settings show lock/reason. Dangerous options use progressive disclosure, not red text alone.

### Pair device

Tabs “Show code” and “Scan code”; QR expiry and refresh; SAS comparison; full fingerprint expandable; explicit “Codes match” / “Cancel.” Camera permission rationale is contextual.

### Incoming request

Modal on desktop, full-height bottom sheet on mobile. Primary Accept is disabled until destination is valid/free space is known. Trust status uses icon+label. A key-changed warning replaces accept with re-pair.

### Transfer progress

Overall ring/bar, state label, speed/ETA, network/transport detail disclosure, item list with status, pause/resume/cancel, minimize/background. Screen-reader announcement is throttled (state changes immediately, progress by milestone/time).

### Completed

Verified icon and text “SHA-256 verified and saved,” destination, duration/speed summary, item results, Open folder/Open file/Copy path, Done. Partial success uses a separate state with failed item list.

### Error

Plain-language title, what remains safe, recovery actions, expandable technical code/correlation ID, and diagnostic export. Examples: connection lost → retry/resume; disk full → choose destination/free space; checksum failed → discard and retry; identity mismatch → cancel/re-pair only.

### Logs

Level/category/date filters, pause live view, copy safe line, export redacted bundle, retention indicator, and fixed privacy note. Logs never reveal clipboard text, keys, QR, complete paths, or payload names by default.

### About

Version/protocol/schema, update status, website/source, license, third-party notices, security reporting, privacy principles, and copy diagnostics version block.

## 9.6 Responsive behavior

| Width | Layout |
|---|---|
| <600 dp | bottom navigation, one column, sheets/full-screen dialogs, 16 dp margins |
| 600–1023 dp | navigation rail, 2-column device grid, 24 dp margins |
| ≥1024 dp | 240 dp side navigation, max content width 1280, 3–4 card grid, persistent transfer rail |

At 200% text scale, breakpoints respond to available logical width; controls wrap and no horizontal scrolling is required except code/log tables with a labeled scroll region.

## 9.7 Visual direction

Brand character: precise, calm, lightweight, trustworthy. Material 3 supplies layout/elevation/state behavior; Fluent conventions inform Windows density/keyboard details. Glass/transparency is restricted to decorative top surfaces and disabled for reduced-transparency/high-contrast modes. Content surfaces remain opaque enough to meet contrast.

Primary seed: deep cyan/teal (`#0A7F78` light, `#57DAD1` dark). Supporting indigo conveys connected state; green is reserved for verified success, amber for attention, red for terminal/destructive action. Status always has text/icon.

## 9.8 Accessibility behavior

- Focus begins on screen heading or first actionable control after navigation.
- Device cards expose a concise semantic label and separate Send/Details actions.
- QR has a text/manual alternative; SAS is selectable/readable.
- Drop zones always have button alternatives.
- Progress bar exposes value/min/max and textual stage; animation stops under reduced motion.
- Dialogs trap focus intentionally and return focus to invoker; Escape rejects only after safe confirmation when work exists.
- Touch targets 48×48 preferred; pointer hover is not required for information.
- Keyboard shortcuts: `Ctrl/Cmd+O` choose files, `Ctrl/Cmd+Shift+O` folder, `Ctrl/Cmd+K` device search, `Ctrl/Cmd+,` settings, Space pause/resume when transfer control focused.

## 9.9 Content design

- Use verbs: “Send files,” “Pause,” “Choose another folder.”
- Avoid unexplained acronyms in primary UI; “QUIC” and hash details live in disclosure.
- Say “No app size limit; storage and filesystem limits still apply,” not “unlimited.”
- Say “Encrypted directly between devices” and disclose relays in Network details.
- ETA is `About 2 min` and hidden when unstable; never display absurd precision.
- Error includes safe result: “Your original file is unchanged. The incomplete copy is kept for resume.”

## 9.10 Localization and bidirectionality

No text in images; flexible widths; 40% expansion budget; localized file-size formatting; RTL mirrors navigation/progress direction where conventional but does not reverse hashes, IPs, codes, paths, or QR. Aliases are isolated with bidi controls in rendering, not modified in storage.

## 9.11 Motion

- 100/200/300 ms motion durations for small/standard/emphasized transitions.
- Device discovery uses a subtle fade/scale once, not continuous pulsing.
- Transfer progress is linear and truthful; no confetti by default.
- Reduced motion replaces spatial movement with instant/fade ≤100 ms.

## 9.12 Usability validation

Test with six personas across four platforms: first send, unknown-peer pairing, incoming reject, pause/resume after Wi-Fi loss, disk-full recovery, history export/redaction, keyboard-only transfer, screen-reader receive. Release blocks on critical task failures, identity confusion, or destructive misunderstanding.
