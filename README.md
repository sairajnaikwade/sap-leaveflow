# LeaveFlow · SAP Employee Leave Management

**Sairaj Naikwade** · ABAP Cloud · RAP · CDS · OData V4 · SAP Fiori elements

An annual leave workflow for SAP BTP, ABAP environment. Employees request dates against an annual allowance. Managers review the request. An employee can see exactly how many days are still available while a decision is pending.

**Project status** · The offline workflow lab runs locally. SAP sources are provided for manual creation in ABAP Development Tools (ADT). Tenant activation, ABAP Unit execution, OData publication, Fiori deployment and SMTP delivery remain unverified.

![Offline workflow lab showing a 20-day account with 14 days available](docs/workflow-lab.png)

### Try it in 60 seconds

Open [demo/index.html](demo/index.html) from the extracted folder in a browser. No install or network access required. The lab uses fictional users and a fixed business date. The role switch is a teaching aid. It provides no security and connects to no SAP service.

1. Submit the prefilled three days. Available days fall from 14 to 11.
2. Submit again. The overlap check should reject the duplicate.
3. Switch to **Manager** and approve the newest request. Available stays at 11 because the days were reserved at submission.
4. Reject request #2. Available rises to 13. Expand the timeline to see who received each simulated alert.

### SAP design

| Layer | Responsibility | Source |
|---|---|---|
| Persistence | One balance per employee and year, UUID requests, email receipts | [Tables](src/) |
| CDS | Account and request lists, grouped totals, reconstructed event history | [Account](src/zi_slaccount.ddls.asddls) · [Report](src/zi_slreport.ddls.asddls) · [Timeline](src/zi_slaudit.ddls.asddls) |
| RAP | Managed writes, parent lock, instance permissions, Apply and Decide actions | [Contract](src/zi_slaccount.bdef.asbdef) · [Handlers](src/zbp_i_slaccount.clas.locals_imp.abap) |
| Access | DCL filters reads on each exposed view. Actions check authenticated identity and assignment. | [Request role](src/zr_slrequest.dcls.asdcls) |
| UI | CDS annotations for Fiori elements list reports and object pages. Create the OData V4 UI binding in ADT. | [Service](src/zui_sl.srvd.srvdsrv) |
| Notifications | Manually run a post-commit dispatcher for one configured test pair. Dry run by default. | [Dispatcher](src/zcl_sl_notify.clas.abap) |

### Business rules

Available = allowance − reserved − approved. Each request counts both endpoints, including weekends and holidays. A request must start today or later and stay within a single account year. Only the assigned employee can apply. A different assigned manager may approve or reject a pending request once. Rejected dates can be reused.

| Event | Reserved | Approved | Available |
|---|---:|---:|---:|
| Apply for N days | +N | unchanged | −N |
| Approve | −N | +N | unchanged |
| Reject | −N | unchanged | +N |

### Build and verify

- [ADT setup, activation, deployment and GitHub](docs/setup.md)
- [Test cases and release checklist](docs/testing.md)
- [Interview walkthrough](docs/interview.md)

With Node.js 22, run `node --test tests/*.js` and `npx --yes @abaplint/cli@2.120.153`. The same commands are in GitHub Actions. JavaScript tests exercise the reference model. Parser checks cannot prove SAP semantics.

### Scope

This portfolio sandbox assumes a fixed manager for the year, whole calendar days and one annual leave type. The timeline reconstructs two events from persisted fields. It cannot evidence direct database changes. Production work would need a governed user directory, immutable audit retention, automated mail retries, business calendars, privacy controls, transport review and concurrent SAP session tests. No SAP credentials or employee records belong in this repository.
