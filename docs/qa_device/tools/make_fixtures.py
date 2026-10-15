"""Build the phone QA fixture set (copies only; originals untouched)."""
import glob, io, os, shutil
from PIL import Image, ImageDraw, ImageEnhance
import pypdf
from pypdf.generic import DecodedStreamObject, NameObject

REPO = r"C:\claude\app-pdf-nova"
OUT = os.environ.get("QA_FIXTURES", os.path.join(os.environ.get("TEMP", "."), "novaqa_fixtures"))  # push to /sdcard/Download/NovaQA/
os.makedirs(OUT, exist_ok=True)
TA = os.path.join(REPO, "test_assets")

# PDFs as they are
for f in ["sample_10p.pdf", "sample_100p.pdf", "sample_500p.pdf", "scan_en.pdf", "scan_ar.pdf", "scan_en.jpg", "scan_ar.jpg"]:
    shutil.copy(os.path.join(TA, f), os.path.join(OUT, f))
shutil.copy(os.path.join(TA, "conversion", "docx_text_styles.ref.pdf"), os.path.join(OUT, "word_styles.pdf"))
shutil.copy(os.path.join(TA, "conversion", "xlsx_invoice.ref.pdf"), os.path.join(OUT, "excel_invoice.pdf"))
for f in ["docx_text_styles.docx", "docx_table_image.docx", "xlsx_invoice.xlsx", "xlsx_grid.xlsx", "pptx_launch.pptx", "pptx_charts.pptx"]:
    shutil.copy(os.path.join(TA, "conversion", f), os.path.join(OUT, f))

# One-page text PDF
r = pypdf.PdfReader(os.path.join(TA, "sample_10p.pdf"))
w = pypdf.PdfWriter()
w.add_page(r.pages[0])
w.write(os.path.join(OUT, "one_page.pdf"))

# Blank-page test: text, truly blank, text, nearly blank (one tiny mark), faint scan
w = pypdf.PdfWriter()
w.add_page(r.pages[0])
w.add_blank_page(595, 842)
w.add_page(r.pages[1])
p = w.add_blank_page(595, 842)
cs = DecodedStreamObject()
cs.set_data(b"0.6 g 300 420 1.5 1.5 re f")
p[NameObject("/Contents")] = w._add_object(cs)
# faint scanned page: the English scan at 25 % contrast, very light
im = Image.open(os.path.join(TA, "scan_en.jpg")).convert("RGB")
im = ImageEnhance.Contrast(im).enhance(0.25)
im = ImageEnhance.Brightness(im).enhance(1.35)
buf = io.BytesIO()
im.save(buf, "PDF", resolution=150)
fr = pypdf.PdfReader(io.BytesIO(buf.getvalue()))
w.add_page(fr.pages[0])
w.write(os.path.join(OUT, "blank_test.pdf"))

# Damaged PDF for Repair: drop the xref table / trailer
data = open(os.path.join(TA, "sample_10p.pdf"), "rb").read()
cut = data.rfind(b"xref")
open(os.path.join(OUT, "damaged.pdf"), "wb").write(data[:cut] + b"\n%%EOF\n")
# Not a PDF at all
open(os.path.join(OUT, "fake.pdf"), "wb").write(b"this is not a pdf\n" * 20)

# Desktop scanner photos (JPEGs named .heic) -> .jpg copies; owner photo set from test_assets
for f in glob.glob(r"C:\Users\NazGouL\Desktop\20261010_*.heic"):
    b = os.path.basename(f)[:-5]
    shutil.copy(f, os.path.join(OUT, "desk_" + b + ".jpg"))
for f in glob.glob(os.path.join(TA, "scanner_real", "*.jpg")):
    shutil.copy(f, os.path.join(OUT, "obj_" + os.path.basename(f)))
# A logo-ish image for watermark / header / add image
im = Image.new("RGBA", (400, 160), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
d.rounded_rectangle((4, 4, 396, 156), 30, fill=(200, 30, 60, 255))
d.text((40, 60), "QA LOGO", fill="white")
im.save(os.path.join(OUT, "logo.png"))
for f in sorted(os.listdir(OUT)):
    print(f"{os.path.getsize(os.path.join(OUT, f)):>10} {f}")
