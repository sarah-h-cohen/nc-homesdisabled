# Deaths in N.C. ICF/IID homes

Programs are numbered in the order they run. If you change one, re-run it and every
program after it. Each file a program writes starts with that program's number, so
`processed/06-deaths-coded.RDS` comes from `06-code-deaths.qmd`.

Paths are written with `here()` from the repo root. Names are lowercase with hyphens.

## Pipeline

| Program | Reads | Writes |
|---|---|---|
| `01-import-nc-deaths.qmd` — import and clean all NC death certificates | `data/all_death_files/` | `data/deaths_2020_to_2026_raw.RDS`, `data/deaths_cleaned_2020_to_2026.RDS`, `data/deaths2020up.duckdb` |
| `02-icf-deaths.qmd` — pull the 483 hand-identified ICF deaths | Google Sheet (RHA, Non-RHA, Gov tabs), `data/deaths_cleaned_2020_to_2026.RDS` | `processed/02-icf-deaths.RDS` |
| `03-icf-provider-match.R` — match each death to a provider (CCN) | `processed/02-icf-deaths.RDS`, `qcor/data/qcor_provider_master.RDS` (NC rows), `icf-match-functions.R` | `processed/03-icf-deaths-matched.RDS`, `processed/03-provider-keys.RDS` |

`icf-match-functions.R` isn't a pipeline step. It holds `addr_key()` and `name_key()`, which `03` uses and the later search of the statewide death file should use too, so provider and death-certificate keys are built the same way.
| `04-cause-code-list.qmd` — every code on the ICF deaths, with a description from the ICD-10 list or, failing that, the NCHS list | `processed/02-icf-deaths.RDS`, `data/cod-codes/allvalid2023-detailed-titles-headings.xlsx`, `data/cod-codes/icd10cm_order_2025.txt` | `processed/04-cause-code-list.RDS` |
| `05-sentinel-lookup.r` — sentinel level, plain-language definition and care area for every cause code | `processed/04-cause-code-list.RDS` | `processed/05-sentinel-lookup.RDS` |
| `06-code-deaths.qmd` — one row per cause, then one row per death with levels and flags; codes only, with each death's certificate and facility details added back at the end | `processed/03-icf-deaths-matched.RDS`, `processed/05-sentinel-lookup.RDS` | `processed/06-causes-coded.RDS`, `processed/06-deaths-coded.RDS` |


`processed/04-raw-cod-list.RDS` is an old copy of the code list from the Google Sheet, left from before the renumbering. Nothing reads it, so it can be deleted.

## Reports

| Report | Reads | Audience |
|---|---|---|
| `reports/firstpass.qmd` | `processed/02`, `05`, `06` files | Team; includes group comparisons and names. The Excel export chunk is `eval: false`; `reports/icf-deaths-cause-coded.xlsx` was hand-formatted on Google Drive, so don't regenerate it. |
| `reports/review.qmd` | `processed/05`, `06` files | One outside reader; no group comparisons or names, `death_id` hidden |
| `reports/expert-review-workbook.qmd` | `processed/05`, `06` files | Expert reviewer. Writes `reports/expert-review-workbook.xlsx` (deaths, cod codes, facility summary, definitions). Run the chunks; don't render. The workbook has names, so it's in `.gitignore`. |

## Other folders

- `data/` — the statewide death files from `01` and the original DHHS downloads. Large; not in git. `data/cod-codes/` holds the two code lists `04` reads; the rest of that folder isn't used.
- `archive/` — retired programs kept for reference (old import, early code-list work, `address-master.r`). Their paths weren't updated and they may not run.
- `scratch/` — examples and notes: `example-death-queries.qmd` (for teammates using the duckdb file), `claude-cod-codes.txt`.

## Adding deaths

1. Add them to the Google Sheet and re-run `02`, then `03` for the provider match.
2. Run `04`. Its `check-unmatched` chunk lists any codes in neither code list; those need a description by hand.
3. Run `05`. Its last line lists any codes with no sentinel level yet. Add them to `sentinel_defs` and `short_labels` in `05-sentinel-lookup.r` and run it again.
4. Run `06`.
5. Re-render the reports.

## To do

- [ ] **Search the statewide death file for ICF deaths missing from the hand-built list.** Build address keys for every death certificate's residence and death addresses with `addr_key()` from `icf-match-functions.R`, and match them to `processed/03-provider-keys.RDS`. Facility-name matching won't help here, since the certificates have no facility name. Check each new match against place of death and dates to weed out false positives, such as someone else living at a group-home address. Only two NC homes have closed since 2020, so the current provider list should cover nearly all of them.
- [ ] **Fix `addr_key()` for the 12 providers it can't key** before running the search, or deaths at those homes can never match by address:
  - two street numbers: `498 & 500 SEAN DRIVE` (Tar River), `410 & 414 MINERAL SPRINGS ROAD`, `3220 & 3224 US HWY 21` (Yadkin II & III), and five more. Give each number its own key, so a certificate with either address matches.
  - a letter after the number: `1615-B MOSS SPRINGS ROAD`
  - the number at the end: `HIGHWAY 152 EAST 6330`
  - no number: `BLUE RIDGE HOMES DRIVE #50`, `MCAULEY CIRCLE`

  Re-run `03` afterward and compare it with the current matches, since the change could shift how a few of the 483 deaths match.
