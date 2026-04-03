@IsTest
private class OpportunitySizeBatchTest {

    @TestSetup
    static void setup() {
        List<Opportunity> opps = new List<Opportunity>();
        opps.add(new Opportunity(Name = 'Small', Amount = 500, StageName = 'Prospecting', CloseDate = Date.today()));
        opps.add(new Opportunity(Name = 'Middle', Amount = 50000, StageName = 'Prospecting', CloseDate = Date.today()));
        opps.add(new Opportunity(Name = 'Large', Amount = 150000, StageName = 'Prospecting', CloseDate = Date.today()));
        insert opps;
    }

    @IsTest
    static void testBatch() {
        Test.startTest();
        Database.executeBatch(new OpportunitySizeBatch(), 200);
        Test.stopTest();

        Opportunity small = [SELECT Size__c FROM Opportunity WHERE Name = 'Small'];
        Opportunity middle = [SELECT Size__c FROM Opportunity WHERE Name = 'Middle'];
        Opportunity large = [SELECT Size__c FROM Opportunity WHERE Name = 'Large'];

        System.assertEquals('Small', small.Size__c, 'Amount 500 should be Small');
        System.assertEquals('Middle', middle.Size__c, 'Amount 50000 should be Middle');
        System.assertEquals('Large', large.Size__c, 'Amount 150000 should be Large');
    }
}
