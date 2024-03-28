@isTest
private class Test_BS_OverrideNewTrattativa {
    static testMethod void BS_OverrideNewTrattativaAllMethods() {

        String OBJ_NAME = 'Trattativa__c';
        String CTRL_FIELD_NAME = 'Tipo_Trattativa__c';
        String DEP_FIELD_NAME = 'Motivo_Spesa__c';
        String CTRL_SELECTED_VALUE = '10';

        BS_OverrideNewTrattativa.dependentPicklistTrattativa('isNewOverride');
        BS_OverrideNewTrattativa.dependentPicklistTrattativa('isGlobalButton');
        BS_OverrideNewTrattativa.dependentPicklistTrattativa('aa');

        BS_OverrideNewTrattativa.calcolaMotivoSpesa(OBJ_NAME, CTRL_FIELD_NAME, DEP_FIELD_NAME, CTRL_SELECTED_VALUE);
        RecordType rtId = BS_OverrideNewTrattativa.recuperaRecordtypeBozza();

        Date periodoDal = Date.today();
        Date periodoAl = periodoDal.addDays(2);

        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;
        Account acc1 = new Account();
        acc1.Z_Da_Prospect__c = true;
        acc1.Z_Codice_Servizi__c = '12345';
        acc1.Z_Descrizione_Nazione__c = nazione.Id;
        acc1.Z_Stato_Fatt__c = true;
        acc1.Name = 'b';
        acc1.Z_Partita_IVA__c = '10991860155';
        acc1.Z_Codice_Fiscale__c = 'GGLLRT84E13M089P';
        acc1.BillingStreet = 'VIA PROVA 27';
        acc1.BillingCity = 'VARESE';
        acc1.BillingPostalCode = '21100';
        acc1.BillingState = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_CAP_Sede_Legale__c = '21019';
        acc1.Z_Localita_sede_legale__c = 'VARESE';
        acc1.Z_Provincia_sede_legale__c = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_Macrocategoria__c = 'ST';
        acc1.Z_Stato_Fatt__c = false;
        acc1.Z_MacroCat__c = 'GG';
        acc1.Z_Sede_Principale__c = true;
        acc1.Z_IDCliente__c = '001-01';
        acc1.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc1.sede_invio_NC__c = true;//BICSWITCHON
        acc1.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc1;
        Trattativa__c trattativa = new Trattativa__c();
        trattativa.Tipo_Trattativa__c = '06';
        trattativa.Modalita_Recupero__c = 'MR01';
        trattativa.Motivo_Spesa__c = '07';
        trattativa.Canale__c = 'Sell out';
        trattativa.RecordTypeId = rtId.Id;
        trattativa.Famiglia_Articolo__c = 'Famiglia';
        trattativa.Descrizione__c = 'Questa non è una trattativa';
        trattativa.Cliente__c = acc.Id;
        trattativa.Periodo_Dal__c = periodoDal;
        trattativa.Periodo_Al__c = periodoAl;
        trattativa.GG_Punto_Vendita__c = acc1.Id;
        trattativa.Sede_Invio_MO_NC__c = acc1.Id;

        BS_OverrideNewTrattativa.salvaTrattativa(trattativa);
        BS_OverrideNewTrattativa.recuperaRecordtypeSpeedOpty();

        Account acc2 = TestMethod_Data.createAccount();
        acc2.Z_MacroCat__c = 'GG';
        acc2.Z_Stato_Fatt__c = false;
        acc2.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc2.sede_invio_NC__c = true;//BICSWITCHON
        acc2.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc2;
        BS_OverrideNewTrattativa.verifyIsGG(acc2.Id, '08');
        BS_OverrideNewTrattativa.isGGAccount(acc2.Id);


        BS_OverrideNewTrattativa.recuperaAccount(acc.Id);

        Opportunity opp = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');

        BS_OverrideNewTrattativa.salvaOpty(opp);

        acc2.Z_Stato_Fatt__c = true;
        update acc2;
        BS_OverrideNewTrattativa.returnUser();//BICSWITCHON
        BS_OverrideNewTrattativa.ggObbligatorio(acc2.Id,'MR01');//BICSWITCHON
        BS_OverrideNewTrattativa.sedeInvio(acc2.Id,'MR01');//BICSWITCHON


    }
}