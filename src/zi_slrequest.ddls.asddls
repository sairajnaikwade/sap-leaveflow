@EndUserText.label: 'Leave requests'
@AccessControl.authorizationCheck: #CHECK
@UI.headerInfo: { typeName: 'Leave requests', typeNamePlural: 'Leave requests', title: { value: 'Employee' } }
define view entity ZI_SLRequest as select from zsl_request
  association to parent ZI_SLAccount as _Account on $projection.Employee = _Account.Employee and $projection.LeaveYear = _Account.LeaveYear
{
  @UI.facet: [{ id: 'Summary', type: #IDENTIFICATION_REFERENCE, label: 'Details', position: 10 }]
  @UI.lineItem: [{ position: 10 }]
  @UI.identification: [{ position: 10 }]
  @EndUserText.label: 'Request Id'
  key requestid as RequestId,
  @UI.lineItem: [{ position: 20 }, { type: #FOR_ACTION, dataAction: 'Decide', label: 'Review request' }]
  @UI.identification: [{ position: 20 }, { type: #FOR_ACTION, dataAction: 'Decide', label: 'Review request' }]
  @UI.selectionField: [{ position: 20 }]
  @EndUserText.label: 'Employee'
  employee as Employee,
  @UI.lineItem: [{ position: 30 }]
  @UI.identification: [{ position: 30 }]
  @UI.selectionField: [{ position: 30 }]
  @EndUserText.label: 'Leave Year'
  leaveyear as LeaveYear,
  @UI.lineItem: [{ position: 40 }]
  @UI.identification: [{ position: 40 }]
  @UI.selectionField: [{ position: 40 }]
  @EndUserText.label: 'Manager'
  manager as Manager,
  @UI.lineItem: [{ position: 50 }]
  @UI.identification: [{ position: 50 }]
  @EndUserText.label: 'Start Date'
  startdate as StartDate,
  @UI.lineItem: [{ position: 60 }]
  @UI.identification: [{ position: 60 }]
  @EndUserText.label: 'End Date'
  enddate as EndDate,
  @UI.lineItem: [{ position: 70 }]
  @UI.identification: [{ position: 70 }]
  @EndUserText.label: 'Days Taken'
  daystaken as DaysTaken,
  @UI.lineItem: [{ position: 80 }]
  @UI.identification: [{ position: 80 }]
  @UI.selectionField: [{ position: 80 }]
  @EndUserText.label: 'State'
  state as State,
  @UI.lineItem: [{ position: 90 }]
  @UI.identification: [{ position: 90 }]
  @EndUserText.label: 'Submitted At'
  submittedat as SubmittedAt,
  @UI.lineItem: [{ position: 100 }]
  @UI.identification: [{ position: 100 }]
  @EndUserText.label: 'Decided By'
  decidedby as DecidedBy,
  @UI.lineItem: [{ position: 110 }]
  @UI.identification: [{ position: 110 }]
  @EndUserText.label: 'Decided At'
  decidedat as DecidedAt,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  @UI.hidden: true
  changedat as ChangedAt,
  _Account
}
