#!/usr/bin/env python3
import re
from docx import Document
from docx.shared import Pt, RGBColor, Cm
from docx.enum.text import WD_ALIGN_PARAGRAPH

def add_markdown_runs(para, text):
    """Parses basic inline markdown and adds it as runs to a paragraph."""
    # Handle links: [text](url) -> <<LINK:text>>
    text = re.sub(r'\[([^\]]+)\]\([^)]+\)', r'<<LINK:\1>>', text)
    
    # Split text by bold, italic, code, and link patterns
    pattern = r'(\*\*[^*]+\*\*|\*[^*]+\*|`[^`]+`|<<LINK:[^>]+>>)'
    parts = re.split(pattern, text)
    
    for part in parts:
        if not part:
            continue
        if part.startswith('**') and part.endswith('**'):
            para.add_run(part[2:-2]).bold = True
        elif part.startswith('*') and part.endswith('*'):
            para.add_run(part[1:-1]).italic = True
        elif part.startswith('`') and part.endswith('`'):
            run = para.add_run(part[1:-1])
            run.font.name = 'Courier New'
            run.font.color.rgb = RGBColor(199, 37, 78) # Dark pink/red for code
        elif part.startswith('<<LINK:') and part.endswith('>>'):
            run = para.add_run(part[7:-2])
            run.font.color.rgb = RGBColor(5, 99, 193) # Word link blue
            run.underline = True
        else:
            para.add_run(part)

def convert_md_to_docx(md_path, docx_path, title):
    doc = Document()
    
    # Attempt to set default styles
    try:
        normal = doc.styles['Normal']
        normal.font.name = 'Calibri'
        normal.font.size = Pt(11)
    except Exception:
        pass

    # Title
    title_heading = doc.add_heading(title, 0)
    title_heading.alignment = WD_ALIGN_PARAGRAPH.CENTER

    with open(md_path, "r", encoding="utf-8") as f:
        lines = f.readlines()

    in_code_block = False
    table_rows = []

    i = 0
    while i < len(lines):
        line = lines[i].rstrip("\n")

        # Code block start/end
        if line.startswith("```"):
            in_code_block = not in_code_block
            i += 1
            continue

        if in_code_block:
            if line:
                para = doc.add_paragraph()
                para.paragraph_format.left_indent = Cm(1)
                run = para.add_run(line)
                run.font.name = "Courier New"
                run.font.size = Pt(9.5)
                run.font.color.rgb = RGBColor(40, 40, 40)
            i += 1
            continue

        # Section headings
        if line.startswith("# "):
            doc.add_heading(line[2:].strip(), 1)
        elif line.startswith("## "):
            doc.add_heading(line[3:].strip(), 2)
        elif line.startswith("### "):
            doc.add_heading(line[4:].strip(), 3)
        elif line.startswith("#### "):
            doc.add_heading(line[5:].strip(), 4)

        # Checkbox items
        elif re.match(r"^- \[ \]", line):
            p = doc.add_paragraph(style="List Bullet")
            add_markdown_runs(p, "☐ " + line[6:])

        # Bullet items
        elif line.startswith("- ") or line.startswith("* "):
            p = doc.add_paragraph(style="List Bullet")
            add_markdown_runs(p, line[2:])

        # Numbered items
        elif re.match(r"^\d+\.\s", line):
            p = doc.add_paragraph(style="List Number")
            add_markdown_runs(p, re.sub(r"^\d+\.\s", "", line))

        # Table handling
        elif "|" in line and re.match(r"^\|.*\|$", line.strip()):
            cells = [c.strip() for c in line.strip().split("|") if c.strip()]
            if cells:
                # Check for separator row
                if all(set(c).issubset(set("-:")) for c in cells):
                    pass # Skip separator row
                else:
                    table_rows.append(cells)
            
            # Process table if the next line is not part of the table
            next_line = lines[i+1].strip() if i+1 < len(lines) else ""
            if not ("|" in next_line and next_line.startswith("|")):
                if table_rows:
                    max_cols = max(len(row) for row in table_rows)
                    table = doc.add_table(rows=len(table_rows), cols=max_cols)
                    
                    try:
                        table.style = 'Light Shading Accent 1' # A nice built-in style
                    except Exception:
                        try:
                            table.style = 'Table Grid'
                        except Exception:
                            pass
                        
                    for r_idx, row_data in enumerate(table_rows):
                        for c_idx, cell_text in enumerate(row_data):
                            if c_idx < max_cols:
                                cell = table.cell(r_idx, c_idx)
                                p = cell.paragraphs[0]
                                add_markdown_runs(p, cell_text)
                                # Bold the header row
                                if r_idx == 0:
                                    for run in p.runs:
                                        run.bold = True
                    table_rows = []

        # Horizontal rule
        elif line.strip() == "---":
            doc.add_paragraph()

        # Empty lines
        elif not line.strip():
            doc.add_paragraph()

        # Regular paragraphs
        else:
            p = doc.add_paragraph()
            add_markdown_runs(p, line)

        i += 1

    doc.save(docx_path)
    print(f"Created: {docx_path}")

if __name__ == "__main__":
    convert_md_to_docx(
        "Automation_Considerations.md",
        "Automation_Considerations.docx",
        "Automation Considerations for GBIF to NatureCounts Pipeline",
    )
    convert_md_to_docx(
        "Implementation_Focus_Areas.md",
        "Implementation_Focus_Areas.docx",
        "Implementation Focus Areas",
    )
