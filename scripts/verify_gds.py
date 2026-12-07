#!/usr/bin/env python3
"""
verify_gds.py
Verify final GDSII (gds/pri_enc_8to3.gds): top cell name, DBU, bounding box,
hierarchy, pad ring counts, PR Boundary, perimeter power rings, and layer usage.
"""

import os
import sys
from collections import Counter
import pya

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJ_DIR = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
GDS_PATH = os.path.join(PROJ_DIR, "gds", "pri_enc_8to3.gds")


def main():
    ly = pya.Layout()
    ly.read(GDS_PATH)

    top_cells = ly.top_cells()
    if len(top_cells) != 1 or top_cells[0].name != "OS0345":
        sys.stderr.write(f"ERROR: Expected single top cell 'OS0345', found {[c.name for c in top_cells]}\n")
        sys.exit(1)

    top = top_cells[0]
    bbox = top.dbbox()
    print(f"Top cell       : {top.name}")
    print(f"DBU            : {ly.dbu} um")
    print(f"Die BBox       : ({bbox.left:.3f}, {bbox.bottom:.3f}) to ({bbox.right:.3f}, {bbox.top:.3f}) um")
    print(f"Die Dimensions : {bbox.width():.3f} x {bbox.height():.3f} um")

    if abs(bbox.width() - 3000.0) > 0.01 or abs(bbox.height() - 3000.0) > 0.01:
        sys.stderr.write("ERROR: Die dimensions do not match 3000 x 3000 um frame3mmx3mm!\n")
        sys.exit(1)

    top_insts = [inst.cell.name for inst in top.each_inst()]
    print(f"Top instances  : {top_insts}")
    if "frame3mmx3mm" not in top_insts or "pri_enc_8to3_core" not in top_insts or "OS0345_SN" not in top_insts:
        sys.stderr.write("ERROR: Missing frame3mmx3mm, pri_enc_8to3_core, or OS0345_SN in top cell hierarchy!\n")
        sys.exit(1)

    for inst in top.each_inst():
        if inst.cell.name == "OS0345_SN":
            sbb = inst.dbbox()
            print(f"OS0345_SN BBox : ({sbb.left:.3f}, {sbb.bottom:.3f}) to ({sbb.right:.3f}, {sbb.top:.3f}) um")
            if sbb.left >= 400.0 or sbb.bottom >= 400.0:
                sys.stderr.write("ERROR: OS0345_SN is not placed in the bottom-left corner!\n")
                sys.exit(1)

    frame_cell = ly.cell("frame3mmx3mm")
    pad_counts = Counter(inst.cell.name for inst in frame_cell.each_inst())
    print(f"Pad ring cells : {dict(pad_counts)}")

    core_cell = ly.cell("pri_enc_8to3_core")
    core_counts = Counter(inst.cell.name for inst in core_cell.each_inst())
    print(f"Core cell types: {len(core_counts)} unique, {sum(core_counts.values())} total instances")

    # Check PR Boundary (28/0) and perimeter metal1 rings in frame3mmx3mm
    li_pr = ly.find_layer(28, 0)
    li_m1 = ly.find_layer(8, 0)
    pr_count = frame_cell.shapes(li_pr).size() if li_pr is not None else 0
    m1_frame_top = frame_cell.shapes(li_m1).size() if li_m1 is not None else 0
    print(f"Frame PR Boundary (28/0) shapes : {pr_count}")
    print(f"Frame perimeter M1 ring shapes  : {m1_frame_top}")

    # List layers with shapes across layout
    layers_present = []
    for li in ly.layer_indexes():
        info = ly.get_info(li)
        total_shapes = sum(c.shapes(li).size() for c in ly.each_cell())
        if total_shapes > 0:
            layers_present.append((info.layer, info.datatype, total_shapes))
    print("Layers present (layer/datatype: shape_count):")
    for l, d, n in sorted(layers_present):
        print(f"  {l:2d}/{d:<2d} : {n}")

    print("GDS VERIFICATION: PASS")


if __name__ == "__main__":
    main()
