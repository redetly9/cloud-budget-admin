trigger OpportunitySizeTrigger on Opportunity (before insert, before update) {
    for (Opportunity opp : Trigger.new) {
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
}
