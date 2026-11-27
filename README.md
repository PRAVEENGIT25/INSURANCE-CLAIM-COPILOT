# Claim Copilot

An assistant that helps a policyholder in India get a **health insurance claim** filed, tracked and, when the insurer stalls, escalated.

It does six things:

1. **Reads your policy** and explains limits, waiting periods, exclusions and deadlines in plain language.
2. **Builds the document checklist** for your claim (reimbursement or cashless) and adds items for accidents, implants and pharmacy bills.
3. **Fills the claim form** from your uploaded documents and flags mismatches (different admission dates, name spellings, policy numbers).
4. **Tracks the claim** on a timeline and runs the settlement clock.
5. **Detects stalling**: no acknowledgement, repeated piecemeal document requests, a silent insurer, an ignored follow-up, a missed deadline.
6. **Drafts the next letter**: follow-up, reply to a query, grievance, rejection appeal, Ombudsman complaint, interest request.

It gives guidance only. It never submits anything for you and cannot promise an outcome.

## Run it

```bash
./run.sh                      # installs requirements, serves http://localhost:8000
```

Open the page and press **Try a demo claim** to see a complete example: a made-up appendectomy claim where the insurer has asked for the same papers three times.

### Switch on Claude

```bash
export ANTHROPIC_API_KEY=sk-ant-...
./run.sh
```

| | Offline (no key) | With `ANTHROPIC_API_KEY` |
|---|---|---|
| Policy analysis | Keyword scan that lists relevant passages | Structured analysis with clause references and a verdict |
| Policy Q&A | Closest passages | Short answer citing the clause |
| Form filling | Regex on labels such as `Patient Name:` | Reads any layout, resolves conflicts |
| Scans and photos | Not read (flagged) | Transcribed by Claude |
| Letters | Templates | Templates, optionally polished (facts are checked and kept) |
| Insurer's PDF form | Matches field names by keyword | Matches field names with the model |

The deadline logic, checklist, readiness score and stall detection are plain code, identical in both modes, and covered by tests.

## How stalling is detected

All rules live in `app/rules.py`.

| Signal | Trigger |
|---|---|
| No acknowledgement | 7 days (warning), 15 days (critical) after submission with nothing logged from the insurer |
| Repeated queries | 2 or more separate document requests |
| Insurer gone quiet | 10 days since the last contact, with no follow-up from you |
| Follow-up ignored | 7 days (warning), 14 days (critical) after your follow-up |
| Settlement overdue | Past 30 days from the last document you gave them (45 if they say they are investigating) |
| Grievance unanswered | 30 days after a written grievance, which opens the Ombudsman route |
| Late settlement | Paid after the deadline, so you can ask for interest |

A reply from you restarts the settlement clock, and an open query is shown as waiting on you, not on the insurer.

The regulatory numbers (30/45 days, interest at bank rate plus 2%, one-year Ombudsman window, representation to the insurer first) are in `SLA` at the top of `rules.py`. They reflect general IRDAI norms and the Insurance Ombudsman Rules, 2017. Policy wording and newer circulars can differ, so check them before relying on a date. The "nudge" thresholds above are this app's own, not regulations.

## Project layout

```
app/
  main.py        FastAPI routes and the /api surface
  service.py     application logic, ties everything together
  rules.py       checklist, readiness score, SLA clocks, stall detection
  letters.py     deterministic letter templates
  ai.py          Claude tasks (coverage, form fill, Q&A, polish, PDF mapping)
  heuristics.py  offline fallbacks for every AI task
  llm.py         thin Anthropic API wrapper (never raises)
  extract.py     PDF and text extraction
  db.py          SQLite storage
static/index.html   the web UI
sample_data/        fictional policy and hospital documents for the demo
tests/              89 tests
```

## Test

```bash
python3 -m pytest -q
```

## Privacy

Everything is stored locally in `data/` (a SQLite file and your uploads). Nothing leaves your machine except, when an API key is set, the text of the documents you ask Claude to read. Do not upload real documents to a copy of this app that you do not control.

## Ideas for next steps

- WhatsApp or email intake instead of the web form
- Reading the insurer's reply emails to log events automatically
- Motor and life claim types (`REQUIREMENTS` in `rules.py` is the place to add them)
- Reminders by email or SMS when a deadline is near
- Multi-user accounts
