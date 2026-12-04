---
name: uk-sole-trader-invoicing
description: >-
  Issue and track UK sole-trader (non-VAT) invoices: FreshBooks-style 7-digit
  numbering, hours×rate, remittance from private sources, Paperless ingest, Mail
  draft only. Use when the user says invoice, issue invoice, bill client, next
  invoice number, mark invoice paid, or sole trader invoice.
---

# UK Sole Trader Invoicing

Thin cross-agent protocol for issuing invoices. **Router only** — do not invent
numbers, bank digits, or auto-send email. Contract/IR35 review stays in
`uk-sole-trader-contract`.

## Hard rules

1. **Number SoT** — Always open `~/Documents/Entrepreneur/Invoices/LEDGER.md`
   first. Use the stated **Next unused** 7-digit zero-padded number. Never
   restart per client. Never use `INV-YYYY-NNN`.
2. **Remittance** — Load account name / sort / account / IBAN / SWIFT only from
   the LEDGER payment table, the last issued PDF in that folder, or gitignored
   `~/Developer/personal-tools/.env.legal`. Never invent digits. Never commit
   bank details into skills, repos, or vault notes.
3. **Layout** — FreshBooks parity: header “Mr Alexander Katin Business Account”
   + phone from remittance source; Billed To / Date of Issue / Due Date /
   Invoice Number / Amount Due; Description · Rate · Qty · Line Total;
   Subtotal / Tax 0 / Total / Amount Paid / Amount Due; Notes bank block;
   Terms (CSA / 30 days). Mandatory line:
   *No VAT charged — supplier is not VAT registered.*
4. **Money gate** — Recount hours × rate from the client hours log before PDF.
   For a client’s first invoice or any remittance change, run consilium
   (`~/Developer/dotfiles/scripts/agent/consilium.sh`) before issue.
5. **Files** — Working HTML under `~/Documents/Work/<Client>/finance/` (or
   equivalent). Chrome headless → PDF. Archive as
   `YYYY-MM-DD_Invoice_NNNNNNN_<Client>.pdf` in
   `~/Documents/Entrepreneur/Invoices/` and append/update the LEDGER row.
6. **Paperless** — Copy into
   `~/Archive/Paperless_Staging_Ingest/Entrepreneur/Invoices/` then push with
   `personal_tools.finance.paperless_push` (from `~/Developer/personal-tools`).
7. **Never auto-send email** — Open a Mail.app draft only; the human hits Send.
8. **Mark paid** — Update LEDGER `Paid` / `Status` only; do not invent schema.

## Execute checklist

```text
1. Read LEDGER.md → claim next number; note remittance block
2. Read client hours.md (or equivalent) → sum hours × rate
3. Draft HTML (match last issued PDF layout); strip any draft banner before issue
4. Issue date = send day; due = + LEGAL_DEFAULT_PAYMENT_TERMS_DAYS (default 30)
5. Chrome --headless --print-to-pdf → archive PDF + update LEDGER
6. Stage + paperless_push
7. Mail.app draft (recipients from client record); attach PDF; stop
```

### PDF render (reference)

```bash
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="$OUT_PDF" "file://$HTML"
```

### Paperless push (reference)

```bash
cd ~/Developer/personal-tools
.venv/bin/python - <<'PY'
from pathlib import Path
from personal_tools.finance.paperless_push import push_docs_to_paperless
doc = Path.home() / "Archive/Paperless_Staging_Ingest/Entrepreneur/Invoices" / "YOUR.pdf"
print(push_docs_to_paperless([doc]))
PY
```

## Keep out of this skill / git

Bank digits, client PII, hours totals, PDF binaries, SMTP/send actions.
Layout markdown (no live digits):
`~/Developer/personal-tools/legal/templates/invoice_non_vat_template.md`

## Related

- Ledger + PDFs: `~/Documents/Entrepreneur/Invoices/`
- Contract skill: `uk-sole-trader-contract`
- Peer money checks: `consilium`
