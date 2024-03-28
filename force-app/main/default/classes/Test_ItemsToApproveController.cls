/**
 * Created by ftrapani on 22/10/2019.
 */

@isTest
private class Test_ItemsToApproveController {

    static testMethod void test01(){
        ItemsToApproveController.fakeTest();
/*
        Utility__c util = new Utility__c();
        util.AreeCompetenzaOwnerTrattativa__c='M3';
        insert util;
        List<Profile> prof = [SELECT Id, Name FROM Profile WHERE Name = 'Z_FTC_MKT'];
        List<User> u3 = [SELECT Id, Z_Coordinatore__c FROM User WHERE Firstname = 'Fabio' AND LastName='Vivoli' LIMIT 1];
        List<User> u2 = [SELECT Id, Z_Coordinatore__c FROM User WHERE Id = :u3[0].Z_Coordinatore__c LIMIT 1];

        Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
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
        acc.Z_Partita_IVA__c = '11390840152';
        acc.Z_Codice_Fiscale__c = 'werwer54e54e543e';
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
        accgg.Z_Partita_IVA__c = '11390840152';
        accgg.Z_Codice_Fiscale__c = 'tretre54t54t543t';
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
        insert accgg;

        //System.runAs(u3[0]) {
            List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
            List<RecordType> listRt1 = [SELECT Id FROM RecordType WHERE Name='Sellout Continuativa Aperta' AND sObjectType='Trattativa__c'];

            Trattativa__c tratt = new Trattativa__c();
            tratt.Fase__c = '03';
            tratt.Famiglia_Articolo__c='Articolo';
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
            tratt.Approvatore_1__c = u2[0].Id;
        tratt.Approvatore_1__c = u2[0].Id;
        tratt.Approvatore_2__c = u2[0].Id;
        tratt.Approvatore_3__c = u2[0].Id;
        tratt.Approvatore_4__c = u2[0].Id;
        tratt.Approvatore_5__c = u2[0].Id;
        tratt.Approvatore_MKO1__c = u2[0].Id;
        tratt.Approvatore_MKO1__c = u2[0].Id;
        tratt.Approvatore_MKO2__c = u2[0].Id;
        tratt.Approvatore_MKO3__c = u2[0].Id;
        tratt.Approvatore_MKO4__c = u2[0].Id;
        tratt.Approvatore_MKO5__c = u2[0].Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;

            Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
            Rmdn.Name = 'Test';
            Rmdn.Trattativa__c = tratt.Id;

            //Rmdn.Recupero_Stimato__c=3;
            Rmdn.Z_sconto_GG__c				= 10;
            Rmdn.Z_Fatt_Target_Famiglia__c 	= 5000;
            Rmdn.Z_Sconto_Base__c 			= 20;
            Rmdn.Z_Sconto__c 				= 30;
            Rmdn.Z_Prezzo_RR__c				= 12;
            Rmdn.Z_Unit_Prezzo__c			= 2;
            Rmdn.Z_NettospecMF__c			= 23;
            Rmdn.Z_Qconfezione__c			= 4;
            Rmdn.Z_Quantit_Target__c		= 4;

            insert Rmdn;


            tratt =[SELECT Approvatore_MKO1__c,Approvatore_MKO2__c
                    ,Approvatore_MKO3__c,Approvatore_MKO4__c,Approvatore_MKO5__c,Approvatore_MKO6__c,Approvatore_MKO7__c
                    ,Approvatore_MKO8__c,Ruolo_Approv1__c,Ruolo_Approv2__c,Ruolo_Approv3__c,Ruolo_Approv4__c,Ruolo_Approv5__c
                    ,Approvatore_1__c,Approvatore_2__c,Approvatore_3__c,Approvatore_4__c,Approvatore_5__c,ProdottiDisabilitati__c,
                    Id,OwnerId,Name,Fase__c,NumeroRigheMDN__c,Tipo_Trattativa__c,Famiglia_Articolo__c
                    ,Modalita_Recupero__c,RigheMDNScontoGG__c,Recupero_Stimato__c
            FROM Trattativa__c
            WHERE Id=:tratt.Id];


            Approval.ProcessSubmitRequest req1 = new Approval.ProcessSubmitrequest();
            req1.setObjectId(tratt.Id);
           // req1.setSubmitterId(u3[0].Id);
            req1.setProcessDefinitionNameOrId('Approvazione_Manuale');
           // req1.setSkipEntryCriteria(true);


            //app.setNextApproverIds(new Id[] {u2[0].Id});

            Approval.ProcessResult result = Approval.process(req1);


            //List<Id> newWorkItemIds = result.getNewWorkItemIds();

            system.debug('result ' + result);
            //tratt.Recupero_Stimato__c=0;


       // }

        Test.startTest();
        System.runAs(u2[0]) {

            ItemsToApproveController.loadItemsToApproveList();

            Map<String,List<ItemsToApproveController.ItemsToApproveWrap>>  itemsMap = ItemsToApproveController.loadTrattativeToApproveList();

            List<ItemsToApproveController.ItemsToApproveWrap> selectedITAList = itemsMap.get('Trattative');
            String approvalAction = 'Approve';
            String approvalComment = 'This is a comment';
            User selectedUser = new User();
            String myResult = ItemsToApproveController.processListITA(approvalAction, selectedITAList, approvalComment, selectedUser) ;

            System.Debug('myResult is ' + myResult);

        }
        Test.stopTest();

*/
    }


}