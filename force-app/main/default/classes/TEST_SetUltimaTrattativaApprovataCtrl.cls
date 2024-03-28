/**
 * Created by Mattia on 17/03/2021.
 */

@IsTest
private class TEST_SetUltimaTrattativaApprovataCtrl {
    @IsTest
    static void testBehavior() {
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Utility__c ut = new Utility__c();
        ut.Name ='Test';
        ut.ProfiliAbilitatiBloccoCreazioneTrat__c='test';
        insert ut;
        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;
        accgg.Z_Stato_Fatt__c = true;
        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'MIlano';
        accgg.Z_Provincia_sede_legale__c = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accgg;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = false;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;


        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;
        SetUltimaTrattativaApprovataController.setUltimaTrattativa(opp.Id);
        ut.ProfiliAbilitatiBloccoCreazioneTrat__c='System Administrator;Amministratore del sistema;';
        update ut;
        SetUltimaTrattativaApprovataController.setUltimaTrattativa(opp.Id);

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Opportunita__c = opp.Id;
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.GG_Punto_Vendita__c=accgg.Id;
        tratt.Sede_Invio_MO_NC__c=accgg.Id;
        tratt.RecordTypeId=listRt[0].Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        tratt.Data_Approvazione__c = dtTo;
        insert tratt;

        SetUltimaTrattativaApprovataController.setUltimaTrattativa(opp.Id);
        test.startTest();
        opp.DataUltimoOrdine__c=system.today();
        update opp;

        SetUltimaTrattativaApprovataController.setUltimaTrattativa(opp.Id);
        SetUltimaTrattativaApprovataController.setUltimaTrattativa(opp.Id);
        test.stopTest();
    }
}