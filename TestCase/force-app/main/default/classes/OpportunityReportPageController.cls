public with sharing class OpportunityReportPageController {

    @AuraEnabled
    public static List<Opportunity> getOpportunitiesServer(Map<String, String> params) {
        String budgetYear = params.get('budgetYear');
        String stageName = params.get('stageName');
        String closeDateStr = params.get('closeDate');
        Date closeDate = !String.isEmpty(closeDateStr) ? Date.valueOf(closeDateStr) : null;

        String s = 'SELECT Id, Name, FiscalYear, Amount, StageName, Description, CloseDate, Size__c ';
        String f = ' FROM Opportunity';
        String w = ' WHERE Id != NULL ';
        String o = ' ORDER BY Name ';

        if (!String.isEmpty(budgetYear) && budgetYear != 'all') {
            w += ' AND FiscalYear = ' + Integer.valueOf(budgetYear) + ' ';
        }
        if (!String.isEmpty(stageName) && stageName != 'all') {
            w += ' AND StageName = :stageName ';
        }
        if (closeDate != null) {
            w += ' AND CloseDate = :closeDate ';
        }

        return Database.query(s + f + w + o);
    }

    @AuraEnabled
    public static List<Map<String, String>> getStagePicklistValues() {
        List<Map<String, String>> options = new List<Map<String, String>>();
        Map<String, String> allOption = new Map<String, String>();
        allOption.put('label', 'All Stages');
        allOption.put('value', 'all');
        options.add(allOption);

        Schema.DescribeFieldResult fieldResult = Opportunity.StageName.getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
            if (entry.isActive()) {
                Map<String, String> option = new Map<String, String>();
                option.put('label', entry.getLabel());
                option.put('value', entry.getValue());
                options.add(option);
            }
        }
        return options;
    }

    @AuraEnabled
    public static void deleteOpportunity(Id opportunityId) {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Id = :opportunityId WITH SECURITY_ENFORCED LIMIT 1];
        delete opp;
    }
}
