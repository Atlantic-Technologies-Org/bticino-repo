@isTest
public class TEST_ClientiCoinvoltiHandler {
    /*
    static testMethod void test00() {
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
        insert acc;

        Account acc1 = new Account();
        acc1.Z_Stato_Fatt__c = true;
        acc1.Name = 'x';
        acc1.Z_Partita_IVA__c = '00182541006';
        acc1.Z_Codice_Fiscale__c = '';
        acc1.BillingStreet = 'VIA test 27';
        acc1.BillingCity = 'ROMA';
        acc1.BillingPostalCode = '00100';
        acc1.BillingState = 'RM';
        acc1.BillingCountry = 'IT';
        acc1.Z_CAP_Sede_Legale__c = '00100';
        acc1.Z_Localita_sede_legale__c = 'ROMA';
        acc1.Z_Provincia_sede_legale__c = 'RM';
        acc1.BillingCountry = 'IT';
        acc1.Z_Macrocategoria__c = 'ST';
        insert acc1;

        User us = [SELECT Z_Dimissionario__c FROM User WHERE Id =:UserInfo.getUserId()];
        us.Z_Dimissionario__c = true;
        update us;

        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
        insert prg;

        Z_Clienti_Coinvolti__c cliente1 = new Z_Clienti_Coinvolti__c();
        cliente1.Z_Account__c = acc1.Id;
        cliente1.Z_Ruolo_Cliente__c  = 'Altro';
        cliente1.Z_Progetto__c  = prg.Id;
        insert cliente1;
    }
    */
    static testMethod void test01() {

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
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
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        insert acc;

        Account acc1 = new Account();
        acc1.Z_Stato_Fatt__c = true;
        acc1.Name = 'x';
        acc1.Z_Partita_IVA__c = '00182541006';
        acc1.Z_Codice_Fiscale__c = '';
        acc1.BillingStreet = 'VIA test 27';
        acc1.BillingCity = 'ROMA';
        acc1.BillingPostalCode = '00100';
        acc1.BillingState = 'RM';
        acc1.BillingCountry = 'IT';
        acc1.Z_CAP_Sede_Legale__c = '00100';
        acc1.Z_Localita_sede_legale__c = 'ROMA';
        acc1.Z_Provincia_sede_legale__c = 'RM';
        acc1.BillingCountry = 'IT';
        acc1.Z_Macrocategoria__c = 'ST';
        acc1.Z_Descrizione_Nazione__c = nazione.Id;
        insert acc1;

        Account acc2 = new Account();
        acc2.Z_Stato_Fatt__c = true;
        acc2.Name = 'y';
        acc2.Z_Partita_IVA__c = '00182541007';
        acc2.Z_Codice_Fiscale__c = '';
        acc2.BillingStreet = 'VIA ciao 27';
        acc2.BillingCity = 'MILANO';
        acc2.BillingPostalCode = '20100';
        acc2.BillingState = 'MI';
        acc2.BillingCountry = 'IT';
        acc2.Z_CAP_Sede_Legale__c = '20100';
        acc2.Z_Localita_sede_legale__c = 'MILANO';
        acc2.Z_Provincia_sede_legale__c = 'MI';
        acc2.BillingCountry = 'IT';
        acc2.Z_Macrocategoria__c = 'ST';
        insert acc2;

        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
        prg.Z_Nazione__c= 'IT';
        insert prg;
        Test.startTest();
        Z_Clienti_Coinvolti__c cliente = new Z_Clienti_Coinvolti__c();
        cliente.Z_Account__c = acc1.Id;
        cliente.Z_Ruolo_Cliente__c  = 'Altro';
        cliente.Z_Progetto__c  = prg.Id;

        insert cliente;

        /*User us = [SELECT Z_Dimissionario__c FROM User WHERE Id =:UserInfo.getUserId()];
        us.Z_Dimissionario__c = true;
        update us;*/

        cliente.Z_Ruolo_Cliente__c = 'Installatore';
        cliente.Fase_Ruolo__c='Aggiudicatario';
        update cliente;

        prg.TrimestreUltimoOrdine__c = 'Q4 - 2020';
        update prg;

        cliente.Fase_Ruolo__c='In gara';
        update cliente;
        Test.stopTest();
        //Z_Account__c
    }
}