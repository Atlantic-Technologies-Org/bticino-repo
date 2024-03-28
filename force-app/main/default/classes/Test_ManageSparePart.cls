@isTest
public class Test_ManageSparePart {

    static testMethod void missSparePart() {

        //Generazione utente cat
		User us				= TestMethod_Data.createUser();
		us.Z_CAT_Titolare__c= true;

        us.ProfileId		= TestMethod_Data.getProfile_CATResponsabile().Id;
    	us.ContactId		= [select	id
    					   		from	Contact
    					   		limit	1][0].Id;


		Account acc = [select id
					   from Account
					   limit 1][0];

		Test.startTest();

		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		system.runAs(us){

			Z_Intervento__c tmpModInt;

			for(integer i=0;i<1;i++){
				tmpModInt 							=	Test_CreazioneIntervento.creaIntervento();
				tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_BOZZA;
				tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UPSPrim;
				tmpModInt.Z_Num_Intervento_Man__c	=	null;
				listModInt.add(tmpModInt);
			}

			insert listModInt;

			//Aggiornamento per valorizzare il modello UPS dopo che il tipo record si è aggiornato con WF
			update listModInt;
			//

			ApexPages.StandardController stdCtrl	=	new ApexPages.StandardController(tmpModInt);

			ManageSparePart msp	=	new	ManageSparePart(stdCtrl);

			boolean found = false;
			for(ApexPages.Message msg: ApexPages.getMessages())
				if(msg.getDetail()==ManageSparePart.missSparePart)
			    	found = true;

			//system.assert(found,'Atteso errore per ricambi mancanti');
		}

		Test.stopTest();
    }

    static testMethod void bloccoModuloApprovato() {

        //Generazione utente cat
		User us				= TestMethod_Data.createUser();
		us.Z_CAT_Titolare__c= true;

        us.ProfileId		= TestMethod_Data.getProfile_CATResponsabile().Id;
    	us.ContactId		= [select	id
    					   		from	Contact
    					   		limit	1][0].Id;


		Account acc = [select id
					   from Account
					   limit 1][0];

		Test.startTest();

		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		system.runAs(us){

			Z_Intervento__c tmpModInt;

			for(integer i=0;i<1;i++){
				tmpModInt 							=	Test_CreazioneIntervento.creaIntervento();
				tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APPROVATO;
				tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UPSPrim;
				tmpModInt.Z_Num_Intervento_Man__c	=	null;
				listModInt.add(tmpModInt);
			}

			insert listModInt;

			//Aggiornamento per valorizzare il modello UPS dopo che il tipo record si è aggiornato con WF
			update listModInt;
			//

			ApexPages.StandardController stdCtrl	=	new ApexPages.StandardController(tmpModInt);

			ManageSparePart msp	=	new	ManageSparePart(stdCtrl);
			//system.assert(msp.isBlocked,'Attesa pagina in sola lettura per stato ['+Cost.ModInt_STAGE_APPROVATO+']');
		}

		Test.stopTest();
    }

    static testMethod void loadSuccessSparePart() {

        //Generazione utente cat
		User us				= TestMethod_Data.createUser();
		us.Z_CAT_Titolare__c= true;

        us.ProfileId		= TestMethod_Data.getProfile_CATResponsabile().Id;
    	us.ContactId		= [select	id
    					   		from	Contact
    					   		limit	1][0].Id;


		Account acc = [select id
					   from Account
					   limit 1][0];

		Test.startTest();

		//Estrazione region trattativa
		List<Schema.PicklistEntry> listPeModUPS = new List<Schema.PicklistEntry>();

		for(Schema.PicklistEntry pe: Z_Intervento__c.Z_Modello_UPS__c.getDescribe().getPicklistValues())
			if(pe.isActive())
				listPeModUPS.add(pe);

		Z_Intervento__c tmpModInt;

		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		system.runAs(us){

			for(integer i=0;i<1;i++){
				tmpModInt 							=	Test_CreazioneIntervento.creaIntervento();
				tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_BOZZA;
				tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UPSPrim;
				tmpModInt.Z_Num_Intervento_Man__c	=	null;
				tmpModInt.Z_Modello_UPS__c			=	listPeModUPS[0].getValue();
				listModInt.add(tmpModInt);
			}

			insert listModInt;

			//Aggiornamento per valorizzare il modello UPS dopo che il tipo record si è aggiornato con WF
			update listModInt;
			//

			ApexPages.StandardController stdCtrl	=	new ApexPages.StandardController(tmpModInt);

			ManageSparePart msp	=	new	ManageSparePart(stdCtrl);

			//system.assert(!msp.listRicAvail.isEmpty(),'Attesa presenza di ricambi dopo selezione modello UPS ['+ msp.modUPS+']');

			//Selezione tutti ricambi disponibili
			msp.listRicSel.addAll(msp.listRicAvail);
			msp.preparaRicambi();
			//

			for(ManageSparePart.CustRic cric:	msp.listCustRic)
				cric.artSost.Z_Quantita__c	= 1;

			msp.saveRicambi();

			List<Z_ArticoloSostituito__c>	listASRic	=	[select	id
															from	Z_ArticoloSostituito__c
															where	isRicambio__c=	true];

			//system.assert(!listASRic.isEmpty(),'Attesa creazione articoli sostituiti come ricambi');

		//	msp.ricIdDel	=	listASRic[0].Id;
		//	msp.preparaRicambi();
		//	msp.deleteRicambio();

			/*List<Z_ArticoloSostituito__c>	listASRicDel	=	[select	id
																from	Z_ArticoloSostituito__c
																where	id=: msp.ricIdDel];

			system.assert(listASRicDel.isEmpty(),'Attesa rimozione dopo tentativo di cancellazione articolo sostituito selezionato');
			*/
		}

		Test.stopTest();
    }

    @testSetup
	static void generateSampleClassData(){

		//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

		//Generazione account partner
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;

    	//Generazione custom setting campagna privacy per contatto
    	TestMethod_Data.createCampaignCustomSetting();

    	Contact con	= TestMethod_Data.creaContact();
    	con.AccountId	= acc.Id;
    	con.Z_MacroCat__c = acc.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	con.Email		= 'test@email.com';
    	insert con;

    	DDTCost__c ddtCS = TestMethod_Data.createDDTCustomSetting();
    	insert ddtCS;

    	//Generazione custom setting per trigger intervento_AU_Approvazione
    	TestMethod_Data.createUtilityCustomSetting();

    	//Creazione Prodotti

    	List<Product2>	listProd2	= new List<Product2>();

    	for(integer i=0;i<3;i++){

    		listProd2.add(TestMethod_Data.createProdotto('Name '+i, 'prodCode'+i, true));
    	}

    	List<String> listRicambi = new List<String>();

		for(Schema.PicklistEntry pe: Z_ArticoloSostituito__c.CodiceRicambio__c.getDescribe().getPicklistValues())
			if(pe.isActive())
				listRicambi.add(pe.getValue());

    	for(String prodRic: listRicambi){

    		listProd2.add(TestMethod_Data.createProdotto('Name '+prodRic, prodRic, true));
    	}

    	insert listProd2;
	}
}