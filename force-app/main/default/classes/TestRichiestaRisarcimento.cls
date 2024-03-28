@isTest(SeeAllData=true)
private class TestRichiestaRisarcimento{

    static testMethod void insertRichiestaRisarcimento() {
                Account accountRecord = TestMethod_Data.createAccountNew('milano','00100','mi');
               insert accountRecord ;
     Z_Segnalazioni_Mercato__c sm = new Z_Segnalazioni_Mercato__c();
     sm.Z_MM_RagSoc__c = accountRecord.Id;
      sm.Z_MM_Prop__c= 'name test';
       sm.Z_MM_Indirizzo_Prop__c = 'via milano';
       sm.Z_MM_Tel_Prop__c = '02123456';
       sm.Z_MM_Email_Prop__c = 'email@email.it';
       sm.Z_MM_Cap_Prop__c = '00100';
       sm.Z_MM_Localita_Prop__c= 'milano';
       sm.Z_MM_ProvProp__c = 'mi';
       insert sm;


       
    Z_RichiestaRisarcimento__c richiesta= new Z_RichiestaRisarcimento__c();
    richiesta.Z_Stato__c = 'Bozza';
    richiesta.Z_Segn__c=sm.Id;
    richiesta.Z_DescrAccaduto__c ='desc';
    richiesta.Z_TotArtInst__c = 5;
    insert richiesta;
    }
 }