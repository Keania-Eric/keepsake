"""Tests for figma_diff on a tiny synthetic file. Run from mobile/:
python3 -I -m unittest discover -s tool -p 'test_*.py'
"""

import copy
import importlib.util
import unittest
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "figma_diff", Path(__file__).with_name("figma_diff.py"))
fd = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fd)

SCREEN = "78:12099"  # 15 · Order tracker in design/INDEX.md


def box(x, y, w, h):
    return {"x": x, "y": y, "width": w, "height": h}


def doc():
    accent = {"r": 0xC2 / 255, "g": 0x55 / 255, "b": 0x2F / 255, "a": 1}
    title = {"id": "1:3", "name": "Title", "type": "TEXT", "characters": "Hi",
             "absoluteBoundingBox": box(10, 10, 100, 33),
             "fills": [{"type": "SOLID", "color": accent}],
             "style": {"fontFamily": "Instrument Serif", "fontSize": 31.0,
                       "lineHeightPx": 32.5}}
    screen = {"id": SCREEN, "name": "Screen / 15", "type": "COMPONENT",
              "absoluteBoundingBox": box(0, 0, 390, 844), "children": [title]}
    button = {"id": "2:1", "name": "Button / Primary", "type": "COMPONENT",
              "absoluteBoundingBox": box(0, 0, 342, 56), "cornerRadius": 28}
    page = {"id": "0:1", "name": "Page", "type": "CANVAS",
            "children": [screen, button]}
    return {"version": "1", "lastModified": "x",
            "document": {"id": "0:0", "name": "Doc", "type": "DOCUMENT",
                         "children": [page]}}


def node(d, nid):
    stack = [d["document"]]
    while stack:
        n = stack.pop()
        if n["id"] == nid:
            return n
        stack += n.get("children", [])


class FigmaDiffTest(unittest.TestCase):
    def test_identical_files_report_nothing(self):
        self.assertIn("No design changes found.", fd.diff(doc(), doc()))

    def test_maps_colour_and_text_changes_to_tokens_and_screen(self):
        new = copy.deepcopy(doc())
        t = node(new, "1:3")
        t["fills"][0]["color"]["b"] = 0x2A / 255
        t["style"]["fontSize"] = 32.0
        report = fd.diff(doc(), new)
        self.assertIn("AppCover.sealInk** #C2552F → #C2552A", report)
        self.assertIn("AppTypography.signUpTitle** fontSize 31.0 → 32.0", report)
        self.assertIn("### 15 · Order tracker (from order)", report)

    def test_component_changes_and_subtree_adds(self):
        new = copy.deepcopy(doc())
        node(new, "2:1")["cornerRadius"] = 20
        node(new, SCREEN)["children"].append(
            {"id": "9:1", "name": "Badge", "type": "FRAME",
             "absoluteBoundingBox": box(0, 0, 10, 10),
             "children": [{"id": "9:2", "name": "Dot", "type": "ELLIPSE",
                           "absoluteBoundingBox": box(0, 0, 4, 4)}]})
        report = fd.diff(doc(), new)
        self.assertIn("### Button / Primary — 1 change(s)", report)
        self.assertIn("radius: 28 → 20", report)
        self.assertIn("+ added frame Badge", report)
        self.assertNotIn("9:2", report, "only the subtree's top is listed")


if __name__ == "__main__":
    unittest.main()
