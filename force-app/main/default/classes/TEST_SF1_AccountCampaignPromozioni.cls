@isTest
public class TEST_SF1_AccountCampaignPromozioni {

	static testmethod void test(){

		Utility__c util = new Utility__c();
		util.AreeCompetenzaOwnerTrattativa__c = 'M1;M2;M3;M4';
		insert util;

    	//Creazione nuovo utente
		User us = TestMethod_Data.createUser();
		us.profileId = UserInfo.getProfileId();

		system.runAs(us){

			//Creo il cap, la nazione e il codice oggetto per l'entità account
		    Z_CAP__c cap = TestMethod_Data.createCAP();
		    insert cap;

		    Z_Nazione__c nazione = TestMethod_data.createNazione();
		    insert nazione;

		    Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		    insert codOgg;

		    Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		    insert codServCS;

		    //Creazione custom setting per escludere campagna privacy contatto
		    TestMethod_Data.createCampaignCustomSetting();
		}

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;

        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '00145541005';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'VARESE';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        insert accgg;


        //Creazione cliente
        Account accInst = TestMethod_Data.createAccount();
        accInst.Z_Provincia_sede_legale__c = '123';
        insert accInst;

        //Recupero campi Codice Servizi e Macro Cat dell'account
		/*accInst = [select id, Name, Z_Codice_Servizi__c,Z_MacroCat__c
					from Account
					where id=:accInst.Id];*/
		WFCAFGUtilities.stop = false;

        //Creazione referente
        Contact conInst = new Contact(AccountId						= accInst.Id,
        								Z_Nominativo_Principale__c	= true,
										Email						= 'same@email.it',
										firstName					= 'firstName',
										lastName					= 'lastName',
										Z_Codice_Servizi_Contatto__c= accInst.Z_Codice_Servizi__c,
										Z_MacroCat__c 				= accInst.Z_MacroCat__c);
        insert conInst;


        List<RecordType> rtList = [SELECT Id FROM RecordType WHERE SobjectType = 'Trattativa__c' AND DeveloperName = 'Bozza' LIMIT 1];
        String recordTypeIdBozza = rtList[0].Id;

        Date periodoDal = Date.today();
        Date periodoAl = periodoDal.addDays(2);

        Trattativa__c trattativa = new Trattativa__c();
        trattativa.Tipo_Trattativa__c = '06';
        trattativa.Tipo_Transfer_Order__c = 'Creazione da Account';
		trattativa.Modalita_Recupero__c = '	MR04';
		trattativa.Motivo_Spesa__c = '08';
		trattativa.Fase__c = '05';
        trattativa.NotePromo__c = 'testttt';
        trattativa.QuotaSpesaAttribuire__c = '30%';
        trattativa.Descrizione__c = 'test'+accInst.Name;
		trattativa.Canale__c = 'Sell out';
        trattativa.EnteAttribuzioneSpesa__c = 'M3';
		trattativa.RecordTypeId = recordTypeIdBozza;
		trattativa.Famiglia_Articolo__c = 'Articolo';
		trattativa.Descrizione__c = 'Questa non è una trattativa';
		trattativa.Cliente__c = accInst.Id;
		trattativa.Periodo_Dal__c = periodoDal;
        trattativa.Template_Promo__c = true;
		trattativa.Periodo_Al__c = periodoAl;
        trattativa.PromozioneKIT__c = true;
        trattativa.GG_Punto_Vendita__c = accgg.Id;
        trattativa.Sede_Invio_MO_NC__c = accgg.Id;
        insert trattativa;

        trattativa.Fase__c = '07';
        update trattativa;


        // Inserisco un corso
        Campaign promo 	= TestMethod_Data.createCampaign();
        promo.Name 		= 'PROVA';
        promo.Status 	= 'Aperta';
        promo.IsActive 	= true;
        promo.StartDate = date.Today() - 30;
        promo.EndDate 	= date.Today() + 30;
        promo.Type 		= 'Promozione';
		promo.Template_Promo_TO__c = trattativa.Id;
        promo.Trattativa__c = trattativa.Id;
        promo.Z_TargetTipo__c 		= 'Tutti';
        promo.Z_Tipo_Promozione__c 	= '08';
        promo.CondizioneFissa__c 	= 'Sconto Extra';
        //try {
        VariabiliStatiche.runInserimentoStatiMembri = false;
        insert promo;
        VariabiliStatiche.runInserimentoStatiMembri = true;

        List<Campaign> cmps = [Select Id,Status,Name,Description
        						from Campaign
        						WHERE Z_Template_Promo_TO__c <> null and
        								EndDate >= TODAY AND
         								Z_TargetTipo__c = 'Tutti' and
         								Campaign.Template_Promo_TO__r.Fase__c = '07' and
         								Status = 'Aperta' and
         								Type = 'Promozione'];

        String strCamp=SF1_AccountCampaignPromozioni.getPromozioni(accInst.Id);

        List<Camp> objCamp= (List<Camp>) JSON.deserialize(strCamp,List<Camp>.class);
    }
    	static testmethod void test2(){

    	//Creazione nuovo utente
		User us = TestMethod_Data.createUser();
		us.profileId = UserInfo.getProfileId();

		system.runAs(us){

			Utility__c util = new Utility__c();
			util.AreeCompetenzaOwnerTrattativa__c = 'M1;M2;M3;M4';
			insert util;

			//Creo il cap, la nazione e il codice oggetto per l'entità account
		    Z_CAP__c cap = TestMethod_Data.createCAP();
		    insert cap;

		    Z_Nazione__c nazione = TestMethod_data.createNazione();
		    insert nazione;

		    Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		    insert codOgg;

		    Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		    insert codServCS;

		    //Creazione custom setting per escludere campagna privacy contatto
		    TestMethod_Data.createCampaignCustomSetting();
		}

        //Creazione cliente
        Account accInst = TestMethod_Data.createAccount();
        accInst.Z_Provincia_sede_legale__c = '123';
        insert accInst;

        //Recupero campi Codice Servizi e Macro Cat dell'account
		/*accInst = [select id, Name, Z_Codice_Servizi__c,Z_MacroCat__c
					from Account
					where id=:accInst.Id];*/
		WFCAFGUtilities.stop = false;

        //Creazione referente
        Contact conInst = new Contact(AccountId						= accInst.Id,
        								Z_Nominativo_Principale__c	= true,
										Email						= 'same@email.it',
										firstName					= 'firstName',
										lastName					= 'lastName',
										Z_Codice_Servizi_Contatto__c= accInst.Z_Codice_Servizi__c,
										Z_MacroCat__c 				= accInst.Z_MacroCat__c);
        insert conInst;


        List<RecordType> rtList = [SELECT Id FROM RecordType WHERE SobjectType = 'Trattativa__c' AND DeveloperName = 'Bozza' LIMIT 1];
        String recordTypeIdBozza = rtList[0].Id;

        Date periodoDal = Date.today();
        Date periodoAl = periodoDal.addDays(2);

            Z_Nazione__c nazione = new Z_Nazione__c();
            nazione.Z_Codice__c = 'IT';
            insert nazione;
            Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
            co.Z_Oggetto__c =  'Cliente';
            co.Z_Ultimo_Utilizzato__c = 23;
            insert co;

            Account accgg = new Account();
            accgg.Z_Da_Prospect__c = true;
            accgg.Z_Codice_Servizi__c= '15645';
            accgg.Z_Descrizione_Nazione__c = nazione.Id;

            accgg.Name = 'accgg';
            accgg.Z_Partita_IVA__c = '00145541005';
            accgg.Z_Codice_Fiscale__c = '';
            accgg.BillingStreet = 'VIA PROVA 27';
            accgg.BillingCity = 'MILANO';
            accgg.BillingPostalCode = '21100';
            accgg.BillingState = 'VA';
            accgg.BillingCountry = 'IT';
            accgg.Z_CAP_Sede_Legale__c = '21019';
            accgg.Z_Localita_sede_legale__c = 'VARESE';
            accgg.Z_Provincia_sede_legale__c = 'VA';
            accgg.BillingCountry = 'IT';
            accgg.Z_Macrocategoria__c = 'ST';
            accgg.Z_Stato_Fatt__c = false;
            accgg.Z_MacroCat__c='GG';
            accgg.Z_Sede_Principale__c=true;
            accgg.Z_IDCliente__c = '001-23';
            insert accgg;
        Trattativa__c trattativa = new Trattativa__c();
        trattativa.Tipo_Trattativa__c = '06';
        trattativa.Tipo_Transfer_Order__c = 'Creazione da Account';
		trattativa.Modalita_Recupero__c = '	MR04';
		trattativa.Motivo_Spesa__c = '08';
		trattativa.Fase__c = '05';
        trattativa.NotePromo__c = 'testttt';
        trattativa.QuotaSpesaAttribuire__c = '30%';
        trattativa.Descrizione__c = 'test'+accInst.Name;
		trattativa.Canale__c = 'Sell out';
        trattativa.EnteAttribuzioneSpesa__c = 'M3';
		trattativa.RecordTypeId = recordTypeIdBozza;
		trattativa.Famiglia_Articolo__c = 'Articolo';
		trattativa.Descrizione__c = 'Questa non è una trattativa';
		trattativa.Cliente__c = accInst.Id;
		trattativa.Periodo_Dal__c = periodoDal;
        trattativa.Template_Promo__c = true;
		trattativa.Periodo_Al__c = periodoAl;
        trattativa.PromozioneKIT__c = true;
            trattativa.GG_Punto_Vendita__c = accgg.Id;
            trattativa.Sede_Invio_MO_NC__c = accgg.Id;
        insert trattativa;

       /* trattativa.Fase__c = '07';
        update trattativa;*/

	    /*Dario Buitta 2023-09-05 Pulizia
        Z_GGTrattativa__c newTrat = new Z_GGTrattativa__c();
        newTrat.Trattativa__c = trattativa.Id;
        newTrat.Z_IDAccount__c = accInst.Id;
        insert newTrat;*/

        // Inserisco un corso
        Campaign promo 	= TestMethod_Data.createCampaign();
        promo.Name 		= 'PROVA';
        promo.Status 	= 'Aperta';
        promo.IsActive 	= true;
        promo.StartDate = date.Today() - 30;
        promo.EndDate 	= date.Today() + 30;
        promo.Type 		= 'Promozione';
		promo.Template_Promo_TO__c = trattativa.Id;
        //promo.Trattativa__c = trattativa.Id;
        promo.Z_TargetTipo__c 		= 'Tutti';
        promo.Z_Tipo_Promozione__c 	= '08';
        promo.CondizioneFissa__c 	= 'Sconto Extra';
        //try {
        VariabiliStatiche.runInserimentoStatiMembri = false;
        insert promo;
        VariabiliStatiche.runInserimentoStatiMembri = true;

        List<CampaignMember> listMember = UtilTrattativa.recuperaMembroCampagna(promo.Id, conInst.Id);
            insert listMember;
        List<Campaign> cmps = [Select Id,Status,Name,Description
        						from Campaign
        						WHERE Z_Template_Promo_TO__c <> null and
        								EndDate >= TODAY AND
         								Z_TargetTipo__c = 'Tutti' and
         								Campaign.Template_Promo_TO__r.Fase__c = '07' and
         								Status = 'Aperta' and
         								Type = 'Promozione'];
        String camId = promo.Id;
        trattativa.CampaignId__c = camId.substring(0, camId.length()-3);
        trattativa.Template_Promo__c = true;
        update trattativa;
            id standardPricebookId = test.getStandardPricebookId();
            PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
            insert cs;
        Product2 p2 = new Product2();
        p2 = TestMethod_Data.createProdotto('CIVILE (CIV.)','CIV.',true);
        insert p2;

        Z_Righe_MDN__c rmdn = new Z_Righe_MDN__c();
        rmdn.Name = 'TUBO TAZ/TAIX (NO ACCESSORI)';
        rmdn.Z_Articolo__c = false;
        rmdn.Z_Clonato__c = true;
        rmdn.Z_Codice_prodotto__c = 'LG4-108-24';
        rmdn.Z_Conflpadrefiglio__c = false;
        rmdn.Z_Da_Approvare__c = false;
        rmdn.Z_Macrofamiglia__c = p2.Id;
        rmdn.Promozione__c = trattativa.CampaignId__c;
        rmdn.Z_Prodotto__c = p2.Id;
        rmdn.Z_RecordType_prodotto__c = '012200000009R8EAAU';
        rmdn.Z_Squadra__c = p2.Id;
        rmdn.Trattativa__c = trattativa.Id;
            Test.startTest();
        insert rmdn;

        String contactId = conInst.Id;
        String accName = accInst.Name;
        String accId = accInst.Id;
        String campaignId = camId.substring(0, camId.length()-3);


        Trattativa__c ttTr = new Trattativa__c();
        ttTr = UtilTrattativa.creaTrattativaDaTemplate(trattativa, promo, accInst.Id, accName, trattativa.Tipo_Transfer_Order__c);
        //insert ttTR;
        List<Z_Righe_MDN__c> listRigheMDN = new List<Z_Righe_MDN__c>();

            //LATRAP BICSWT-478 oggetto in disuso
		//UtilTrattativa.generaGGTrattativa(ttTR, trattativa);
        UtilTrattativa.getRigheTemplateTo(ttTR);

        SF1_AccountCampaignPromozioni.creaTrattativa(campaignId, contactId, accName, accId);
            UtilTrattativa.miniFakeMeth();

            UtilTrattativa.preparaRiga(ttTr,rmdn,1);
            UtilTrattativa.picklistTrattativa();
                    UtilTrattativa.getWrapperPicklist('Trattativa__c','Tipo_Trattativa__c');
        Test.stopTest();
    }
    public class Camp{

		public 	Campaign 	objCamp 	{get;set;}
        public 	boolean 	hasMember 	{get;set;}
				Account 	Acc 		{get;set;}
        		Contact 	Contatto 	{get;set;}

        public Camp(Campaign camp,Account a,Contact c,boolean flag){

            objCamp		= camp;
            hasMember	= flag;
            Acc			= a;
            Contatto	= c;
        }
    }

}