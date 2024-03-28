@isTest
public class Test_BS_AccordoStudio_Controller {
    static testMethod void test01() {
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 1;
        insert co;
        
        Z_Nazione__c naz = new Z_Nazione__c();
        naz.Z_Codice__c ='IT';
        insert naz;
        
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
		/*
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Z_Nazione__c = 'IT';
        insert prg;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
         */
        Account acc = new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
		acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c='ST';
        acc.Z_Descrizione_Nazione__c = naz.Id;
        acc.OwnerId = UserInfo.getUserId();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        insert acc;
        
		List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
        prg.Z_Nazione__c = 'IT';
        insert prg;         
 
        Z_Accordo_Studio__c acs = new Z_Accordo_Studio__c();
        acs.Z_Progetto__c = prg.id;
        acs.Z_Studio__c = acc.id;
        acs.Z_Percentuale_std__c = '3';  
        acs.Z_Corr_Max_Er__c = 200;
        acs.Z_Stato__c = 'Bozza';
        acs.Z_Data_Accordo__c = Date.today();
        insert acs;
            
        Test.startTest();
        BS_AccordoStudio_Controller.retrieveAccordo(acs.id);
        BS_AccordoStudio_Controller.retrieveStampaPermission();
        BS_AccordoStudio_Controller.retrieveCreaSchedaPermission();
        Test.stopTest();
        
    }
}