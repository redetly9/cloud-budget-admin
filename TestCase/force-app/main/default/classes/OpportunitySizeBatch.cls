public class OpportunitySizeBatch implements Database.Batchable<SObject> {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id, Amount, Size__c FROM Opportunity');
    }

    public void execute(Database.BatchableContext bc, List<Opportunity> scope) {
        for (Opportunity opp : scope) {
            if (opp.Amount == null) {
                opp.Size__c = null;
            } else if (opp.Amount < 1000) {
                opp.Size__c = 'Small';
            } else if (opp.Amount > 100000) {
                opp.Size__c = 'Large';
            } else {
                opp.Size__c = 'Middle';
            }
        }
        update scope;
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('OpportunitySizeBatch completed.');
    }
}
