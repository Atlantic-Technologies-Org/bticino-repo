@isTest
private class Test_RigheMDN {

    //31/08/2010:ABorsani:rigenerato metodo di test
    //BICSWITCHON 24/07/2020
   /* private static testmethod void Test_CheckRigaMDN()
    {
        //Creazione di una riga MDN senza inserirla
        Z_Righe_MDN__c riga = new Z_Righe_MDN__c();
        Test.startTest();
        *//*Per coprire la riga con operatore ternario (<condizione>? vero: falso),
è necessario simulare tutti i casi *//*
        
        //Chiamo il costruttore per la trattativa 07
        CheckRigaMDN check = new CheckRigaMDN(riga,Cost.NEGOZIAZIONE_07);
        
        //Chiamo il costruttore per la trattativa 08
        check = new CheckRigaMDN(riga,Cost.NEGOZIAZIONE_08);
        Test.stopTest();
    }*//*Dario Buitta 2023-09-22 Pulizia
    private static testMethod void Test_CheckRigaMDN(){
        CheckRigaMDN check = new CheckRigaMDN();
    }*/
    
    public static testmethod void test_Pulizia_Righe_MDN()
    {

            Z_Nazione__c nazione = new Z_Nazione__c();
            nazione.Z_Codice__c = 'IT';
            insert nazione;
            Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
            co.Z_Oggetto__c =  'Cliente';
            co.Z_Ultimo_Utilizzato__c = 23;
            insert co;

        List<Account> accList = new List<Account>();
            Account acc = new Account();
            acc.Z_Da_Prospect__c = true;
            acc.Z_Codice_Servizi__c= '12345';
            acc.Z_Descrizione_Nazione__c = nazione.Id;

            acc.Name = 'b';
            acc.Z_Partita_IVA__c = '11390840152';
            acc.Z_Codice_Fiscale__c = '11390840152';
            acc.BillingStreet = 'VIA PROVA 27';
            acc.BillingCity = 'VARESE';
            acc.BillingPostalCode = '21100';
            acc.BillingState = 'VA';
            acc.BillingCountry = 'IT';
            acc.Z_Stato_Fatt__c = false;
            acc.Z_CAP_Sede_Legale__c = '21019';
            acc.Z_Localita_sede_legale__c = 'VARESE';
            acc.Z_Provincia_sede_legale__c = 'VA';
            acc.BillingCountry = 'IT';
            acc.Z_Macrocategoria__c = 'ST';
        accList.add(acc);

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;
        accgg.Z_Stato_Fatt__c = false;
        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '11390840152';
        accgg.Z_Codice_Fiscale__c = '11390840152';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'MIlano';
        accgg.Z_Provincia_sede_legale__c = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'GG';
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accList.add(accgg);
        insert accList;

        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);




        List<Trattativa__c> tratList = new List<Trattativa__c>();
                List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
            Trattativa__c opp1 = new Trattativa__c();
            opp1.Fase__c = '03';
            opp1.Famiglia_Articolo__c='Famiglia';
            opp1.Tipo_Trattativa__c = '05';
            opp1.Modalita_Recupero__c='MR02';
            opp1.Canale__c='Sell out';
            opp1.Descrizione__c='Test';
            opp1.Cliente__c=acc.Id;
            opp1.Motivo_Spesa__c='21';
            opp1.Anno_Dal__c='2019';
            opp1.Anno_Al__c='2020';
            opp1.Mese_Al__c='11';
            opp1.Mese_Dal__c='11';
            opp1.RecordTypeId=listRt[0].Id;
        opp1.GG_Punto_Vendita__c=accgg.Id;
        opp1.Sede_Invio_MO_NC__c=accgg.Id;
        opp1.Periodo_Dal__c			= dtFrom;
        opp1.Periodo_Al__c			= dtTo;
        tratList.add(opp1);

        Trattativa__c tratt2 = new Trattativa__c();
        tratt2.Fase__c = '03';
        tratt2.Famiglia_Articolo__c='Articolo';
        tratt2.Tipo_Trattativa__c = '04';
        tratt2.Modalita_Recupero__c='MR01';
        tratt2.Canale__c='Sell In';
        tratt2.Descrizione__c='Test';
        tratt2.Cliente__c=acc.Id;
        tratt2.Motivo_Spesa__c='25';
        tratt2.Anno_Dal__c='2019';
        tratt2.Anno_Al__c='2020';
        tratt2.Mese_Al__c='11';
        tratt2.Mese_Dal__c='11';
        tratt2.RecordTypeId=listRt[0].Id;
        tratt2.GG_Punto_Vendita__c=accgg.Id;
        tratt2.Sede_Invio_MO_NC__c=accgg.Id;

        tratt2.Periodo_Dal__c			= dtFrom;
        tratt2.Periodo_Al__c			= dtTo;
        tratList.add(tratt2);
            insert tratList;

            Product2 macrofamiglia = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_confezione__c, Z_Costo_produzione__c, Z_Sottogruppo__c, Z_Gruppo__c,
                                      Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c,
                                      Z_QtaMinAcq__c, Z_CostoPDB__c
                                      From Product2
                                      Where RecordTypeId=:Cost.RECORD_TYPE_MACROFAMIGLIA LIMIT 1];

            Product2 squadra = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_confezione__c, Z_Costo_produzione__c, Z_Sottogruppo__c, Z_Gruppo__c,
                                Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c,
                                Z_QtaMinAcq__c, Z_CostoPDB__c
                                From Product2
                                Where RecordTypeId=:Cost.RECORD_TYPE_SQUADRA and Z_Macrofamiglia__c<>:macrofamiglia.Id
                                LIMIT 1];

            Product2 gruppo = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_confezione__c, Z_Costo_produzione__c, Z_Sottogruppo__c, Z_Gruppo__c,
                               Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c,
                               Z_QtaMinAcq__c, Z_CostoPDB__c
                               From Product2
                               Where RecordTypeId=:Cost.RECORD_TYPE_GRUPPO and Z_Squadra__c<>:squadra.Id LIMIT 1];

            Product2 sottogruppo = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_confezione__c, Z_Costo_produzione__c, Z_Sottogruppo__c, Z_Gruppo__c,
                                    Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c,
                                    Z_QtaMinAcq__c, Z_CostoPDB__c
                                    From Product2
                                    Where RecordTypeId=:Cost.RECORD_TYPE_SOTTOGRUPPO and Z_Gruppo__c<>:gruppo.Id LIMIT 1];
/*
            Database.Insert(RigheMDN_Manager.createRigaMDN(macrofamiglia, opp1),false);
            Database.Insert(RigheMDN_Manager.createRigaMDN(squadra, opp1),false);
            Database.Insert(RigheMDN_Manager.createRigaMDN(gruppo, opp1),false);
            Database.Insert(RigheMDN_Manager.createRigaMDN(sottogruppo, opp1),false);

            Product2 macrofamiglia2 = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_confezione__c, Z_Costo_produzione__c, Z_Sottogruppo__c, Z_Gruppo__c,
                                       Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c,
                                       Z_QtaMinAcq__c, Z_CostoPDB__c
                                       From Product2
                                       Where RecordTypeId=:Cost.RECORD_TYPE_MACROFAMIGLIA
                                       LIMIT 1];

            Product2 squadra2 = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_confezione__c, Z_Costo_produzione__c, Z_Sottogruppo__c, Z_Gruppo__c,
                                 Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c,
                                 Z_QtaMinAcq__c, Z_CostoPDB__c
                                 From Product2
                                 Where RecordTypeId=:Cost.RECORD_TYPE_SQUADRA and
                                 Z_Macrofamiglia__c<>:macrofamiglia.Id
                                 LIMIT 1];

            Product2 gruppo2 = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_confezione__c, Z_Costo_produzione__c, Z_Sottogruppo__c, Z_Gruppo__c,
                                Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c,
                                Z_QtaMinAcq__c, Z_CostoPDB__c
                                From Product2
                                Where RecordTypeId=:Cost.RECORD_TYPE_GRUPPO and Z_Squadra__c<>:squadra.Id
                                LIMIT 1];

            Product2 sottogruppo2 = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_confezione__c, Z_Costo_produzione__c, Z_Sottogruppo__c, Z_Gruppo__c,
                                     Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c,
                                     Z_QtaMinAcq__c, Z_CostoPDB__c
                                     From Product2 p
                                     Where RecordTypeId=:Cost.RECORD_TYPE_SOTTOGRUPPO and Z_Gruppo__c<>:gruppo.Id
                                     LIMIT 1];*/
        Test.startTest();
           // Database.Insert(RigheMDN_Manager.createRigaMDN(macrofamiglia, opp1),false);
        List<Z_Righe_MDN__c> righelist = new List<Z_Righe_MDN__c>();
            Z_Righe_MDN__c myRiga = RigheMDN_Manager.createRigaMDN(macrofamiglia, opp1);
        righelist.add(myRiga);


        Z_Righe_MDN__c myRiga1 = RigheMDN_Manager.createRigaMDN(macrofamiglia, tratt2);
        myRiga1.CreataDaClone__c = true;
        righelist.add(myRiga1);
        insert righelist;

        Set<Id> processaRigheMdnIdSet = new  Set<Id>();
        processaRigheMdnIdSet.add(righelist[0].id);
        Set<Id> productIdSet = new  Set<Id>();
        productIdSet.add(righelist[0].Z_Prodotto__c);
        RigheMDN.calcolaScontoGG(processaRigheMdnIdSet, productIdSet);

        List<Z_Righe_MDN__c> righelisttoupdate = new List<Z_Righe_MDN__c>();
            myRiga.Z_Sconto_Base__c =10;
            myRiga.Z_Contributo__c = 10;
        righelisttoupdate.add(myRiga);


            myRiga1.Z_Sconto_Base__c = 10;
            myRiga1.Z_Contributo__c = 10;
        righelisttoupdate.add(myRiga1);

        VariabiliStatiche.mdnFatturatiValorizzatiInInsert= new List<Id>();//BICSWITCHON

        update righelisttoupdate;



        RigheMDN.deleteRighe(righelisttoupdate);
            Test.stopTest();


    }

    public static testmethod void test_righeMDN()
    {

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        List<Account> accList = new List<Account>();
        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;

        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '11390840152';
        acc.Z_Codice_Fiscale__c = '11390840152';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Stato_Fatt__c = false;
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        accList.add(acc);

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;
        accgg.Z_Stato_Fatt__c = false;
        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '11390840152';
        accgg.Z_Codice_Fiscale__c = '11390840152';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'MIlano';
        accgg.Z_Provincia_sede_legale__c = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'GG';
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accList.add(accgg);
        insert accList;

        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);




        List<Trattativa__c> tratList = new List<Trattativa__c>();
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c opp1 = new Trattativa__c();
        opp1.Fase__c = '03';
        opp1.Famiglia_Articolo__c='Famiglia';
        opp1.Tipo_Trattativa__c = '01';
        opp1.Modalita_Recupero__c='MR02';
        opp1.Canale__c='Sell out';
        opp1.Descrizione__c='Test';
        opp1.Cliente__c=acc.Id;
        opp1.Motivo_Spesa__c='21';
        opp1.Anno_Dal__c='2019';
        opp1.Anno_Al__c='2020';
        opp1.Mese_Al__c='11';
        opp1.Mese_Dal__c='11';
        opp1.RecordTypeId=listRt[0].Id;
        opp1.GG_Punto_Vendita__c=accgg.Id;
        opp1.Sede_Invio_MO_NC__c=accgg.Id;
        opp1.Periodo_Dal__c			= dtFrom;
        opp1.Periodo_Al__c			= dtTo;
        tratList.add(opp1);

        insert tratList;

        Product2 macrofamiglia = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_confezione__c, Z_Costo_produzione__c, Z_Sottogruppo__c, Z_Gruppo__c,
                Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c,
                Z_QtaMinAcq__c, Z_CostoPDB__c
        From Product2
        Where RecordTypeId=:Cost.RECORD_TYPE_MACROFAMIGLIA LIMIT 1];

        Product2 squadra = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_confezione__c, Z_Costo_produzione__c, Z_Sottogruppo__c, Z_Gruppo__c,
                Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c,
                Z_QtaMinAcq__c, Z_CostoPDB__c
        From Product2
        Where RecordTypeId=:Cost.RECORD_TYPE_SQUADRA and Z_Macrofamiglia__c<>:macrofamiglia.Id
        LIMIT 1];

        Product2 gruppo = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_confezione__c, Z_Costo_produzione__c, Z_Sottogruppo__c, Z_Gruppo__c,
                Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c,
                Z_QtaMinAcq__c, Z_CostoPDB__c
        From Product2
        Where RecordTypeId=:Cost.RECORD_TYPE_GRUPPO and Z_Squadra__c<>:squadra.Id LIMIT 1];

        Product2 sottogruppo = [Select IsActive, Id, Z_MDN__c, Z_Selezionato__c, Z_Quantit_confezione__c, Z_Costo_produzione__c, Z_Sottogruppo__c, Z_Gruppo__c,
                Z_Squadra__c, Z_Macrofamiglia__c, RecordTypeId, RecordType.Name, Description, ProductCode, Name, Z_Sconto_listino_GG__c,
                Z_QtaMinAcq__c, Z_CostoPDB__c
        From Product2
        Where RecordTypeId=:Cost.RECORD_TYPE_SOTTOGRUPPO and Z_Gruppo__c<>:gruppo.Id LIMIT 1];

        Test.startTest();
        // Database.Insert(RigheMDN_Manager.createRigaMDN(macrofamiglia, opp1),false);
        List<Z_Righe_MDN__c> righelist = new List<Z_Righe_MDN__c>();
        Z_Righe_MDN__c myRiga = RigheMDN_Manager.createRigaMDN(macrofamiglia, opp1);
        righelist.add(myRiga);


        insert righelist;


        RigheMDN.verificaScontiGG(righelist);


        RIgheMDN.qualifiedFatturCentr('MR01');


        Test.stopTest();


    }
   /* static testmethod void testDeleteTratt(){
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
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '11390840152';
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

        Account accgg = new Account();
        accgg.Name = 'Acc dataCreator';
        accgg.Z_Partita_IVA__c = '11390840152';
        accgg.Z_Codice_Fiscale__c = 'ertert54e45e456f';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'GENOVA';
        accgg.BillingPostalCode = '21110';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21110';
        accgg.Z_Localita_sede_legale__c = 'GENOVA';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;
        accgg.Z_Macrocategoria__c='ST';
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c = 'Test';
        accgg.Z_MacroArea__c ='M1';
        accgg.Z_MacroCat__c = 'GG';
        accgg.Z_Stato_Fatt__c=false;
        accgg.Z_IdCliente__c='9999-00';

        insert accgg;

        Test.startTest();
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '05';//'03';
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
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c			= dtFrom;
        tratt.Periodo_Al__c			= dtTo;
        tratt.TrattativaOneShot__c=true;
        tratt.GG_Punto_Vendita__c=accgg.Id;
        tratt.Sede_Invio_MO_NC__c=accgg.Id;
        //tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.RecordTypeId=listRt[0].Id;
        insert tratt;

        Map<Id,Trattativa__c> trattToNegoz = new Map<Id,Trattativa__c>();
        trattToNegoz.put(tratt.Id, tratt);
        
        Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
        Rmdn.Name = 'Test';
        Rmdn.Trattativa__c = tratt.Id;
        insert Rmdn;

        List<Z_Righe_MDN__c> listRighe = new List<Z_Righe_MDN__c>();
        
        try
        {
            delete Rmdn;
            throw new MyException('ATTENZIONE: puoi cancellare le Righe solo se la Trattativa associata è in Fase di Negoziazione!'); 
        }
        catch(Exception e)
        {
            Boolean expectedExceptionThrown =  e.getMessage().contains('ATTENZIONE: puoi cancellare le Righe solo se la Trattativa associata è in Fase di Negoziazione!') ? true : false;
            System.AssertEquals(expectedExceptionThrown, true);
        }

        
        RigheMDN.deleteRighe(listRighe);
        Test.stopTest();
    }*/
}