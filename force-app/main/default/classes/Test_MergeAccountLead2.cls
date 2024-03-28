@IsTest public class Test_MergeAccountLead2 {

    @TestSetup
    public static void Test_MergeAccountLead2() {
        
        //Users CoverMore
        UserRole rol1 = TestMethod_Data.getRoleByName('FTC-MKT-M4-A6');
        Profile p1 = TestMethod_Data.getProfileByName('Z_FTC_MKT');
        User ownerAcc1 = TestMethod_Data.createUser();
        ownerAcc1.UserRoleId = rol1.id;
        ownerAcc1.ProfileId = p1.Id;
        ownerAcc1.Z_Disattiva_Trigger__c = true;
        ownerAcc1.Z_Area__c = 'M4';
        ownerAcc1.lastname = 'CoverMoreUser1';
        OwnerAcc1.Z_Auto_Riferimento__c = 'FTC';
        insert ownerAcc1;
        
        UserRole rol2 = TestMethod_Data.getRoleByName('FTC-MKT-M4-A6');
        Profile p2 = TestMethod_Data.getProfileByName('Z_FTC_MKT');
        User ownerAcc2 = TestMethod_Data.createUser();
        ownerAcc2.UserRoleId = rol2.id;
        ownerAcc2.ProfileId = p2.Id;
        ownerAcc2.Z_Disattiva_Trigger__c = true;
        ownerAcc2.Z_Area__c = 'M4';
        ownerAcc2.lastname = 'CoverMoreUser2';
        OwnerAcc2.Z_Auto_Riferimento__c = 'FTC';
        insert ownerAcc2;
        
        //Users CoverMore2
        UserRole rol3 = TestMethod_Data.getRoleByName('FTC-MKT-M4-A6');
        Profile p3 = TestMethod_Data.getProfileByName('Z_FTC_MKT');
        User ownerAcc3 = TestMethod_Data.createUser();
        ownerAcc3.UserRoleId = rol1.id;
        ownerAcc3.ProfileId = p1.Id;
        ownerAcc3.Z_Disattiva_Trigger__c = true;
        ownerAcc3.Z_Area__c = 'M4';
        ownerAcc3.lastname = 'CoverMore2User1';
        ownerAcc3.Z_Auto_Riferimento__c = 'FTC';
        insert ownerAcc3;
        
        UserRole rol4 = TestMethod_Data.getRoleByName('FTC-MKT-M3-A6');
        Profile p4 = TestMethod_Data.getProfileByName('Z_FTC_MKT');
        User ownerAcc4 = TestMethod_Data.createUser();
        ownerAcc4.UserRoleId = rol2.id;
        ownerAcc4.ProfileId = p2.Id;
        ownerAcc4.Z_Disattiva_Trigger__c = true;
        ownerAcc4.Z_Area__c = 'M3';
        ownerAcc4.lastname = 'CoverMore2User2';
        ownerAcc4.Z_Auto_Riferimento__c = 'FTC';
        insert ownerAcc4;
        
        //Users CoverMore3
        UserRole rol5 = TestMethod_Data.getRoleByName('FTC-MKT-M4-A6');
        Profile p5 = TestMethod_Data.getProfileByName('Z_FTC_MKT');
        User ownerAcc5 = TestMethod_Data.createUser();
        ownerAcc5.UserRoleId = rol1.id;
        ownerAcc5.ProfileId = p1.Id;
        ownerAcc5.Z_Disattiva_Trigger__c = true;
        ownerAcc5.Z_Area__c = 'M4';
        ownerAcc5.lastname = 'CoverMore3User1';
        ownerAcc5.Z_Auto_Riferimento__c = 'FTC';
        insert ownerAcc5;
        
        UserRole rol6 = TestMethod_Data.getRoleByName('FTC-MKT-M3-A6');
        Profile p6 = TestMethod_Data.getProfileByName('Z_FTC_MKT');
        User ownerAcc6 = TestMethod_Data.createUser();
        ownerAcc6.UserRoleId = rol2.id;
        ownerAcc6.ProfileId = p2.Id;
        ownerAcc6.Z_Disattiva_Trigger__c = true;
        ownerAcc6.Z_Area__c = 'M3';
        ownerAcc6.lastname = 'CoverMore3User2';
        ownerAcc6.Z_Auto_Riferimento__c = 'FTC';
        insert ownerAcc6;

    }
    
    @isTest
    public static void coverMore(){//2 FTC della stessa area     
        
        
        
        Z_CAP__c cap = null;
        Z_Nazione__c nazione = null;
        Z_Codice_Oggetto__c codOgg = null;
        Codice_Servizi__c codServCS = null;
        
        cap = TestMethod_Data.createCAP();
        insert cap;
        nazione = TestMethod_Data.createNazione();
        insert nazione;
        codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        list<account> accs = new list<account>();
        
        test.startTest();
        
        list<Merge_Mapping__c> mms = new list<Merge_Mapping__c>();
        
        Merge_Mapping__c merg40 = new Merge_Mapping__c();merg40.Name = 'Z_MacroCat__c';
        merg40.Nome_Lead__c = 'Z_Macrocategoria__c';merg40.Visibile__c = true;
        merg40.Selezionabile__c = true;merg40.Campo_Principale__c = '';
        merg40.Campo_Vincente__c = '';merg40.Attivo__c = true;
        merg40.Tipo__c = 'PICKLIST';merg40.Ordine__c = 80;mms.add(merg40);

        Merge_Mapping__c merg36 = new Merge_Mapping__c();merg36.Name = 'Name';
        merg36.Nome_Lead__c = 'Company';merg36.Visibile__c = true;merg36.Selezionabile__c = true;
        merg36.Campo_Principale__c = '';merg36.Campo_Vincente__c = '';merg36.Attivo__c = true;
        merg36.Tipo__c = 'STRING';merg36.Ordine__c = 40;mms.add( merg36);

        Merge_Mapping__c merg51 = new Merge_Mapping__c();merg51.Name = 'Z_Stato_Fatt__c';
        merg51.Nome_Lead__c = '';merg51.Visibile__c = true;merg51.Selezionabile__c = false;
        merg51.Campo_Principale__c = '';merg51.Campo_Vincente__c = '';merg51.Attivo__c = true;
        merg51.Tipo__c = 'BOOLEAN';merg51.Ordine__c = 200;mms.add( merg51);

        Merge_Mapping__c merg5 = new Merge_Mapping__c();merg5.Name = 'BillingCountry';
        merg5.Nome_Lead__c = 'Country';merg5.Visibile__c = false;merg5.Selezionabile__c = false;
        merg5.Campo_Principale__c = 'BillingAddressFull__c';merg5.Campo_Vincente__c = '';merg5.Attivo__c = true;
        merg5.Tipo__c = 'STRING';merg5.Ordine__c = 10000;mms.add( merg5);

        /*Merge_Mapping__c merg42 = new Merge_Mapping__c(Name = 'Z_Caccia_grossa__c',
                Nome_Lead__c = '',
                Visibile__c = true,
                Selezionabile__c = false,
                Campo_Principale__c = '',
                Campo_Vincente__c = 'MAX',
                Attivo__c = true,
                Tipo__c = 'BOOLEAN',
                Ordine__c = 110);
        mms.add( merg42);*/

        Merge_Mapping__c merg61 = new Merge_Mapping__c();merg61.Name = 'Z_Punteggio_MHPro__c';
        merg61.Nome_Lead__c = '';merg61.Visibile__c = true;merg61.Selezionabile__c = false;
        merg61.Campo_Principale__c = '';merg61.Campo_Vincente__c = 'SUM';merg61.Attivo__c = true;
        merg61.Tipo__c = 'DOUBLE';merg61.Ordine__c = 390;mms.add( merg61);

        Merge_Mapping__c merg38 = new Merge_Mapping__c();merg38.Name = 'Z_Region__c';
        merg38.Nome_Lead__c = 'Z_Region__c';merg38.Visibile__c = false;merg38.Selezionabile__c = false;
        merg38.Campo_Principale__c = 'BillingAddressFull__c';merg38.Campo_Vincente__c = '';merg38.Attivo__c = true;
        merg38.Tipo__c = 'STRING';merg38.Ordine__c = 60;mms.add( merg38);

        Merge_Mapping__c merg1 = new Merge_Mapping__c();merg1.Name = 'ADSF__BillingValidated__c';
        merg1.Nome_Lead__c = 'ADSF__AddressValidated__c';merg1.Visibile__c = false;merg1.Selezionabile__c = false;
        merg1.Campo_Principale__c = 'BillingAddressFull__c';merg1.Campo_Vincente__c = '';merg1.Attivo__c = true;
        merg1.Tipo__c = 'BOOLEAN';merg1.Ordine__c = 10000;mms.add( merg1);

        Merge_Mapping__c merg2 = new Merge_Mapping__c();merg2.Name = 'ADSF__HouseNumber__c';
        merg2.Nome_Lead__c = 'ADSF__HouseNumber__c';merg2.Visibile__c = false;merg2.Selezionabile__c = false;
        merg2.Campo_Principale__c = 'BillingAddressFull__c';merg2.Campo_Vincente__c = '';merg2.Attivo__c = true;
        merg2.Tipo__c = 'STRING';merg2.Ordine__c = 10000;mms.add( merg2);

        Merge_Mapping__c merg3 = new Merge_Mapping__c();merg3.Name = 'ADSF__Validation_Status__c';
        merg3.Nome_Lead__c = 'ADSF__Validation_Status__c';merg3.Visibile__c = false;merg3.Selezionabile__c = false;
        merg3.Campo_Principale__c = 'BillingAddressFull__c';merg3.Campo_Vincente__c = '';merg3.Attivo__c = true;
        merg3.Tipo__c = 'PICKLIST';merg3.Ordine__c = 10000;mms.add( merg3);

        Merge_Mapping__c merg4 = new Merge_Mapping__c();merg4.Name = 'BillingCity';merg4.Nome_Lead__c = 'City';
        merg4.Visibile__c = false;merg4.Selezionabile__c = false;merg4.Campo_Principale__c = 'BillingAddressFull__c';
        merg4.Campo_Vincente__c = '';merg4.Attivo__c = true;merg4.Tipo__c = 'STRING';merg4.Ordine__c = 10000;mms.add( merg4);

        Merge_Mapping__c merg6 = new Merge_Mapping__c();merg6.Name = 'BillingPostalCode';
        merg6.Nome_Lead__c = 'PostalCode';merg6.Visibile__c = false;merg6.Selezionabile__c = false;
        merg6.Campo_Principale__c = 'BillingAddressFull__c';merg6.Campo_Vincente__c = '';merg6.Attivo__c = true;
        merg6.Tipo__c = 'STRING';merg6.Ordine__c = 10000;mms.add( merg6);

        Merge_Mapping__c merg7 = new Merge_Mapping__c();merg7.Name = 'BillingState';
        merg7.Nome_Lead__c = 'State';merg7.Visibile__c = false;merg7.Selezionabile__c = false;
        merg7.Campo_Principale__c = 'BillingAddressFull__c';merg7.Campo_Vincente__c = '';merg7.Attivo__c = true;
        merg7.Tipo__c = 'STRING';merg7.Ordine__c = 10000;mms.add( merg7);

        Merge_Mapping__c merg8 = new Merge_Mapping__c();merg8.Name = 'BillingStreet';merg8.Nome_Lead__c = 'Street';
        merg8.Visibile__c = false;merg8.Selezionabile__c = false;merg8.Campo_Principale__c = 'BillingAddressFull__c';
        merg8.Campo_Vincente__c = '';merg8.Attivo__c = true;merg8.Tipo__c = 'TEXTAREA';merg8.Ordine__c = 10000;mms.add( merg8);

        Merge_Mapping__c merg37 = new Merge_Mapping__c();merg37.Name = 'BillingAddressFull__c';
        merg37.Nome_Lead__c = 'Z_Address_Full__c';merg37.Visibile__c = true;merg37.Selezionabile__c = true;
        merg37.Campo_Principale__c = 'BillingAddressFull__c';merg37.Campo_Vincente__c = '';merg37.Attivo__c = true;
        merg37.Tipo__c = 'FORMULA';merg37.Ordine__c = 50;mms.add( merg37);

        Merge_Mapping__c merg33 = new Merge_Mapping__c();merg33.Name = 'Z_Territori_Non_Attivo__c';
        merg33.Nome_Lead__c = '';merg33.Visibile__c = false;merg33.Selezionabile__c = false;
        merg33.Campo_Principale__c = 'BillingAddressFull__c';merg33.Campo_Vincente__c = '';merg33.Attivo__c = true;
        merg33.Tipo__c = 'STRING';merg33.Ordine__c = 10000;mms.add( merg33);

        //Aggiunto per testare le date
        Merge_Mapping__c merg41 = new Merge_Mapping__c();merg41.Name = 'Z_MN_LastImport__c';
        merg41.Nome_Lead__c = '';merg41.Visibile__c = true;merg41.Selezionabile__c = true;
        merg41.Campo_Principale__c = '';merg41.Campo_Vincente__c = '';merg41.Attivo__c = true;
        merg41.Tipo__c = 'DATE';merg41.Ordine__c = 10000;mms.add( merg41);

        Merge_Mapping__c merg43 = new Merge_Mapping__c();merg43.Name = 'Z_NumeroContratti__c';
        merg43.Nome_Lead__c = '';merg43.Visibile__c = true;
        merg43.Selezionabile__c = false;merg43.Campo_Principale__c = '';
        merg43.Campo_Vincente__c = '';merg43.Attivo__c = true;
        merg43.Tipo__c = 'INTEGER';merg43.Ordine__c = 500;mms.add( merg43);
        
        insert mms;
        
        User ownerAcc1 = [select id from user where lastname='CoverMoreUser1'];
        User ownerAcc2 = [select id from user where lastname='CoverMoreUser2'];
        
        Account acc1 = TestMethod_Data.createAccount();
        acc1.name='Account1';
        acc1.Z_Stato_Fatt__c = true;
        acc1.Z_MacroCat__c = 'ST';
        acc1.ownerid = ownerAcc1.id;
        accs.add(acc1);
        
        Account acc2 = TestMethod_Data.createAccount();
        acc2.name='Account2';
        acc2.Z_Stato_Fatt__c = true;
        acc2.Z_MacroCat__c = 'ST';
        acc2.ownerid = ownerAcc2.Id;
        accs.add(acc2);
        
        
        insert accs;
        
        System.debug('SLantini::acc1 '+ acc1.Id);
        System.debug('SLantini::acc2 '+ acc2.Id);
        
        PageReference pageRef = Page.MergeAccountLeadPage;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('acc1', acc1.Id);
        ApexPages.currentPage().getParameters().put('acc2', acc2.Id);
        ApexPages.currentPage().getParameters().put('leadId', null);
        MergeAccountLead mal = new MergeAccountLead();
        
        mal.getListContacts();
        mal.DeduplicaContatti();
        mal.checkEsic();
        test.stopTest();
    }
    
    @isTest
    public static void coverMore2(){//2 FTC di aree diverse, <> AREA primaria    
        
        
        
        Z_CAP__c cap = null;
        Z_Nazione__c nazione = null;
        Z_Codice_Oggetto__c codOgg = null;
        Codice_Servizi__c codServCS = null;
        
        cap = TestMethod_Data.createCAP();
        insert cap;
        nazione = TestMethod_Data.createNazione();
        insert nazione;
        codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        list<account> accs = new list<account>();
        
        test.startTest();
        
        list<Merge_Mapping__c> mms = new list<Merge_Mapping__c>();
        
        Merge_Mapping__c merg40 = new Merge_Mapping__c();merg40.Name = 'Z_MacroCat__c';
        merg40.Nome_Lead__c = 'Z_Macrocategoria__c';merg40.Visibile__c = true;
        merg40.Selezionabile__c = true;merg40.Campo_Principale__c = '';
        merg40.Campo_Vincente__c = '';merg40.Attivo__c = true;
        merg40.Tipo__c = 'PICKLIST';merg40.Ordine__c = 80;mms.add(merg40);

        Merge_Mapping__c merg36 = new Merge_Mapping__c();merg36.Name = 'Name';
        merg36.Nome_Lead__c = 'Company';merg36.Visibile__c = true;merg36.Selezionabile__c = true;
        merg36.Campo_Principale__c = '';merg36.Campo_Vincente__c = '';merg36.Attivo__c = true;
        merg36.Tipo__c = 'STRING';merg36.Ordine__c = 40;mms.add( merg36);

        Merge_Mapping__c merg51 = new Merge_Mapping__c();merg51.Name = 'Z_Stato_Fatt__c';
        merg51.Nome_Lead__c = '';merg51.Visibile__c = true;merg51.Selezionabile__c = false;
        merg51.Campo_Principale__c = '';merg51.Campo_Vincente__c = '';merg51.Attivo__c = true;
        merg51.Tipo__c = 'BOOLEAN';merg51.Ordine__c = 200;mms.add( merg51);

        Merge_Mapping__c merg5 = new Merge_Mapping__c();merg5.Name = 'BillingCountry';
        merg5.Nome_Lead__c = 'Country';merg5.Visibile__c = false;merg5.Selezionabile__c = false;
        merg5.Campo_Principale__c = 'BillingAddressFull__c';merg5.Campo_Vincente__c = '';merg5.Attivo__c = true;
        merg5.Tipo__c = 'STRING';merg5.Ordine__c = 10000;mms.add( merg5);

        /*Merge_Mapping__c merg42 = new Merge_Mapping__c(Name = 'Z_Caccia_grossa__c',
                Nome_Lead__c = '',
                Visibile__c = true,
                Selezionabile__c = false,
                Campo_Principale__c = '',
                Campo_Vincente__c = 'MAX',
                Attivo__c = true,
                Tipo__c = 'BOOLEAN',
                Ordine__c = 110);
        mms.add( merg42);*/

        Merge_Mapping__c merg61 = new Merge_Mapping__c();merg61.Name = 'Z_Punteggio_MHPro__c';
        merg61.Nome_Lead__c = '';merg61.Visibile__c = true;merg61.Selezionabile__c = false;
        merg61.Campo_Principale__c = '';merg61.Campo_Vincente__c = 'SUM';merg61.Attivo__c = true;
        merg61.Tipo__c = 'DOUBLE';merg61.Ordine__c = 390;mms.add( merg61);

        Merge_Mapping__c merg38 = new Merge_Mapping__c();merg38.Name = 'Z_Region__c';
        merg38.Nome_Lead__c = 'Z_Region__c';merg38.Visibile__c = false;merg38.Selezionabile__c = false;
        merg38.Campo_Principale__c = 'BillingAddressFull__c';merg38.Campo_Vincente__c = '';merg38.Attivo__c = true;
        merg38.Tipo__c = 'STRING';merg38.Ordine__c = 60;mms.add( merg38);

        Merge_Mapping__c merg1 = new Merge_Mapping__c();merg1.Name = 'ADSF__BillingValidated__c';
        merg1.Nome_Lead__c = 'ADSF__AddressValidated__c';merg1.Visibile__c = false;merg1.Selezionabile__c = false;
        merg1.Campo_Principale__c = 'BillingAddressFull__c';merg1.Campo_Vincente__c = '';merg1.Attivo__c = true;
        merg1.Tipo__c = 'BOOLEAN';merg1.Ordine__c = 10000;mms.add( merg1);

        Merge_Mapping__c merg2 = new Merge_Mapping__c();merg2.Name = 'ADSF__HouseNumber__c';
        merg2.Nome_Lead__c = 'ADSF__HouseNumber__c';merg2.Visibile__c = false;merg2.Selezionabile__c = false;
        merg2.Campo_Principale__c = 'BillingAddressFull__c';merg2.Campo_Vincente__c = '';merg2.Attivo__c = true;
        merg2.Tipo__c = 'STRING';merg2.Ordine__c = 10000;mms.add( merg2);

        Merge_Mapping__c merg3 = new Merge_Mapping__c();merg3.Name = 'ADSF__Validation_Status__c';
        merg3.Nome_Lead__c = 'ADSF__Validation_Status__c';merg3.Visibile__c = false;merg3.Selezionabile__c = false;
        merg3.Campo_Principale__c = 'BillingAddressFull__c';merg3.Campo_Vincente__c = '';merg3.Attivo__c = true;
        merg3.Tipo__c = 'PICKLIST';merg3.Ordine__c = 10000;mms.add( merg3);

        Merge_Mapping__c merg4 = new Merge_Mapping__c();merg4.Name = 'BillingCity';merg4.Nome_Lead__c = 'City';
        merg4.Visibile__c = false;merg4.Selezionabile__c = false;merg4.Campo_Principale__c = 'BillingAddressFull__c';
        merg4.Campo_Vincente__c = '';merg4.Attivo__c = true;merg4.Tipo__c = 'STRING';merg4.Ordine__c = 10000;mms.add( merg4);

        Merge_Mapping__c merg6 = new Merge_Mapping__c();merg6.Name = 'BillingPostalCode';
        merg6.Nome_Lead__c = 'PostalCode';merg6.Visibile__c = false;merg6.Selezionabile__c = false;
        merg6.Campo_Principale__c = 'BillingAddressFull__c';merg6.Campo_Vincente__c = '';merg6.Attivo__c = true;
        merg6.Tipo__c = 'STRING';merg6.Ordine__c = 10000;mms.add( merg6);

        Merge_Mapping__c merg7 = new Merge_Mapping__c();merg7.Name = 'BillingState';
        merg7.Nome_Lead__c = 'State';merg7.Visibile__c = false;merg7.Selezionabile__c = false;
        merg7.Campo_Principale__c = 'BillingAddressFull__c';merg7.Campo_Vincente__c = '';merg7.Attivo__c = true;
        merg7.Tipo__c = 'STRING';merg7.Ordine__c = 10000;mms.add( merg7);

        Merge_Mapping__c merg8 = new Merge_Mapping__c();merg8.Name = 'BillingStreet';merg8.Nome_Lead__c = 'Street';
        merg8.Visibile__c = false;merg8.Selezionabile__c = false;merg8.Campo_Principale__c = 'BillingAddressFull__c';
        merg8.Campo_Vincente__c = '';merg8.Attivo__c = true;merg8.Tipo__c = 'TEXTAREA';merg8.Ordine__c = 10000;mms.add( merg8);

        Merge_Mapping__c merg37 = new Merge_Mapping__c();merg37.Name = 'BillingAddressFull__c';
        merg37.Nome_Lead__c = 'Z_Address_Full__c';merg37.Visibile__c = true;merg37.Selezionabile__c = true;
        merg37.Campo_Principale__c = 'BillingAddressFull__c';merg37.Campo_Vincente__c = '';merg37.Attivo__c = true;
        merg37.Tipo__c = 'FORMULA';merg37.Ordine__c = 50;mms.add( merg37);

        Merge_Mapping__c merg33 = new Merge_Mapping__c();merg33.Name = 'Z_Territori_Non_Attivo__c';
        merg33.Nome_Lead__c = '';merg33.Visibile__c = false;merg33.Selezionabile__c = false;
        merg33.Campo_Principale__c = 'BillingAddressFull__c';merg33.Campo_Vincente__c = '';merg33.Attivo__c = true;
        merg33.Tipo__c = 'STRING';merg33.Ordine__c = 10000;mms.add( merg33);

        //Aggiunto per testare le date
        Merge_Mapping__c merg41 = new Merge_Mapping__c();merg41.Name = 'Z_MN_LastImport__c';
        merg41.Nome_Lead__c = '';merg41.Visibile__c = true;merg41.Selezionabile__c = true;
        merg41.Campo_Principale__c = '';merg41.Campo_Vincente__c = '';merg41.Attivo__c = true;
        merg41.Tipo__c = 'DATE';merg41.Ordine__c = 10000;mms.add( merg41);

        Merge_Mapping__c merg43 = new Merge_Mapping__c();merg43.Name = 'Z_NumeroContratti__c';
        merg43.Nome_Lead__c = '';merg43.Visibile__c = true;
        merg43.Selezionabile__c = false;merg43.Campo_Principale__c = '';
        merg43.Campo_Vincente__c = '';merg43.Attivo__c = true;
        merg43.Tipo__c = 'INTEGER';merg43.Ordine__c = 500;mms.add( merg43);
        
        insert mms;
        
        User ownerAcc1 = [select id from user where lastname='CoverMore2User1'];
        User ownerAcc2 = [select id from user where lastname='CoverMore2User2'];
        
        Account acc1 = TestMethod_Data.createAccount();
        acc1.name='Account1';
        acc1.Z_Stato_Fatt__c = true;
        acc1.Z_MacroCat__c = 'ST';
        acc1.ownerid = ownerAcc1.id;
        accs.add(acc1);
        
        Account acc2 = TestMethod_Data.createAccount();
        acc2.name='Account2';
        acc2.Z_Stato_Fatt__c = true;
        acc2.Z_MacroCat__c = 'ST';
        acc2.ownerid = ownerAcc2.Id;
        accs.add(acc2);
        
        
        insert accs;
        
        System.debug('SLantini::acc1 '+ acc1.Id);
        System.debug('SLantini::acc2 '+ acc2.Id);
        
        PageReference pageRef = Page.MergeAccountLeadPage;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('acc1', acc1.Id);
        ApexPages.currentPage().getParameters().put('acc2', acc2.Id);
        ApexPages.currentPage().getParameters().put('leadId', null);
        MergeAccountLead mal = new MergeAccountLead();
        mal.InoltraBO();
        mal.NonDoppio();
        test.stopTest();
    }
}