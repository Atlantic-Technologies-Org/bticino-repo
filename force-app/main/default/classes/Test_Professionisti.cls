@istest
private class Test_Professionisti {

/*
*  Il portale a cui fanno riferimento è il BTicino Professionisti
*/

/*---------------------------------------------------------------------------------*/
// TEST METHOD della classe: Case_Professionisti
// Ramona - 23.09.2015
/*---------------------------------------------------------------------------------*/
    static testMethod void Case_Professionisti_Test1(){
        //Creo un utente appartenente a tale region
        User myUser = TestMethod_Data.createUser();

        myUser.ProfileId = UserInfo.getProfileId();

        system.runAs(myUser){
            // Creazione Custom Setting per invio email
            TestMethod_Data.createEmailCustomSetting();
        }

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.OwnerId = UserInfo.getUserId();
        acc.Z_MacroCat__c = 'IT';
        insert acc;

        //Creazione custom setting campagne per la privacy dei contatti
        TestMethod_Data.createCampaignCustomSetting();

        //Creazione Contatto
        Contact con;
        con = TestMethod_Data.createContact();
        con.AccountId = acc.Id;
        con.Z_Email__c = 'mail@ma.it';
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        con.Z_Stato_Nominativo__c = 'Attivo';
        insert con;


        // [1] - Imposto i parametri e invoco il metodo per inviare la mail
        Case_Professionisti bs = new Case_Professionisti();
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        email.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>1111<11>' + acc.Id + '<stop>';
        email.fromAddress = 'PIPPO@PLUTO.COM';
        email.subject = 'btprof_scrivici';

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList = new List<Messaging.InboundEmail.TextAttachment>();
        Messaging.InboundEmail.TextAttachment obj = new Messaging.InboundEmail.TextAttachment();
        obj.body = 'test';
        obj.fileName = 'test.txt';
        obj.mimeTypeSubType = 'text';
        obj.charset = 'utf-8';
        objList.add(obj);
        email.textAttachments = objList;

        // Invio la mail [1]
        bs.handleInboundEmail(email, env);
    }
    static testMethod void Case_Professionisti_Test2(){
        //Creo un utente appartenente a tale region
        User myUser = TestMethod_Data.createUser();

        myUser.ProfileId = UserInfo.getProfileId();

        system.runAs(myUser){
            // Creazione Custom Setting per invio email
            TestMethod_Data.createEmailCustomSetting();
        }

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.OwnerId = UserInfo.getUserId();
        acc.Z_MacroCat__c = 'IT';
        insert acc;

        //Creazione custom setting campagne per la privacy dei contatti
        TestMethod_Data.createCampaignCustomSetting();

        //Creazione Contatto
        Contact con;
        con = TestMethod_Data.createContact();
        con.AccountId = acc.Id;
        con.Z_Email__c = 'mail@ma.it';
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        con.Z_Stato_Nominativo__c = 'Attivo';
        insert con;
        // [2] - Imposto i parametri e invoco il metodo per inviare la mail
        Case_Professionisti bs2 = new Case_Professionisti();
        Messaging.InboundEmail email2 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env2 = new Messaging.InboundEnvelope();
        email2.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>1111<11>' + con.Id + '<stop>';
        email2.fromAddress = 'PIPPO@PLUTO.COM';
        email2.subject = 'btprof_scrivici';

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList2 = new List<Messaging.InboundEmail.TextAttachment>();
        Messaging.InboundEmail.TextAttachment obj2 = new Messaging.InboundEmail.TextAttachment();
        obj2.body = 'test';
        obj2.fileName = 'test.txt';
        obj2.mimeTypeSubType = 'text';
        obj2.charset = 'utf-8';
        objList2.add(obj2);
        email2.textAttachments = objList2;

        // Invio la mail [2]
        bs2.handleInboundEmail(email2, env2);
    }
    static testMethod void Case_Professionisti_Test3(){
        //Creo un utente appartenente a tale region
        User myUser = TestMethod_Data.createUser();

        myUser.ProfileId = UserInfo.getProfileId();

        system.runAs(myUser){
            // Creazione Custom Setting per invio email
            TestMethod_Data.createEmailCustomSetting();
        }

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.OwnerId = UserInfo.getUserId();
        acc.Z_MacroCat__c = 'IT';
        insert acc;

        //Creazione custom setting campagne per la privacy dei contatti
        TestMethod_Data.createCampaignCustomSetting();

        //Creazione Contatto
        Contact con;
        con = TestMethod_Data.createContact();
        con.AccountId = acc.Id;
        con.Z_Email__c = 'mail@ma.it';
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        con.Z_Stato_Nominativo__c = 'Attivo';
        insert con;
        // [3] - Imposto i parametri e invoco il metodo per inviare la mail (quadri)
        Case_Professionisti bs3 = new Case_Professionisti();
        Messaging.InboundEmail email3 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env3 = new Messaging.InboundEnvelope();
        email3.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>Quadri<11><stop>';
        email3.fromAddress = 'PIPPO@PLUTO.COM';
        email3.subject = 'btprof_scrivici';

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList3 = new List<Messaging.InboundEmail.TextAttachment>();
        Messaging.InboundEmail.TextAttachment obj3 = new Messaging.InboundEmail.TextAttachment();
        obj3.body = 'test';
        obj3.fileName = 'test.txt';
        obj3.mimeTypeSubType = 'text';
        obj3.charset = 'utf-8';
        objList3.add(obj3);
        email3.textAttachments = objList3;

        // Invio la mail [3]
        bs3.handleInboundEmail(email3, env3);
    }
    static testMethod void Case_Professionisti_Test4(){
        //Creo un utente appartenente a tale region
        User myUser = TestMethod_Data.createUser();

        myUser.ProfileId = UserInfo.getProfileId();

        system.runAs(myUser){
            // Creazione Custom Setting per invio email
            TestMethod_Data.createEmailCustomSetting();
        }

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.OwnerId = UserInfo.getUserId();
        acc.Z_MacroCat__c = 'IT';
        insert acc;

        //Creazione custom setting campagne per la privacy dei contatti
        TestMethod_Data.createCampaignCustomSetting();

        //Creazione Contatto
        Contact con;
        con = TestMethod_Data.createContact();
        con.AccountId = acc.Id;
        con.Z_Email__c = 'mail@ma.it';
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        con.Z_Stato_Nominativo__c = 'Attivo';
        insert con;
        // [4] - Chiamata con idcontatto vuoto e mail uguale a quella del contatto
        Case_Professionisti bs4 = new Case_Professionisti();
        Messaging.InboundEmail email4 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env4 = new Messaging.InboundEnvelope();
        email4.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>' + con.Z_Email__c + '<7>NOME<8>COGN<9>ESIGENZA<10>IT<11><stop>';
        email4.fromAddress = 'PIPPO@PLUTO.COM';
        email4.subject = 'btappcon_scrivici';

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList4 = new List<Messaging.InboundEmail.TextAttachment>();
        Messaging.InboundEmail.TextAttachment obj4 = new Messaging.InboundEmail.TextAttachment();
        obj4.body = 'test';
        obj4.fileName = 'test.txt';
        obj4.mimeTypeSubType = 'text';
        obj4.charset = 'utf-8';
        objList4.add(obj4);
        email4.textAttachments = objList4;

        // Invio la mail [4]
        bs4.handleInboundEmail(email4, env4);
    }
    static testMethod void Case_Professionisti_Test5(){
        //Creo un utente appartenente a tale region
        User myUser = TestMethod_Data.createUser();

        myUser.ProfileId = UserInfo.getProfileId();

        system.runAs(myUser){
            // Creazione Custom Setting per invio email
            TestMethod_Data.createEmailCustomSetting();
        }

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.OwnerId = UserInfo.getUserId();
        acc.Z_MacroCat__c = 'IT';
        insert acc;

        //Creazione custom setting campagne per la privacy dei contatti
        TestMethod_Data.createCampaignCustomSetting();

        //Creazione Contatto
        Contact con;
        con = TestMethod_Data.createContact();
        con.AccountId = acc.Id;
        con.Z_Email__c = 'mail@ma.it';
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        con.Z_Stato_Nominativo__c = 'Attivo';
        insert con;
        // [5] - Chiamata con mail e idcontatto vuoti
        Case_Professionisti bs5 = new Case_Professionisti();
        Messaging.InboundEmail email5 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env5 = new Messaging.InboundEnvelope();
        email5.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6><7>NOME<8>COGN<9>ESIGENZA<10>IT<11><stop>';
        email5.fromAddress = 'PIPPO@PLUTO.COM';
        email5.subject = 'btappcon_scrivici';

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList5 = new List<Messaging.InboundEmail.TextAttachment>();
        Messaging.InboundEmail.TextAttachment obj5 = new Messaging.InboundEmail.TextAttachment();
        obj5.body = 'test';
        obj5.fileName = 'test.txt';
        obj5.mimeTypeSubType = 'text';
        obj5.charset = 'utf-8';
        objList5.add(obj5);
        email5.textAttachments = objList5;

        // Invio la mail [5]
        bs5.handleInboundEmail(email5, env5);
    }
    static testMethod void Case_Professionisti_Test6(){
        //Creo un utente appartenente a tale region
        User myUser = TestMethod_Data.createUser();

        myUser.ProfileId = UserInfo.getProfileId();

        system.runAs(myUser){
            // Creazione Custom Setting per invio email
            TestMethod_Data.createEmailCustomSetting();
        }

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.OwnerId = UserInfo.getUserId();
        acc.Z_MacroCat__c = 'IT';
        insert acc;

        //Creazione custom setting campagne per la privacy dei contatti
        TestMethod_Data.createCampaignCustomSetting();

        //Creazione Contatto
        Contact con;
        con = TestMethod_Data.createContact();
        con.AccountId = acc.Id;
        con.Z_Email__c = 'mail@ma.it';
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        con.Z_Stato_Nominativo__c = 'Attivo';
        insert con;
        // [6] - Chiamata con mail e idcontatto vuoti
        Case_Professionisti bs6 = new Case_Professionisti();
        Messaging.InboundEmail email6 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env6 = new Messaging.InboundEnvelope();
        email6.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6><7>NOME<8>COGN<9>ESIGENZA<10>IT<11><stop>';
        email6.fromAddress = 'PIPPO@PLUTO.COM';
        email6.subject = 'btMHS1_scrivici';

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList6 = new List<Messaging.InboundEmail.TextAttachment>();
        Messaging.InboundEmail.TextAttachment obj6 = new Messaging.InboundEmail.TextAttachment();
        obj6.body = 'test';
        obj6.fileName = 'test.txt';
        obj6.mimeTypeSubType = 'text';
        obj6.charset = 'utf-8';
        objList6.add(obj6);
        email6.textAttachments = objList6;

        // Invio la mail [6]
        bs6.handleInboundEmail(email6, env6);
    }
    static testMethod void Case_Professionisti_Test7(){
        //Creo un utente appartenente a tale region
        User myUser = TestMethod_Data.createUser();

        myUser.ProfileId = UserInfo.getProfileId();

        system.runAs(myUser){
            // Creazione Custom Setting per invio email
            TestMethod_Data.createEmailCustomSetting();
        }

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.OwnerId = UserInfo.getUserId();
        acc.Z_MacroCat__c = 'IT';
        insert acc;

        //Creazione custom setting campagne per la privacy dei contatti
        TestMethod_Data.createCampaignCustomSetting();

        //Creazione Contatto
        Contact con;
        con = TestMethod_Data.createContact();
        con.AccountId = acc.Id;
        con.Z_Email__c = 'mail@ma.it';
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        con.Z_Stato_Nominativo__c = 'Attivo';
        insert con;
        // [7] - Chiamata con mail e idcontatto vuoti
        Case_Professionisti bs7 = new Case_Professionisti();
        Messaging.InboundEmail email7 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env7 = new Messaging.InboundEnvelope();
        email7.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6><7>NOME<8>COGN<9>ESIGENZA<10>IT<11><stop>';
        email7.fromAddress = 'PIPPO@PLUTO.COM';
        email7.subject = 'bt300EOS_scrivici';

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList7 = new List<Messaging.InboundEmail.TextAttachment>();
        Messaging.InboundEmail.TextAttachment obj7 = new Messaging.InboundEmail.TextAttachment();
        obj7.body = 'test';
        obj7.fileName = 'test.txt';
        obj7.mimeTypeSubType = 'text';
        obj7.charset = 'utf-8';
        objList7.add(obj7);
        email7.textAttachments = objList7;

        // Invio la mail [7]
        bs7.handleInboundEmail(email7, env7);
    }
    static testMethod void Case_Professionisti_Test8(){
        //Creo un utente appartenente a tale region
        User myUser = TestMethod_Data.createUser();

        myUser.ProfileId = UserInfo.getProfileId();

        system.runAs(myUser){
            // Creazione Custom Setting per invio email
            TestMethod_Data.createEmailCustomSetting();
        }

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.OwnerId = UserInfo.getUserId();
        acc.Z_MacroCat__c = 'IT';
        insert acc;

        //Creazione custom setting campagne per la privacy dei contatti
        TestMethod_Data.createCampaignCustomSetting();

        //Creazione Contatto
        Contact con;
        con = TestMethod_Data.createContact();
        con.AccountId = acc.Id;
        con.Z_Email__c = 'mail@ma.it';
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        con.Z_Stato_Nominativo__c = 'Attivo';
        insert con;

        Case_Professionisti bs8 = new Case_Professionisti();
        Messaging.InboundEmail email8 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env8 = new Messaging.InboundEnvelope();
        email8.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6><7>NOME<8>COGN<9>ESIGENZA<10>11<11><stop>';
        email8.fromAddress = 'PIPPO@PLUTO.COM';
        email8.subject = 'btwhatsappinoltro_scrivici';

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList8 = new List<Messaging.InboundEmail.TextAttachment>();
        Messaging.InboundEmail.TextAttachment obj8 = new Messaging.InboundEmail.TextAttachment();
        obj8.body = 'test';
        obj8.fileName = 'test.txt';
        obj8.mimeTypeSubType = 'text';
        obj8.charset = 'utf-8';
        objList8.add(obj8);
        email8.textAttachments = objList8;

        // Invio la mail [8]
        bs8.handleInboundEmail(email8, env8);

    }
}