# Live AI run 2026-10-03T17:28:28.347443 against https://pdf-nova-api.paperly-api-worker.workers.dev

### 1. summarize (37602 ms)
chunks: 0/p1 0/p2 0/p3 0/p4
```json
"ERROR PdfNovaFailure(aiUnavailable: HTTP 502)"
```

### 2. tasks (38257 ms)
chunks: 0/p1 0/p2 0/p3 0/p4
```json
{
 "tasks": [
  {
   "task": "Host the FleetTrack route-planning platform for the Client",
   "responsible": "Provider",
   "deadline": null,
   "amount": null,
   "chunk": 0,
   "quote": "The Provider will host, operate and support the FleetTrack route-planning platform for the Client and migrate the Client's existing dispatch data to it."
  },
  {
   "task": "Operate the FleetTrack route-planning platform for the Client",
   "responsible": "Provider",
   "deadline": null,
   "amount": null,
   "chunk": 0,
   "quote": "The Provider will host, operate and support the FleetTrack route-planning platform for the Client and migrate the Client's existing dispatch data to it."
  },
  {
   "task": "Support the FleetTrack route-planning platform for the Client",
   "responsible": "Provider",
   "deadline": null,
   "amount": null,
   "chunk": 0,
   "quote": "The Provider will host, operate and support the FleetTrack route-planning platform for the Client and migrate the Client's existing dispatch data to it."
  },
  {
   "task": "Migrate the Client's existing dispatch data to the platform",
   "responsible": "Provider",
   "deadline": null,
   "amount": null,
   "chunk": 0,
   "quote": "The Provider will host, operate and support the FleetTrack route-planning platform for the Client and migrate the Client's existing dispatch data to it."
  },
  {
   "task": "Pay a monthly service fee of EUR 4,850.00",
   "responsible": "Client",
   "deadline": "within 30 days of the invoice date",
   "amount": "EUR 4,850.00",
   "chunk": 1,
   "quote": "The Client shall pay a monthly service fee of EUR 4,850.00, invoiced on the first working day of each month and payable within 30 days of the invoice date."
  },
  {
   "task": "Pay a one-time setup fee of EUR 12,000.00",
   "responsible": "Client",
   "deadline": "by 15 March 2027",
   "amount": "EUR 12,000.00",
   "chunk": 1,
   "quote": "A one-time setup fee of EUR 12,000.00 is due by 15 March 2027."
  },
  {
   "task": "Give the Provider access to its dispatch systems",
   "responsible": "Client",
   "deadline": "by 1 March 2027",
   "amount": null,
   "chunk": 2,
   "quote": "The Client must give the Provider access to its dispatch systems by 1 March 2027."
  },
  {
   "task": "Deliver the data migration plan",
   "responsible": "Provider",
   "deadline": "by 30 April 2027",
   "amount": null,
   "chunk": 2,
   "quote": "The Provider must deliver the data migration plan by 30 April 2027"
  },
  {
   "task": "Complete the migration",
   "responsible": "Provider",
   "deadline": "by 30 June 2027",
   "amount": null,
   "chunk": 2,
   "quote": "and complete the migration by 30 June 2027."
  },
  {
   "task": "Ensure platform availability of 99.5% each calendar month",
   "responsible": "Provider",
   "deadline": "each calendar month",
   "amount": null,
   "chunk": 2,
   "quote": "The platform shall be available 99.5% of each calendar month."
  },
  {
   "task": "Credit 5% of the monthly fee for each 0.5% of availability shortfall",
   "responsible": "Provider",
   "deadline": null,
   "amount": null,
   "chunk": 2,
   "quote": "For each 0.5% of availability below that level, the Provider credits 5% of the monthly fee."
  },
  {
   "task": "Hold a service review meeting every quarter",
   "responsible": "Both parties",
   "deadline": "every quarter",
   "amount": null,
   "chunk": 2,
   "quote": "The parties hold a service review meeting every quarter."
  }
 ]
}
```

### 3. ask (2598 ms)
chunks: 0/p2 0/p3
question: What is the monthly service fee and when is it payable?
```json
{
 "answer": "The monthly service fee is EUR 4,850.00, invoiced on the first working day of each month and payable within 30 days of the invoice date.",
 "citations": [
  {
   "id": 0,
   "quote": "The Client shall pay a monthly service fee of EUR 4,850.00, invoiced on the first working day of each month and payable within 30 days of the invoice date."
  }
 ]
}
```

### 4. ask (1380 ms)
chunks: 0/p4
question: How much notice is needed to terminate for convenience?
```json
{
 "answer": "90 days' written notice is required to terminate for convenience.",
 "citations": [
  {
   "id": 0,
   "quote": "Either party may terminate this Agreement for convenience with 90 days' written notice."
  }
 ]
}
```

### 5. ask (1229 ms)
chunks: 0/p1 0/p2 0/p3 0/p4
question: What is the capital city of Australia?
```json
{
 "answer": "The provided documents do not contain that information.",
 "citations": []
}
```

### 6. ask (4395 ms)
chunks: 0/p3 0/p4
question: What are the key risks, obligations and deadlines in this document?
```json
{
 "answer": "Key obligations and deadlines:\n- The Client must give the Provider access to its dispatch systems by 1 March 2027. (cited)\n- The Provider must deliver a data‑migration plan by 30 April 2027 and finish the migration by 30 June 2027. (cited)\n- The platform must be available at least 99.5 % of each calendar month; for every 0.5 % shortfall the Provider must credit 5 % of the monthly fee. (cited)\n- The parties must hold a service‑review meeting every quarter. (cited)\n\nKey risks and liability provisions:\n- If the platform’s availability falls below the 99.5 % target, the Provider incurs a financial credit to the Client. (cited)\n- Either party can terminate the Agreement for convenience with 90 days’ written notice, creating a risk of early contract ending. (cited)\n- Either party can terminate for material breach if the breach is not cured within 30 days of notice, adding a risk of breach‑related termination. (cited)\n- Each party’s total liability is capped at the fees paid in the 12 months preceding a claim, limiting exposure but also limiting recovery. (cited)\n- Confidentiality obligations survive for 5 years after termination, imposing a long‑term compliance risk. (cited)\n- The Agreement is governed by the laws of England and Wales, which may affect dispute resolution risk. (cited)",
 "citations": [
  {
   "id": 0,
   "quote": "The Client must give the Provider access to its dispatch systems by 1 March 2027. The Provider must deliver the data migration plan by 30 April 2027 and complete the migration by 30 June 2027. The platform shall be available 99.5% of each calendar month. For each 0.5% of availability below that level, the Provider credits 5% of the monthly fee. The parties hold a service review meeting every quarter."
  },
  {
   "id": 1,
   "quote": "Either party may terminate this Agreement for convenience with 90 days' written notice. Either party may terminate for material breach if the breach is not cured within 30 days of written notice. Each party's total liability under this Agreement is limited to the fees paid in the 12 months before the claim. Confidentiality obligations survive for 5 years after termination."
  }
 ]
}
```

### 7. insights (3308 ms)
chunks: 0/p1 0/p2 0/p3 0/p4
```json
{
 "items": [
  {
   "title": "Northwind Logistics Ltd",
   "detail": "The Client that will receive hosting, operation, and support of the FleetTrack platform and will pay the agreed fees.",
   "type": "organization",
   "chunk": 0
  },
  {
   "title": "Bluefin Software SAS",
   "detail": "The Provider that will host, operate, support the FleetTrack platform and perform the data migration for the Client.",
   "type": "organization",
   "chunk": 0
  },
  {
   "title": "Martin Hale",
   "detail": "Chief Operating Officer of Northwind Logistics Ltd, representing the Client and signing the agreement.",
   "type": "person",
   "chunk": 0
  },
  {
   "title": "Claire Dubois",
   "detail": "Chief Executive Officer of Bluefin Software SAS, representing the Provider and signing the agreement.",
   "type": "person",
   "chunk": 0
  }
 ]
}
```

### 8. insights (19208 ms)
chunks: 0/p1 0/p2 0/p3 0/p4
```json
{
 "items": [
  {
   "title": "1 February 2027",
   "detail": "Effective Date of the Master Services Agreement.",
   "type": null,
   "chunk": 0
  },
  {
   "title": "first working day of each month",
   "detail": "Monthly service fee is invoiced.",
   "type": null,
   "chunk": 1
  },
  {
   "title": "1 March 2027",
   "detail": "Client must provide Provider access to its dispatch systems.",
   "type": null,
   "chunk": 2
  },
  {
   "title": "15 March 2027",
   "detail": "One-time setup fee of EUR 12,000.00 is due.",
   "type": null,
   "chunk": 1
  },
  {
   "title": "30 April 2027",
   "detail": "Provider must deliver the data migration plan.",
   "type": null,
   "chunk": 2
  },
  {
   "title": "30 June 2027",
   "detail": "Provider must complete the data migration.",
   "type": null,
   "chunk": 2
  },
  {
   "title": "every quarter",
   "detail": "Service review meeting is held every quarter.",
   "type": null,
   "chunk": 2
  },
  {
   "title": "24 months from the Effective Date",
   "detail": "Initial term lasts 24 months from the Effective Date.",
   "type": null,
   "chunk": 3
  },
  {
   "title": "5 years after termination",
   "detail": "Confidentiality obligations survive for 5 years after termination.",
   "type": null,
   "chunk": 3
  }
 ]
}
```

### 9. insights (6696 ms)
chunks: 0/p1 0/p2 0/p3 0/p4
```json
{
 "items": [
  {
   "title": "Effective Date",
   "detail": "1 February 2027",
   "type": "term",
   "chunk": 0
  },
  {
   "title": "Fees and Payment",
   "detail": "Monthly service fee of EUR 4,850 invoiced on the first working day of each month payable within 30 days; one‑time setup fee of EUR 12,000 due by 15 March 2027; late payments incur interest at 1.5% per month; amounts are exclusive of VAT.",
   "type": "clause",
   "chunk": 1
  },
  {
   "title": "Obligations and Service Levels",
   "detail": "Client must give Provider access to dispatch systems by 1 March 2027; Provider must deliver data migration plan by 30 April 2027 and complete migration by 30 June 2027; platform availability guaranteed at 99.5% per calendar month, with a credit of 5% of the monthly fee for each 0.5% shortfall; service review meeting held quarterly.",
   "type": "clause",
   "chunk": 2
  },
  {
   "title": "Term, Termination and Liability",
   "detail": "Initial term of 24 months from the Effective Date; either party may terminate for convenience with 90 days' written notice; termination for material breach if not cured within 30 days of notice; each party's total liability limited to fees paid in the preceding 12 months; confidentiality obligations survive 5 years after termination; governed by the laws of England and Wales.",
   "type": "clause",
   "chunk": 3
  }
 ]
}
```

### 10. study (8611 ms)
chunks: 0/p1 0/p2 0/p3 0/p4
```json
{
 "items": [
  {
   "front": "Who are the parties involved in the Master Services Agreement and what are their roles?",
   "back": "The Client is Northwind Logistics Ltd, represented by Martin Hale, Chief Operating Officer, and the Provider is Bluefin Software SAS, represented by Claire Dubois, Chief Executive Officer.",
   "options": [],
   "answer": null,
   "level": null,
   "chunk": 0
  },
  {
   "front": "What is the monthly service fee and the one-time setup fee, and when are they due?",
   "back": "The monthly service fee is EUR 4,850.00, invoiced on the first working day of each month and payable within 30 days of the invoice date; the one-time setup fee is EUR 12,000.00, due by 15 March 2027.",
   "options": [],
   "answer": null,
   "level": null,
   "chunk": 1
  },
  {
   "front": "What availability level must the platform meet, and what credit is given for shortfalls?",
   "back": "The platform must be available 99.5% of each calendar month; for each 0.5% of availability below that level, the Provider credits 5% of the monthly fee.",
   "options": [],
   "answer": null,
   "level": null,
   "chunk": 2
  },
  {
   "front": "What is the initial term of the agreement and the notice period for termination for convenience?",
   "back": "The agreement runs for an initial term of 24 months from the Effective Date, and either party may terminate for convenience with 90 days' written notice.",
   "options": [],
   "answer": null,
   "level": null,
   "chunk": 3
  },
  {
   "front": "What is the limit on each party's liability and which law governs the agreement?",
   "back": "Each party's total liability is limited to the fees paid in the 12 months before the claim, and the agreement is governed by the laws of England and Wales.",
   "options": [],
   "answer": null,
   "level": null,
   "chunk": 3
  }
 ]
}
```

### 11. study (18873 ms)
chunks: 0/p1 0/p2 0/p3 0/p4
```json
{
 "items": [
  {
   "front": "When does the Master Services Agreement become effective?",
   "back": "The agreement states the Effective Date is 1 February 2027.",
   "options": [
    "1 February 2027",
    "15 March 2027",
    "1 March 2027",
    "30 June 2027"
   ],
   "answer": 0,
   "level": null,
   "chunk": 0
  },
  {
   "front": "What is the monthly service fee the Client must pay?",
   "back": "The agreement specifies a monthly fee of EUR 4,850.00.",
   "options": [
    "EUR 4,850.00",
    "EUR 12,000.00",
    "EUR 5,000.00",
    "EUR 3,500.00"
   ],
   "answer": 0,
   "level": null,
   "chunk": 1
  },
  {
   "front": "What credit does the Provider owe if platform availability falls 1% below the 99.5% target?",
   "back": "Since each 0.5% shortfall triggers a 5% credit, a 1% shortfall results in a 10% credit.",
   "options": [
    "5% of monthly fee",
    "10% of monthly fee",
    "15% of monthly fee",
    "No credit"
   ],
   "answer": 1,
   "level": null,
   "chunk": 2
  },
  {
   "front": "How many months' fees limit each party's total liability under the Agreement?",
   "back": "Liability is limited to the fees paid in the 12 months before the claim.",
   "options": [
    "12 months",
    "24 months",
    "6 months",
    "No limit"
   ],
   "answer": 0,
   "level": null,
   "chunk": 3
  }
 ]
}
```

### 12. study_assess (2371 ms)
chunks: 0/p4
question: How much notice must a party give to terminate for convenience?
```json
{
 "score": 100,
 "verdict": "correct",
 "feedback": "Well done! You correctly identified that a party must give ninety days' written notice to terminate for convenience. Your answer captures the required notice period and form. No additional details are needed.",
 "missing": [],
 "chunk": 0
}
```

### 13. translate (5284 ms)
chunks: 
```json
{
 "translation": "2. HONORAIRES ET PAIEMENT\r\nLe Client doit payer des honoraires de service mensuels de EUR 4 850,00, facturés le premier jour ouvrable de chaque mois et payables dans les 30 jours suivant la date de facturation.\r\nDes frais d'installation uniques de EUR 12 000,00 sont dus au plus tard le 15 mars 2027.\r\nLes paiements tardifs portent intérêt à hauteur de 1,5 % par mois à compter de la date d'échéance jusqu'au paiement complet. Tous les montants sont hors TVA."
}
```

### 14. translate (11584 ms)
chunks: 
```json
{
 "translation": "2. الرسوم والدفع\r\nيتعين على العميل دفع رسوم خدمة شهرية قدرها EUR 4,850.00، تُفوتر في أول يوم عمل من\r\nكل شهر وتستحق خلال 30 يوماً من تاريخ الفاتورة.\r\nرسوم إعداد لمرة واحدة قدرها EUR 12,000.00 مستحقة بحلول 15 مارس 2027.\r\nتتحمل المدفوعات المتأخرة فائدة بنسبة 1.5٪ شهرياً من تاريخ الاستحقاق حتى السداد الكامل. جميع المبالغ\r\nخالية من ضريبة القيمة المضافة."
}
```

### 15. ask_across (2233 ms)
chunks: 1/p1 0/p2 0/p3 0/p4 0/p1
question: What total amount, including VAT, is due on 15 March 2027, and for what?
```json
{
 "answer": "The total amount due on 15 March 2027 is EUR 14,400.00, which includes VAT. It is the one‑time setup fee for the Master Services Agreement.",
 "citations": [
  {
   "id": 0,
   "quote": "One-time setup fee (Master Services Agreement): EUR 12,000.00. VAT 20%: EUR 2,400.00. Total due: EUR 14,400.00. Due date: 15 March 2027."
  }
 ]
}
```

### 16. summarize (17712 ms)
chunks: 0/p1 0/p1 0/p2 0/p2 0/p3 0/p3 0/p4 0/p4 0/p5 0/p5 0/p6 0/p6 0/p7 0/p7 0/p8 0/p8
```json
{
 "documentType": "report",
 "fields": [
  {
   "key": "title",
   "value": "Site inspection report",
   "chunk": 0
  },
  {
   "key": "author",
   "value": null,
   "chunk": null
  },
  {
   "key": "date",
   "value": null,
   "chunk": null
  }
 ],
 "overview": "This document is a site inspection report covering warehouses W1 through W8, inspected between 3 May and 10 May 2027. It records safety findings such as fire‑exit conditions and ventilation rates, and assigns corrective actions to the site managers with weekly reporting to the regional safety officer.",
 "keyPoints": [
  {
   "text": "Inspections of eight warehouses were performed from 3 May to 10 May 2027 by various inspectors.",
   "chunk": 0
  },
  {
   "text": "Fire exits were clear in warehouses W1, W3, W5 and W7, while they were blocked in W2, W4, W6 and W8, requiring clearance by mid‑June 2027.",
   "chunk": 2
  },
  {
   "text": "Ventilation in the forklift battery charging area of warehouse W1 measured 41 air changes per hour, below the required minimum of 45.",
   "chunk": 0
  },
  {
   "text": "Ventilation in warehouse W5 met the minimum requirement with 45 air changes per hour.",
   "chunk": 8
  },
  {
   "text": "Ventilation in warehouse W8 exceeded the minimum, measuring 48 air changes per hour.",
   "chunk": 14
  },
  {
   "text": "Corrective actions for each warehouse are assigned to the site manager, who must report progress weekly to the regional safety officer.",
   "chunk": 0
  }
 ]
}
```

### 17. summarize (6824 ms)
chunks: 0/p9 0/p9 0/p10 0/p10
```json
{
 "documentType": "report",
 "fields": [
  {
   "key": "title",
   "value": null,
   "chunk": null
  },
  {
   "key": "author",
   "value": null,
   "chunk": null
  },
  {
   "key": "date",
   "value": null,
   "chunk": null
  }
 ],
 "overview": "The document is a site inspection report covering warehouses W9 and W10. It records the inspectors' visits, safety findings, fire‑exit conditions, ventilation measurements, and outlines corrective actions assigned to site managers with weekly reporting to the regional safety officer.",
 "keyPoints": [
  {
   "text": "Inspector Sara Kim inspected warehouse W9 on 11 May 2027, noting 27 safety findings.",
   "chunk": 0
  },
  {
   "text": "Warehouse W9 fire exits were clear.",
   "chunk": 0
  },
  {
   "text": "Forklift battery charging area ventilation in W9 measured 49 air changes per hour, above the required 45.",
   "chunk": 0
  },
  {
   "text": "Inspector Ana Lopez inspected warehouse W10 on 12 May 2027, noting 30 safety findings.",
   "chunk": 2
  },
  {
   "text": "Warehouse W10 fire exits were blocked by pallets and must be cleared by 20 June 2027.",
   "chunk": 2
  },
  {
   "text": "Corrective actions for both warehouses are assigned to the site managers, with weekly progress reports to the regional safety officer.",
   "chunk": 0
  }
 ]
}
```

### 18. summarize (19768 ms)
chunks: 0/p1 0/p2 0/p1 0/p5 0/p8 0/p1 0/p9 0/p9 0/p9 0/p10 0/p10 0/p9
```json
{
 "documentType": "report",
 "fields": [
  {
   "key": "title",
   "value": "Site inspection report",
   "chunk": null
  },
  {
   "key": "author",
   "value": null,
   "chunk": null
  },
  {
   "key": "date",
   "value": null,
   "chunk": null
  }
 ],
 "overview": "The document is a site inspection report covering warehouses W1 through W10 inspected between 3 May and 12 May 2027. It records fire‑exit conditions, ventilation rates in forklift battery charging areas, and the number of safety findings for each warehouse. Corrective actions are assigned to the site managers, who must report progress weekly to the regional safety officer, with specific clearance deadlines for blocked exits.",
 "keyPoints": [
  {
   "text": "Inspections were carried out for warehouses W1‑W8 from 3 May to 10 May 2027, and for W9 on 11 May and W10 on 12 May 2027.",
   "chunk": 0
  },
  {
   "text": "Fire exits were clear in W1, W3, W5, W7 and W9, but blocked in W2, W4, W6, W8 (requiring clearance by mid‑June 2027) and in W10 (must be cleared by 20 June 2027).",
   "chunk": 1
  },
  {
   "text": "Ventilation in forklift battery charging areas met or exceeded the 45 air‑changes‑per‑hour minimum in W5 (45 ACH), W8 (48 ACH) and W9 (49 ACH), while W1 fell short at 41 ACH.",
   "chunk": 2
  },
  {
   "text": "Site managers are responsible for corrective actions and must submit weekly progress reports to the regional safety officer.",
   "chunk": 5
  },
  {
   "text": "Inspectors recorded safety findings: 27 findings in W9 (inspected by Sara Kim) and 30 findings in W10 (inspected by Ana Lopez).",
   "chunk": 6
  }
 ]
}
```

live AI: 18 requests; ms per task {summarize: [37602, 17712, 6824, 19768], tasks: [38256], ask: [2598, 1380, 1229, 4395], insights: [3308, 19208, 6696], study: [8611, 18873], study_assess: [2371], translate: [5284, 11584], ask_across: [2233]}
