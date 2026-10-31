"""Fictional sample PDFs (EN, FR, ES, DE, IT, AR) shown in the Play screenshots. Usage: python tool/play/sample_docs.py OUT_DIR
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
[dir=rtl] th { text-align: right; } [dir=rtl] td.n, [dir=rtl] th.n { text-align: left; }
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
    "es": dict(
        contract=("Contrato diseño", """
<h1>Contrato de prestación de servicios</h1><div class="sub">Contrato n.º CS-2026-118 · 2 de octubre de 2026</div>
<p>El presente contrato se celebra entre <b>Estudio Faro S.L.</b>, calle de Alcalá 14, 28014 Madrid (el «Prestador»),
y <b>Bodegas Aldea S.A.</b>, calle Larga 3, 46001 Valencia (el «Cliente»).</p>
<h2>1. Objeto</h2><p>El Prestador diseñará y entregará la nueva identidad visual del Cliente: logotipo, paleta de
colores, papelería y plantillas para redes sociales, conforme al briefing adjunto.</p>
<h2>2. Duración</h2><p>El trabajo comienza el 12 de octubre de 2026 y termina el 15 de diciembre de 2026. Las partes
pueden prorrogarlo de común acuerdo y por escrito.</p>
<h2>3. Precio y pago</h2>
<table><tr><th>Hito</th><th>Vencimiento</th><th class="n">Importe</th></tr>
<tr><td>Inicio e investigación</td><td>12/10/2026</td><td class="n">1.200,00 €</td></tr>
<tr><td>Logotipo y paleta</td><td>06/11/2026</td><td class="n">2.400,00 €</td></tr>
<tr><td>Papelería y plantillas</td><td>15/12/2026</td><td class="n">1.800,00 €</td></tr>
<tr class="total"><td>Total sin IVA</td><td></td><td class="n">5.400,00 €</td></tr></table>
<p>Las facturas se pagan por transferencia bancaria en un plazo de 30 días desde su recepción.</p>
<h2>4. Confidencialidad</h2><p>Cada parte mantendrá confidencial la información recibida de la otra y solo la
utilizará para cumplir este contrato.</p>
<h2 class="brk">5. Propiedad intelectual</h2><p>Tras el pago íntegro, los derechos sobre los entregables finales
pasan al Cliente. El Prestador puede mostrar el trabajo en su portafolio.</p>
<h2>6. Resolución</h2><p>Cualquiera de las partes puede resolver el contrato con un preaviso escrito de 14 días.
El trabajo realizado hasta esa fecha se abonará.</p>
<h2>7. Ley aplicable</h2><p>Este contrato se rige por la legislación española.</p>
<div class="sig"><div>Por el Prestador<br>Carmen Ruiz, administradora<br>Fecha:</div>
<div>Por el Cliente<br>Javier Molina, director general<br>Fecha:</div></div>
"""),
        report=("Informe T3 2026", """
<div class="hdr"><span class="logo">Bodegas Aldea</span><span>Informe trimestral · T3 2026</span></div>
<h1 style="margin-top:14pt">Informe trimestral — T3 2026</h1><div class="sub">Preparado por Finanzas · 5 de octubre de 2026</div>
<div class="kpis"><div><b>1,84 M€</b>Ingresos (+12 %)</div><div><b>38 %</b>Margen bruto</div><div><b>4.210</b>Clientes activos</div></div>
<h2>Aspectos destacados</h2><p>Los ingresos crecen un 12 % respecto al T2, impulsados por la nueva tienda
en línea y la fuerte demanda en la región Norte. El margen bruto sube al 38 % tras pasar a un único operador logístico.</p>
<svg width="100%" height="150" viewBox="0 0 400 150" font-family="Segoe UI, Arial" font-size="10">
<rect x="30" y="60" width="60" height="70" fill="#d9a3ae"/><rect x="130" y="40" width="60" height="90" fill="#c2566b"/>
<rect x="230" y="20" width="60" height="110" fill="#7a1c2c"/><line x1="20" y1="130" x2="320" y2="130" stroke="#999"/>
<text x="45" y="145">Julio</text><text x="140" y="145">Agosto</text><text x="232" y="145">Septiembre</text>
<text x="38" y="55">0,52 M€</text><text x="138" y="35">0,60 M€</text><text x="238" y="15">0,72 M€</text></svg>
<h2>Ingresos por región</h2>
<table><tr><th>Región</th><th class="n">T2 2026</th><th class="n">T3 2026</th><th class="n">Variación</th></tr>
<tr><td>Norte</td><td class="n">610 k€</td><td class="n">724 k€</td><td class="n">+19 %</td></tr>
<tr><td>Sur</td><td class="n">540 k€</td><td class="n">583 k€</td><td class="n">+8 %</td></tr>
<tr><td>Oeste</td><td class="n">492 k€</td><td class="n">533 k€</td><td class="n">+8 %</td></tr></table>
<h2>Próximos pasos</h2><p>Lucía Romero lanzará el programa de fidelización antes del 30 de noviembre de 2026. El equipo
de operaciones debe renovar el contrato del almacén antes del 15 de diciembre de 2026. Marketing presentará el
presupuesto de 2027 el 8 de enero de 2027.</p>
"""),
        invoice=("Factura FA-147", """
<div class="hdr"><span class="logo">Estudio Faro S.L.</span><span>Calle de Alcalá 14, 28014 Madrid</span></div>
<h1 style="margin-top:18pt">Factura</h1><div class="sub">N.º 2026-0147 · Emitida el 6 de noviembre de 2026 · Vence el 6 de diciembre de 2026</div>
<p><b>Cliente:</b> Bodegas Aldea S.A., calle Larga 3, 46001 Valencia</p>
<table><tr><th>Descripción</th><th class="n">Cant.</th><th class="n">Precio unitario</th><th class="n">Importe</th></tr>
<tr><td>Diseño del logotipo</td><td class="n">1</td><td class="n">1.500,00 €</td><td class="n">1.500,00 €</td></tr>
<tr><td>Paleta de colores y guía de estilo</td><td class="n">1</td><td class="n">900,00 €</td><td class="n">900,00 €</td></tr>
<tr><td>Base imponible</td><td></td><td></td><td class="n">2.400,00 €</td></tr>
<tr><td>IVA 21 %</td><td></td><td></td><td class="n">504,00 €</td></tr>
<tr class="total"><td>Total a pagar</td><td></td><td></td><td class="n">2.904,00 €</td></tr></table>
<p>Gracias por su confianza. Pago por transferencia bancaria en 30 días.</p>
"""),
    ),
    "de": dict(
        contract=("Designvertrag", """
<h1>Dienstleistungsvertrag</h1><div class="sub">Vertrag Nr. DV-2026-118 · 2. Oktober 2026</div>
<p>Dieser Vertrag wird geschlossen zwischen <b>Atelier Nordlicht GmbH</b>, Lindenstraße 14, 80331 München (der „Auftragnehmer“),
und <b>Hafenkontor AG</b>, Mühlenweg 3, 20457 Hamburg (der „Auftraggeber“).</p>
<h2>1. Leistungen</h2><p>Der Auftragnehmer gestaltet und liefert die neue Markenidentität des Auftraggebers: Logo,
Farbpalette, Geschäftsausstattung und Vorlagen für soziale Medien gemäß dem beiliegenden Briefing.</p>
<h2>2. Laufzeit</h2><p>Die Arbeit beginnt am 12. Oktober 2026 und endet am 15. Dezember 2026. Die Parteien können die
Laufzeit einvernehmlich in Schriftform verlängern.</p>
<h2>3. Vergütung und Zahlung</h2>
<table><tr><th>Meilenstein</th><th>Fällig am</th><th class="n">Betrag</th></tr>
<tr><td>Auftakt und Recherche</td><td>12.10.2026</td><td class="n">1.200,00 €</td></tr>
<tr><td>Logo und Farbpalette</td><td>06.11.2026</td><td class="n">2.400,00 €</td></tr>
<tr><td>Geschäftsausstattung und Vorlagen</td><td>15.12.2026</td><td class="n">1.800,00 €</td></tr>
<tr class="total"><td>Gesamt netto</td><td></td><td class="n">5.400,00 €</td></tr></table>
<p>Rechnungen sind innerhalb von 30 Tagen nach Erhalt per Überweisung zu begleichen.</p>
<h2>4. Vertraulichkeit</h2><p>Jede Partei behandelt alle von der anderen Partei erhaltenen Informationen vertraulich
und verwendet sie nur zur Erfüllung dieses Vertrags.</p>
<h2 class="brk">5. Geistiges Eigentum</h2><p>Nach vollständiger Zahlung gehen alle Rechte an den endgültigen Arbeitsergebnissen
auf den Auftraggeber über. Der Auftragnehmer darf die Arbeit in seinem Portfolio zeigen.</p>
<h2>6. Kündigung</h2><p>Jede Partei kann den Vertrag mit einer Frist von 14 Tagen schriftlich kündigen. Bis dahin
erbrachte Leistungen werden vergütet.</p>
<h2>7. Anwendbares Recht</h2><p>Dieser Vertrag unterliegt deutschem Recht.</p>
<div class="sig"><div>Für den Auftragnehmer<br>Katharina Vogel, Geschäftsführerin<br>Datum:</div>
<div>Für den Auftraggeber<br>Jonas Brandt, Vorstand<br>Datum:</div></div>
"""),
        report=("Bericht Q3 2026", """
<div class="hdr"><span class="logo">Hafenkontor</span><span>Quartalsbericht · Q3 2026</span></div>
<h1 style="margin-top:14pt">Quartalsbericht — Q3 2026</h1><div class="sub">Erstellt vom Finanzbereich · 5. Oktober 2026</div>
<div class="kpis"><div><b>1,84 Mio. €</b>Umsatz (+12 %)</div><div><b>38 %</b>Bruttomarge</div><div><b>4.210</b>Aktive Kunden</div></div>
<h2>Highlights</h2><p>Der Umsatz stieg gegenüber Q2 um 12 %, getragen vom neuen Online-Shop und starker Nachfrage
in der Region Nord. Die Bruttomarge verbesserte sich auf 38 %, nachdem wir auf einen einzigen Logistikpartner umgestellt haben.</p>
<svg width="100%" height="150" viewBox="0 0 400 150" font-family="Segoe UI, Arial" font-size="10">
<rect x="30" y="60" width="60" height="70" fill="#d9a3ae"/><rect x="130" y="40" width="60" height="90" fill="#c2566b"/>
<rect x="230" y="20" width="60" height="110" fill="#7a1c2c"/><line x1="20" y1="130" x2="320" y2="130" stroke="#999"/>
<text x="45" y="145">Juli</text><text x="138" y="145">August</text><text x="232" y="145">September</text>
<text x="34" y="55">0,52 Mio. €</text><text x="134" y="35">0,60 Mio. €</text><text x="234" y="15">0,72 Mio. €</text></svg>
<h2>Umsatz nach Region</h2>
<table><tr><th>Region</th><th class="n">Q2 2026</th><th class="n">Q3 2026</th><th class="n">Veränderung</th></tr>
<tr><td>Nord</td><td class="n">610 Tsd. €</td><td class="n">724 Tsd. €</td><td class="n">+19 %</td></tr>
<tr><td>Süd</td><td class="n">540 Tsd. €</td><td class="n">583 Tsd. €</td><td class="n">+8 %</td></tr>
<tr><td>West</td><td class="n">492 Tsd. €</td><td class="n">533 Tsd. €</td><td class="n">+8 %</td></tr></table>
<h2>Nächste Schritte</h2><p>Anna Becker startet das Treueprogramm bis zum 30. November 2026. Das Operations-Team muss
den Lagervertrag vor dem 15. Dezember 2026 verlängern. Das Marketing stellt das Budget für 2027 am 8. Januar 2027 vor.</p>
"""),
        invoice=("Rechnung RE-147", """
<div class="hdr"><span class="logo">Atelier Nordlicht GmbH</span><span>Lindenstraße 14, 80331 München</span></div>
<h1 style="margin-top:18pt">Rechnung</h1><div class="sub">Nr. 2026-0147 · Ausgestellt am 6. November 2026 · Fällig am 6. Dezember 2026</div>
<p><b>Rechnungsempfänger:</b> Hafenkontor AG, Mühlenweg 3, 20457 Hamburg</p>
<table><tr><th>Beschreibung</th><th class="n">Menge</th><th class="n">Einzelpreis</th><th class="n">Betrag</th></tr>
<tr><td>Logo-Design</td><td class="n">1</td><td class="n">1.500,00 €</td><td class="n">1.500,00 €</td></tr>
<tr><td>Farbpalette und Styleguide</td><td class="n">1</td><td class="n">900,00 €</td><td class="n">900,00 €</td></tr>
<tr><td>Zwischensumme</td><td></td><td></td><td class="n">2.400,00 €</td></tr>
<tr><td>MwSt. 19 %</td><td></td><td></td><td class="n">456,00 €</td></tr>
<tr class="total"><td>Rechnungsbetrag</td><td></td><td></td><td class="n">2.856,00 €</td></tr></table>
<p>Vielen Dank für Ihren Auftrag. Bitte überweisen Sie den Betrag innerhalb von 30 Tagen.</p>
"""),
    ),
    "it": dict(
        contract=("Contratto design", """
<h1>Contratto di prestazione di servizi</h1><div class="sub">Contratto n. CP-2026-118 · 2 ottobre 2026</div>
<p>Il presente contratto è concluso tra <b>Studio Aurora S.r.l.</b>, via Garibaldi 14, 10122 Torino (il «Fornitore»),
e <b>Casa Ardesia S.p.A.</b>, via dei Mille 3, 40121 Bologna (il «Cliente»).</p>
<h2>1. Oggetto</h2><p>Il Fornitore progetta e consegna la nuova identità visiva del Cliente: logo, palette di
colori, cancelleria e modelli per i social media, secondo il brief allegato.</p>
<h2>2. Durata</h2><p>Il lavoro inizia il 12 ottobre 2026 e termina il 15 dicembre 2026. Le parti possono
prorogarlo di comune accordo, per iscritto.</p>
<h2>3. Corrispettivo e pagamento</h2>
<table><tr><th>Fase</th><th>Scadenza</th><th class="n">Importo</th></tr>
<tr><td>Avvio e ricerca</td><td>12/10/2026</td><td class="n">1.200,00 €</td></tr>
<tr><td>Logo e palette</td><td>06/11/2026</td><td class="n">2.400,00 €</td></tr>
<tr><td>Cancelleria e modelli</td><td>15/12/2026</td><td class="n">1.800,00 €</td></tr>
<tr class="total"><td>Totale IVA esclusa</td><td></td><td class="n">5.400,00 €</td></tr></table>
<p>Le fatture sono pagabili tramite bonifico bancario entro 30 giorni dal ricevimento.</p>
<h2>4. Riservatezza</h2><p>Ciascuna parte mantiene riservate le informazioni ricevute dall'altra e le utilizza
solo per l'esecuzione del presente contratto.</p>
<h2 class="brk">5. Proprietà intellettuale</h2><p>Con il pagamento integrale, i diritti sui prodotti finali passano
al Cliente. Il Fornitore può mostrare il lavoro nel proprio portfolio.</p>
<h2>6. Recesso</h2><p>Ciascuna parte può recedere con un preavviso scritto di 14 giorni. Il lavoro svolto fino a
tale data sarà pagato.</p>
<h2>7. Legge applicabile</h2><p>Il presente contratto è regolato dalla legge italiana.</p>
<div class="sig"><div>Per il Fornitore<br>Chiara Moretti, amministratrice<br>Data:</div>
<div>Per il Cliente<br>Marco Bellini, presidente<br>Data:</div></div>
"""),
        report=("Rapporto T3 2026", """
<div class="hdr"><span class="logo">Casa Ardesia</span><span>Rapporto trimestrale · T3 2026</span></div>
<h1 style="margin-top:14pt">Rapporto trimestrale — T3 2026</h1><div class="sub">A cura della Direzione finanziaria · 5 ottobre 2026</div>
<div class="kpis"><div><b>1,84 Mln €</b>Ricavi (+12%)</div><div><b>38%</b>Margine lordo</div><div><b>4.210</b>Clienti attivi</div></div>
<h2>Risultati principali</h2><p>I ricavi crescono del 12% rispetto al T2, trainati dal nuovo negozio online e dalla
forte domanda nella regione Nord. Il margine lordo sale al 38% dopo il passaggio a un unico partner logistico.</p>
<svg width="100%" height="150" viewBox="0 0 400 150" font-family="Segoe UI, Arial" font-size="10">
<rect x="30" y="60" width="60" height="70" fill="#d9a3ae"/><rect x="130" y="40" width="60" height="90" fill="#c2566b"/>
<rect x="230" y="20" width="60" height="110" fill="#7a1c2c"/><line x1="20" y1="130" x2="320" y2="130" stroke="#999"/>
<text x="45" y="145">Luglio</text><text x="138" y="145">Agosto</text><text x="232" y="145">Settembre</text>
<text x="34" y="55">0,52 Mln €</text><text x="134" y="35">0,60 Mln €</text><text x="234" y="15">0,72 Mln €</text></svg>
<h2>Ricavi per regione</h2>
<table><tr><th>Regione</th><th class="n">T2 2026</th><th class="n">T3 2026</th><th class="n">Variazione</th></tr>
<tr><td>Nord</td><td class="n">610 k€</td><td class="n">724 k€</td><td class="n">+19%</td></tr>
<tr><td>Sud</td><td class="n">540 k€</td><td class="n">583 k€</td><td class="n">+8%</td></tr>
<tr><td>Ovest</td><td class="n">492 k€</td><td class="n">533 k€</td><td class="n">+8%</td></tr></table>
<h2>Prossimi passi</h2><p>Giulia Ferrari lancerà il programma fedeltà entro il 30 novembre 2026. Il team operativo
deve rinnovare il contratto del magazzino prima del 15 dicembre 2026. Il marketing presenterà il budget 2027
l'8 gennaio 2027.</p>
"""),
        invoice=("Fattura FT-147", """
<div class="hdr"><span class="logo">Studio Aurora S.r.l.</span><span>Via Garibaldi 14, 10122 Torino</span></div>
<h1 style="margin-top:18pt">Fattura</h1><div class="sub">N. 2026-0147 · Emessa il 6 novembre 2026 · Scadenza 6 dicembre 2026</div>
<p><b>Cliente:</b> Casa Ardesia S.p.A., via dei Mille 3, 40121 Bologna</p>
<table><tr><th>Descrizione</th><th class="n">Qtà</th><th class="n">Prezzo unitario</th><th class="n">Importo</th></tr>
<tr><td>Progettazione del logo</td><td class="n">1</td><td class="n">1.500,00 €</td><td class="n">1.500,00 €</td></tr>
<tr><td>Palette colori e linee guida</td><td class="n">1</td><td class="n">900,00 €</td><td class="n">900,00 €</td></tr>
<tr><td>Imponibile</td><td></td><td></td><td class="n">2.400,00 €</td></tr>
<tr><td>IVA 22%</td><td></td><td></td><td class="n">528,00 €</td></tr>
<tr class="total"><td>Totale da pagare</td><td></td><td></td><td class="n">2.928,00 €</td></tr></table>
<p>Grazie per la fiducia. Pagamento tramite bonifico bancario entro 30 giorni.</p>
"""),
    ),
    "ar": dict(
        contract=("عقد التصميم", """
<h1>عقد تقديم خدمات</h1><div class="sub">عقد رقم خ-2026-118 · 2 أكتوبر 2026</div>
<p>أُبرم هذا العقد بين <b>استوديو النخلة للتصميم</b>، شارع الشيخ زايد 14، دبي («مقدّم الخدمة»)،
و<b>مجموعة الواحة التجارية</b>، طريق الملك فهد 3، الرياض («العميل»).</p>
<h2>1. الخدمات</h2><p>يتولى مقدّم الخدمة تصميم وتسليم الهوية البصرية الجديدة للعميل، وتشمل الشعار
ولوحة الألوان والمطبوعات المكتبية وقوالب وسائل التواصل الاجتماعي، وفقًا للمواصفات المرفقة.</p>
<h2>2. المدة</h2><p>يبدأ العمل في 12 أكتوبر 2026 وينتهي في 15 ديسمبر 2026. يجوز للطرفين تمديد المدة
باتفاق كتابي مشترك.</p>
<h2>3. الأتعاب والدفع</h2>
<table><tr><th>المرحلة</th><th>تاريخ الاستحقاق</th><th class="n">المبلغ</th></tr>
<tr><td>الانطلاق والبحث</td><td>12 أكتوبر 2026</td><td class="n">1,200.00 د.إ</td></tr>
<tr><td>الشعار ولوحة الألوان</td><td>6 نوفمبر 2026</td><td class="n">2,400.00 د.إ</td></tr>
<tr><td>المطبوعات والقوالب</td><td>15 ديسمبر 2026</td><td class="n">1,800.00 د.إ</td></tr>
<tr class="total"><td>الإجمالي</td><td></td><td class="n">5,400.00 د.إ</td></tr></table>
<p>تُسدَّد الفواتير بالتحويل المصرفي خلال 30 يومًا من تاريخ استلامها.</p>
<h2>4. السرّية</h2><p>يلتزم كل طرف بالحفاظ على سرّية المعلومات التي يتلقاها من الطرف الآخر،
وباستخدامها فقط لتنفيذ هذا العقد.</p>
<h2 class="brk">5. الملكية الفكرية</h2><p>عند سداد المبلغ كاملًا، تنتقل جميع الحقوق في المخرجات النهائية إلى العميل.
ويحق لمقدّم الخدمة عرض العمل ضمن أعماله السابقة.</p>
<h2>6. الإنهاء</h2><p>يجوز لأي من الطرفين إنهاء العقد بإشعار كتابي مدته 14 يومًا. ويُسدَّد مقابل العمل المنجز حتى
ذلك التاريخ.</p>
<h2>7. القانون الواجب التطبيق</h2><p>يخضع هذا العقد لقوانين دولة الإمارات العربية المتحدة.</p>
<div class="sig"><div>عن مقدّم الخدمة<br>ليلى الحارثي، المديرة<br>التاريخ:</div>
<div>عن العميل<br>خالد الشامسي، الشريك المدير<br>التاريخ:</div></div>
"""),
        report=("تقرير الربع الثالث", """
<div class="hdr"><span class="logo">مجموعة الواحة</span><span>التقرير الفصلي · الربع الثالث 2026</span></div>
<h1 style="margin-top:14pt">التقرير الفصلي — الربع الثالث 2026</h1><div class="sub">إعداد الإدارة المالية · 5 أكتوبر 2026</div>
<div class="kpis"><div><b>1.84 مليون د.إ</b>الإيرادات (+12%)</div><div><b>38%</b>هامش الربح الإجمالي</div><div><b>4,210</b>عميل نشط</div></div>
<h2>أبرز النتائج</h2><p>ارتفعت الإيرادات بنسبة 12% مقارنة بالربع الثاني، بدعم من المتجر الإلكتروني الجديد
والطلب القوي في المنطقة الشمالية. وتحسّن هامش الربح الإجمالي إلى 38% بعد الانتقال إلى شريك لوجستي واحد.</p>
<svg width="100%" height="150" viewBox="0 0 400 150" font-family="Segoe UI, Arial" font-size="10">
<rect x="30" y="60" width="60" height="70" fill="#d9a3ae"/><rect x="130" y="40" width="60" height="90" fill="#c2566b"/>
<rect x="230" y="20" width="60" height="110" fill="#7a1c2c"/><line x1="20" y1="130" x2="320" y2="130" stroke="#999"/>
<text x="45" y="145">يوليو</text><text x="143" y="145">أغسطس</text><text x="238" y="145">سبتمبر</text>
<text x="34" y="55">0.52 مليون</text><text x="134" y="35">0.60 مليون</text><text x="234" y="15">0.72 مليون</text></svg>
<h2>الإيرادات حسب المنطقة</h2>
<table><tr><th>المنطقة</th><th class="n">الربع الثاني 2026</th><th class="n">الربع الثالث 2026</th><th class="n">التغيّر</th></tr>
<tr><td>الشمال</td><td class="n">610 ألف</td><td class="n">724 ألف</td><td class="n">+19%</td></tr>
<tr><td>الجنوب</td><td class="n">540 ألف</td><td class="n">583 ألف</td><td class="n">+8%</td></tr>
<tr><td>الغرب</td><td class="n">492 ألف</td><td class="n">533 ألف</td><td class="n">+8%</td></tr></table>
<h2>الخطوات القادمة</h2><p>ستطلق سارة المنصوري برنامج الولاء بحلول 30 نوفمبر 2026. ويجب على فريق العمليات
تجديد عقد المستودع قبل 15 ديسمبر 2026. وسيعرض فريق التسويق ميزانية 2027 في 8 يناير 2027.</p>
"""),
        invoice=("فاتورة 147", """
<div class="hdr"><span class="logo">استوديو النخلة للتصميم</span><span>شارع الشيخ زايد 14، دبي</span></div>
<h1 style="margin-top:18pt">فاتورة</h1><div class="sub">رقم 2026-0147 · صدرت في 6 نوفمبر 2026 · تستحق في 6 ديسمبر 2026</div>
<p><b>إلى:</b> مجموعة الواحة التجارية، طريق الملك فهد 3، الرياض</p>
<table><tr><th>الوصف</th><th class="n">الكمية</th><th class="n">سعر الوحدة</th><th class="n">المبلغ</th></tr>
<tr><td>تصميم الشعار</td><td class="n">1</td><td class="n">1,500.00 د.إ</td><td class="n">1,500.00 د.إ</td></tr>
<tr><td>لوحة الألوان ودليل الهوية</td><td class="n">1</td><td class="n">900.00 د.إ</td><td class="n">900.00 د.إ</td></tr>
<tr><td>المجموع الفرعي</td><td></td><td></td><td class="n">2,400.00 د.إ</td></tr>
<tr><td>ضريبة القيمة المضافة 5%</td><td></td><td></td><td class="n">120.00 د.إ</td></tr>
<tr class="total"><td>الإجمالي المستحق</td><td></td><td></td><td class="n">2,520.00 د.إ</td></tr></table>
<p>شكرًا لتعاملكم معنا. يُرجى السداد بالتحويل المصرفي خلال 30 يومًا.</p>
"""),
    ),
}

out = Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
for lang, docs in T.items():
    for key, (title, body) in docs.items():
        html = out / f"{key}_{lang}.html"
        html.write_text(f'<!doctype html><html lang="{lang}"{" dir=rtl" if lang == "ar" else ""}><meta charset="utf-8"><title>{title}</title>'
                        f"<style>{CSS}</style><body>{body}</body></html>", encoding="utf-8")
        pdf = out / f"{title}.pdf"
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--no-pdf-header-footer",
                        f"--print-to-pdf={pdf}", html.as_uri()], check=True, capture_output=True)
        html.unlink()
        print(pdf.name, pdf.stat().st_size)
