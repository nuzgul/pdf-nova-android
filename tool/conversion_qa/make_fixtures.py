"""Authors the Office fixtures in test_assets/conversion (DOCX with python-docx, XLSX with openpyxl; PPTX comes from
make_pptx.ps1). Run from the repo root: python tool/conversion_qa/make_fixtures.py, then export the reference PDFs
with office_render.ps1 (see docs/VISUAL_QA.md). Deterministic: fixed dates and seeds."""
import datetime
import os
import random

from docx import Document
from docx.enum.section import WD_ORIENT
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Inches, Pt, RGBColor
from openpyxl import Workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from PIL import Image, ImageDraw

OUT = os.path.normpath(os.path.join(os.path.dirname(__file__), '..', '..', 'test_assets', 'conversion'))
os.makedirs(OUT, exist_ok=True)


def picture(w=320, h=160, name='chart.png'):
    im = Image.new('RGB', (w, h), (235, 242, 255))
    d = ImageDraw.Draw(im)
    for i, hgt in enumerate([40, 90, 60, 130, 100]):
        d.rectangle([20 + i * 60, h - 15 - hgt, 60 + i * 60, h - 15], fill=(40, 90, 200))
    d.line([10, h - 15, w - 10, h - 15], fill=(0, 0, 0), width=2)
    p = os.path.join(OUT, name)
    im.save(p, optimize=True)
    return p


def run(p, text, font=None, size=None, bold=None, italic=None, color=None):
    r = p.add_run(text)
    if font:
        r.font.name = font
        r._element.rPr.rFonts.set(qn('w:eastAsia'), font)
    if size:
        r.font.size = Pt(size)
    if bold is not None:
        r.bold = bold
    if italic is not None:
        r.italic = italic
    if color:
        r.font.color.rgb = RGBColor(*color)
    return r


def shade(cell, hex6):
    tcPr = cell._element.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), hex6)
    tcPr.append(shd)


def page_number_field(p):
    for tag, text in (('begin', None), (None, ' PAGE '), ('end', None)):
        if tag:
            el = OxmlElement('w:fldChar')
            el.set(qn('w:fldCharType'), tag)
        else:
            el = OxmlElement('w:instrText')
            el.set(qn('xml:space'), 'preserve')
            el.text = text
        r = p.add_run()
        r._r.append(el)


def set_columns(section, n):
    cols = OxmlElement('w:cols')
    cols.set(qn('w:num'), str(n))
    cols.set(qn('w:space'), '720')
    section._sectPr.append(cols)


def docx_text_styles():
    """Fonts, sizes, weights, colours, alignment, line spacing, lists, Arabic, header/footer with page numbers (2 pages)."""
    d = Document()
    s = d.sections[0]
    s.page_width, s.page_height = Cm(21), Cm(29.7)
    s.left_margin = s.right_margin = Cm(2.5)
    s.header.paragraphs[0].text = 'PDF NOVA conversion fixture'
    fp = s.footer.paragraphs[0]
    fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run(fp, 'Page ')
    page_number_field(fp)
    h = d.add_paragraph()
    run(h, 'Quarterly report', font='Georgia', size=24, bold=True, color=(0x1F, 0x3A, 0x68))
    h.alignment = WD_ALIGN_PARAGRAPH.CENTER
    for font, size in (('Arial', 11), ('Times New Roman', 12), ('Calibri', 10), ('Georgia', 13)):
        p = d.add_paragraph()
        run(p, f'{font} {size} pt regular, ', font=font, size=size)
        run(p, 'bold, ', font=font, size=size, bold=True)
        run(p, 'italic, ', font=font, size=size, italic=True)
        run(p, 'bold italic red.', font=font, size=size, bold=True, italic=True, color=(0xC0, 0, 0))
    for al, name in ((WD_ALIGN_PARAGRAPH.LEFT, 'left'), (WD_ALIGN_PARAGRAPH.CENTER, 'centred'), (WD_ALIGN_PARAGRAPH.RIGHT, 'right'), (WD_ALIGN_PARAGRAPH.JUSTIFY, 'justified')):
        p = d.add_paragraph()
        p.alignment = al
        run(p, f'This paragraph is {name}. ' + 'The quick brown fox jumps over the lazy dog. ' * (4 if name == 'justified' else 1), font='Calibri', size=11)
    p = d.add_paragraph()
    p.paragraph_format.line_spacing_rule = WD_LINE_SPACING.DOUBLE
    run(p, 'Double line spacing paragraph. ' * 6, font='Arial', size=10, color=(0x40, 0x40, 0x40))
    for t in ('First bullet item', 'Second bullet item with more words', 'Third bullet'):
        d.add_paragraph(t, style='List Bullet')
    for t in ('Step one', 'Step two', 'Step three'):
        d.add_paragraph(t, style='List Number')
    p = d.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    r = run(p, 'هذه فقرة باللغة العربية لاختبار التحويل من وورد إلى ملف PDF مع الحفاظ على الاتجاه.', font='Arial', size=14)
    r._element.rPr.append(OxmlElement('w:rtl'))
    p._p.get_or_add_pPr().append(OxmlElement('w:bidi'))
    d.add_page_break()
    p = d.add_paragraph()
    run(p, 'Second page', font='Georgia', size=18, bold=True)
    for i in range(8):
        d.add_paragraph('Paragraph %d on the second page. ' % (i + 1) + 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. ' * 2)
    d.save(os.path.join(OUT, 'docx_text_styles.docx'))


def docx_table_image():
    """A bordered, shaded table with a merged header row, a picture, and a caption (1 page)."""
    d = Document()
    p = d.add_paragraph()
    run(p, 'Sales by region', font='Calibri', size=16, bold=True, color=(0x2E, 0x74, 0xB5))
    t = d.add_table(rows=5, cols=4)
    t.style = 'Table Grid'
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr = t.cell(0, 0).merge(t.cell(0, 3))
    hdr.text = ''
    run(hdr.paragraphs[0], 'Fiscal year 2025', font='Calibri', size=12, bold=True, color=(0xFF, 0xFF, 0xFF))
    hdr.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
    shade(hdr, '2E74B5')
    for c, h in enumerate(('Region', 'Q1', 'Q2', 'Total')):
        cell = t.cell(1, c)
        run(cell.paragraphs[0], h, font='Calibri', size=11, bold=True)
        shade(cell, 'DEEAF6')
    for r, (reg, q1, q2) in enumerate((('North', 1200, 1350), ('South', 980, 1010), ('East', 1430, 1600)), start=2):
        for c, v in enumerate((reg, f'{q1:,}', f'{q2:,}', f'{q1 + q2:,}')):
            cell = t.cell(r, c)
            run(cell.paragraphs[0], v, font='Calibri', size=11)
            if c:
                cell.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.RIGHT
    d.add_paragraph()
    d.add_picture(picture(), width=Inches(4))
    d.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
    p = d.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run(p, 'Figure 1: units sold per month', font='Calibri', size=9, italic=True, color=(0x59, 0x59, 0x59))
    d.save(os.path.join(OUT, 'docx_table_image.docx'))


def docx_columns():
    """A two-column section after a full-width title, then a landscape section (2 pages)."""
    d = Document()
    p = d.add_paragraph()
    run(p, 'Newsletter', font='Times New Roman', size=22, bold=True)
    s2 = d.add_section()
    s2.start_type = 0  # continuous
    set_columns(s2, 2)
    for i in range(10):
        d.add_paragraph('Column text paragraph %d. ' % (i + 1) + 'Pellentesque habitant morbi tristique senectus et netus et malesuada fames ac turpis egestas. ' * 2)
    s3 = d.add_section()
    s3.orientation = WD_ORIENT.LANDSCAPE
    s3.page_width, s3.page_height = Cm(29.7), Cm(21)
    p = d.add_paragraph()
    run(p, 'Landscape appendix', font='Times New Roman', size=16, bold=True)
    d.add_paragraph('A single wide paragraph on a landscape page. ' * 5)
    d.save(os.path.join(OUT, 'docx_columns.docx'))


def xlsx_invoice():
    """Merged title, currency / percentage / date formats, fills, borders, column widths; a second sheet."""
    wb = Workbook()
    ws = wb.active
    ws.title = 'Invoice'
    thin = Side(style='thin', color='999999')
    border = Border(left=thin, right=thin, top=thin, bottom=thin)
    ws.merge_cells('A1:E1')
    ws['A1'] = 'INVOICE 2025-0042'
    ws['A1'].font = Font(name='Calibri', size=18, bold=True, color='FFFFFF')
    ws['A1'].fill = PatternFill('solid', fgColor='1F3A68')
    ws['A1'].alignment = Alignment(horizontal='center')
    for c, (h, w) in enumerate((('Item', 28), ('Date', 12), ('Qty', 8), ('Unit price', 14), ('Discount', 10)), start=1):
        cell = ws.cell(row=3, column=c, value=h)
        cell.font = Font(bold=True)
        cell.fill = PatternFill('solid', fgColor='DEEAF6')
        cell.border = border
        ws.column_dimensions[cell.column_letter].width = w
    rows = (('Website maintenance', datetime.date(2025, 3, 14), 1, 315.0, 0.0), ('Hosting (12 months)', datetime.date(2025, 3, 15), 12, 100.05, 0.1),
            ('Domain renewal', datetime.date(2025, 4, 1), 2, 14.9, 0.0), ('Support hours', datetime.date(2025, 4, 2), 6, 60.0, 0.25))
    for r, row in enumerate(rows, start=4):
        for c, v in enumerate(row, start=1):
            cell = ws.cell(row=r, column=c, value=v)
            cell.border = border
            if c == 2:
                cell.number_format = 'DD/MM/YYYY'
            if c == 4:
                cell.number_format = '#,##0.00 €'
            if c == 5:
                cell.number_format = '0%'
    ws['D9'] = 'Total'
    ws['D9'].font = Font(bold=True)
    ws['E9'] = '=SUMPRODUCT(C4:C7,D4:D7,1-E4:E7)'
    ws['E9'].number_format = '#,##0.00 €'
    ws['E9'].font = Font(bold=True, color='C00000')
    ws['E9'].fill = PatternFill('solid', fgColor='FFF2CC')
    ws2 = wb.create_sheet('Notes')
    ws2['A1'] = 'Payment terms'
    ws2['A1'].font = Font(name='Arial', size=14, bold=True)
    ws2['A2'] = 'Pay within 30 days.'
    ws2['A3'] = 'Late fee'
    ws2['B3'] = 0.015
    ws2['B3'].number_format = '0.0%'
    ws2.column_dimensions['A'].width = 30
    wb.save(os.path.join(OUT, 'xlsx_invoice.xlsx'))


def xlsx_grid():
    """A wider numeric grid with alternating fills, coloured percentages and a frozen header (landscape)."""
    wb = Workbook()
    ws = wb.active
    ws.title = 'Grid'
    ws.page_setup.orientation = 'landscape'
    months = ('Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec')
    ws.cell(row=1, column=1, value='Product').font = Font(bold=True)
    for c, m in enumerate(months, start=2):
        ws.cell(row=1, column=c, value=m).font = Font(bold=True)
        ws.cell(row=1, column=c).alignment = Alignment(horizontal='center')
    rnd = random.Random(7)
    for r in range(2, 14):
        ws.cell(row=r, column=1, value=f'Product {chr(63 + r)}').font = Font(name='Arial', size=10)
        for c in range(2, 14):
            cell = ws.cell(row=r, column=c, value=rnd.randint(100, 9999) / 10)
            cell.number_format = '0.0'
            if r % 2 == 0:
                cell.fill = PatternFill('solid', fgColor='F2F2F2')
    ws.cell(row=15, column=1, value='Growth').font = Font(bold=True, italic=True)
    for c in range(2, 14):
        cell = ws.cell(row=15, column=c, value=rnd.randint(-20, 40) / 100)
        cell.number_format = '0%'
        cell.font = Font(color='C00000' if cell.value < 0 else '008000')
    ws.freeze_panes = 'B2'
    wb.save(os.path.join(OUT, 'xlsx_grid.xlsx'))


def xlsx_print():
    """Print geometry on an explicit A4 page (no printer-driver paper substitution): Excel's default margins, varied
    column widths, fit to one page wide, centred horizontally, a merged title and a wrapped note."""
    wb = Workbook()
    ws = wb.active
    ws.title = 'Budget'
    ws.page_setup.paperSize = 9
    ws.page_setup.orientation = 'portrait'
    ws.page_margins.left = ws.page_margins.right = 0.7
    ws.page_margins.top = ws.page_margins.bottom = 0.75
    ws.page_margins.header = ws.page_margins.footer = 0.3
    ws.sheet_properties.pageSetUpPr.fitToPage = True
    ws.page_setup.fitToWidth = 1
    ws.page_setup.fitToHeight = 0
    ws.print_options.horizontalCentered = True
    widths = (24, 10, 10, 12, 12, 14, 9, 9, 16, 11)
    heads = ('Department', 'Q1', 'Q2', 'Q3', 'Q4', 'Total', 'Staff', 'Sites', 'Owner', 'Change')
    thin = Side(style='thin', color='808080')
    ws.merge_cells('A1:J1')
    ws['A1'] = 'Budget 2025 (k EUR)'
    ws['A1'].font = Font(size=16, bold=True, color='1F3A68')
    for c, (h, w) in enumerate(zip(heads, widths), start=1):
        cell = ws.cell(row=3, column=c, value=h)
        cell.font = Font(bold=True, color='FFFFFF')
        cell.fill = PatternFill('solid', fgColor='2E74B5')
        cell.border = Border(bottom=thin)
        ws.column_dimensions[cell.column_letter].width = w
    rnd = random.Random(11)
    owners = ('A. Martin', 'B. Haddad', 'C. Lopez', 'D. Smith')
    for r, dept in enumerate(('Sales', 'Marketing', 'Engineering', 'Support', 'Finance', 'Operations', 'Legal', 'Research'), start=4):
        q = [rnd.randint(50, 900) for _ in range(4)]
        for c, v in enumerate([dept, *q, sum(q), rnd.randint(3, 80), rnd.randint(1, 6), owners[r % 4], rnd.randint(-15, 25) / 100], start=1):
            cell = ws.cell(row=r, column=c, value=v)
            cell.border = Border(bottom=Side(style='hair', color='BFBFBF'))
            if 2 <= c <= 6:
                cell.number_format = '#,##0'
            if c == 10:
                cell.number_format = '0%'
            if r % 2:
                cell.fill = PatternFill('solid', fgColor='F2F2F2')
    ws['A13'] = 'Figures are estimates and will be revised after the quarterly review.'
    ws['A13'].alignment = Alignment(wrap_text=True, vertical='top')
    ws.merge_cells('A13:C14')
    wb.save(os.path.join(OUT, 'xlsx_print.xlsx'))


if __name__ == '__main__':
    import sys
    if sys.argv[1:]:  # build only the named fixtures: python make_fixtures.py xlsx_print
        for name in sys.argv[1:]:
            globals()[name]()
        sys.exit(0)
    docx_text_styles()
    docx_table_image()
    docx_columns()
    xlsx_invoice()
    xlsx_grid()
    xlsx_print()
    for f in sorted(os.listdir(OUT)):
        print(f, os.path.getsize(os.path.join(OUT, f)))
