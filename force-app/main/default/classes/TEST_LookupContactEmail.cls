@isTest
public class TEST_LookupContactEmail {
    @isTest
    public static void Test01(){
        Z_Nazione__c naz = new Z_Nazione__c();
        naz.Z_Codice__c ='IT';
		insert naz;
        
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 1;
        insert co;
        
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
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_Descrizione_Nazione__c = naz.Id;
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        insert acc;

        LookupContactEmail controller = new LookupContactEmail();
        controller.currentAddrStr='Test';
        controller.populateContacts();
        controller.putSelectedInAddr();
        controller.accId = acc.Id;
        controller.populateContacts();
		        
    }

}