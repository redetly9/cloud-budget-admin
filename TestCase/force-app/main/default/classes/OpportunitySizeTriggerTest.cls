@IsTest
private class OpportunitySizeTriggerTest {

    @IsTest
    static void testInsertSmall() {
        Opportunity opp = new Opportunity(Name = 'Test Small', Amount = 500, StageName = 'Prospecting', CloseDate = Date.today());
        insert opp;

        opp = [SELECT Size__c FROM Opportunity WHERE Id = :opp.Id];
        System.assertEquals('Small', opp.Size__c, 'Amount < 1000 should be Small');
    }

    @IsTest
    static void testInsertMiddle() {
        Opportunity opp = new Opportunity(Name = 'Test Middle', Amount = 50000, StageName = 'Prospecting', CloseDate = Date.today());
        insert opp;

        opp = [SELECT Size__c FROM Opportunity WHERE Id = :opp.Id];
        System.assertEquals('Middle', opp.Size__c, 'Amount between 1000 and 100000 should be Middle');
    }

    @IsTest
    static void testInsertLarge() {
        Opportunity opp = new Opportunity(Name = 'Test Large', Amount = 150000, StageName = 'Prospecting', CloseDate = Date.today());
        insert opp;

        opp = [SELECT Size__c FROM Opportunity WHERE Id = :opp.Id];
        System.assertEquals('Large', opp.Size__c, 'Amount > 100000 should be Large');
    }

    @IsTest
    static void testUpdateChangesSize() {
        Opportunity opp = new Opportunity(Name = 'Test Update', Amount = 500, StageName = 'Prospecting', CloseDate = Date.today());
        insert opp;

        opp.Amount = 150000;
        update opp;

        opp = [SELECT Size__c FROM Opportunity WHERE Id = :opp.Id];
        System.assertEquals('Large', opp.Size__c, 'Updated amount > 100000 should be Large');
    }

    @IsTest
    static void testNullAmount() {
        Opportunity opp = new Opportunity(Name = 'Test Null', Amount = null, StageName = 'Prospecting', CloseDate = Date.today());
        insert opp;

        opp = [SELECT Size__c FROM Opportunity WHERE Id = :opp.Id];
        System.assertEquals(null, opp.Size__c, 'Null amount should have null Size');
    }
}
