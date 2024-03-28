@isTest
public class TEST_BS_RichiediApprovazioneController {
    static testMethod void test01() {
        /*List<Profile> prof = [SELECT Id, Name FROM Profile WHERE Name = 'Z_FTC_MKT'];*/
        List<User> u3 = [SELECT Id, UserRoleId, UserRole.Name, Z_Coordinatore__c FROM User WHERE UserName IN ('fabio.vivoli@bticino.it.quality', 'fabio.vivoli@bticino.it', 'fabio.vivoli@bticino.it.bicswitch')];
        /*Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
        //abil.Name='Test';
        abil.Z_Attiva__c=true;
        abil.Z_Region__c='M3';
        abil.Z_MDN__c ='05';
        abil.Z_ModalitaRecupero__c='MR02';
        insert abil;
        Z_Abilitazione_Profili_MDN__c abilProf = new Z_Abilitazione_Profili_MDN__c();
        abilProf.Z_Nome_profilo__c=prof[0].Name;//'Z_FTC_MKT';
        abilProf.Z_Operazione__c='Creazione';
        //abilProf.Name='Test';
        abilProf.Abilitazioni_MDN__c=abil.Id;
        abilProf.Z_Id_profilo__c=prof[0].Id;
        insert abilProf;*/


        Z_Soglia_Approvazione__c soglia = new Z_Soglia_Approvazione__c();
        soglia.Z_Valore_dal__c = 2;
        soglia.Z_MDN__c = '05';
        soglia.Z_Id_Ruolo_Rich__c = null;
        soglia.Z_Solo_Responsabili__c = false;
        insert soglia;

        List<Z_Soglia_Approvazione__c> soglieList = new List<Z_Soglia_Approvazione__c>();
        soglieList.add(soglia);

        /*Z_Nazione__c nazione = new Z_Nazione__c();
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
        insert acc;*/


        /*System.runAs(u3[0]) {*/
        /*List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];*/
        List<RecordType> listRt1 = [SELECT Id FROM RecordType WHERE Name = 'Sellout Continuativa Aperta' AND sObjectType = 'Trattativa__c'];
        Trattativa__c tratt = [SELECT id FROM Trattativa__c where CampaignId__c!= null limit 1];

/*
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
            insert accgg;*/

        /*Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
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
        insert tratt;
*/

        BS_RichiediApprovazioneController controller = new BS_RichiediApprovazioneController(u3[0].Id);
        tratt = BS_RichiediApprovazioneController.getTrattativa(tratt.Id);
        controller.responsiblesHierarchy();
        controller.haveResponsables();
        controller.getUserRespByRole(u3[0].UserRoleId, u3[0].Id);
        controller.getUserRespByRole(u3[0].UserRoleId);
        controller.getUserByRoleAndId(u3[0].UserRoleId, u3[0].Id);
        BS_RichiediApprovazioneController.findApprover(soglia, controller);
        controller.getPrefixUserRoleName('thisisname');
        //controller.setApprovers('thisisname');
        BS_RichiediApprovazioneController.getSoglieApprov(tratt, 10);
        Set<Id> setIdUserApprover = new Set<Id>();
        setIdUserApprover.add(u3[0].Z_Coordinatore__c);
        Map<String, String> mapApprovers = new Map<String, String>();
        mapApprovers.put(u3[0].Id, u3[0].Z_Coordinatore__c);

        BS_RichiediApprovazioneController.checkMKO(tratt, mapApprovers);

        //BS_RichiediApprovazioneController.checkHierchicalApprovers(tratt,soglieList,mapApprovers);
        BS_RichiediApprovazioneController.getApproversFromSoglie(tratt, soglieList, controller, mapApprovers);


        tratt = BS_RichiediApprovazioneController.getTrattativa(tratt.Id);
        User user = new User(alias = 'standt', email='standarduser@testorg.com',
                emailencodingkey='UTF-8', lastname='Testing1', languagelocalekey='en_US',
                localesidkey='en_US',
                timezonesidkey='America/Los_Angeles', username='AccApprRep@testorg.com');
        user.FirstName = 'Test';
        user.ProfileId = [SELECT Id,Name FROM Profile WHERE name= 'Z_FTC_MKT'].Id;

        System.runAs(user) {
            BS_RichiediApprovazioneController.approva(tratt);
        }
        /*//BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Product2 product = new Product2();
        product.Name = 'product';
        product.ProductCode = 'CIV.';
        product.IsActive = true;
        product.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert product;


        Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
        Rmdn.Name = 'Test';
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Z_Prodotto__c = product.Id;//BICSWITCHON
        //Rmdn.Promozione__c = tratt.CampaignId__c;
        insert Rmdn;*/

        Z_Righe_MDN__c Rmdn = [SELECT Id,Z_Sconto_GG__c,Recupero_Stimato__c FROM Z_Righe_MDN__c limit 1];

        tratt = [
                SELECT Id,OwnerId,Name,Fase__c,NumeroRigheMDN__c,Tipo_Trattativa__c,Famiglia_Articolo__c
                        ,Modalita_Recupero__c,RigheMDNScontoGG__c,Recupero_Stimato__c,Approvatore_MKO1__c,Approvatore_MKO2__c
                        ,Approvatore_MKO3__c,Approvatore_MKO4__c,Approvatore_MKO5__c,Approvatore_MKO6__c,Approvatore_MKO7__c
                        ,Approvatore_MKO8__c,Ruolo_Approv1__c,Ruolo_Approv2__c,Ruolo_Approv3__c,Ruolo_Approv4__c,Ruolo_Approv5__c
                        ,Approvatore_1__c,Approvatore_2__c,Approvatore_3__c,Approvatore_4__c,Approvatore_5__c,ProdottiDisabilitati__c,CampaignId__r.EndDate,CampaignId__c
                FROM Trattativa__c
                WHERE Id = :tratt.Id
        ];
        BS_RichiediApprovazioneController.getTrattativa(tratt.Id);
        BS_RichiediApprovazioneController.approva(tratt);
        System.debug('pretest');
        Test.startTest();
        //tratt.Recupero_Stimato__c=0;
        Rmdn.Z_Sconto_GG__c = 0.5;
        update Rmdn;
        tratt = [
                SELECT Id,OwnerId,Name,Fase__c,NumeroRigheMDN__c,Tipo_Trattativa__c,Famiglia_Articolo__c
                        ,Modalita_Recupero__c,RigheMDNScontoGG__c,Recupero_Stimato__c,Approvatore_MKO1__c,Approvatore_MKO2__c
                        ,Approvatore_MKO3__c,Approvatore_MKO4__c,Approvatore_MKO5__c,Approvatore_MKO6__c,Approvatore_MKO7__c
                        ,Approvatore_MKO8__c,Ruolo_Approv1__c,Ruolo_Approv2__c,Ruolo_Approv3__c,Ruolo_Approv4__c,Ruolo_Approv5__c
                        ,Approvatore_1__c,Approvatore_2__c,Approvatore_3__c,Approvatore_4__c,Approvatore_5__c,ProdottiDisabilitati__c,CampaignId__r.EndDate,CampaignId__c
                FROM Trattativa__c
                WHERE Id = :tratt.Id
        ];
        BS_RichiediApprovazioneController.getTrattativa(tratt.Id);
        BS_RichiediApprovazioneController.approva(tratt);

        Rmdn.Recupero_Stimato__c = 0;
        update Rmdn;
        tratt = [
                SELECT Id,OwnerId,Name,Fase__c,NumeroRigheMDN__c,Tipo_Trattativa__c,Famiglia_Articolo__c
                        ,Modalita_Recupero__c,RigheMDNScontoGG__c,Recupero_Stimato__c,Approvatore_MKO1__c,Approvatore_MKO2__c
                        ,Approvatore_MKO3__c,Approvatore_MKO4__c,Approvatore_MKO5__c,Approvatore_MKO6__c,Approvatore_MKO7__c
                        ,Approvatore_MKO8__c,Ruolo_Approv1__c,Ruolo_Approv2__c,Ruolo_Approv3__c,Ruolo_Approv4__c,Ruolo_Approv5__c
                        ,Approvatore_1__c,Approvatore_2__c,Approvatore_3__c,Approvatore_4__c,Approvatore_5__c,ProdottiDisabilitati__c,CampaignId__r.EndDate,CampaignId__c
                FROM Trattativa__c
                WHERE Id = :tratt.Id
        ];
        BS_RichiediApprovazioneController.getTrattativa(tratt.Id);
        BS_RichiediApprovazioneController.approva(tratt);

        Rmdn.Recupero_Stimato__c = 3;
        update Rmdn;
        tratt.RecordTypeId = listRt1[0].Id;
        //tratt.Tipo_Trattativa__c='11';
        update tratt;
        tratt = [
                SELECT Id,OwnerId,Name,Fase__c,NumeroRigheMDN__c,Tipo_Trattativa__c,Famiglia_Articolo__c,RecordType.Name
                        ,Modalita_Recupero__c,RigheMDNScontoGG__c,Recupero_Stimato__c,Approvatore_MKO1__c,Approvatore_MKO2__c
                        ,Approvatore_MKO3__c,Approvatore_MKO4__c,Approvatore_MKO5__c,Approvatore_MKO6__c,Approvatore_MKO7__c
                        ,Approvatore_MKO8__c,Ruolo_Approv1__c,Ruolo_Approv2__c,Ruolo_Approv3__c,Ruolo_Approv4__c,Ruolo_Approv5__c
                        ,Approvatore_1__c,Approvatore_2__c,Approvatore_3__c,Approvatore_4__c,Approvatore_5__c,ProdottiDisabilitati__c,CampaignId__r.EndDate,CampaignId__c
                FROM Trattativa__c
                WHERE Id = :tratt.Id
        ];
        BS_RichiediApprovazioneController.getTrattativa(tratt.Id);
        BS_RichiediApprovazioneController.approva(tratt);


        BS_RichiediApprovazioneController.resetApprovatori(tratt);

        Test.stopTest();
        /*}*/
    }
    static testMethod void test02() {
        /* List<Profile> prof = [SELECT Id, Name FROM Profile WHERE Name = 'Z_FTC_MKT'];*/
        List<User> u3 = [SELECT Id FROM User WHERE UserName IN ('fabio.vivoli@bticino.it.quality', 'fabio.vivoli@bticino.it', 'fabio.vivoli@bticino.it.bicswitch')];
        Trattativa__c tratt = [SELECT id, CampaignId__c FROM Trattativa__c WHERE CampaignId__c = null limit 1];
        /*Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
        //abil.Name='Test';
        abil.Z_Attiva__c=true;
        abil.Z_Region__c='M3';
        abil.Z_MDN__c ='05';
        abil.Z_ModalitaRecupero__c='MR02';
        insert abil;
        Z_Abilitazione_Profili_MDN__c abilProf = new Z_Abilitazione_Profili_MDN__c();
        abilProf.Z_Nome_profilo__c=prof[0].Name;//'Z_FTC_MKT';
        abilProf.Z_Operazione__c='Creazione';
        //abilProf.Name='Test';
        abilProf.Abilitazioni_MDN__c=abil.Id;
        abilProf.Z_Id_profilo__c=prof[0].Id;
        insert abilProf;

        
        Z_Soglia_Approvazione__c soglia = new Z_Soglia_Approvazione__c();
        soglia.Z_Valore_dal__c=2;
        soglia.Z_MDN__c='05';
        soglia.Z_Id_Ruolo_Rich__c=null;
        soglia.Z_Solo_Responsabili__c=false;
        insert soglia;
        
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
        insert acc;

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
        insert accgg;*/

        /*System.runAs(u3[0]) {    */
        /*List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];*/
        List<RecordType> listRt1 = [SELECT Id FROM RecordType WHERE Name = 'Sellout Continuativa Aperta' AND sObjectType = 'Trattativa__c'];

        /*Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';//BICSWITCHON precedente valore Articolo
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
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c=accgg.Id;
        tratt.Sede_Invio_MO_NC__c=accgg.Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;*/

        tratt = BS_RichiediApprovazioneController.getTrattativa(tratt.Id);

        BS_RichiediApprovazioneController.approva(tratt);


        /*//BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Product2 product = new Product2();
        product.Name = 'product';
        product.ProductCode = 'CIV.';
        product.IsActive = true;
        product.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert product;


        Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
        Rmdn.Name = 'Test';
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Z_Prodotto__c = product.Id;//BICSWITCHON
        system.debug('testiamo');

        insert Rmdn;*/

        Z_Righe_MDN__c Rmdn = [SELECT Id,Z_Sconto_GG__c,Recupero_Stimato__c FROM Z_Righe_MDN__c limit 1];
        tratt = [
                SELECT Id,OwnerId,Name,Fase__c,NumeroRigheMDN__c,Tipo_Trattativa__c,Famiglia_Articolo__c
                        ,Modalita_Recupero__c,RigheMDNScontoGG__c,Recupero_Stimato__c,Approvatore_MKO1__c,Approvatore_MKO2__c
                        ,Approvatore_MKO3__c,Approvatore_MKO4__c,Approvatore_MKO5__c,Approvatore_MKO6__c,Approvatore_MKO7__c
                        ,Approvatore_MKO8__c,Ruolo_Approv1__c,Ruolo_Approv2__c,Ruolo_Approv3__c,Ruolo_Approv4__c,Ruolo_Approv5__c
                        ,Approvatore_1__c,Approvatore_2__c,Approvatore_3__c,Approvatore_4__c,Approvatore_5__c,ProdottiDisabilitati__c,CampaignId__r.EndDate,CampaignId__c
                FROM Trattativa__c
                WHERE Id = :tratt.Id
        ];
        BS_RichiediApprovazioneController.getTrattativa(tratt.Id);
        BS_RichiediApprovazioneController.approva(tratt);

        //tratt.Recupero_Stimato__c=0;
        Rmdn.Z_Sconto_GG__c = 0.5;
        update Rmdn;

        tratt = [
                SELECT Id,OwnerId,Name,Fase__c,NumeroRigheMDN__c,Tipo_Trattativa__c,Famiglia_Articolo__c
                        ,Modalita_Recupero__c,RigheMDNScontoGG__c,Recupero_Stimato__c,Approvatore_MKO1__c,Approvatore_MKO2__c
                        ,Approvatore_MKO3__c,Approvatore_MKO4__c,Approvatore_MKO5__c,Approvatore_MKO6__c,Approvatore_MKO7__c
                        ,Approvatore_MKO8__c,Ruolo_Approv1__c,Ruolo_Approv2__c,Ruolo_Approv3__c,Ruolo_Approv4__c,Ruolo_Approv5__c
                        ,Approvatore_1__c,Approvatore_2__c,Approvatore_3__c,Approvatore_4__c,Approvatore_5__c,ProdottiDisabilitati__c,CampaignId__r.EndDate,CampaignId__c
                FROM Trattativa__c
                WHERE Id = :tratt.Id
        ];
        BS_RichiediApprovazioneController.getTrattativa(tratt.Id);
        BS_RichiediApprovazioneController.approva(tratt);
        Test.startTest();
        Rmdn.Recupero_Stimato__c = 0;
        update Rmdn;
        tratt = [
                SELECT Id,OwnerId,Name,Fase__c,NumeroRigheMDN__c,Tipo_Trattativa__c,Famiglia_Articolo__c
                        ,Modalita_Recupero__c,RigheMDNScontoGG__c,Recupero_Stimato__c,Approvatore_MKO1__c,Approvatore_MKO2__c
                        ,Approvatore_MKO3__c,Approvatore_MKO4__c,Approvatore_MKO5__c,Approvatore_MKO6__c,Approvatore_MKO7__c
                        ,Approvatore_MKO8__c,Ruolo_Approv1__c,Ruolo_Approv2__c,Ruolo_Approv3__c,Ruolo_Approv4__c,Ruolo_Approv5__c
                        ,Approvatore_1__c,Approvatore_2__c,Approvatore_3__c,Approvatore_4__c,Approvatore_5__c,ProdottiDisabilitati__c,CampaignId__r.EndDate,CampaignId__c
                FROM Trattativa__c
                WHERE Id = :tratt.Id
        ];
        BS_RichiediApprovazioneController.getTrattativa(tratt.Id);
        BS_RichiediApprovazioneController.approva(tratt);

        Rmdn.Recupero_Stimato__c = 3;
        update Rmdn;
        tratt.RecordTypeId = listRt1[0].Id;
        update tratt;
        tratt = [
                SELECT Id,OwnerId,Name,Fase__c,NumeroRigheMDN__c,Tipo_Trattativa__c,Famiglia_Articolo__c,RecordType.Name
                        ,Modalita_Recupero__c,RigheMDNScontoGG__c,Recupero_Stimato__c,Approvatore_MKO1__c,Approvatore_MKO2__c
                        ,Approvatore_MKO3__c,Approvatore_MKO4__c,Approvatore_MKO5__c,Approvatore_MKO6__c,Approvatore_MKO7__c
                        ,Approvatore_MKO8__c,Ruolo_Approv1__c,Ruolo_Approv2__c,Ruolo_Approv3__c,Ruolo_Approv4__c,Ruolo_Approv5__c
                        ,Approvatore_1__c,Approvatore_2__c,Approvatore_3__c,Approvatore_4__c,Approvatore_5__c,ProdottiDisabilitati__c,CampaignId__r.EndDate,CampaignId__c
                FROM Trattativa__c
                WHERE Id = :tratt.Id
        ];
        BS_RichiediApprovazioneController.getTrattativa(tratt.Id);

        BS_RichiediApprovazioneController.approva(tratt);
        Test.stopTest();
        /*}*/
    }
    /*static testMethod void test03(){
        List<User> u3 = [SELECT Id,UserRoleId FROM User WHERE UserName IN ('fabio.vivoli@bticino.it.quality','fabio.vivoli@bticino.it')];
        UserRole userRole1= [SELECT Id FROM UserRole WHERE Id=:u3[0].UserRoleId];
		Map<Id,UserRole> mappa = BS_RichiediApprovazioneController.loadParentsRole(userRole1.Id);
        
    }*/


    @TestSetup
    static void setup() {
        Test.startTest();
        List<User> u3 = [SELECT Id, UserRoleId, UserRole.Name, Z_Coordinatore__c FROM User WHERE UserName IN ('fabio.vivoli@bticino.it.quality', 'fabio.vivoli@bticino.it', 'fabio.vivoli@bticino.it.bicswitch')];
        List<Profile> prof = [SELECT Id, Name FROM Profile WHERE Name = 'Z_FTC_MKT'];
        Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
        //abil.Name='Test';
        abil.Z_Attiva__c = true;
        abil.Z_Region__c = 'M3';
        abil.Z_MDN__c = '05';
        abil.Z_ModalitaRecupero__c = 'MR02';
        insert abil;
        Z_Abilitazione_Profili_MDN__c abilProf = new Z_Abilitazione_Profili_MDN__c();
        abilProf.Z_Nome_profilo__c = prof[0].Name;//'Z_FTC_MKT';
        abilProf.Z_Operazione__c = 'Creazione';
        //abilProf.Name='Test';
        abilProf.Abilitazioni_MDN__c = abil.Id;
        abilProf.Z_Id_profilo__c = prof[0].Id;
        insert abilProf;

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = '12345';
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
        insert acc;
        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c = '15645';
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
        accgg.Z_MacroCat__c = 'GG';
        accgg.Z_Sede_Principale__c = true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.sede_invio_extrasconto__c = true;
        accgg.sede_invio_NC__c = true;
        accgg.Z_Flag_SedeOmaggio__c = true;
        insert accgg;
        Campaign camp = new Campaign();
        camp.Name = 'Test check campagna';
        camp.Status = Cost.STATO_CAMPAGNA_PIANIFICATO;
        camp.StartDate = date.Today() - 30;
        camp.Type = 'Promozione';
        camp.Z_Tipo_Promozione__c = '07';
        camp.Z_TargetTipo__c = 'Tutti';
        camp.IsActive = true;
        Date dtToday = date.today();
        camp.EndDate = dtToday.addDays(-2);
        insert camp;
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name = 'Bozza' AND sObjectType = 'Trattativa__c'];
        List<RecordType> listRt1 = [SELECT Id FROM RecordType WHERE Name = 'Sellout Continuativa Aperta' AND sObjectType = 'Trattativa__c'];

        List<Trattativa__c> trattativas = new List<Trattativa__c>();
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c = 'Famiglia';//BICSWITCHON precedente valore Articolo
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c = 'MR02';
        tratt.Canale__c = 'Sell out';
        tratt.Descrizione__c = 'Test';
        tratt.Cliente__c = acc.Id;
        tratt.Motivo_Spesa__c = '21';
        tratt.Anno_Dal__c = '2019';
        tratt.Anno_Al__c = '2020';
        tratt.Mese_Al__c = '11';
        tratt.Mese_Dal__c = '11';
        tratt.RecordTypeId = listRt[0].Id;
        tratt.GG_Punto_Vendita__c = accgg.Id;
        tratt.Sede_Invio_MO_NC__c = accgg.Id;
        Date dtFrom = dtToday.addDays(-3);
        Date dtTo = dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;

        trattativas.add(tratt);
        Trattativa__c tratt2 = new Trattativa__c();
        tratt2.Fase__c = '03';
        tratt2.Famiglia_Articolo__c = 'Famiglia';//BICSWITCHON precedente valore Articolo
        tratt2.Tipo_Trattativa__c = '05';
        tratt2.Modalita_Recupero__c = 'MR02';
        tratt2.Canale__c = 'Sell out';
        tratt2.Descrizione__c = 'Test';
        tratt2.Cliente__c = acc.Id;
        tratt2.Motivo_Spesa__c = '21';
        tratt2.Anno_Dal__c = '2019';
        tratt2.Anno_Al__c = '2020';
        tratt2.Mese_Al__c = '11';
        tratt2.Mese_Dal__c = '11';
        tratt2.RecordTypeId = listRt[0].Id;
        tratt2.GG_Punto_Vendita__c = accgg.Id;
        tratt2.Sede_Invio_MO_NC__c = accgg.Id;
        tratt2.CampaignId__c = camp.Id;
        tratt2.Periodo_Dal__c = dtFrom;
        tratt2.Periodo_Al__c = dtTo;

        trattativas.add(tratt2);
        insert trattativas;
        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Product2 product = new Product2();
        product.Name = 'product';
        product.ProductCode = 'CIV.';
        product.IsActive = true;
        product.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert product;

        List<Z_Righe_MDN__c> zRigheMDNS = new List<Z_Righe_MDN__c>();
        Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
        Rmdn.Name = 'Test';
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Z_Prodotto__c = product.Id;//BICSWITCHON
        zRigheMDNS.add(Rmdn);
        Z_Righe_MDN__c Rmdn2 = new Z_Righe_MDN__c();
        Rmdn2.Name = 'Test';
        Rmdn2.Trattativa__c = tratt2.Id;
        Rmdn2.Z_Prodotto__c = product.Id;
        zRigheMDNS.add(Rmdn2);
        insert zRigheMDNS;
        Test.stopTest();
    }
}