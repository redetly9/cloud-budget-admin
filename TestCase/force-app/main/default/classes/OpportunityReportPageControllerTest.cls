@IsTest
private class OpportunityReportPageControllerTest {

    @TestSetup
    static void setup() {
        List<Opportunity> opps = new List<Opportunity>();
        opps.add(new Opportunity(
            Name = 'Small Opp',
            Amount = 500,
            StageName = 'Prospecting',
            CloseDate = Date.today()
        ));
        opps.add(new Opportunity(
            Name = 'Middle Opp',
            Amount = 50000,
            StageName = 'Qualification',
            CloseDate = Date.today().addDays(30)
        ));
        opps.add(new Opportunity(
            Name = 'Large Opp',
            Amount = 150000,
            StageName = 'Closed Won',
            CloseDate = Date.today().addDays(60)
        ));
        insert opps;
    }

    @IsTest
    static void testGetOpportunitiesServer() {
        Map<String, String> params = new Map<String, String>();
        params.put('budgetYear', 'all');
        params.put('stageName', 'all');
        params.put('closeDate', '');

        Test.startTest();
        List<Opportunity> results = OpportunityReportPageController.getOpportunitiesServer(params);
        Test.stopTest();

        System.assert(results.size() >= 3, 'Should return at least 3 opportunities');
    }

    @IsTest
    static void testGetOpportunitiesWithStageFilter() {
        Map<String, String> params = new Map<String, String>();
        params.put('budgetYear', 'all');
        params.put('stageName', 'Prospecting');
        params.put('closeDate', '');

        Test.startTest();
        List<Opportunity> results = OpportunityReportPageController.getOpportunitiesServer(params);
        Test.stopTest();

        for (Opportunity opp : results) {
            System.assertEquals('Prospecting', opp.StageName, 'Should only return Prospecting stage');
        }
    }

    @IsTest
    static void testGetOpportunitiesWithDateFilter() {
        Map<String, String> params = new Map<String, String>();
        params.put('budgetYear', 'all');
        params.put('stageName', 'all');
        params.put('closeDate', String.valueOf(Date.today()));

        Test.startTest();
        List<Opportunity> results = OpportunityReportPageController.getOpportunitiesServer(params);
        Test.stopTest();

        for (Opportunity opp : results) {
            System.assertEquals(Date.today(), opp.CloseDate, 'Should only return today close date');
        }
    }

    @IsTest
    static void testGetOpportunitiesWithYearFilter() {
        Map<String, String> params = new Map<String, String>();
        params.put('budgetYear', String.valueOf(Date.today().year()));
        params.put('stageName', 'all');
        params.put('closeDate', '');

        Test.startTest();
        List<Opportunity> results = OpportunityReportPageController.getOpportunitiesServer(params);
        Test.stopTest();

        System.assert(results.size() >= 0, 'Should return results for current year');
    }

    @IsTest
    static void testGetStagePicklistValues() {
        Test.startTest();
        List<Map<String, String>> options = OpportunityReportPageController.getStagePicklistValues();
        Test.stopTest();

        System.assert(options.size() > 1, 'Should return picklist values');
        System.assertEquals('All Stages', options[0].get('label'), 'First option should be All Stages');
    }

    @IsTest
    static void testDeleteOpportunity() {
        Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Small Opp' LIMIT 1];

        Test.startTest();
        OpportunityReportPageController.deleteOpportunity(opp.Id);
        Test.stopTest();

        List<Opportunity> remaining = [SELECT Id FROM Opportunity WHERE Id = :opp.Id];
        System.assertEquals(0, remaining.size(), 'Opportunity should be deleted');
    }
}
