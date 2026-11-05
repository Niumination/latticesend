# LatticeSend — Raven UI Prototype

Prototipe UI desktop (Mac dulu) untuk LatticeSend memakai [Raven](https://github.com/oscar-soirey/Raven) —
diambil dari spesifikasi UI resmi repo ini (`docs/09-ui-design.md`, `docs/10-component-design.md`),
sebagai jalur cepat "walking skeleton" sebelum core Rust (QUIC/E2EE) siap.

## Kenapa Raven di sini

Repo LatticeSend saat ini **blueprint tanpa kode**. Rencana resmi: Flutter UI + Rust core via FFI
(milestone M1, 6 minggu). Prototipe Raven memungkinkan validasi alur UI (send/receive/trust)
dalam hitungan hari, dengan widget yang kebetulan cocok spec-nya: file dialog native,
drag-drop antar app, glass material untuk estetika Mac, node graph untuk visualisasi peer.

## Jalankan (Mac)

```sh
xcode-select --install && brew install molten-vk
python3 -m venv .venv
.venv/bin/pip install raven-gui
.venv/bin/python raven-proto/main.py
```

> Paket PyPI-nya **raven-gui** (`raven` = klien Sentry, bukan ini).

## Status stub

- `start_send` adalah stub — core asli (protobuf `proto/latticesend/v1`, E2EE sesuai
  `docs/11-security-design.md`) dipasang kemudian di belakang action yang sama.
- Daftar perangkat statis; discovery mDNS (docs/08-protocol-design.md) menyusul.
- Progress mengikuti semantik spec: sent / verified / committed.
