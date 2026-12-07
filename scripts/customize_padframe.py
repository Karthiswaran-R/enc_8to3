#!/usr/bin/env python3
"""
customize_padframe.py
Customize frame3mmx3mm.gds and frame3mmx3mm.cdl per constraints/pad_map
without altering pad-frame geometry or fixed PVDD01/PVSS01 power pads.
"""

import os
import re
import pya

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJ_DIR = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
PDK_V1 = os.path.join(SCRIPT_DIR, "pdk_v1")
FRAME_GDS = os.path.join(PDK_V1, "PadFrame_cp8d", "Padframe_database", "pad_frame_gds", "frame3mmx3mm.gds")
IOPAD_GDS = os.path.join(PDK_V1, "PadFrame_cp8d", "Padframe_database", "klayout", "gds", "io_pad_cp8d.gds")
IOPAD_CDL = os.path.join(PDK_V1, "PadFrame_cp8d", "Padframe_database", "klayout", "lvs_cdl", "io_pad_cp8d.cdl")
PAD_MAP_PATH = os.path.join(PROJ_DIR, "constraints", "pad_map")

OUT_DIR = os.path.join(PROJ_DIR, "gds")
OUT_GDS = os.path.join(OUT_DIR, "frame3mmx3mm_pri_enc.gds")
OUT_CDL = os.path.join(OUT_DIR, "frame3mmx3mm_pri_enc.cdl")
OUT_PIN_JSON = os.path.join(OUT_DIR, "frame3mmx3mm_pins.json")


def parse_pad_map(path):
    mapping = {}
    with open(path) as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split()
            if len(parts) < 6:
                continue
            side, slot, cell_type, sig, direction, core_pin = parts[:6]
            if slot.startswith("PAD"):
                mapping[slot] = {
                    "side": side,
                    "cell": cell_type,
                    "signal": sig,
                    "direction": direction,
                    "core_pin": core_pin,
                }
    return mapping


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    pad_map = parse_pad_map(PAD_MAP_PATH)

    ly = pya.Layout()
    ly.read(FRAME_GDS)
    top = ly.top_cell()

    io_ly = pya.Layout()
    io_ly.read(IOPAD_GDS)

    # Import OTPD02 (and ensure SPAD00 is available) from io_pad_cp8d.gds
    imported_cells = {}
    for cname in ("SPAD00", "OTPD02"):
        if ly.cell(cname) is not None:
            imported_cells[cname] = ly.cell(cname)
        else:
            src_c = io_ly.cell(cname)
            dst_c = ly.create_cell(cname)
            dst_c.copy_tree(src_c)
            imported_cells[cname] = dst_c

    m2_t = ly.layer(10, 7)
    m2 = ly.layer(10, 0)

    # Collect existing top-level PADx and PADx_OUT texts
    pad_texts = []
    for sh in top.shapes(m2_t).each():
        if sh.is_text():
            pad_texts.append((sh.text.string, sh.text.x * ly.dbu, sh.text.y * ly.dbu, sh))

    # Match each signal pad instance to PAD1..PAD24
    slot_info = {}
    insts = list(top.each_inst())
    for inst in insts:
        cn = inst.cell.name
        if cn not in ("SPAD00", "ASPAD00"):
            continue
        ib = inst.dbbox()
        pname = None
        for s, tx, ty, _ in pad_texts:
            if ib.left - 5.0 <= tx <= ib.right + 5.0 and ib.bottom - 5.0 <= ty <= ib.top + 5.0:
                if re.match(r"^PAD\d+$", s):
                    pname = s
                    break
        if pname is None:
            raise RuntimeError(f"Could not match PAD label for instance {cn} at {ib}")

        target_cell_name = pad_map[pname]["cell"]
        sig_name = pad_map[pname]["signal"]

        # Replace pad master if different from default frame cell
        if target_cell_name != cn:
            inst.cell = imported_cells[target_cell_name]

        # Determine side and inner M2 signal pin bbox in global um
        new_ib = inst.dbbox()
        if new_ib.bottom < 10.0:
            side = "SOUTH"
        elif new_ib.top > 2990.0:
            side = "NORTH"
        elif new_ib.left < 10.0:
            side = "WEST"
        else:
            side = "EAST"

        inner_b = None
        for sh in inst.cell.shapes(m2).each():
            b = sh.dbbox().transformed(inst.dcplx_trans)
            if side == "SOUTH" and abs(b.top - 304.9) < 1.0 and b.width() < 20.0:
                inner_b = b
            elif side == "NORTH" and abs(b.bottom - 2695.1) < 1.0 and b.width() < 20.0:
                inner_b = b
            elif side == "WEST" and abs(b.right - 304.9) < 1.0 and b.height() < 20.0:
                inner_b = b
            elif side == "EAST" and abs(b.left - 2695.1) < 1.0 and b.height() < 20.0:
                inner_b = b

        # Update/add inner signal label (PADx_OUT for SPAD00, PADx_IN for OTPD02)
        old_out_name = f"{pname}_OUT"
        for s, tx, ty, sh in pad_texts:
            if s == old_out_name:
                top.shapes(m2_t).erase(sh)

        if target_cell_name == "SPAD00":
            lbl = f"{pname}_OUT"
            cx = (inner_b.left + inner_b.right) / 2.0
            cy = (inner_b.bottom + inner_b.top) / 2.0
            top.shapes(m2_t).insert(pya.Text(lbl, int(round(cx / ly.dbu)), int(round(cy / ly.dbu))))
        elif target_cell_name == "OTPD02":
            lbl = f"{pname}_IN"
            cx = (inner_b.left + inner_b.right) / 2.0
            cy = (inner_b.bottom + inner_b.top) / 2.0
            top.shapes(m2_t).insert(pya.Text(lbl, int(round(cx / ly.dbu)), int(round(cy / ly.dbu))))
            # Add minimal M2 pin pad inside OTPD02 inner M2 port so KLayout deep LVS promotes IN1
            top.shapes(m2).insert(pya.Box(
                int(round((cx - 1.25) / ly.dbu)), int(round((cy - 1.25) / ly.dbu)),
                int(round((cx + 1.25) / ly.dbu)), int(round((cy + 1.25) / ly.dbu))
            ))
        else:
            lbl = None

        slot_info[pname] = {
            "side": side,
            "cell": target_cell_name,
            "signal": sig_name,
            "inner_label": lbl,
            "inner_bbox": [round(inner_b.left, 3), round(inner_b.bottom, 3),
                           round(inner_b.right, 3), round(inner_b.top, 3)] if inner_b else None,
        }

    ly.write(OUT_GDS)
    print(f"Wrote {OUT_GDS}")

    import json
    with open(OUT_PIN_JSON, "w") as f:
        json.dump(slot_info, f, indent=2, sort_keys=True)
    print(f"Wrote {OUT_PIN_JSON}")

    # Emit customized frame3mmx3mm_pri_enc.cdl
    ports = [f"PAD{i}" for i in range(1, 25)]
    internal_ports = []
    inst_lines = []
    for i in range(1, 25):
        pname = f"PAD{i}"
        c = slot_info[pname]["cell"]
        if c == "SPAD00":
            internal_ports.append(f"{pname}_OUT")
            inst_lines.append(f"x{i}  GROUND {pname} {pname}_OUT VDD SPAD00")
        elif c == "OTPD02":
            internal_ports.append(f"{pname}_IN")
            inst_lines.append(f"x{i}  GROUND {pname} VDD {pname}_IN OTPD02")
        else:
            inst_lines.append(f"x{i}  GROUND {pname} VDD ASPAD00")

    all_ports = ports + internal_ports + ["VDD", "GROUND"]
    cdl_lines = [
        f".INCLUDE {os.path.abspath(IOPAD_CDL)}",
        "",
        ".SUBCKT frame3mmx3mm " + " ".join(all_ports),
        "",
        *inst_lines,
        "",
        "x25  VDD GROUND PVDD01",
        "x26  GROUND VDD PVSS01",
        "x27  VDD GROUND PVDD01",
        "x28  GROUND VDD PVSS01",
        "",
        ".ends frame3mmx3mm",
        "",
    ]
    with open(OUT_CDL, "w") as f:
        f.write("\n".join(cdl_lines))
    print(f"Wrote {OUT_CDL}")


if __name__ == "__main__":
    main()
