# Verification plan

## Local evidence

From the project root run `node --test tests/*.js`. Ten reference-model cases cover date arithmetic, overlap, permissions, transitions and balances. Run `npx --yes @abaplint/cli@2.120.153` for a parser pass. The configuration checks parser errors only. Some SAP artifacts have limited parser coverage.

For the browser smoke test install Python, then run `python -m pip install playwright`, `python -m playwright install chromium` and `python tests/browser.py`. Alternatively set CHROMIUM_PATH to an existing Chromium executable. The test submits dates twice, approves, rejects and resets at 1280 and 390 pixels. The simulated business date is fixed. Event times use the actual UTC clock.

## SAP acceptance tests · pending

Start with 20 days, one employee E, assigned manager M and unrelated user U. Choose a three-day period this year starting no earlier than today. Use a fresh sandbox account for independent cases. Capture sanitized evidence with the system release, expected result and actual result.

| Case | Procedure | Expected evidence |
|---|---|---|
| Unit | Run ZCL_SL_RULES as ABAP Unit | Four tests pass including leap year and endpoint equality |
| Access | Query every exposed entity as U including direct key reads | No data from E, including totals or timeline |
| Apply | E submits three days | One pending UUID, 3 held, 0 used, 17 available |
| Tampering | Attempt direct changes to state, allowance or manager through the service | No external update, create or delete path |
| Validation | Try reversed, past, cross-year, overlapping and excessive dates | Error with unchanged balances and event count |
| Role | E attempts Decide and M attempts Apply on E’s account | Both denied even when invoked outside the UI |
| Approve | M approves once and repeats | 0 held, 3 used, 17 available. Second call cannot consume days |
| Reject | Submit a different two days and reject | Available returns to 17. Same dates can be submitted again |
| Race | Two sessions submit overlapping dates against the same account simultaneously | At most one success. Refresh after lock or ETag conflict |
| Race | Approve and reject the same pending UUID concurrently | Exactly one final state and one balance adjustment |
| Rollback | Force a failed change set in a sandbox | Neither partial reservation nor orphan request survives. EML callers must roll back failed units of work |
| Report | Compare Summary against request rows | Grouped counts and day sums match. Rejected days never count as used |
| Audit | Sort Timeline by EventTime | Submission by E and one decision by M per completed request |
| Email | Run preview, then authorized sandbox mail twice | Correct recipient per event. No second queue receipt. Confirm transport status separately |
| Deployment | Open generated app URL using assigned roles | Correct lists, actions and negative access checks after launch |

Stop release for any access leak, orphan request or broken invariant. Reconcile account ReservedDays with pending days and UsedDays with approved days. Run ATC using the tenant’s Cloud checks. Record activation errors and results before claiming a deployed application.
