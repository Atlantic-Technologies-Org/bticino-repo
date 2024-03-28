@isTest
public class TEST_BS_ClonaDestinazioneController {
    @isTest
    public static void Test01(){
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 1;
        insert co;
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Account acc = new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test';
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
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';       
        insert acc;
        Z_Destinazioni_Merce__c dest = new Z_Destinazioni_Merce__c();
        dest.Account__c = acc.Id;
        dest.Z_DM_Indirizzo__c='Test';
        dest.Z_DM_Ragione_Sociale__c='Test';
        insert dest;
        List<String> destIdList = new List<String>();
        destIdList.add(dest.Id);
        BS_ClonaDestinazioneController.getListDestMerce(acc.Id);
        BS_ClonaDestinazioneController.clonaDestinazioni(destIdList);
        
    }
}