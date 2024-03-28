@isTest
public class TEST_BS_ViewFile {
    
    public static testmethod void test_getFile(){
         Opportunity opp = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');
        insert opp; 
        
        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        //off.Z_Stato__c='In Lavorazione';
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Z_Listino__c = null;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Opportunity__c = opp.Id;
        insert off;
        
        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = opp.AccountId;
        prg.Z_Nazione__c = 'IT';
        insert prg;
        
        
        ContentNote nt = new ContentNote();
        nt.Title = 'Test';
        nt.Content = Blob.valueOf('Test');
        insert nt;
        
        ContentDocument cd=[select id from ContentDocument where id=:nt.Id];
        
        ContentDocumentLink cdl=new ContentDocumentLink();
        cdl.ContentDocumentId=cd.id;
        cdl.LinkedEntityId=prg.Id;
        cdl.ShareType='V';
        cdl.Visibility='AllUsers';
        insert cdl;

        
        Test.startTest();
        BS_ViewFile_PrevSistema.getFile(opp.Id);
        Test.stopTest();
    }
    
}