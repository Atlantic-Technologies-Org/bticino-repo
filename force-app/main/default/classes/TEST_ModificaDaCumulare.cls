/**
 * Created by Mattia on 05/01/2021.
 */

@IsTest
private class TEST_ModificaDaCumulare {
    @IsTest
    static void testBehavior() {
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
        acc.Z_Descrizione_Nazione__c = nazione.Id;

        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
        acc.Z_Codice_Fiscale__c = '05042160969';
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
        acc.Z_Stato_Fatt__c = false;
        acc.Z_MacroCat__c='GG';

        acc.Z_Sede_Principale__c=true;
        acc.Z_IDCliente__c = '001-01';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '06';
        tratt.Modalita_Recupero__c='MR04';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.Sede_Invio_MO_NC__c=acc.Id;
        tratt.RecordTypeId=listRt[0].Id;
        tratt.Fatturato_Completato__c = true;
        tratt.Da_cumulare__c = true;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;
        Approval.ProcessSubmitRequest req1 = new Approval.ProcessSubmitRequest();
        req1.setObjectId(tratt.Id);
        Approval.ProcessResult result = Approval.process(req1);

        System.debug(' test APP ' + result );
        Test.startTest();
        tratt.Approvazione_scostamento__c = 'In corso';
        tratt.Approvatore_1__c = UserInfo.getUserId();
        tratt.Ruolo_Approv1__c = 'COO';
        update tratt;
        Approval.ProcessSubmitRequest req2 = new Approval.ProcessSubmitRequest();
        req2.setObjectId(tratt.Id);
        Approval.ProcessResult result2 = Approval.process(req2);
        System.debug(' test APP ' + result2 );
        List<ProcessInstanceWorkitem> piw = [SELECT id,ProcessInstance.TargetObjectId, ActorId, ProcessInstance.ProcessDefinition.DeveloperName FROM ProcessInstanceWorkitem ];
        System.debug(' test APP ' + piw );

        ModificaDaCumulare.verifyTrattativa(piw[0].Id);
        ModificaDaCumulare.saveTrattiva(tratt);

        Test.stopTest();
    }

    @IsTest
    static void testBehavior2() {
        Utility__c util = new Utility__c();
        util.ProfiliAbilitatiDaCumulare__c = 'Amministratore del sistema';
        insert util;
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
        acc.Z_Descrizione_Nazione__c = nazione.Id;

        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
        acc.Z_Codice_Fiscale__c = '05042160969';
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
        acc.Z_Stato_Fatt__c = false;
        acc.Z_MacroCat__c='GG';

        acc.Z_Sede_Principale__c=true;
        acc.Z_IDCliente__c = '001-01';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '05';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '06';
        tratt.Modalita_Recupero__c='MR01';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.Sede_Invio_MO_NC__c=acc.Id;
        tratt.RecordTypeId=listRt[0].Id;
        tratt.Fatturato_Completato__c = true;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;

        ModificaDaCumulare.verifyTrattativa(tratt.Id);
        ModificaDaCumulare.saveTrattiva(tratt);

    }
}