@isTest
public class TEST_Evento {
    @isTest
    public static void test01(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;


        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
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
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        insert acc;

        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
        prg.Z_Nazione__c= 'IT';
        insert prg;

        Opportunity opty = new Opportunity();
        opty.Name='Test';
        opty.AccountId=acc.id;
        opty.stageName='Qualifica';
        opty.CloseDate=date.today().addDays(10);
        opty.Z_Tipo_Negoziazione__c=Cost.NEGOZIAZIONE_07;
        opty.Z_Canale__c=Cost.CANALE_SELLOUT;
        opty.Cantiere_provincia__c= 'RM';
        opty.Cantiere_citta__c= 'Roma';
        opty.Cantiere_Nazione__c= 'IT';
        //opty.Mercato__c = 'INDUSTRIALE';
        opty.Z_Settmerc__c='AUTOMAZIONE';
        //opty.Categoria_Progetto__c = 'QUADRI/AUTOMAZIONE';
        opty.Stato__c = 'Vendita';
        insert opty;


        Event evt0 = new Event();
        //evt.Subject = 'Chiamata';
        evt0.Z_EvtType__c = 'Visita';
        evt0.WhatId = opty.Id;
        evt0.DurationInMinutes = 60;
        evt0.ActivityDateTime = datetime.now();
        insert evt0;

        Event evt1 = new Event();
        //evt.Subject = 'Chiamata';
        evt1.Z_EvtType__c = 'Visita';
        evt1.WhatId = prg.Id;
        evt1.DurationInMinutes = 60;
        evt1.ActivityDateTime = datetime.now();
        evt1.Z_CAP__c = '20092';
        evt1.Z_Via__c = 'test_Via';
        evt1.Z_Localit__c = 'Cinisello Balsamo';
        evt1.Z_nazione__c = 'Italia';
        evt1.Z_CliProvincia__c = 'Milano';
        insert evt1;

        Event evt2 = new Event();
        //evt.Subject = 'Chiamata';
        evt2.Z_EvtType__c = 'Visita';
        evt2.WhatId = acc.Id;
        evt2.DurationInMinutes = 60;
        evt2.ActivityDateTime = datetime.now();
        insert evt2;

        Event evt3 = new Event();
        evt3.Z_EvtType__c = 'Visita';
        evt3.DurationInMinutes = 60;
        evt3.ActivityDateTime = datetime.now();
        insert evt3;
    }
}