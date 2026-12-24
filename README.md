# LeaveFlow

**Annual leave management with SAP ABAP Cloud and RAP**

LeaveFlow lets employees request time off and shows how many days they can still use while a manager reviews their request. It reserves days at submission, so two pending requests cannot spend the same allowance. Approval moves the reservation into approved leave without deducting those days twice.

[Download demo and source](https://github.com/sairajnaikwade/sap-leaveflow/archive/refs/heads/main.zip) · [SAP setup](docs/setup.md) · [Test plan](docs/testing.md) · [ABAP source](src/)

![LeaveFlow offline demo showing 14 available days, 2 pending days and 4 approved days out of 20](docs/workflow-lab.png)

## Try the workflow

Extract the ZIP and open **`demo/index.html`** in a browser. The demo runs offline with fictional users and a simulated date of 4 January 2027. No install or SAP account is required.

Start as **Employee** with the prefilled dates, 8–10 March. Follow the steps below to see how each decision affects a 20-day allowance.

| Step | Pending | Approved | Available |
|---|---:|---:|---:|
| Open the demo | 2 | 4 | **14** |
| Click **Submit request** for three days | 5 | 4 | **11** |
| Submit the same dates again. The overlap check blocks the request. | 5 | 4 | **11** |
| Switch to **Manager** and approve request #3 | 2 | 7 | **11** |
| Reject the earlier two-day request #2 | 0 | 7 | **13** |

**Available days = annual allowance − pending days − approved days.** Use **Reset demo** to repeat the scenario.

## Business rules

- **Dates** must start today or later and fall within one leave year. Both endpoints count, including weekends and holidays.
- **Requests** must fit the available balance. Pending and approved requests block overlapping dates. Rejection releases the reserved days and makes the dates available again.
- **Decisions** belong to the assigned manager. Employees cannot approve their own requests, and a manager can decide each pending request only once.

## SAP implementation

The [ABAP Cloud source](src/) models one account per employee and leave year. In the managed RAP business object, the account owns its requests and provides the lock for changes to the shared balance.

| Component | Responsibility |
|---|---|
| [Account](src/zi_slaccount.ddls.asddls) and [request](src/zi_slrequest.ddls.asddls) CDS views | Connect each request to its annual account and expose the available balance. |
| [RAP behavior](src/zi_slaccount.bdef.asbdef) and [action handlers](src/zbp_i_slaccount.clas.locals_imp.abap) | `Apply` validates dates and reserves days. `Decide` records the manager’s decision and updates the balance. |
| [Leave rules](src/zcl_sl_rules.clas.abap) and [ABAP Unit cases](src/zcl_sl_rules.clas.testclasses.abap) | Isolate date validation, overlap checks and available-balance checks from the action handlers. |
| [CDS access control](src/zr_slrequest.dcls.asdcls) | Filters reads by user assignment. RAP handlers check who can execute each action. |
| [Service definition](src/zui_sl.srvd.srvdsrv) | Exposes `Accounts`, `Requests`, `Timeline` and `Summary` for an OData V4 UI binding in ABAP Development Tools. |
| [Notification dispatcher](src/zcl_sl_notify.clas.abap) | Processes notifications after commit for a configured test pair. Runs manually in dry-run mode by default. |

The [timeline](src/zi_slaudit.ddls.asddls) reconstructs submissions and decisions from request fields. The [summary](src/zi_slreport.ddls.asddls) groups leave totals by status.

## Run the checks

From the repository root with Node.js 22, run the same checks as the [GitHub Actions workflow](.github/workflows/checks.yml).

```sh
node --test tests/*.js
npx --yes @abaplint/cli@2.120.153
```

The [10 JavaScript tests](tests/policy.test.js) cover date boundaries, insufficient balance, overlap, role separation and repeated decisions. The [browser test](tests/browser.py) exercises the workflow at desktop and mobile widths. See the [verification guide](docs/testing.md) for browser prerequisites and SAP acceptance cases.

## Runtime and scope

The [browser demo](demo/index.html) uses a separate [JavaScript model](demo/policy.js). Its role switch and notifications are simulated. It does not connect to SAP.

To run the ABAP version, follow the [ADT setup guide](docs/setup.md) to create the objects and publish the OData V4 UI binding. SAP tenant activation, ABAP Unit execution, OData publication, Fiori deployment and email delivery remain unverified. The ABAP lint configuration checks parsing only.

The current model assumes one annual leave type, whole calendar days and a fixed manager for each leave year.

---

Built by [Sairaj Naikwade](https://github.com/sairajnaikwade)
