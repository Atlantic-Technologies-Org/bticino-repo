@isTest
private class Test_RigaOfferta {

	//15/03/2013:ABorsani: creato metodo per classe RigaOfferta_Handler
	//
    static testMethod void RigaOfferta_Handler() {
        /*Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
        cs.StandardPricebookID__c=pricebookId;
        insert cs;
        //29/11/2016:ABorsani:bypassa controllo embargo nazione
        //Test_RichiestaPrev.prepareNation();

        User us = TestMethod_Data.createUser();
		us.ProfileId = UserInfo.getProfileId();

		*//*system.runAs(us){

			//Creazione custom setting Richiesta Preventivo
			TestMethod_Data.createRichPrevCustomSetting();
		}*//*

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

		//Lista che contiene tutti i prodotti
		List<Product2> listAllArt = new List<Product2>();
		listAllArt.addAll(listProd1);
		listAllArt.addAll(listProd2);
		listAllArt.addAll(listProd3);
		listAllArt.addAll(listProd4);
		listAllArt.addAll(listProd5);

		//********** Inizio Creazione listino ed estensione RR ***********

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

		//********** Fine Creazione listino ed estensione RR ***********

		//Creazione Richiesta Preventivo
		//Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
		//insert richPrev;

		//Creazione Offerta
        Test.startTest();
		Z_Offerta__c off 					= new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione);
		List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);



        //********** Copertuta metodo "productTranslations" *************

        RigaOfferta_Handler.CheckProdMacrotipo(off.Id);

        //Aggiorno un prodotto utilizzato sull'offerta affinché diventi di tipo macrotipo
        Product2 tmpProdMacrotipo = listArt[0];
        tmpProdMacrotipo.Family='2';
        update tmpProdMacrotipo;*/

        Z_Offerta__c off 					= [SELECT Id,Opportunity__c FROM Z_Offerta__c ORDER BY CreatedDate LIMIT 1];
        List<Z_RigaOfferta__c> listRigaOff	= [SELECT Id,Z_ProductFamily__c,Z_ElaborazioneRisolutore__c FROM Z_RigaOfferta__c ORDER BY CreatedDate ];

        //Aggiorno il campo sulla riga dell'offerta
        listRigaOff[0].Z_ProductFamily__c ='2';
        update listRigaOff[0];
        Test.startTest();
        //Richiamo il metodo
        RigaOfferta_Handler.CheckProdMacrotipo(off.Id);

        //Richiamo ulteriormente il metodo in quanto non ci sono altri prodotti macrotipo, dopo che il flusso
        //oracle ha estratto la richiesta

        for(Z_RigaOfferta__c rigaoff: listRigaOff)
        	rigaoff.Z_ElaborazioneRisolutore__c = true;
        update listRigaOff;
        RigaOfferta_Handler.CheckProdMacrotipo(off.Id);

        //********** Copertuta metodo "productTranslations" *************

        //Viene utilizzata la lingua dell'utente di default
        RigaOfferta_Handler.productTranslations(off.Id);


        List<String> listLingue = new List<String>{'DE','FR','EN','ES','AA'};
        //Aggiorno la richiesta preventivo con ogni lingua e richiamo il metodo
        for(String lingua: listLingue){

    	//	richPrev.Z_Lingua_stampa_offerta__c = lingua;
    	//	update richPrev;
    		RigaOfferta_Handler.productTranslations(off.Id);
    	}

        //********** Copertuta metodo "DeleteSelectedRows" *************
        RigaOfferta_Handler.DeleteSelectedRows(new List<Id>{listRigaOff[1].Id});

        //Modifico lo stato della offerta
        //off.Z_Stato__c = Cost.OFFERTA_STAGE_DaAssegnare;
        //update off;
        //Richiamo i metodi testati in precedenza per coprire il codice
        RigaOfferta_Handler.CheckProdMacrotipo(off.Id);
        RigaOfferta_Handler.productTranslations(off.Id);
        RigaOfferta_Handler.DeleteSelectedRows(new List<Id>{listRigaOff[2].Id});

        //Cancellazione offerta
        //delete off;
        RigaOfferta_Handler.CheckProdMacrotipo(off.Id);
        RigaOfferta_Handler.productTranslations(off.Id);
        RigaOfferta_Handler.DeleteSelectedRows(new List<Id>{listRigaOff[0].Id});
        Integer i = RigaOfferta.scaleCosto;
        i = RigaOfferta.scaleCostoUDM;
        i = RigaOfferta.scalePrListFisso;

        Test.stopTest();
    }

    @TestSetup
    static void test_data(){

        Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
        cs.StandardPricebookID__c=pricebookId;
        insert cs;
        //29/11/2016:ABorsani:bypassa controllo embargo nazione
        //Test_RichiestaPrev.prepareNation();

        User us = TestMethod_Data.createUser();
        us.ProfileId = UserInfo.getProfileId();

        /*system.runAs(us){

            //Creazione custom setting Richiesta Preventivo
            TestMethod_Data.createRichPrevCustomSetting();
        }*/

        //Creazione Prodotti
        List<Product2> listProd1 = new List<Product2>();
        List<Product2> listProd2 = new List<Product2>();
        List<Product2> listProd3 = new List<Product2>();
        List<Product2> listProd4 = new List<Product2>();
        List<Product2> listProd5 = new List<Product2>();

        TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

        List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

        //Lista che contiene tutti i prodotti
        List<Product2> listAllArt = new List<Product2>();
        listAllArt.addAll(listProd1);
        listAllArt.addAll(listProd2);
        listAllArt.addAll(listProd3);
        listAllArt.addAll(listProd4);
        listAllArt.addAll(listProd5);

        //********** Inizio Creazione listino ed estensione RR ***********
        Test.startTest();
        Utility__c util = new Utility__c();
        util.Z_IntegrationUser__c = true;
        insert util;
        List<Z_Listino__c> listExt = new List<Z_Listino__c>();
        List<Pricebook2> listPb = new List<Pricebook2>();
        TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

        //********** Fine Creazione listino ed estensione RR ***********

        //Creazione Richiesta Preventivo
        //Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        //insert richPrev;

        //Creazione Offerta

        String codiceServizi = '';
        for (Integer i=0; i<5; i++) {

            codiceServizi+=''+Integer.valueof((Math.random() * 9));
        }

        String partitaiva = '';
        for (Integer i=0; i<11; i++) {

            partitaiva+=''+Integer.valueof((Math.random() * 9));
        }


        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= codiceServizi;
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = true;
        acc.Name = System.currentTimeMillis()+'-001';
        acc.Z_Partita_IVA__c = partitaiva;
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27 ' + System.currentTimeMillis()+'-001';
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
        Date dtToday = Date.today();
        Date dtFuture = dtToday.addDays(2);



        Opportunity opp =  new Opportunity(
                stageName                   = 'Qualifica',
                Z_Canale__c                 = 'Sell in',
                Z_Famiglia_Articolo__c      = 'Famiglia',
                Z_Valido_dal__c             = dtToday,
                Z_Val_al__c                 = dtFuture,
                Cantiere_citta__c			= 'Milano',
                Cantiere_provincia__c		= 'MI',
                Cantiere_Nazione__c			= 'Italia',
                Name = 'Test',
                AccountId=acc.Id,
                DaAssegnare__c=false,
                Stato__c = 'Vendita',
                CloseDate= date.today().addDays(1)
        );
        opp.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Lavoro').getRecordTypeId();
        insert opp;

        Z_Offerta__c off 					= new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione);
        List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();
        Z_Offerta__c off2 					= new Z_Offerta__c();
        //List<Z_Gruppo_offerta__c> listGrp2 	= new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff2	= new List<Z_RigaOfferta__c>();
        if(String.isBlank(off.Z_Stato__c))
            off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = 'myName';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Z_Listino__c = null;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Opportunity__c = opp.Id;

        off2 = off.clone();
        off2.Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione;
        off2.Z_Variante_Quadri__c= true;
        insert new List<Z_Offerta__c>{off, off2};

        //Creazione gruppi
        for(integer i=0;i<4;i++){
            listGrp.add(new Z_Gruppo_offerta__c(Name='Name '+i,Z_Offerta__c=off.Id));
            listGrp.add(new Z_Gruppo_offerta__c(Name='Name '+i,Z_Offerta__c=off2.Id));
        }
        insert listGrp;

        //Product2 prod = new Product2(Name='myProd',productCode='prodCode',isActive=true);
        //insert prod;

        //Creazione righe
        for(Z_Gruppo_offerta__c grpOff: listGrp)
            for(Product2 prod: listArt)
                listRigaOff.add(new Z_RigaOfferta__c(Z_GruppOfferta__c=grpOff.Id,Z_Offerta__c=grpOff.Z_Offerta__c,
                        Z_Prodotto__c=prod.Id));
        insert listRigaOff;

        //********** Copertuta metodo "productTranslations" *************

        RigaOfferta_Handler.CheckProdMacrotipo(off.Id);

        //Aggiorno un prodotto utilizzato sull'offerta affinché diventi di tipo macrotipo
        Product2 tmpProdMacrotipo = listArt[0];
        tmpProdMacrotipo.Family='2';
        update tmpProdMacrotipo;
        Test.stopTest();

       /* Z_Offerta__c off2 					= new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione, Z_Variante_Quadri__c= true);
        List<Z_Gruppo_offerta__c> listGrp2 	= new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff2	= new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(off2, listGrp2, listRigaOff2, listArt, listExt[0]);*/
        Z_RigaOfferta__c riga = [SELECT Id FROM Z_RigaOfferta__c WHERE Z_Offerta__r.Z_Variante_Quadri__c = TRUE LIMIT 1];
        riga.Z_Prodotto__c = listProd5[1].Id;
        update riga;
    }
}