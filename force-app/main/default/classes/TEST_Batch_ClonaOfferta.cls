@isTest
public class TEST_Batch_ClonaOfferta {
    
    public static TestMethod void Batch_ClonaOfferta(){

        //Opportunity opp = new Opportunity();
        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;

        Z_Offerta__c off1 = new Z_Offerta__c();
        off1.Name = 'Test';
        off1.Opportunity__c = opp.Id;
        insert off1;
        
        Email__c emCS = new Email__c();
        emCS.Name='Test';
        emCS.MailRevOffProdKO__c='TestKO';
        emCS.MailRevOffProdOK__c='TestOK';
        insert emCS;

        
        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Z_Offerta__c = off1.Id;
        insert gruppo;

        Test.startTest();
        Database.executeBatch(new Batch_ClonaOfferta(new Map<Id, String>{off1.Id => 'Test'}),1);
        Test.stopTest();
    }
}