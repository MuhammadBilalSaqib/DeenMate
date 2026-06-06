"""Convert DeenMate_Project_Report.md to Word (.docx) using python-docx."""

import re
from docx import Document
from docx.shared import Pt, RGBColor, Cm, Inches
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

# ── Read markdown ────────────────────────────────────────────────────────────
with open("DeenMate_Project_Report.md", encoding="utf-8") as f:
    lines = f.readlines()

doc = Document()

# ── Page setup ───────────────────────────────────────────────────────────────
for sec in doc.sections:
    sec.top_margin    = Cm(2.54)
    sec.bottom_margin = Cm(2.54)
    sec.left_margin   = Cm(3.0)
    sec.right_margin  = Cm(2.5)

# ── Helpers ───────────────────────────────────────────────────────────────────
NAVY  = RGBColor(0x1F, 0x39, 0x64)
GOLD  = RGBColor(0xC0, 0x9A, 0x1A)
BLACK = RGBColor(0x00, 0x00, 0x00)
GRAY  = RGBColor(0x40, 0x40, 0x40)

def set_run_format(run, bold=False, italic=False, color=None, size=11, font="Calibri"):
    run.font.name   = font
    run.font.size   = Pt(size)
    run.font.bold   = bold
    run.font.italic = italic
    if color:
        run.font.color.rgb = color

def para_spacing(para, before=0, after=6, spacing=1.15):
    pf = para.paragraph_format
    pf.space_before      = Pt(before)
    pf.space_after       = Pt(after)
    pf.line_spacing_rule = WD_LINE_SPACING.MULTIPLE
    pf.line_spacing      = spacing

def apply_inline(para, text, base_size=11, base_color=None):
    """Parse **bold**, `code`, and plain text in a single paragraph."""
    # Split on **bold** and `code`
    tokens = re.split(r'(\*\*[^*]+\*\*|`[^`]+`)', text)
    for tok in tokens:
        if tok.startswith('**') and tok.endswith('**'):
            run = para.add_run(tok[2:-2])
            set_run_format(run, bold=True, size=base_size, color=base_color)
        elif tok.startswith('`') and tok.endswith('`'):
            run = para.add_run(tok[1:-1])
            set_run_format(run, size=base_size - 1, font="Courier New", color=GRAY)
        else:
            run = para.add_run(tok)
            set_run_format(run, size=base_size, color=base_color)

def add_heading(text, level):
    cfg = {
        1: (16, NAVY, 16, 8,  True),
        2: (14, NAVY, 12, 6,  True),
        3: (12, NAVY,  8, 4,  True),
        4: (11, NAVY,  6, 3,  True),
    }
    size, color, sb, sa, bold = cfg.get(level, (11, BLACK, 4, 3, True))
    p = doc.add_paragraph()
    run = p.add_run(text)
    set_run_format(run, bold=bold, size=size, color=color)
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    para_spacing(p, before=sb, after=sa, spacing=1.0)
    return p

def add_normal(text, bold=False, italic=False, size=11, color=None,
               align=WD_ALIGN_PARAGRAPH.JUSTIFY, before=0, after=4):
    p = doc.add_paragraph()
    p.alignment = align
    apply_inline(p, text, base_size=size, base_color=color)
    para_spacing(p, before=before, after=after)
    return p

def add_bullet(text, level=0):
    p = doc.add_paragraph(style="List Bullet")
    p.paragraph_format.left_indent = Cm(0.5 + level * 0.5)
    apply_inline(p, text, base_size=11)
    para_spacing(p, before=0, after=2, spacing=1.15)
    return p

def add_numbered(text, level=0):
    p = doc.add_paragraph(style="List Number")
    p.paragraph_format.left_indent = Cm(0.5 + level * 0.5)
    apply_inline(p, text, base_size=11)
    para_spacing(p, before=0, after=2, spacing=1.15)
    return p

def add_code_block(lines_block):
    joined = "\n".join(lines_block)
    p = doc.add_paragraph()
    run = p.add_run(joined)
    run.font.name  = "Courier New"
    run.font.size  = Pt(9)
    run.font.color.rgb = RGBColor(0x20, 0x20, 0x20)
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    # light gray shading
    pPr = p._p.get_or_add_pPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), 'F2F2F2')
    pPr.append(shd)
    para_spacing(p, before=4, after=4, spacing=1.0)
    return p

def add_table(rows_data):
    """rows_data: list of lists of cell strings."""
    if not rows_data:
        return
    cols = max(len(r) for r in rows_data)
    tbl  = doc.add_table(rows=0, cols=cols)
    tbl.style = "Table Grid"
    tbl.alignment = WD_TABLE_ALIGNMENT.LEFT

    for r_idx, row_cells in enumerate(rows_data):
        row = tbl.add_row()
        # header row styling
        is_header = (r_idx == 0)
        for c_idx in range(cols):
            cell_text = row_cells[c_idx] if c_idx < len(row_cells) else ""
            cell = row.cells[c_idx]
            p    = cell.paragraphs[0]
            apply_inline(p, cell_text.strip(), base_size=10,
                         base_color=(NAVY if is_header else BLACK))
            for run in p.runs:
                run.font.bold = is_header
            p.alignment = WD_ALIGN_PARAGRAPH.LEFT
            para_spacing(p, before=2, after=2, spacing=1.0)
            if is_header:
                # shade header
                tc   = cell._tc
                tcPr = tc.get_or_add_tcPr()
                shd  = OxmlElement('w:shd')
                shd.set(qn('w:val'), 'clear')
                shd.set(qn('w:color'), 'auto')
                shd.set(qn('w:fill'), 'DCE6F1')
                tcPr.append(shd)
    # small spacing after table
    doc.add_paragraph()

def add_separator():
    p = doc.add_paragraph()
    pPr = p._p.get_or_add_pPr()
    pBdr = OxmlElement('w:pBdr')
    bottom = OxmlElement('w:bottom')
    bottom.set(qn('w:val'), 'single')
    bottom.set(qn('w:sz'), '6')
    bottom.set(qn('w:space'), '1')
    bottom.set(qn('w:color'), '1F3964')
    pBdr.append(bottom)
    pPr.append(pBdr)
    para_spacing(p, before=4, after=4)

# ── Parse & render ─────────────────────────────────────────────────────────────
i = 0
total = len(lines)

while i < total:
    line = lines[i].rstrip('\n')

    # ── Code block ──────────────────────────────────────────────────────────
    if line.strip().startswith('```'):
        code_lines = []
        i += 1
        while i < total and not lines[i].strip().startswith('```'):
            code_lines.append(lines[i].rstrip('\n'))
            i += 1
        add_code_block(code_lines)
        i += 1
        continue

    # ── Horizontal rule ─────────────────────────────────────────────────────
    if re.match(r'^\s*---+\s*$', line):
        add_separator()
        i += 1
        continue

    # ── Headings ────────────────────────────────────────────────────────────
    m = re.match(r'^(#{1,4})\s+(.*)', line)
    if m:
        level = len(m.group(1))
        text  = m.group(2).strip()
        add_heading(text, level)
        i += 1
        continue

    # ── Table ───────────────────────────────────────────────────────────────
    if line.strip().startswith('|'):
        table_rows = []
        while i < total and lines[i].strip().startswith('|'):
            row_line = lines[i].strip()
            # Skip separator rows like |---|---|
            if re.match(r'^\|[-|: ]+\|$', row_line):
                i += 1
                continue
            cells = [c.strip() for c in row_line.strip('|').split('|')]
            table_rows.append(cells)
            i += 1
        add_table(table_rows)
        continue

    # ── Bullet list ─────────────────────────────────────────────────────────
    m = re.match(r'^(\s*)[-*]\s+(.*)', line)
    if m:
        indent = len(m.group(1)) // 2
        text   = m.group(2)
        # Handle checkboxes
        text = re.sub(r'^\[x\]\s*', '☑ ', text)
        text = re.sub(r'^\[ \]\s*', '☐ ', text)
        add_bullet(text, level=indent)
        i += 1
        continue

    # ── Numbered list ────────────────────────────────────────────────────────
    m = re.match(r'^(\s*)\d+\.\s+(.*)', line)
    if m:
        indent = len(m.group(1)) // 2
        text   = m.group(2)
        add_numbered(text, level=indent)
        i += 1
        continue

    # ── Blank line ───────────────────────────────────────────────────────────
    if not line.strip():
        i += 1
        continue

    # ── Normal paragraph ─────────────────────────────────────────────────────
    add_normal(line)
    i += 1

# ── Save ─────────────────────────────────────────────────────────────────────
out = "DeenMate_Project_Report.docx"
doc.save(out)
print(f"Saved: {out}")
