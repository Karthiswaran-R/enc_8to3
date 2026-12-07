#!/usr/bin/env python3
"""
assemble_chip.py
Assemble final full-chip GDS (gds/pri_enc_8to3.gds) and CDL (netlist/pri_enc_8to3.cdl)
by combining frame3mmx3mm_pri_enc.gds + pri_enc_core.gds (at 330,330 um),
routing all 16 signal pads + 4 fixed power pads, and running clean LVS netlist generation.
"""

import json
import os
import re
import pya

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJ_DIR = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
PDK_V1 = os.path.join(SCRIPT_DIR, "pdk_v1")

FRAME_GDS = os.path.join(PROJ_DIR, "gds", "frame3mmx3mm_pri_enc.gds")
FRAME_CDL = os.path.join(PROJ_DIR, "gds", "frame3mmx3mm_pri_enc.cdl")
PINS_JSON = os.path.join(PROJ_DIR, "gds", "frame3mmx3mm_pins.json")
CORE_GDS = os.path.join(PROJ_DIR, "gds", "pri_enc_core.gds")
CORE_CDL = os.path.join(PROJ_DIR, "netlist", "pri_enc_core_pnr.cdl")
CORE_IOLIB_CDL = os.path.join(
    PDK_V1, "digital_cp8d", "my_dtech_cp8d", "Open_Source_SCL_0.8micron_PDK_digital",
    "open_source_scl_cp8d", "open_pdks", "scl_cp8d", "libs.ref", "digital_cp8d", "cdl", "core_iolib_cp8d.cdl"
)
IOPAD_CDL = os.path.join(
    PDK_V1, "PadFrame_cp8d", "Padframe_database", "klayout", "lvs_cdl", "io_pad_cp8d.cdl"
)

OUT_GDS = os.path.join(PROJ_DIR, "gds", "pri_enc_8to3.gds")
OUT_CDL = os.path.join(PROJ_DIR, "netlist", "pri_enc_8to3.cdl")
SERIAL_GDS = os.path.join(PROJ_DIR, "gds", "OS0345.gds")

CORE_OFFSET_X = 330.0
CORE_OFFSET_Y = 330.0
SN_OFFSET_X = 64.0
SN_OFFSET_Y = 140.0


def snap5(v):
    return round(v / 0.005) * 0.005


def um_box(x1, y1, x2, y2, dbu):
    xlo, xhi = min(snap5(x1), snap5(x2)), max(snap5(x1), snap5(x2))
    ylo, yhi = min(snap5(y1), snap5(y2)), max(snap5(y1), snap5(y2))
    return pya.Box(
        int(round(xlo / dbu)), int(round(ylo / dbu)),
        int(round(xhi / dbu)), int(round(yhi / dbu)),
    )


def add_via(cell, li_m1, li_via, li_m2, cx, cy, dbu):
    # DRC-clean 1.5x1.5 um via with 0.5 um M1/M2 enclosure (2.5x2.5 um)
    cell.shapes(li_via).insert(um_box(cx - 0.75, cy - 0.75, cx + 0.75, cy + 0.75, dbu))
    cell.shapes(li_m1).insert(um_box(cx - 1.25, cy - 1.25, cx + 1.25, cy + 1.25, dbu))
    cell.shapes(li_m2).insert(um_box(cx - 1.25, cy - 1.25, cx + 1.25, cy + 1.25, dbu))


def import_cell_tree(dst_ly, src_path, top_name=None):
    src_ly = pya.Layout()
    src_ly.read(src_path)
    tc = src_ly.cell(top_name) if top_name else src_ly.top_cells()[0]
    new_cell = dst_ly.create_cell(tc.name)
    new_cell.copy_tree(tc)
    return new_cell


def main():
    with open(PINS_JSON) as f:
        slot_info = json.load(f)

    ly = pya.Layout()
    ly.dbu = 0.001
    top = ly.create_cell("OS0345")

    li_m1 = ly.layer(8, 0)
    li_via = ly.layer(9, 0)
    li_m2 = ly.layer(10, 0)
    li_m1_t = ly.layer(8, 7)
    li_m2_t = ly.layer(10, 7)

    frame_cell = import_cell_tree(ly, FRAME_GDS, "frame3mmx3mm")
    core_cell = import_cell_tree(ly, CORE_GDS, "pri_enc_8to3_core")
    sn_cell = import_cell_tree(ly, SERIAL_GDS, "OS0345_SN")

    # Ensure every VIA_via1_2_* PDN via cell satisfies >= 0.50 um M1/M2 enclosure
    li_via_c = ly.layer(9, 0)
    li_m1_c = ly.layer(8, 0)
    li_m2_c = ly.layer(10, 0)
    for c in ly.each_cell():
        if c.name.startswith("VIA_"):
            for sh in c.shapes(li_via_c).each():
                eb = sh.bbox().enlarged(int(round(0.50 / ly.dbu)))
                c.shapes(li_m1_c).insert(eb)
                c.shapes(li_m2_c).insert(eb)

    # Fix any < 2.0 um M2 pin-landing step notches inside core_cell (cp8d Rule 10.2.1)
    core_m2_reg = pya.Region(core_cell.begin_shapes_rec(li_m2_c)).merged()
    ep_w = core_m2_reg.width_check(2000)
    if ep_w.count() > 0:
        # Merge nearby edge-pair bboxes per notch cluster and fill to >= 2.2 um width/height
        cluster_reg = pya.Region()
        for e in ep_w.each():
            cluster_reg.insert(e.bbox().enlarged(200))
        for p in cluster_reg.merged().each():
            b = p.bbox()
            # Ensure patch is at least 2.2 um in both X and Y
            cx, cy = (b.left + b.right) // 2, (b.bottom + b.top) // 2
            x1 = min(b.left, cx - 1100)
            x2 = max(b.right, cx + 1100)
            y1 = min(b.bottom, cy - 1100)
            y2 = max(b.top, cy + 1100)
            core_cell.shapes(li_m2_c).insert(pya.Box(x1, y1, x2, y2))

    top.insert(pya.CellInstArray(frame_cell.cell_index(), pya.Trans(pya.Point(0, 0))))
    top.insert(pya.CellInstArray(core_cell.cell_index(), pya.Trans(pya.Point(
        int(round(CORE_OFFSET_X / ly.dbu)), int(round(CORE_OFFSET_Y / ly.dbu))
    ))))
    top.insert(pya.CellInstArray(sn_cell.cell_index(), pya.Trans(pya.Point(
        int(round(SN_OFFSET_X / ly.dbu)), int(round(SN_OFFSET_Y / ly.dbu))
    ))))

    # Promote external bonding-pad labels (PAD1..PAD24 on M2 10/7, VDD/GROUND on M1 8/7)
    for sh in frame_cell.shapes(li_m2_t).each():
        if sh.is_text() and re.match(r"^PAD\d+$", sh.text.string):
            top.shapes(li_m2_t).insert(sh.text)
    for sh in frame_cell.shapes(li_m1_t).each():
        if sh.is_text() and sh.text.string in ("VDD", "GROUND"):
            top.shapes(li_m1_t).insert(sh.text)

    # Locate all core signal pin bboxes in global chip coordinates
    core_pins = {}
    for lnum, lname in ((8, "M1"), (10, "M2")):
        lt = ly.find_layer(lnum, 7)
        lm = ly.find_layer(lnum, 0)
        if lt is None or lm is None:
            continue
        texts = []
        for sh in core_cell.shapes(lt).each():
            if sh.is_text():
                texts.append((sh.text.string, sh.text.x * ly.dbu, sh.text.y * ly.dbu))
        for name, tx, ty in texts:
            if name in ("VDD", "GROUND"):
                continue
            gx = tx + CORE_OFFSET_X
            gy = ty + CORE_OFFSET_Y
            core_pins[name] = (lname, gx, gy)

    # Route all 16 active signal pads to core pins
    routed = 0
    w = 2.5
    for pname, info in sorted(slot_info.items(), key=lambda kv: int(kv[0][3:])):
        sig = info["signal"]
        if sig == "NC":
            continue
        side = info["side"]
        ib = info["inner_bbox"]
        px = snap5((ib[0] + ib[2]) / 2.0)
        py = snap5((ib[1] + ib[3]) / 2.0)

        clayer, cx, cy = core_pins[sig]
        cx = snap5(cx)
        cy = snap5(cy)

        if side == "SOUTH":
            # Core pin on M2 near y=332.5; pad inner M2 at y=304.9 (overlap >= 3.0 um inside pad)
            if abs(px - cx) < 0.1:
                top.shapes(li_m2).insert(um_box(cx - w / 2, 301.9, cx + w / 2, 333.5, ly.dbu))
            else:
                ymid = 318.0
                top.shapes(li_m2).insert(um_box(px - w / 2, 301.9, px + w / 2, ymid + w / 2, ly.dbu))
                top.shapes(li_m2).insert(um_box(min(px, cx) - w / 2, ymid - w / 2, max(px, cx) + w / 2, ymid + w / 2, ly.dbu))
                top.shapes(li_m2).insert(um_box(cx - w / 2, ymid - w / 2, cx + w / 2, 333.5, ly.dbu))
        elif side == "NORTH":
            # Core pin on M2 near y=2667.5; pad inner M2 at y=2695.1 (overlap >= 3.0 um inside pad)
            if abs(px - cx) < 0.1:
                top.shapes(li_m2).insert(um_box(cx - w / 2, 2666.5, cx + w / 2, 2698.1, ly.dbu))
            else:
                ymid = 2682.0
                top.shapes(li_m2).insert(um_box(px - w / 2, ymid - w / 2, px + w / 2, 2698.1, ly.dbu))
                top.shapes(li_m2).insert(um_box(min(px, cx) - w / 2, ymid - w / 2, max(px, cx) + w / 2, ymid + w / 2, ly.dbu))
                top.shapes(li_m2).insert(um_box(cx - w / 2, 2666.5, cx + w / 2, ymid + w / 2, ly.dbu))
        elif side == "WEST":
            # Core pin on M1 near x=332.5; pad inner M2 at x=304.9 (overlap >= 3.0 um inside pad)
            vx = 318.0
            add_via(top, li_m1, li_via, li_m2, vx, cy, ly.dbu)
            top.shapes(li_m1).insert(um_box(vx - 1.25, cy - 1.25, 333.5, cy + 1.25, ly.dbu))
            if abs(py - cy) < 0.1:
                top.shapes(li_m2).insert(um_box(301.9, py - w / 2, vx + 1.25, py + w / 2, ly.dbu))
            else:
                top.shapes(li_m2).insert(um_box(301.9, py - w / 2, vx + w / 2, py + w / 2, ly.dbu))
                top.shapes(li_m2).insert(um_box(vx - w / 2, min(py, cy) - w / 2, vx + w / 2, max(py, cy) + w / 2, ly.dbu))
        elif side == "EAST":
            # Core pin on M1 near x=2667.5; pad inner M2 at x=2695.1 (overlap >= 3.0 um inside pad)
            vx = 2682.0
            add_via(top, li_m1, li_via, li_m2, vx, cy, ly.dbu)
            top.shapes(li_m1).insert(um_box(2666.5, cy - 1.25, vx + 1.25, cy + 1.25, ly.dbu))
            if abs(py - cy) < 0.1:
                top.shapes(li_m2).insert(um_box(vx - 1.25, py - w / 2, 2698.1, py + w / 2, ly.dbu))
            else:
                top.shapes(li_m2).insert(um_box(vx - w / 2, min(py, cy) - w / 2, vx + w / 2, max(py, cy) + w / 2, ly.dbu))
                top.shapes(li_m2).insert(um_box(vx - w / 2, py - w / 2, 2698.1, py + w / 2, ly.dbu))
        routed += 1

    # Bridge the 4 fixed power/ground pads (M2, width 20 um <= 25 um PDK limit)
    # West PVDD01 (y=1100..1120) -> core x=330
    top.shapes(li_m2).insert(um_box(302.0, 1100.0, 332.0, 1120.0, ly.dbu))
    # West PVSS01 (y=1830..1850) -> core x=330
    top.shapes(li_m2).insert(um_box(302.0, 1830.0, 332.0, 1850.0, ly.dbu))
    # East PVSS01 (y=1100..1120) -> core x=2670
    top.shapes(li_m2).insert(um_box(2668.0, 1100.0, 2698.0, 1120.0, ly.dbu))
    # East PVDD01 (y=1830..1850) -> core x=2670
    top.shapes(li_m2).insert(um_box(2668.0, 1830.0, 2698.0, 1850.0, ly.dbu))

    ly.write(OUT_GDS)
    print(f"Wrote {OUT_GDS} ({routed}/16 signal pads + 4/4 power pads routed)")

    # Generate full-chip LVS CDL netlist
    with open(CORE_CDL) as f:
        ccdl = f.read()
    cm = re.search(r"\.SUBCKT\s+pri_enc_8to3_core\s+(.*?)\n", ccdl, re.I)
    if not cm:
        raise RuntimeError("Could not parse .SUBCKT pri_enc_8to3_core in CORE_CDL")
    # Deduplicate VDD/GROUND ports emitted twice by verilog2spice when PG pins are in Verilog ports
    raw_core_ports = cm.group(1).split()
    core_ports = []
    seen_ports = set()
    for p in raw_core_ports:
        pu = p.upper()
        if pu not in seen_ports:
            seen_ports.add(pu)
            core_ports.append(p)
    ccdl = re.sub(
        r"(\.SUBCKT\s+pri_enc_8to3_core\s+).*?\n",
        r"\1" + " ".join(core_ports) + "\n",
        ccdl, count=1, flags=re.I
    )

    with open(FRAME_CDL) as f:
        fcdl = f.read()
    fm = re.search(r"\.SUBCKT\s+frame3mmx3mm\s+(.*?)\n", fcdl, re.I)
    frame_ports = fm.group(1).split()

    # Map frame3mmx3mm internal ports (PADx_OUT / PADx_IN) to core signal names
    net_map = {}
    for pname, info in slot_info.items():
        sig = info["signal"]
        lbl = info["inner_label"]
        if sig != "NC" and lbl is not None:
            net_map[lbl] = sig.upper()

    frame_inst_nets = [net_map.get(p, p.upper()) for p in frame_ports]
    core_inst_nets = [p.upper() for p in core_ports]
    top_ports = " ".join([f"PAD{i}" for i in range(1, 25)] + ["VDD", "GROUND"])

    fcdl_body = "\n".join(
        line for line in fcdl.splitlines()
        if not re.match(r"^\s*\.include\b", line, re.I)
    )
    ccdl_body = "\n".join(
        line for line in ccdl.splitlines()
        if not re.match(r"^\s*\.include\b", line, re.I)
    )

    chip_cdl = [
        f"* Full-chip LVS CDL netlist for GDS top cell OS0345 (frame3mmx3mm + pri_enc_8to3_core)",
        f".INCLUDE {os.path.abspath(CORE_IOLIB_CDL)}",
        "",
        fcdl_body,
        "",
        ccdl_body,
        "",
        f".SUBCKT OS0345 {top_ports}",
        "XFRAME " + " ".join(frame_inst_nets) + " frame3mmx3mm",
        "XCORE " + " ".join(core_inst_nets) + " pri_enc_8to3_core",
        ".ENDS OS0345",
        "",
    ]
    with open(OUT_CDL, "w") as f:
        f.write("\n".join(chip_cdl))
    print(f"Wrote {OUT_CDL}")


if __name__ == "__main__":
    main()
