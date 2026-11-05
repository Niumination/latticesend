#!/usr/bin/env python3
"""
LatticeSend — Raven UI prototype (walking-skeleton M1, jalur cepat)

Repo ini saat ini berupa spesifikasi (blueprint) tanpa implementasi.
Kerangka ini mengimplementasikan alur UI utama dari docs/09-ui-design.md
(send flow) memakai Raven GUI, dengan core yang di-stub — persis pola
"M1 secure vertical slice" di docs/16-milestones.md: UI berjalan, core
asli (QUIC/E2EE Rust) dipasang kemudian di belakang interface yang sama.

Jalankan (Mac):
  python3 -m venv .venv
  .venv/bin/pip install raven-gui
  .venv/bin/python raven-proto/main.py
"""
from __future__ import annotations

import sys
from pathlib import Path

import raven as r  # pip install raven-gui

HERE = Path(__file__).parent

g_w: dict[str, object] = {}
g_items: list[Path] = []


def _set(name: str, text: str) -> None:
    r.Rlabel_set_text(g_w[name], text)


# ----- actions -----
def pick_content(sender, action, user) -> None:
    desc = r.RFileDialogDesc()
    desc.parent = r.R_INVALID_ID
    desc.title = "Pilih file untuk dikirim"
    path = r.Rfile_dialog_open(desc)
    if not path:
        return
    p = Path(path.decode() if isinstance(path, bytes) else path)
    g_items.append(p)
    total = sum(
        (f.stat().st_size if f.is_file() else 0) for f in g_items
    )
    _set(
        "lbl-content",
        f"Konten: {', '.join(f.name for f in g_items[-3:])}"
        f"{' …' if len(g_items) > 3 else ''} — {len(g_items)} item, "
        f"~{total / 1024:.0f} KB",
    )


def start_send(sender, action, user) -> None:
    if not g_items:
        _set("lbl-progress", "Tidak ada konten — pilih file dulu.")
        return
    # STUB core: di sinilah nanti Rust core dipanggil (gRPC over UDS / FFI).
    # Protokol: proto/latticesend/v1, keamanan: docs/11-security-design.md
    _set("lbl-progress", "Transfer: 0% terkirim | 0% terverifikasi | 0% tersimpan (stub)")


def main() -> int:
    r.Rinit(r.R_BACKEND_VULKAN)
    window = r.Rwindow_create_from_xml((HERE / "window.xml").read_text())
    for name in ("btn-add", "btn-send", "lbl-content", "lbl-progress", "lbl-status"):
        g_w[name] = r.Rwidget_find(window, name)
    r.Raction_bind("pick_content", pick_content)
    r.Raction_bind("start_send", start_send)
    while r.Rwait_frame(-1.0):
        pass
    r.Rshutdown()
    return 0


if __name__ == "__main__":
    sys.exit(main())
