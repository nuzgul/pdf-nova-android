"""Fictional sample PDFs (EN + FR) shown in the Play screenshots. Usage: python tool/play/sample_docs.py OUT_DIR
Prints HTML to PDF with headless Chrome. Every company, person and figure here is invented."""
import subprocess
import sys
from pathlib import Path

CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"

CSS = """
@page { size: A5; margin: 11mm 11mm; }
body { font-family: Georgia, 'Times New Roman', serif; color: #1d1d24; font-size: 11pt; line-height: 1.5; }
h1 { font-family: 'Segoe UI', Arial, sans-serif; font-size: 22pt; margin: 0 0 4pt; color: #7a1c2c; }
h2 { font-family: 'Segoe UI', Arial, sans-serif; font-size: 12.5pt; margin: 16pt 0 4pt; color: #7a1c2c; }
.sub { font-family: 'Segoe UI', Arial, sans-serif; color: #666; margin-bottom: 14pt; }
table { border-collapse: collapse; width: 100%; margin: 8pt 0; font-family: 'Segoe UI', Arial, sans-serif; font-size: 10pt; }
th { background: #7a1c2c; color: white; text-align: left; padding: 6pt; }
td { border-bottom: 1px solid #ddd; padding: 6pt; }
td.n, th.n { text-align: right; }
.total td { font-weight: bold; border-top: 2px solid #7a1c2c; }
.sig { display: flex; gap: 30pt; margin-top: 40pt; font-family: 'Segoe UI', Arial, sans-serif; font-size: 10pt; }
.sig div { flex: 1; border-top: 1px solid #333; padding-top: 6pt; }
.kpis { display: flex; gap: 10pt; margin: 10pt 0; font-family: 'Segoe UI', Arial, sans-serif; }
.kpis div { flex: 1; background: #f6eef0; border-radius: 8pt; padding: 10pt; }
.kpis b { display: block; font-size: 18pt; color: #7a1c2c; }
.brk { page-break-before: always; }
.hdr { display: flex; justify-content: space-between; font-family: 'Segoe UI', Arial, sans-serif; }
.logo { font-weight: 700; font-size: 16pt; color: #7a1c2c; }
"""

T = {
    "en": dict(
        contract=("Design contract", """
<h1>Service Agreement</h1><div class="sub">Agreement no. SA-2026-118 · 2 October 2026</div>
<p>This Service Agreement is made between <b>Bluebird Design Co.</b>, 14 Harbour Street, Bristol (the “Provider”),
and <b>Harbor &amp; Pine Ltd.</b>, 3 Mill Lane, Leeds (the “Client”).</p>
<h2>1. Services</h2><p>The Provider will design and deliver a new brand identity for the Client, including a logo,
a colour palette, business stationery and a set of social media templates, as described in the attached brief.</p>
<h2>2. Term</h2><p>The work starts on 12 October 2026 and ends on 15 December 2026. Either party may extend the term
in writing by mutual agreement.</p>
<h2>3. Fees and payment</h2>
<table><tr><th>Milestone</th><th>Due date</th><th class="n">Amount</th></tr>
<tr><td>Kick-off and research</td><td>12 Oct 2026</td><td class="n">£1,200.00</td></tr>
<tr><td>Logo and palette</td><td>6 Nov 2026</td><td class="n">£2,400.00</td></tr>
<tr><td>Stationery and templates</td><td>15 Dec 2026</td><td class="n">£1,800.00</td></tr>
<tr class="total"><td>Total</td><td></td><td class="n">£5,400.00</td></tr></table>
<p>Invoices are payable within 30 days of receipt by bank transfer.</p>
<h2>4. Confidentiality</h2><p>Each party will keep confidential all information received from the other party and
will use it only to perform this Agreement.</p>
<h2 class="brk">5. Intellectual property</h2><p>On full payment, all rights in the final deliverables pass to the Client.
The Provider may show the work in its portfolio.</p>
<h2>6. Termination</h2><p>Either party may end this Agreement with 14 days' written notice. Work completed up to
that date will be paid.</p>
<h2>7. Governing law</h2><p>This Agreement is governed by the laws of England and Wales.</p>
<div class="sig"><div>For the Provider<br>Emma Clarke, Director<br>Date:</div>
<div>For the Client<br>Daniel Hughes, Managing Partner<br>Date:</div></div>
"""),
        report=("Q3 2026 report", """
<div class="hdr"><span class="logo">Harbor &amp; Pine</span><span>Quarterly Report · Q3 2026</span></div>
<h1 style="margin-top:14pt">Quarterly Report — Q3 2026</h1><div class="sub">Prepared by Finance · 5 October 2026</div>
<div class="kpis"><div><b>£1.84M</b>Revenue (+12%)</div><div><b>38%</b>Gross margin</div><div><b>4,210</b>Active customers</div></div>
<h2>Highlights</h2><p>Revenue grew 12% compared with Q2, driven by the new online store and strong demand in the
North region. Gross margin improved to 38% after the switch to a single logistics partner.</p>
<svg width="100%" height="150" viewBox="0 0 400 150" font-family="Segoe UI, Arial" font-size="10">
<rect x="30" y="60" width="60" height="70" fill="#d9a3ae"/><rect x="130" y="40" width="60" height="90" fill="#c2566b"/>
<rect x="230" y="20" width="60" height="110" fill="#7a1c2c"/><line x1="20" y1="130" x2="320" y2="130" stroke="#999"/>
<text x="45" y="145">July</text><text x="143" y="145">August</text><text x="235" y="145">September</text>
<text x="40" y="55">£0.52M</text><text x="140" y="35">£0.60M</text><text x="240" y="15">£0.72M</text></svg>
<h2>Revenue by region</h2>
<table><tr><th>Region</th><th class="n">Q2 2026</th><th class="n">Q3 2026</th><th class="n">Change</th></tr>
<tr><td>North</td><td class="n">£610k</td><td class="n">£724k</td><td class="n">+19%</td></tr>
<tr><td>South</td><td class="n">£540k</td><td class="n">£583k</td><td class="n">+8%</td></tr>
<tr><td>West</td><td class="n">£492k</td><td class="n">£533k</td><td class="n">+8%</td></tr></table>
<h2>Next steps</h2><p>Sarah Mitchell will launch the loyalty programme by 30 November 2026. The operations team must
renew the warehouse contract before 15 December 2026. Marketing will present the 2027 budget on 8 January 2027.</p>
"""),
        invoice=("Invoice INV-147", """
<div class="hdr"><span class="logo">Bluebird Design Co.</span><span>14 Harbour Street, Bristol</span></div>
<h1 style="margin-top:18pt">Invoice</h1><div class="sub">No. 2026-0147 · Issued 6 November 2026 · Due 6 December 2026</div>
<p><b>Bill to:</b> Harbor &amp; Pine Ltd., 3 Mill Lane, Leeds</p>
<table><tr><th>Description</th><th class="n">Qty</th><th class="n">Unit price</th><th class="n">Amount</th></tr>
<tr><td>Logo design</td><td class="n">1</td><td class="n">£1,500.00</td><td class="n">£1,500.00</td></tr>
<tr><td>Colour palette and guidelines</td><td class="n">1</td><td class="n">£900.00</td><td class="n">£900.00</td></tr>
<tr><td>Subtotal</td><td></td><td></td><td class="n">£2,400.00</td></tr>
<tr><td>VAT 20%</td><td></td><td></td><td class="n">£480.00</td></tr>
<tr class="total"><td>Total due</td><td></td><td></td><td class="n">£2,880.00</td></tr></table>
<p>Thank you for your business. Please pay by bank transfer within 30 days.</p>
"""),
    ),
    "fr": dict(
        contract=("Contrat design", """
<h1>Contrat de prestation de services</h1><div class="sub">Contrat n° CP-2026-118 · 2 octobre 2026</div>
<p>Le présent contrat est conclu entre <b>Atelier Lumière SARL</b>, 14 rue des Lilas, 69003 Lyon (le « Prestataire »),
et <b>Maison Ardoise SAS</b>, 3 quai des Tanneurs, 44000 Nantes (le « Client »).</p>
<h2>1. Objet</h2><p>Le Prestataire conçoit et livre la nouvelle identité visuelle du Client : logo, palette de
couleurs, papeterie et modèles pour les réseaux sociaux, conformément au cahier des charges joint.</p>
<h2>2. Durée</h2><p>La mission débute le 12 octobre 2026 et se termine le 15 décembre 2026. Les parties peuvent
la prolonger d'un commun accord, par écrit.</p>
<h2>3. Prix et paiement</h2>
<table><tr><th>Étape</th><th>Échéance</th><th class="n">Montant</th></tr>
<tr><td>Lancement et recherche</td><td>12/10/2026</td><td class="n">1 200,00 €</td></tr>
<tr><td>Logo et palette</td><td>06/11/2026</td><td class="n">2 400,00 €</td></tr>
<tr><td>Papeterie et modèles</td><td>15/12/2026</td><td class="n">1 800,00 €</td></tr>
<tr class="total"><td>Total HT</td><td></td><td class="n">5 400,00 €</td></tr></table>
<p>Les factures sont payables par virement sous 30 jours à réception.</p>
<h2>4. Confidentialité</h2><p>Chaque partie garde confidentielles les informations reçues de l'autre partie et ne
les utilise que pour l'exécution du présent contrat.</p>
<h2 class="brk">5. Propriété intellectuelle</h2><p>Après paiement intégral, les droits sur les livrables finaux sont
cédés au Client. Le Prestataire peut présenter le travail dans son portfolio.</p>
<h2>6. Résiliation</h2><p>Chaque partie peut résilier le contrat avec un préavis écrit de 14 jours. Le travail
réalisé jusqu'à cette date reste dû.</p>
<h2>7. Droit applicable</h2><p>Le présent contrat est soumis au droit français.</p>
<div class="sig"><div>Pour le Prestataire<br>Claire Martin, gérante<br>Date :</div>
<div>Pour le Client<br>Julien Morel, président<br>Date :</div></div>
"""),
        report=("Rapport T3 2026", """
<div class="hdr"><span class="logo">Maison Ardoise</span><span>Rapport trimestriel · T3 2026</span></div>
<h1 style="margin-top:14pt">Rapport trimestriel — T3 2026</h1><div class="sub">Préparé par la Direction financière · 5 octobre 2026</div>
<div class="kpis"><div><b>1,84 M€</b>Chiffre d'affaires (+12 %)</div><div><b>38 %</b>Marge brute</div><div><b>4 210</b>Clients actifs</div></div>
<h2>Faits marquants</h2><p>Le chiffre d'affaires progresse de 12 % par rapport au T2, porté par la nouvelle boutique
en ligne et une forte demande dans la région Nord. La marge brute atteint 38 % grâce au passage à un logisticien unique.</p>
<svg width="100%" height="150" viewBox="0 0 400 150" font-family="Segoe UI, Arial" font-size="10">
<rect x="30" y="60" width="60" height="70" fill="#d9a3ae"/><rect x="130" y="40" width="60" height="90" fill="#c2566b"/>
<rect x="230" y="20" width="60" height="110" fill="#7a1c2c"/><line x1="20" y1="130" x2="320" y2="130" stroke="#999"/>
<text x="45" y="145">Juillet</text><text x="148" y="145">Août</text><text x="235" y="145">Septembre</text>
<text x="38" y="55">0,52 M€</text><text x="138" y="35">0,60 M€</text><text x="238" y="15">0,72 M€</text></svg>
<h2>Chiffre d'affaires par région</h2>
<table><tr><th>Région</th><th class="n">T2 2026</th><th class="n">T3 2026</th><th class="n">Évolution</th></tr>
<tr><td>Nord</td><td class="n">610 k€</td><td class="n">724 k€</td><td class="n">+19 %</td></tr>
<tr><td>Sud</td><td class="n">540 k€</td><td class="n">583 k€</td><td class="n">+8 %</td></tr>
<tr><td>Ouest</td><td class="n">492 k€</td><td class="n">533 k€</td><td class="n">+8 %</td></tr></table>
<h2>Prochaines étapes</h2><p>Sophie Laurent lancera le programme de fidélité d'ici le 30 novembre 2026. L'équipe
logistique doit renouveler le contrat d'entrepôt avant le 15 décembre 2026. Le marketing présentera le budget 2027
le 8 janvier 2027.</p>
"""),
        invoice=("Facture FA-147", """
<div class="hdr"><span class="logo">Atelier Lumière SARL</span><span>14 rue des Lilas, 69003 Lyon</span></div>
<h1 style="margin-top:18pt">Facture</h1><div class="sub">N° 2026-0147 · Émise le 6 novembre 2026 · Échéance 6 décembre 2026</div>
<p><b>Client :</b> Maison Ardoise SAS, 3 quai des Tanneurs, 44000 Nantes</p>
<table><tr><th>Désignation</th><th class="n">Qté</th><th class="n">Prix unitaire</th><th class="n">Montant</th></tr>
<tr><td>Création du logo</td><td class="n">1</td><td class="n">1 500,00 €</td><td class="n">1 500,00 €</td></tr>
<tr><td>Palette de couleurs et charte</td><td class="n">1</td><td class="n">900,00 €</td><td class="n">900,00 €</td></tr>
<tr><td>Total HT</td><td></td><td></td><td class="n">2 400,00 €</td></tr>
<tr><td>TVA 20 %</td><td></td><td></td><td class="n">480,00 €</td></tr>
<tr class="total"><td>Total TTC</td><td></td><td></td><td class="n">2 880,00 €</td></tr></table>
<p>Merci de votre confiance. Paiement par virement sous 30 jours.</p>
"""),
    ),
}

out = Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
for lang, docs in T.items():
    for key, (title, body) in docs.items():
        html = out / f"{key}_{lang}.html"
        html.write_text(f'<!doctype html><html lang="{lang}"><meta charset="utf-8"><title>{title}</title>'
                        f"<style>{CSS}</style><body>{body}</body></html>", encoding="utf-8")
        pdf = out / f"{title}.pdf"
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--no-pdf-header-footer",
                        f"--print-to-pdf={pdf}", html.as_uri()], check=True, capture_output=True)
        html.unlink()
        print(pdf.name, pdf.stat().st_size)
