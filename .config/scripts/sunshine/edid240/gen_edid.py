#!/usr/bin/env python3
"""Generate a test virtual-display EDID with 60/120/240 Hz modes.

Layout mirrors the edid.build file that already works on this NVIDIA driver:
  block 0: base EDID 1.3 (2 DTDs + name)
  block 1: block map
  block 2: CTA-861 (HDMI VSDB + HF-VSDB + DTDs <= 655.35 MHz)
  block 3: DisplayID 1.3 Type I timings (for > 655 MHz modes)
Timings are CVT reduced blanking v2.
"""
import math, sys

def cvt_rb2(h, v, r, vblank=None):
    """CVT-RB2; pass vblank (lines) to override the 460 us minimum (virtual display only)."""
    hblank, hfp, hsync = 80, 8, 32
    vsync, vbp_min, vfp_min, min_vbi_us = 8, 6, 1, 460.0
    hper_est = ((1e6 / r) - min_vbi_us) / v
    vbi = max(math.floor(min_vbi_us / hper_est) + 1, vfp_min + vsync + vbp_min)
    if vblank is not None:
        vbi = vblank
    vtotal, htotal = v + vbi, h + hblank
    pclk_khz = math.floor(r * vtotal * htotal / 1000)  # kHz
    pclk_10k = round(pclk_khz / 10)
    return dict(h=h, v=v, r=r, pclk_10k=pclk_10k,
                hblank=hblank, hfp=hfp, hsync=hsync,
                # DTD vfront is only 6 bits: keep it at 3 like the real panel, put the rest in back porch
                vblank=vbi, vfp=3, vsync=vsync,
                hpos=True, vpos=False)

def dtd(t):
    p = t['pclk_10k']
    assert p <= 0xFFFF, "too fast for DTD"
    b = bytearray(18)
    b[0:2] = p.to_bytes(2, 'little')
    h, hb, v, vb = t['h'], t['hblank'], t['v'], t['vblank']
    b[2], b[3] = h & 0xFF, hb & 0xFF
    b[4] = ((h >> 8) << 4) | (hb >> 8)
    b[5], b[6] = v & 0xFF, vb & 0xFF
    b[7] = ((v >> 8) << 4) | (vb >> 8)
    hfp, hs, vfp, vs = t['hfp'], t['hsync'], t['vfp'], t['vsync']
    b[8], b[9] = hfp & 0xFF, hs & 0xFF
    b[10] = ((vfp & 0xF) << 4) | (vs & 0xF)
    b[11] = ((hfp >> 8) << 6) | ((hs >> 8) << 4) | ((vfp >> 4) << 2) | (vs >> 4)
    # image size 0 mm, no border
    b[17] = 0x18 | (0x02 if t['hpos'] else 0) | (0x04 if t['vpos'] else 0)
    return bytes(b)

def displayid_type1(t, preferred=False):
    p = t['pclk_10k'] - 1
    b = bytearray(20)
    b[0:3] = p.to_bytes(3, 'little')
    aspect = {(16, 9): 4, (16, 10): 5, (4, 3): 2}[ratio(t['h'], t['v'])]
    b[3] = (0x80 if preferred else 0) | aspect
    def w(off, val):
        b[off:off + 2] = (val - 1).to_bytes(2, 'little')
    # DisplayID 1.3 Type I: sync offset carries polarity in bit 15, width is plain
    w(4, t['h']); w(6, t['hblank'])
    b[8:10] = ((t['hfp'] - 1) | (0x8000 if t['hpos'] else 0)).to_bytes(2, 'little')
    w(10, t['hsync'])
    w(12, t['v']); w(14, t['vblank'])
    b[16:18] = ((t['vfp'] - 1) | (0x8000 if t['vpos'] else 0)).to_bytes(2, 'little')
    w(18, t['vsync'])
    return bytes(b)

def ratio(h, v):
    return min([(16, 9), (16, 10), (4, 3)], key=lambda a: abs(h / v - a[0] / a[1]))

def csum(block):
    block[127] = (-sum(block[:127])) & 0xFF

def text_desc(tag, s):
    s = s.encode()[:13]
    s = s + (b'\n' + b' ' * 12 if len(s) < 13 else b'')
    return bytes([0, 0, 0, tag, 0]) + s[:13]

import argparse
ap = argparse.ArgumentParser()
ap.add_argument('out', nargs='?', default='virtual-test240.bin')
ap.add_argument('--short-1600-240', type=int, metavar='LINES',
                help='vertical blanking for 2560x1600@240 (default: CVT-RB2, 199 lines)')
args = ap.parse_args()

M = lambda h, v, r, **k: cvt_rb2(h, v, r, **k)
base_dtds = [M(1920, 1080, 120), M(2560, 1600, 120)]
cta_dtds = [M(1920, 1080, 60), M(1920, 1080, 240), M(2560, 1440, 60),
            M(2560, 1440, 120), M(1280, 720, 120)]
did_modes = [M(1920, 1200, 120), M(1920, 1200, 240),
             M(2560, 1440, 240), M(2560, 1600, 240, vblank=args.short_1600_240),
             M(2752, 2064, 120)]   # iPad Pro 13" client, was in the edid.build file
# 160/180 Hz for the four main resolutions, in extra DisplayID blocks
did_modes += [M(h, v, r) for (h, v) in ((1920, 1080), (2560, 1440), (1920, 1200), (2560, 1600))
              for r in (160, 180)]
# 100 Hz for every resolution that has a high-refresh mode, in further DisplayID blocks
did_modes += [M(h, v, 100) for (h, v) in ((1920, 1080), (2560, 1440), (1920, 1200), (2560, 1600),
                                          (2752, 2064), (1280, 720))]
# 60 Hz for the iPad resolution (the others get 60 Hz from the CTA block or the driver)
did_modes += [M(2752, 2064, 60)]
# v6: exact 60 Hz for 1200p/1600p (driver only offers 59.95/59.99), and 30 Hz for every resolution
did_modes += [M(1920, 1200, 60), M(2560, 1600, 60)]
did_modes += [M(h, v, 30) for (h, v) in ((1920, 1080), (2560, 1440), (1920, 1200), (2560, 1600),
                                         (2752, 2064), (1280, 720))]
# v8: iPad 200 Hz (240 exceeds the per-head hardware limit ~1340 MHz); CVT-RB2 ~1288 MHz, needs NoDisplayPortBandwidthCheck on DP-0
# (DP link check ~1080 MHz), stays under the display engine's 2670 MHz
did_modes += [M(2752, 2064, 200)]
DID_PER_BLOCK = 5
did_chunks = [did_modes[i:i + DID_PER_BLOCK] for i in range(0, len(did_modes), DID_PER_BLOCK)]
n_ext = 2 + len(did_chunks)                 # block map + CTA + DisplayID blocks

# ---- block 0 ----
b0 = bytearray(128)
b0[0:8] = bytes([0, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0])
# manufacturer "VTD"
m = ((ord('V') - 64) << 10) | ((ord('T') - 64) << 5) | (ord('D') - 64)
b0[8:10] = m.to_bytes(2, 'big')
b0[10:12] = (0x0240).to_bytes(2, 'little')   # product code
b0[12:16] = (0).to_bytes(4, 'little')
b0[16], b0[17] = 46, 2026 - 1990            # week, year
b0[18], b0[19] = 1, 3                        # EDID 1.3
b0[20] = 0x80                                # digital
b0[21] = b0[22] = 0                          # size unknown
b0[23] = 0x78                                # gamma 2.2
b0[24] = 0x06                                # RGB, first DTD preferred
b0[25:35] = bytes([0xEE, 0x91, 0xA3, 0x54, 0x4C, 0x99, 0x26, 0x0F, 0x50, 0x54])  # sRGB chroma
b0[38:54] = bytes([1, 1] * 8)                # no standard timings
b0[54:72] = dtd(base_dtds[0])
b0[72:90] = dtd(base_dtds[1])
b0[90:108] = text_desc(0xFC, 'VirtTest240')
b0[108:126] = bytes([0, 0, 0, 0x10] + [0] * 14)  # dummy
b0[126] = n_ext
csum(b0)

# ---- block 1: block map ----
b1 = bytearray(128)
b1[0], b1[1] = 0xF0, 0x02
for i in range(len(did_chunks)):
    b1[2 + i] = 0x70
csum(b1)

# ---- block 2: CTA-861 ----
dbs = bytearray()
vics = [16, 4, 1]                            # 1080p60, 720p60, 640x480 fallbacks
dbs += bytes([(2 << 5) | len(vics)] + vics)  # video data block
hdmi = bytes([0x03, 0x0C, 0x00, 0x10, 0x00, 0x00, 340 // 5])  # HDMI VSDB, phys 1.0.0.0, max TMDS 340
dbs += bytes([(3 << 5) | len(hdmi)]) + hdmi
hf = bytes([0xD8, 0x5D, 0xC4, 0x01, 600 // 5, 0x80, 0x00])     # HF-VSDB, max TMDS 600, SCDC
dbs += bytes([(3 << 5) | len(hf)]) + hf
dbs += bytes([0xE2, 0x00, 0xCA])             # VCDB (same as edid.build file)
b2 = bytearray(128)
b2[0], b2[1] = 0x02, 0x03
b2[2] = 4 + len(dbs)
b2[3] = 0xB0                                 # underscan, YCbCr 4:4:4 + 4:2:2
b2[4:4 + len(dbs)] = dbs
off = 4 + len(dbs)
for t in cta_dtds:
    assert off + 18 <= 127, "CTA block full"
    b2[off:off + 18] = dtd(t); off += 18
csum(b2)

# ---- blocks 3..: DisplayID 1.3 ----
def displayid_block(chunk, first, n_more):
    timings = b''.join(displayid_type1(t) for t in chunk)
    payload = bytes([0x03, 0x00, len(timings)]) + timings
    # first section: product type 'standalone display' + count of extension sections; later ones: type 0
    sec = bytearray([0x13, len(payload), 0x03 if first else 0x00, n_more if first else 0x00]) + payload
    sec.append((-sum(sec)) & 0xFF)
    b = bytearray(128)
    b[0] = 0x70
    assert 1 + len(sec) <= 127, "DisplayID block full"
    b[1:1 + len(sec)] = sec
    csum(b)
    return b
did_blocks = [displayid_block(c, i == 0, len(did_chunks) - 1) for i, c in enumerate(did_chunks)]

out = args.out
open(out, 'wb').write(bytes(b0 + b1 + b2 + b''.join(did_blocks)))
for name, lst in (('base', base_dtds), ('cta', cta_dtds), ('displayid', did_modes)):
    for t in lst:
        print(f"{name:9s} {t['h']}x{t['v']}@{t['r']}  {t['pclk_10k'] / 100:.2f} MHz")
print('wrote', out)
