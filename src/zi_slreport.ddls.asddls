@EndUserText.label: 'Annual leave by status'
@AccessControl.authorizationCheck: #CHECK
define view entity ZI_SLReport as select from zsl_request
{
  @UI.lineItem: [{ position: 10 }]
  @UI.selectionField: [{ position: 10 }]
  key employee as Employee,
  @UI.lineItem: [{ position: 20 }]
  key manager as Manager,
  @UI.lineItem: [{ position: 30 }]
  @UI.selectionField: [{ position: 20 }]
  key leaveyear as LeaveYear,
  @UI.lineItem: [{ position: 40 }]
  key state as State,
  @UI.lineItem: [{ position: 50 }]
  @EndUserText.label: 'Requests'
  count(*) as RequestCount,
  @UI.lineItem: [{ position: 60 }]
  @EndUserText.label: 'Calendar days'
  sum( daystaken ) as TotalDays
}
group by employee, manager, leaveyear, state
