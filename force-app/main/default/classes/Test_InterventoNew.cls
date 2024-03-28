@isTest
public class Test_InterventoNew {
	
	static testMethod void Test_InterventoTrigger(){
		
		//Generazione utente cat
		User us			= TestMethod_Data.createUser();
        us.ProfileId	= TestMethod_Data.getProfile_CATResponsabile().Id;
        //La classe di test crea un solo contatto
    	us.ContactId	= [select id 
    					   from Contact
    					   limit 1][0].Id;
    	us.Z_CAT_Titolare__c= true;
		
		Account acc = [select id
					   from Account
					   limit 1][0];
		
		Test.startTest();
		system.runAs(us){
			
			//Generazione interventi UPS
			List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
			Z_Intervento__c tmpModInt;
			
			for(integer i=0;i<3;i++){
				tmpModInt 							=	Test_CreazioneIntervento.creaIntervento();
				tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_BOZZA;
				tmpModInt.Z_Tipo_Intervento__c		=	'UPS';
				if (i==2) {
					tmpModInt.Z_Tipo_Intervento__c	=	Cost.MODINT_TIPO_UpsPrim;
					tmpModInt.Z_SerialNumber__c		=	'K31M407000';
				}
				tmpModInt.Z_Num_Intervento_Man__c	= null;
				listModInt.add(tmpModInt);
			}
			
			insert listModInt;
			
			Callout_SerialNumber.WS_getArticolo_Intervento(listModInt.get(2).Id);
			
			//Generazione ODS per coprire trigger
			List<Z_OrdineServizio__c> listODS = new List<Z_OrdineServizio__c>();
			for(Z_Intervento__c modInt: listModInt)
				listODS.add(TestMethod_Data.createODS(acc, 'tipoOds'));			
			insert listODS;
			
			//Associazione modulo intervento-ods
			List<Z_Intervento__c> listModIntNew = new List<Z_Intervento__c>();
			integer size= listModInt.size();
			for(integer i=0;i<size;i++)
				listModIntNew.add(new Z_Intervento__c(Id= listModInt[i].Id, 
													  Z_OrdineServizioID__c = listODS[i].Id));
			update listModIntNew;
			
			//Generazione custom setting per generazione casi per trigger Caso_BI_BU_Controllo_Campi
    		Casi__c casiCS = TestMethod_Data.createCasiCustomSetting();
    		insert casiCS;
			
			//Generazione ticket per coprire ticket
			List<Case> listTkt = new List<Case>();
			for(Z_Intervento__c modInt: listModInt)	
				listTkt.add(TestMethod_Data.createCase());
			
            //20/11/2020:Aborsani:commented for test methods
			//insert listTkt;
			
			//Associazione modulo intervento-ticket
			for(integer i=0;i<size;i++){
				listModIntNew[i].Z_Ticket__c 			= listTkt[i].Id;
				listModIntNew[i].Z_OrdineServizioID__c 	= null;
			}
			update listModIntNew;
			
			Test.stopTest();
		}
	}
	
	static testMethod void ApprMod_UserNotEnabled(){
		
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
			
			for(integer i=0;i<3;i++){
				tmpModInt 							=	Test_CreazioneIntervento.creaIntervento();
				tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_BOZZA;
				tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_AMM;
				tmpModInt.Z_Num_Intervento_Man__c	=	null;
				listModInt.add(tmpModInt);
			}
			
			insert listModInt;
		}
		
		//Creazione utente altro profilo
		User usStcAdm		= TestMethod_Data.createUser();
        usStcAdm.ProfileId	= TestMethod_Data.getProfileByName(Cost.Profile_Name_STCADM).Id;
        system.runAs(usStcAdm){
        	
        	//Tentativo invio in approvazione
        	String retVal	=	Approvazione_ModInt.ApproveModInt(listModInt[0].Id);
        	system.assert(retVal==Approvazione_ModInt.userNotEnabled, 'Atteso messaggio ['+Approvazione_ModInt.userNotEnabled+'] anziché ['+retVal+']');
        }
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_BuoniRequired(){
		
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
			
			for(integer i=0;i<3;i++){
				tmpModInt 							=	Test_CreazioneIntervento.creaIntervento();
				tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_BOZZA;
				tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_AMM;
				tmpModInt.Z_OrigineServizio__c 		=	Cost.ModInt_OrigServiz_Buoni;
				tmpModInt.Z_Num_Intervento_Man__c	=	null;
				listModInt.add(tmpModInt);
			}
			
			insert listModInt;
			
			//Tentativo invio in approvazione
			String retVal	=	Approvazione_ModInt.ApproveModInt(listModInt[0].Id);
        	system.assert(retVal==Approvazione_ModInt.msgBuonoRequired, 'Atteso messaggio ['+Approvazione_ModInt.msgBuonoRequired+'] anziché ['+retVal+']');
		}
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_MissContoGenerico(){
		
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
			
			for(integer i=0;i<3;i++){
				tmpModInt 							=	Test_CreazioneIntervento.creaIntervento();
				tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_BOZZA;
				tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_AMM;
				tmpModInt.Z_Num_Intervento_Man__c	=	null;
				listModInt.add(tmpModInt);
			}
			
			insert listModInt;
			
			//Tentativo invio in approvazione
			String retVal	=	Approvazione_ModInt.ApproveModInt(listModInt[0].Id);
        	system.assert(retVal==Approvazione_ModInt.msgMissContoGenerico, 'Atteso messaggio ['+Approvazione_ModInt.msgMissContoGenerico+'] anziché ['+retVal+']');
		}
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_InitContoAdmin(){
		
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
		
		//Creazione conto amministrativo generico
		Z_ContoAmministrativo__c conAmm	=	Test_CreazioneIntervento.creaContoAmm('conto admin generico');
		insert conAmm;
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		system.runAs(us){
			
			Z_Intervento__c tmpModInt;
			
			for(integer i=0;i<3;i++){
				tmpModInt 							=	Test_CreazioneIntervento.creaIntervento();
				tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APERTO;
				tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_AMM;
				tmpModInt.Z_Num_Intervento_Man__c	=	null;
				listModInt.add(tmpModInt);
			}
			
			insert listModInt;
			
			Id tmpModIntId	=	listModInt[0].Id;
			
			//Tentativo invio in approvazione
			String retVal	=	Approvazione_ModInt.ApproveModInt(listModInt[0].Id);
			
			Map<Id, Z_Intervento__c>	mapModIntCheck	=	checkInterventi(listModInt);
			tmpModInt	=	mapModIntCheck.get(tmpModIntId);
						
        	system.assert(retVal==null && tmpModInt.Z_Stato__c	==	Cost.ModInt_STAGE_CHIUSO,
        					'Atteso invio in approvazione con successo anziché ['+retVal+'].'+
        					'Atteso stato ['+ Cost.ModInt_STAGE_CHIUSO+'] anziché ['+ tmpModInt.Z_Stato__c +']');
        					
        	//Ripetizione operazione per copertura eccezione
        	retVal	=	Approvazione_ModInt.ApproveModInt(listModInt[0].Id);
        	system.assert(retVal!=null, 'Attesa eccezione per valore nullo anziché operazione avvenuta con successo');
		}
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_InitContoGenerico(){
		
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
		
		//Creazione conto amministrativo generico
		List<Z_ContoAmministrativo__c>	listConAmm	=	new List<Z_ContoAmministrativo__c>();
		listConAmm.add(Test_CreazioneIntervento.creaContoAmm('conto admin generico'));
		insert listConAmm;
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		system.runAs(us){
			
			Z_Intervento__c tmpModInt;
			
			for(integer i=0;i<3;i++){
				tmpModInt 							=	Test_CreazioneIntervento.creaIntervento();
				tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APERTO;
				tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_AMM;
				tmpModInt.Z_Num_Intervento_Man__c	=	null;
				listModInt.add(tmpModInt);
			}
			
			insert listModInt;
			
			Id tmpModIntId	=	listModInt[0].Id;
			
			//Tentativo invio in approvazione
			String retVal	=	Approvazione_ModInt.ApproveModInt(listModInt[0].Id);
			
			Map<Id, Z_Intervento__c>	mapModIntCheck	=	checkInterventi(listModInt);
			tmpModInt	=	mapModIntCheck.get(tmpModIntId);
						
        	system.assert(retVal==null,'Atteso invio in approvazione con successo anziché ['+retVal+']');
        					
        	system.assert(tmpModInt.Z_Stato__c==Cost.ModInt_STAGE_CHIUSO,
        					'Atteso stato ['+ Cost.ModInt_STAGE_CHIUSO+'] anziché ['+ tmpModInt.Z_Stato__c +']');
        	
        	Z_ContoAmministrativo__c conAmm	= listConAmm[0];
        				
        	system.assert(tmpModInt.Z_ContoAmministrativoId__c==conAmm.Id,
        					'Attesa associazione con conto amministrativo ['+conAmm.Id+'] invece di ['+ tmpModInt.Z_ContoAmministrativoId__c+']');
		}
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_InitContoAdminTipoModulo(){
		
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
		
		Z_ContoAmministrativo__c	conAmm;
		
		//Creazione conti amministrativi per coprire combinazioni di ricerca
		List<Z_ContoAmministrativo__c>	listConAmm	=	new List<Z_ContoAmministrativo__c>();
		
		conAmm	=	Test_CreazioneIntervento.creaContoAmm('fake conto admin');
		conAmm.Z_TipoModulo__c				=	Cost.MODINT_TIPO_AMM;
		conAmm.Z_TipoServizio__c			=	'Fake tipo servizio';
		listConAmm.add(conAmm);
		
		listConAmm.add(Test_CreazioneIntervento.creaContoAmm('conto admin generico'));
		
		conAmm								=	Test_CreazioneIntervento.creaContoAmm('other con amm1');
		conAmm.Z_TipoModulo__c				=	'Fake tipo modulo';
		conAmm.Z_TipoServizio__c			=	null;
		conAmm.Z_SottoTipoServizio__c		=	'Fake sotto tipo servizio';
		listConAmm.add(conAmm);
		
		conAmm								=	Test_CreazioneIntervento.creaContoAmm('other con amm2');
		conAmm.Z_TipoModulo__c				=	Cost.MODINT_TIPO_AMM;
		conAmm.Z_TipoServizio__c			=	'Fake tipo servizio';
		conAmm.Z_SottoTipoServizio__c		=	'My sotto tipo servizio';
		listConAmm.add(conAmm);
		
		conAmm								=	Test_CreazioneIntervento.creaContoAmm('other con amm3');
		conAmm.Z_TipoModulo__c				=	Cost.MODINT_TIPO_AMM;
		conAmm.Z_TipoServizio__c			=	'My tipo servizio';
		conAmm.Z_SottoTipoServizio__c		=	'Fake sotto tipo servizio';
		listConAmm.add(conAmm);
		
		conAmm								=	Test_CreazioneIntervento.creaContoAmm('other con amm4');
		conAmm.Z_TipoModulo__c				=	Cost.MODINT_TIPO_AMM;
		conAmm.Z_TipoServizio__c			=	'My tipo servizio';
		conAmm.Z_SottoTipoServizio__c		=	'My sotto tipo servizio';
		listConAmm.add(conAmm);
		insert listConAmm;
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		system.runAs(us){
			
			Z_Intervento__c tmpModInt;
			
			for(integer i=0;i<3;i++){
				tmpModInt 							=	Test_CreazioneIntervento.creaIntervento();
				tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APERTO;
				tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_AMM;
				tmpModInt.Z_Num_Intervento_Man__c	=	null;
				tmpModInt.Z_Tipo_Amminstrativo__c	=	conAmm.Z_TipoServizio__c;
				tmpModInt.Z_OrigineServizio__c		=	conAmm.Z_SottoTipoServizio__c;
				listModInt.add(tmpModInt);
			}
			
			insert listModInt;
			
			Id tmpModIntId	=	listModInt[0].Id;
			
			//Tentativo invio in approvazione
			String retVal	=	Approvazione_ModInt.ApproveModInt(listModInt[0].Id);
			
			Map<Id, Z_Intervento__c>	mapModIntCheck	=	checkInterventi(listModInt);
			tmpModInt	=	mapModIntCheck.get(tmpModIntId);
						
        	system.assert(retVal==null,'Atteso invio in approvazione con successo anziché ['+retVal+']');
        					
        	system.assert(tmpModInt.Z_Stato__c==Cost.ModInt_STAGE_CHIUSO,
        					'Atteso stato ['+ Cost.ModInt_STAGE_CHIUSO+'] anziché ['+ tmpModInt.Z_Stato__c +']');
        					
        	system.assert(tmpModInt.Z_ContoAmministrativoId__c==conAmm.Id,
        					'Attesa associazione con conto amministrativo ['+conAmm.Id+'] invece di ['+ tmpModInt.Z_ContoAmministrativoId__c+']');
		}
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_InitContoUPSTipoModulo(){
		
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
		
		Z_ContoAmministrativo__c	conAmm;
		
		//Creazione conti amministrativi per coprire combinazioni di ricerca
		List<Z_ContoAmministrativo__c>	listConAmm	=	new List<Z_ContoAmministrativo__c>();
		
		conAmm	=	Test_CreazioneIntervento.creaContoAmm('fake conto admin');
		conAmm.Z_TipoModulo__c				=	Cost.MODINT_TIPO_UpsPrim;
		conAmm.Z_TipoServizio__c			=	'Fake tipo servizio';
		listConAmm.add(conAmm);
		
		listConAmm.add(Test_CreazioneIntervento.creaContoAmm('conto admin generico'));
		
		conAmm								=	Test_CreazioneIntervento.creaContoAmm('other con amm1');
		conAmm.Z_TipoModulo__c				=	'Fake tipo modulo';
		conAmm.Z_TipoServizio__c			=	null;
		conAmm.Z_SottoTipoServizio__c		=	'Fake sotto tipo servizio';
		listConAmm.add(conAmm);
		
		conAmm								=	Test_CreazioneIntervento.creaContoAmm('other con amm2');
		conAmm.Z_TipoModulo__c				=	Cost.MODINT_TIPO_UpsPrim;
		conAmm.Z_TipoServizio__c			=	'Fake tipo servizio';
		conAmm.Z_SottoTipoServizio__c		=	'My sotto tipo servizio';
		listConAmm.add(conAmm);
		
		conAmm								=	Test_CreazioneIntervento.creaContoAmm('other con amm3');
		conAmm.Z_TipoModulo__c				=	Cost.MODINT_TIPO_UpsPrim;
		conAmm.Z_TipoServizio__c			=	'My tipo servizio';
		conAmm.Z_SottoTipoServizio__c		=	'Fake sotto tipo servizio';
		listConAmm.add(conAmm);
		
		conAmm								=	Test_CreazioneIntervento.creaContoAmm('other con amm4');
		conAmm.Z_TipoModulo__c				=	Cost.MODINT_TIPO_UpsPrim;
		conAmm.Z_TipoServizio__c			=	'My tipo servizio';
		conAmm.Z_SottoTipoServizio__c		=	'My sotto tipo servizio';
		listConAmm.add(conAmm);
		insert listConAmm;
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		
		Z_Intervento__c tmpModInt;
			
		for(integer i=0;i<3;i++){
			tmpModInt							=	Test_CreazioneIntervento.creaIntervento();
			tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APERTO;
			tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UpsPrim;
			tmpModInt.Z_Num_Intervento_Man__c	=	null;
			tmpModInt.Z_TipoAssistenza__c		=	conAmm.Z_TipoServizio__c;
			tmpModInt.Z_Garanzia__c				=	conAmm.Z_SottoTipoServizio__c;
			tmpModInt.Z_OrigineServizio__c		=	conAmm.Z_SottoTipoServizio__c;
			tmpModInt.Z_Modello_UPS__c			=	'My Model';
			tmpModInt.Z_CAT__c					=	acc.Id;
			listModInt.add(tmpModInt);
		}
		
		Z_Tariffa__c tar			=	Test_CreazioneIntervento.creaTariffa(tmpModInt.Z_Tipo_Intervento__c, tmpModInt.Z_TipoAssistenza__c);
		tar.Z_Modello__c			=	tmpModInt.Z_Modello_UPS__c;
		tar.Z_OrigineServizio__c	=	tmpModInt.Z_OrigineServizio__c;
		insert tar;
		
		Z_TariffaCAT__c tarCAT		=	Test_CreazioneIntervento.creaTariffaCat(acc, tar);
		insert tarCAT;
		
		//for(Z_Intervento__c modInt: listModInt){
		//	
		//	modInt.Z_TariffaUPS__c			=	tarCAT.Id;
		//}
			
		system.runAs(us){
			
			insert listModInt;
			
			Id tmpModIntId	=	listModInt[0].Id;
			
			//Tentativo invio in approvazione
			String retVal	=	Approvazione_ModInt.ApproveModInt(listModInt[0].Id);
			
			Map<Id, Z_Intervento__c>	mapModIntCheck	=	checkInterventi(listModInt);
			tmpModInt	=	mapModIntCheck.get(tmpModIntId);
						
        	system.assert(retVal==null,'Atteso invio in approvazione con successo anziché ['+retVal+']');
        					
        	system.assert(tmpModInt.Z_Stato__c==Cost.ModInt_STAGE_CHIUSO,
        					'Atteso stato ['+ Cost.ModInt_STAGE_CHIUSO+'] anziché ['+ tmpModInt.Z_Stato__c +']');
        					
        	system.assert(tmpModInt.Z_ContoAmministrativoId__c==conAmm.Id,
        					'Attesa associazione con conto amministrativo ['+conAmm.Id+'] invece di ['+ tmpModInt.Z_ContoAmministrativoId__c+']');
		}
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_InitArticoliSost(){
		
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
		
		Z_ContoAmministrativo__c	conAmm;
		
		//Creazione conto amministrativo
		List<Z_ContoAmministrativo__c>	listConAmm	=	new List<Z_ContoAmministrativo__c>();
		listConAmm.add(Test_CreazioneIntervento.creaContoAmm('conto admin generico'));
		insert listConAmm;
		
		conAmm	=	listConAmm[0];
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		
		Z_Intervento__c tmpModInt;
			
		for(integer i=0;i<3;i++){
			tmpModInt							=	Test_CreazioneIntervento.creaIntervento();
			tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APERTO;
			tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UpsPrim;
			tmpModInt.Z_Num_Intervento_Man__c	=	null;
			tmpModInt.Z_TipoAssistenza__c		=	'My tipo servizio';
			tmpModInt.Z_Garanzia__c				=	'My Garanzia';
			tmpModInt.Z_OrigineServizio__c		=	'My Sotto tipo servizio';
			tmpModInt.Z_Modello_UPS__c			=	'My Model';
			tmpModInt.Z_CAT__c					=	acc.Id;
			listModInt.add(tmpModInt);
		}
		
		List<Product2>	listProd	=	[select id
										from	Product2];
		
		system.runAs(us){
			
			insert listModInt;
			
			List<Z_ArticoloSostituito__c>	listArtSost	=	new List<Z_ArticoloSostituito__c>();
			
			Z_ArticoloSostituito__c artSost;
			for(Z_Intervento__c	modInt:	listModInt){
			
				for(Product2 prod:	listProd){
					
					artSost				=	Test_CreazioneIntervento.createArticoloSost(modInt, prod, prod);
					artSost.Z_Stato__c	=	Cost.ArtSost_Stato_DaSpedire;
					listArtSost.add(artSost);
				}
			}
			insert listArtSost;
			
			Id tmpModIntId	=	listModInt[0].Id;
			
			//Tentativo invio in approvazione
			String retVal	=	Approvazione_ModInt.ApproveModInt(listModInt[0].Id);
			
			Map<Id, Z_Intervento__c>	mapModIntCheck	=	checkInterventi(listModInt);
			tmpModInt	=	mapModIntCheck.get(tmpModIntId);
						
        	system.assert(retVal!=null && retVal.contains(Approvazione_ModInt.suffixArtSostMiss), 'Atteso prodotto mancante anziché messaggio ['+retVal+']');
        					
        	system.assert(tmpModInt.Z_Stato__c==Cost.ModInt_STAGE_APERTO,
        					'Atteso stato ['+ Cost.ModInt_STAGE_APERTO+'] anziché ['+ tmpModInt.Z_Stato__c +']');
        					
		}
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_InitArtSostContoDepQtaNotEnough(){
		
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
		
		Z_ContoAmministrativo__c	conAmm;
		
		//Creazione conto amministrativo
		List<Z_ContoAmministrativo__c>	listConAmm	=	new List<Z_ContoAmministrativo__c>();
		listConAmm.add(Test_CreazioneIntervento.creaContoAmm('conto admin generico'));
		insert listConAmm;
		
		conAmm	=	listConAmm[0];
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		
		Z_Intervento__c tmpModInt;
			
		for(integer i=0;i<3;i++){
			tmpModInt							=	Test_CreazioneIntervento.creaIntervento();
			tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APERTO;
			tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UpsPrim;
			tmpModInt.Z_Num_Intervento_Man__c	=	null;
			tmpModInt.Z_TipoAssistenza__c		=	'My tipo servizio';
			tmpModInt.Z_Garanzia__c				=	'My Garanzia';
			tmpModInt.Z_OrigineServizio__c		=	'My Sotto tipo servizio';
			tmpModInt.Z_Modello_UPS__c			=	'My Model';
			tmpModInt.Z_CAT__c					=	acc.Id;
			listModInt.add(tmpModInt);
		}
		
		List<Product2>	listProd	=	[select id
										from	Product2];
		
		//Creazione conto deposito
		List<Z_ContoDeposito__c>	listContDep	=	new	List<Z_ContoDeposito__c>();
		Z_ContoDeposito__c contDep;
		for(Product2 prod:	listProd){
			
			contDep					=	Test_CreazioneIntervento.creaContoDepNew(prod, acc);
			contDep.Z_Quantita__c	=	0;
			
			listContDep.add(contDep);
		}
		insert listContDep;
		
		system.runAs(us){
			
			insert listModInt;
			
			List<Z_ArticoloSostituito__c>	listArtSost	=	new List<Z_ArticoloSostituito__c>();
			
			Z_ArticoloSostituito__c artSost;
			for(Z_Intervento__c	modInt:	listModInt){
			
				for(Product2 prod:	listProd){
					
					artSost				=	Test_CreazioneIntervento.createArticoloSost(modInt, prod, prod);
					artSost.Z_Stato__c	=	Cost.ArtSost_Stato_DaSpedire;
					listArtSost.add(artSost);
				}
			}
			insert listArtSost;
			
			Id tmpModIntId	=	listModInt[0].Id;
			
			//Tentativo invio in approvazione
			String retVal	=	Approvazione_ModInt.ApproveModInt(listModInt[0].Id);
			
			Map<Id, Z_Intervento__c>	mapModIntCheck	=	checkInterventi(listModInt);
			tmpModInt	=	mapModIntCheck.get(tmpModIntId);
						
        	system.assert(retVal!=null && retVal.contains(Approvazione_ModInt.qtyNotEnough), 'Attesa qta non sufficiente anziché messaggio ['+retVal+']');
        					
        	system.assert(tmpModInt.Z_Stato__c==Cost.ModInt_STAGE_APERTO,
        					'Atteso stato ['+ Cost.ModInt_STAGE_APERTO+'] anziché ['+ tmpModInt.Z_Stato__c +']');
        					
		}
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_InitArtSostContoDepQtaPartial(){
		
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
		
		Z_ContoAmministrativo__c	conAmm;
		
		//Creazione conto amministrativo
		List<Z_ContoAmministrativo__c>	listConAmm	=	new List<Z_ContoAmministrativo__c>();
		listConAmm.add(Test_CreazioneIntervento.creaContoAmm('conto admin generico'));
		insert listConAmm;
		
		conAmm	=	listConAmm[0];
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		
		Z_Intervento__c tmpModInt;
			
		for(integer i=0;i<3;i++){
			tmpModInt							=	Test_CreazioneIntervento.creaIntervento();
			tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APERTO;
			tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UpsPrim;
			tmpModInt.Z_Num_Intervento_Man__c	=	null;
			tmpModInt.Z_TipoAssistenza__c		=	'My tipo servizio';
			tmpModInt.Z_Garanzia__c				=	'My Garanzia';
			tmpModInt.Z_OrigineServizio__c		=	'My Sotto tipo servizio';
			tmpModInt.Z_Modello_UPS__c			=	'My Model';
			tmpModInt.Z_CAT__c					=	acc.Id;
			listModInt.add(tmpModInt);
		}
		
		List<Product2>	listProd	=	[select id
										from	Product2];
		
		//Creazione conto deposito
		List<Z_ContoDeposito__c>	listContDep	=	new	List<Z_ContoDeposito__c>();
		Z_ContoDeposito__c contDep, contDepCheck;
		
		for(Product2 prod:	listProd){
			
			contDep					=	Test_CreazioneIntervento.creaContoDepNew(prod, acc);
			contDep.Z_Quantita__c	=	9;
			
			listContDep.add(contDep);
			
			//escludo di proposito un articolo per coprire il controllo sugli articoli sostituiti
			break;
			//
		}
		insert listContDep;
		
		String retVal;
		List<Z_ArticoloSostituito__c>	listArtSost	=	new List<Z_ArticoloSostituito__c>();
		Id tmpModIntId;
		
		system.runAs(us){
			
			insert listModInt;
			
			Z_ArticoloSostituito__c artSost;
			for(Z_Intervento__c	modInt:	listModInt){
			
				for(Product2 prod:	listProd){
					
					artSost				=	Test_CreazioneIntervento.createArticoloSost(modInt, prod, prod);
					artSost.Z_Stato__c	=	Cost.ArtSost_Stato_DaSpedire;
					listArtSost.add(artSost);
				}
			}
			insert listArtSost;
			
			tmpModIntId	=	listModInt[0].Id;
			
			//Tentativo invio in approvazione
			retVal	=	Approvazione_ModInt.ApproveModInt(listModInt[0].Id);
		}
		
		Map<Id, Z_Intervento__c>	mapModIntCheck	=	checkInterventi(listModInt);
		tmpModInt	=	mapModIntCheck.get(tmpModIntId);
					
    	system.assert(retVal!=null && retVal.contains(Approvazione_ModInt.suffixArtSostMiss),
    					'Attesa qta non sufficiente anziché messaggio ['+retVal+']');
    							
		system.assert(tmpModInt.Z_Stato__c==Cost.ModInt_STAGE_APERTO,
        				'Atteso stato ['+ Cost.ModInt_STAGE_APERTO+'] anziché ['+ tmpModInt.Z_Stato__c +']');
        					
		Test.stopTest();
	}
	
	static testMethod void ApprMod_InitArtSostContoDepQtaEnough(){
		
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
		
		Z_ContoAmministrativo__c	conAmm;
		
		//Creazione conto amministrativo
		List<Z_ContoAmministrativo__c>	listConAmm	=	new List<Z_ContoAmministrativo__c>();
		listConAmm.add(Test_CreazioneIntervento.creaContoAmm('conto admin generico'));
		insert listConAmm;
		
		conAmm	=	listConAmm[0];
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		
		Z_Intervento__c tmpModInt;
			
		for(integer i=0;i<3;i++){
			tmpModInt							=	Test_CreazioneIntervento.creaIntervento();
			tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APERTO;
			tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UpsPrim;
			tmpModInt.Z_Num_Intervento_Man__c	=	null;
			tmpModInt.Z_TipoAssistenza__c		=	'My tipo servizio';
			tmpModInt.Z_Garanzia__c				=	'My Garanzia';
			tmpModInt.Z_OrigineServizio__c		=	'My Sotto tipo servizio';
			tmpModInt.Z_Modello_UPS__c			=	'My Model';
			tmpModInt.Z_CAT__c					=	acc.Id;
			listModInt.add(tmpModInt);
		}
		
		List<Product2>	listProd	=	[select id
										from	Product2];
		
		//Creazione conto deposito
		List<Z_ContoDeposito__c>	listContDep	=	new	List<Z_ContoDeposito__c>();
		Z_ContoDeposito__c contDep, contDepCheck;
		
		for(Product2 prod:	listProd){
			
			contDep					=	Test_CreazioneIntervento.creaContoDepNew(prod, acc);
			contDep.Z_Quantita__c	=	9;
			
			listContDep.add(contDep);
		}
		insert listContDep;
		
		String retVal;
		List<Z_ArticoloSostituito__c>	listArtSost	=	new List<Z_ArticoloSostituito__c>();
		Id tmpModIntId;
		
		system.runAs(us){
			
			insert listModInt;
			
			Z_ArticoloSostituito__c artSost;
			for(Z_Intervento__c	modInt:	listModInt){
			
				for(Product2 prod:	listProd){
					
					artSost				=	Test_CreazioneIntervento.createArticoloSost(modInt, prod, prod);
					artSost.Z_Stato__c	=	Cost.ArtSost_Stato_DaSpedire;
					listArtSost.add(artSost);
				}
			}
			insert listArtSost;
			
			tmpModIntId	=	listModInt[0].Id;
			
			//Tentativo invio in approvazione
			retVal	=	Approvazione_ModInt.ApproveModInt(listModInt[0].Id);
		}
		
		Map<Id, Z_Intervento__c>	mapModIntCheck	=	checkInterventi(listModInt);
		tmpModInt	=	mapModIntCheck.get(tmpModIntId);
					
    	system.assert(retVal==null, 'Atteso invio in approvazione con successo anziché messaggio ['+retVal+']');
    					
    	system.assert(tmpModInt.Z_Stato__c==Cost.ModInt_STAGE_CHIUSO,
    					'Atteso stato ['+ Cost.ModInt_STAGE_CHIUSO+'] anziché ['+ tmpModInt.Z_Stato__c +']');
    	
    	system.assert(tmpModInt.Z_ContoAmministrativoId__c==conAmm.Id,
    					'Attesa associazione con conto amministrativo ['+conAmm.Id+'] invece di ['+ tmpModInt.Z_ContoAmministrativoId__c+']');
		
		Map<Id, Z_ContoDeposito__c>	mapContDepOrig	=	createMapContoDep(listContDep);
    	Map<Id, Z_ContoDeposito__c>	mapContDepCheck	=	createMapContoDep(checkContoDep(acc));
		decimal qty, qtyCheck, qtyImp;
		
		for(Z_ArticoloSostituito__c	ai:	listArtSost){
			
			contDep			=	mapContDepOrig.get(ai.Z_Installato__c);
			contDepCheck	=	mapContDepCheck.get(ai.Z_Installato__c);
			qty				=	contDep.Z_Quantita__c - ai.Z_Quantita__c;
			qtyCheck		=	contDepCheck.Z_Disponibilita__c;
			qtyImp			=	contDepCheck.Z_Impegnato__c;
			
			system.assert(qty==qtyCheck,'Attesa quantità rimanente ['+qty+'] anziché ['+qtyCheck+']');
			system.assert(qtyImp==ai.Z_Quantita__c,'Atteso qta impegnata uguale a ['+qtyImp+'] anziché ['+ai.Z_Quantita__c+']');
		}
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_AnnullaApprov(){
		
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
		
		Z_ContoAmministrativo__c	conAmm;
		
		//Creazione conto amministrativo
		List<Z_ContoAmministrativo__c>	listConAmm	=	new List<Z_ContoAmministrativo__c>();
		listConAmm.add(Test_CreazioneIntervento.creaContoAmm('conto admin generico'));
		insert listConAmm;
		
		conAmm	=	listConAmm[0];
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		
		Z_Intervento__c tmpModInt;
			
		for(integer i=0;i<3;i++){
			tmpModInt							=	Test_CreazioneIntervento.creaIntervento();
			tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APPROVATO;
			tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UpsPrim;
			tmpModInt.Z_Num_Intervento_Man__c	=	null;
			tmpModInt.Z_TipoAssistenza__c		=	'My tipo servizio';
			tmpModInt.Z_Garanzia__c				=	'My Garanzia';
			tmpModInt.Z_OrigineServizio__c		=	'My Sotto tipo servizio';
			tmpModInt.Z_Modello_UPS__c			=	'My Model';
			tmpModInt.Z_CAT__c					=	acc.Id;
			listModInt.add(tmpModInt);
		}
		
		List<Product2>	listProd	=	[select id
										from	Product2];
		
		//Creazione conto deposito
		List<Z_ContoDeposito__c>	listContDep	=	new	List<Z_ContoDeposito__c>();
		Z_ContoDeposito__c contDep, contDepCheck;
		
		for(Product2 prod:	listProd){
			
			contDep					=	Test_CreazioneIntervento.creaContoDepNew(prod, acc);
			contDep.Z_Quantita__c	=	9;
			
			listContDep.add(contDep);
		}
		insert listContDep;
		
		String retVal;
		List<Z_ArticoloSostituito__c>	listArtSost	=	new List<Z_ArticoloSostituito__c>();
		Id tmpModIntId;
		
		system.runAs(us){
			
			insert listModInt;
			
			Z_ArticoloSostituito__c artSost;
			for(Z_Intervento__c	modInt:	listModInt){
			
				for(Product2 prod:	listProd){
					
					artSost				=	Test_CreazioneIntervento.createArticoloSost(modInt, prod, prod);
					artSost.Z_Stato__c	=	Cost.ArtSost_Stato_DaSpedire;
					listArtSost.add(artSost);
				}
			}
			insert listArtSost;
			
			tmpModIntId	=	listModInt[0].Id;
			
			//Tentativo invio in approvazione
			retVal	=	Approvazione_ModInt.RichiamaApproveModInt(listModInt[0].Id);
			
			system.assert(retVal!=null && retVal.containsIgnoreCase(Approvazione_ModInt.userNotEnabled),
							'Atteso utente non abilitato anziché messaggio ['+retVal+']');
		}
		
		Test.stopTest();
		
	}
	
	static testMethod void ApprMod_AnnullaApprovSTCADM(){
		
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
			
			for(integer i=0;i<3;i++){
				tmpModInt 							=	Test_CreazioneIntervento.creaIntervento();
				tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_BOZZA;
				tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_AMM;
				tmpModInt.Z_Num_Intervento_Man__c	=	null;
				listModInt.add(tmpModInt);
			}
			
			insert listModInt;
		}
		
		//Creazione utente altro profilo
		User usStcAdm		= TestMethod_Data.createUser();
        usStcAdm.ProfileId	= TestMethod_Data.getProfileByName(Cost.Profile_Name_STCADM).Id;
        system.runAs(usStcAdm){
        	
        	//Tentativo invio in approvazione
			String	retVal	=	Approvazione_ModInt.RichiamaApproveModInt(listModInt[0].Id);
			
			system.assert(retVal!=null && retVal.containsIgnoreCase(Approvazione_ModInt.userNotEnabled),
							'Atteso utente non abilitato anziché messaggio ['+retVal+']');
        }
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_AnnullaApprovOK(){
		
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
			
			for(integer i=0;i<3;i++){
				tmpModInt 							=	Test_CreazioneIntervento.creaIntervento();
				tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APPROVATO;
				tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_AMM;
				tmpModInt.Z_Num_Intervento_Man__c	=	null;
				listModInt.add(tmpModInt);
			}
			
			insert listModInt;
		}
		
		Map<Id, Z_Intervento__c>	mapModIntCheck = checkInterventi(listModInt);
		for(Z_Intervento__c modInt: mapModIntCheck.values())
			system.assert(modInt.Z_Stato__c==Cost.ModInt_STAGE_APPROVATO,
							'Atteso stato ['+Cost.ModInt_STAGE_APPROVATO+'] anziché ['+modInt.Z_Stato__c+']');
		
		//Creazione utente altro profilo
		User usStcAdm		= TestMethod_Data.createUser();
        usStcAdm.ProfileId	= TestMethod_Data.getProfileByName(Cost.Profile_Name_STCADM).Id;
        insert usStcAdm;
        
        //Abilitazione annullamento approvazione
        DefaultCat__c dfCS		=	Test_CreazioneIntervento.createDefaultCatCS();
        dfCS.setupOwnerId		=	usStcAdm.Id;
        dfCS.AnnulApprModInt__c	=	true;
        insert dfCS;
        //
        
        system.runAs(usStcAdm){
        	
        	//Tentativo invio in approvazione
			String	retVal	=	Approvazione_ModInt.RichiamaApproveModInt(listModInt[0].Id);
			
			system.assert(retVal!=null, 'Atteso errore perché autore invio iniziale non ammesso anziché messaggio ['+retVal+']');
        }
        
        system.runAs(new User(Id=UserInfo.getUserId())){
        	
	        //Tentativo invio in approvazione
			String	retVal	=	Approvazione_ModInt.RichiamaApproveModInt(listModInt[0].Id);
			system.assert(retVal==null, 'Attesa operazione con successo anziché messaggio ['+retVal+']');
			
        }
        
		Test.stopTest();
	}
	
	static testMethod void ApprMod_AnnullaApprovArtSost(){
		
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
		
		Z_ContoAmministrativo__c	conAmm;
		
		//Creazione conto amministrativo
		List<Z_ContoAmministrativo__c>	listConAmm	=	new List<Z_ContoAmministrativo__c>();
		listConAmm.add(Test_CreazioneIntervento.creaContoAmm('conto admin generico'));
		insert listConAmm;
		
		conAmm	=	listConAmm[0];
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		
		Z_Intervento__c tmpModInt;
			
		for(integer i=0;i<3;i++){
			tmpModInt							=	Test_CreazioneIntervento.creaIntervento();
			tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APPROVATO;
			tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UpsPrim;
			tmpModInt.Z_Num_Intervento_Man__c	=	null;
			tmpModInt.Z_TipoAssistenza__c		=	'My tipo servizio';
			tmpModInt.Z_Garanzia__c				=	'My Garanzia';
			tmpModInt.Z_OrigineServizio__c		=	'My Sotto tipo servizio';
			tmpModInt.Z_Modello_UPS__c			=	'My Model';
			tmpModInt.Z_CAT__c					=	acc.Id;
			listModInt.add(tmpModInt);
		}
		
		List<Product2>	listProd	=	[select id
										from	Product2];
		
		//Creazione conto deposito
		List<Z_ContoDeposito__c>	listContDep	=	new	List<Z_ContoDeposito__c>();
		Z_ContoDeposito__c contDep, contDepCheck;
		
		for(Product2 prod:	listProd){
			
			contDep					=	Test_CreazioneIntervento.creaContoDepNew(prod, acc);
			contDep.Z_Quantita__c	=	9;
			
			listContDep.add(contDep);
		}
		insert listContDep;
		
		String retVal;
		List<Z_ArticoloSostituito__c>	listArtSost	=	new List<Z_ArticoloSostituito__c>();
		Id tmpModIntId;
		
		system.runAs(us){
			
			insert listModInt;
			
			Z_ArticoloSostituito__c artSost;
			for(Z_Intervento__c	modInt:	listModInt){
			
				for(Product2 prod:	listProd){
					
					artSost				=	Test_CreazioneIntervento.createArticoloSost(modInt, prod, prod);
					artSost.Z_Stato__c	=	Cost.ArtSost_Stato_DaSpedire;
					listArtSost.add(artSost);
				}
			}
			insert listArtSost;
			
			tmpModIntId	=	listModInt[0].Id;
			
		}
		
		//Tentativo invio in approvazione
		retVal	=	Approvazione_ModInt.RichiamaApproveModInt(listModInt[0].Id);
		
		system.assert(retVal!=null && retVal.containsIgnoreCase(Approvazione_ModInt.qtyNotRestore),
						'Attesa qta non sufficiente per ripristino anziché messaggio ['+retVal+']');
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_AnnullaApprArtSostNoContDepPartial(){
		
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
		
		Z_ContoAmministrativo__c	conAmm;
		
		//Creazione conto amministrativo
		List<Z_ContoAmministrativo__c>	listConAmm	=	new List<Z_ContoAmministrativo__c>();
		listConAmm.add(Test_CreazioneIntervento.creaContoAmm('conto admin generico'));
		insert listConAmm;
		
		conAmm	=	listConAmm[0];
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		
		Z_Intervento__c tmpModInt;
			
		for(integer i=0;i<3;i++){
			tmpModInt							=	Test_CreazioneIntervento.creaIntervento();
			tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APPROVATO;
			tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UpsPrim;
			tmpModInt.Z_Num_Intervento_Man__c	=	null;
			tmpModInt.Z_TipoAssistenza__c		=	'My tipo servizio';
			tmpModInt.Z_Garanzia__c				=	'My Garanzia';
			tmpModInt.Z_OrigineServizio__c		=	'My Sotto tipo servizio';
			tmpModInt.Z_Modello_UPS__c			=	'My Model';
			tmpModInt.Z_CAT__c					=	acc.Id;
			listModInt.add(tmpModInt);
		}
		
		List<Product2>	listProd	=	[select id
										from	Product2];
		
		//Creazione conto deposito
		List<Z_ContoDeposito__c>	listContDep	=	new	List<Z_ContoDeposito__c>();
		Z_ContoDeposito__c contDep, contDepCheck;
		
		for(Product2 prod:	listProd){
			
			contDep					=	Test_CreazioneIntervento.creaContoDepNew(prod, acc);
			contDep.Z_Quantita__c	=	9;
			contDep.Z_Impegnato__c	=	contDep.Z_Quantita__c;
			
			listContDep.add(contDep);
			
			//Aggiunta di proposito per copertura metodi di test
			break;
			//
		}
		insert listContDep;
		
		String retVal;
		List<Z_ArticoloSostituito__c>	listArtSost	=	new List<Z_ArticoloSostituito__c>();
		Id tmpModIntId;
		
		system.runAs(us){
			
			insert listModInt;
			
			Z_ArticoloSostituito__c artSost;
			for(Z_Intervento__c	modInt:	listModInt){
			
				for(Product2 prod:	listProd){
					
					artSost				=	Test_CreazioneIntervento.createArticoloSost(modInt, prod, prod);
					artSost.Z_Stato__c	=	Cost.ArtSost_Stato_DaSpedire;
					listArtSost.add(artSost);
				}
			}
			insert listArtSost;
			
			tmpModIntId	=	listModInt[0].Id;
			
		}
		
		//Tentativo invio in approvazione
		retVal	=	Approvazione_ModInt.RichiamaApproveModInt(listModInt[0].Id);
		
		system.assert(retVal!=null && retVal.containsIgnoreCase(Approvazione_ModInt.suffixArtSostMiss),
						'Atteso conto deposito mancante anziché messaggio ['+retVal+']');
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_AnnullaApprArtSostNoRestore(){
		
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
		
		Z_ContoAmministrativo__c	conAmm;
		
		//Creazione conto amministrativo
		List<Z_ContoAmministrativo__c>	listConAmm	=	new List<Z_ContoAmministrativo__c>();
		listConAmm.add(Test_CreazioneIntervento.creaContoAmm('conto admin generico'));
		insert listConAmm;
		
		conAmm	=	listConAmm[0];
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		
		Z_Intervento__c tmpModInt;
			
		for(integer i=0;i<3;i++){
			tmpModInt							=	Test_CreazioneIntervento.creaIntervento();
			tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APPROVATO;
			tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UpsPrim;
			tmpModInt.Z_Num_Intervento_Man__c	=	null;
			tmpModInt.Z_TipoAssistenza__c		=	'My tipo servizio';
			tmpModInt.Z_Garanzia__c				=	'My Garanzia';
			tmpModInt.Z_OrigineServizio__c		=	'My Sotto tipo servizio';
			tmpModInt.Z_Modello_UPS__c			=	'My Model';
			tmpModInt.Z_CAT__c					=	acc.Id;
			listModInt.add(tmpModInt);
		}
		
		List<Product2>	listProd	=	[select id
										from	Product2];
		
		//Creazione conto deposito
		List<Z_ContoDeposito__c>	listContDep	=	new	List<Z_ContoDeposito__c>();
		Z_ContoDeposito__c contDep, contDepCheck;
		
		for(Product2 prod:	listProd){
			
			contDep					=	Test_CreazioneIntervento.creaContoDepNew(prod, acc);
			contDep.Z_Quantita__c	=	9;
			
			listContDep.add(contDep);
		}
		insert listContDep;
		
		String retVal;
		List<Z_ArticoloSostituito__c>	listArtSost	=	new List<Z_ArticoloSostituito__c>();
		Id tmpModIntId;
		
		system.runAs(us){
			
			insert listModInt;
			
			Z_ArticoloSostituito__c artSost;
			for(Z_Intervento__c	modInt:	listModInt){
			
				for(Product2 prod:	listProd){
					
					artSost				=	Test_CreazioneIntervento.createArticoloSost(modInt, prod, prod);
					artSost.Z_Stato__c	=	Cost.ArtSost_Stato_DaSpedire;
					listArtSost.add(artSost);
				}
			}
			insert listArtSost;
			
			tmpModIntId	=	listModInt[0].Id;
			
		}
		
		//Tentativo invio in approvazione
		retVal	=	Approvazione_ModInt.RichiamaApproveModInt(listModInt[0].Id);
		
		system.assert(retVal!=null && retVal.containsIgnoreCase(Approvazione_ModInt.qtyNotRestore),
						'Attesa qta non sufficiente per ripristino anziché messaggio ['+retVal+']');
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_AnnullaApprArtSostMissContDep(){
		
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
		
		Z_ContoAmministrativo__c	conAmm;
		
		//Creazione conto amministrativo
		List<Z_ContoAmministrativo__c>	listConAmm	=	new List<Z_ContoAmministrativo__c>();
		listConAmm.add(Test_CreazioneIntervento.creaContoAmm('conto admin generico'));
		insert listConAmm;
		
		conAmm	=	listConAmm[0];
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		
		Z_Intervento__c tmpModInt;
			
		for(integer i=0;i<3;i++){
			tmpModInt							=	Test_CreazioneIntervento.creaIntervento();
			tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APPROVATO;
			tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UpsPrim;
			tmpModInt.Z_Num_Intervento_Man__c	=	null;
			tmpModInt.Z_TipoAssistenza__c		=	'My tipo servizio';
			tmpModInt.Z_Garanzia__c				=	'My Garanzia';
			tmpModInt.Z_OrigineServizio__c		=	'My Sotto tipo servizio';
			tmpModInt.Z_Modello_UPS__c			=	'My Model';
			tmpModInt.Z_CAT__c					=	acc.Id;
			listModInt.add(tmpModInt);
		}
		
		List<Product2>	listProd	=	[select id
										from	Product2];
		
		String retVal;
		List<Z_ArticoloSostituito__c>	listArtSost	=	new List<Z_ArticoloSostituito__c>();
		Id tmpModIntId;
		
		system.runAs(us){
			
			insert listModInt;
			
			Z_ArticoloSostituito__c artSost;
			for(Z_Intervento__c	modInt:	listModInt){
			
				for(Product2 prod:	listProd){
					
					artSost				=	Test_CreazioneIntervento.createArticoloSost(modInt, prod, prod);
					artSost.Z_Stato__c	=	Cost.ArtSost_Stato_DaSpedire;
					listArtSost.add(artSost);
				}
			}
			insert listArtSost;
			
			tmpModIntId	=	listModInt[0].Id;
			
		}
		
		//Tentativo invio in approvazione
		retVal	=	Approvazione_ModInt.RichiamaApproveModInt(listModInt[0].Id);
		
		system.assert(retVal!=null && retVal.containsIgnoreCase(Approvazione_ModInt.suffixArtSostMiss),
						'Atteso articolo mancante a conto deposito anziché messaggio ['+retVal+']');
		
		Test.stopTest();
	}
	
	static testMethod void ApprMod_AnnullaApprArtSostRestoreOK(){
		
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
		
		Z_ContoAmministrativo__c	conAmm;
		
		//Creazione conto amministrativo
		List<Z_ContoAmministrativo__c>	listConAmm	=	new List<Z_ContoAmministrativo__c>();
		listConAmm.add(Test_CreazioneIntervento.creaContoAmm('conto admin generico'));
		insert listConAmm;
		
		conAmm	=	listConAmm[0];
		
		List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
		
		Z_Intervento__c tmpModInt;
			
		for(integer i=0;i<3;i++){
			tmpModInt							=	Test_CreazioneIntervento.creaIntervento();
			tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APPROVATO;
			tmpModInt.Z_Tipo_Intervento__c		=	Cost.MODINT_TIPO_UpsPrim;
			tmpModInt.Z_Num_Intervento_Man__c	=	null;
			tmpModInt.Z_TipoAssistenza__c		=	'My tipo servizio';
			tmpModInt.Z_Garanzia__c				=	'My Garanzia';
			tmpModInt.Z_OrigineServizio__c		=	'My Sotto tipo servizio';
			tmpModInt.Z_Modello_UPS__c			=	'My Model';
			tmpModInt.Z_CAT__c					=	acc.Id;
			listModInt.add(tmpModInt);
		}
		
		List<Product2>	listProd	=	[select id
										from	Product2];
		
		//Creazione conto deposito
		List<Z_ContoDeposito__c>	listContDep	=	new	List<Z_ContoDeposito__c>();
		Z_ContoDeposito__c contDep, contDepCheck;
		
		for(Product2 prod:	listProd){
			
			contDep					=	Test_CreazioneIntervento.creaContoDepNew(prod, acc);
			contDep.Z_Quantita__c	=	9;
			contDep.Z_Impegnato__c	=	6;
			
			listContDep.add(contDep);
		}
		insert listContDep;
		
		String retVal;
		List<Z_ArticoloSostituito__c>	listArtSost	=	new List<Z_ArticoloSostituito__c>();
		Id tmpModIntId;
		
		system.runAs(us){
			
			insert listModInt;
			
			Z_ArticoloSostituito__c artSost;
			for(Z_Intervento__c	modInt:	listModInt){
			
				for(Product2 prod:	listProd){
					
					artSost				=	Test_CreazioneIntervento.createArticoloSost(modInt, prod, prod);
					artSost.Z_Stato__c	=	Cost.ArtSost_Stato_DaSpedire;
					listArtSost.add(artSost);
				}
			}
			insert listArtSost;
			
			tmpModIntId	=	listModInt[0].Id;
			
		}
		
		//Tentativo invio in approvazione
		retVal	=	Approvazione_ModInt.RichiamaApproveModInt(listModInt[0].Id);
		
		system.assert(retVal==null,	'Attesa operazione con successo anziché messaggio ['+retVal+']');
		
		Map<Id, Z_Intervento__c>	mapModIntCheck	=	checkInterventi(listModInt);
		tmpModInt	=	mapModIntCheck.get(tmpModIntId);
									
    	system.assert(tmpModInt.Z_Stato__c==Cost.ModInt_STAGE_RIFIUTATO,
    					'Atteso stato ['+ Cost.ModInt_STAGE_RIFIUTATO+'] anziché ['+ tmpModInt.Z_Stato__c +']');
    	
    	system.assert(tmpModInt.Z_ContoAmministrativoId__c==null,
    					'Atteso modulo senza conto amministrativo invece di ['+ tmpModInt.Z_ContoAmministrativoId__c+']');
		
		Map<Id, Z_ContoDeposito__c>	mapContDepOrig	=	createMapContoDep(listContDep);
    	Map<Id, Z_ContoDeposito__c>	mapContDepCheck	=	createMapContoDep(checkContoDep(acc));
		decimal qty, qtyCheck, qtyImp, qtyImpCalc;
		
		for(Z_ArticoloSostituito__c	ai:	listArtSost){
			
			contDep			=	mapContDepOrig.get(ai.Z_Installato__c);
			contDepCheck	=	mapContDepCheck.get(ai.Z_Installato__c);
			qty				=	contDep.Z_Quantita__c - contDep.Z_Impegnato__c + ai.Z_Quantita__c;
			qtyCheck		=	contDepCheck.Z_Disponibilita__c;
			qtyImp			=	contDepCheck.Z_Impegnato__c;
			qtyImpCalc		=	(contDep.Z_Impegnato__c-ai.Z_Quantita__c);
			
			//system.assert(qty==qtyCheck,'Attesa disponibilità rimanente ['+qty+'] anziché ['+qtyCheck+']');
			//system.assert(qtyImp==qtyImpCalc,'Atteso ripristino qta impegnata a ['+qtyImpCalc+'] anziché ['+qtyImp+']');
		}
		
		Test.stopTest();
	}
	
	static testMethod void CheckModuloIntervento(){
		
		String retVal = Approvazione_ModInt.CheckModuloIntervento(null);
		system.assert(retVal!=null, 'Attesa eccezione per valore nullo anziché operazione avvenuta con successo');
	}
	
	static testMethod void CheckGaranzia(){
	
		String retVal = Approvazione_ModInt.CheckGaranzia(null);
		system.assert(retVal!=null, 'Attesa eccezione per valore nullo anziché operazione avvenuta con successo');
		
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
		
		Z_Intervento__c tmpModInt;
			
		for(integer i=0;i<3;i++){
			tmpModInt							=	Test_CreazioneIntervento.creaIntervento();
			tmpModInt.Z_Stato__c 				=	Cost.ModInt_STAGE_APPROVATO;
			tmpModInt.Z_Tipo_Intervento__c		=	(Math.mod(i,2)==0?Cost.MODINT_TIPO_UpsPrim: Cost.MODINT_TIPO_AMM);
			tmpModInt.Z_Num_Intervento_Man__c	=	null;
			tmpModInt.Z_TipoAssistenza__c		=	'My tipo servizio';
			tmpModInt.Z_Garanzia__c				=	Cost.ModInt_NonGaranzia;
			tmpModInt.Z_OrigineServizio__c		=	'My Sotto tipo servizio';
			tmpModInt.Z_Modello_UPS__c			=	'My Model';
			tmpModInt.Z_CAT__c					=	acc.Id;
			listModInt.add(tmpModInt);
		}
		
		Id tmpModIntId;
		
		system.runAs(us){
			
			insert listModInt;
			tmpModIntId	=	listModInt[0].Id;
			
			retVal = Approvazione_ModInt.CheckGaranzia(tmpModIntId);
			system.assert(retVal==null, 'Attesa operazione avvenuta con successo anziché messaggio ['+ retVal+']');
			
			retVal = Approvazione_ModInt.CheckGaranzia(listModInt[1].Id);
			system.assert(retVal!=null && retVal.startsWithIgnoreCase(Approvazione_ModInt.prefixNonInGaranzia),
							'Atteso errore per valore "Non in Garanzia" anziché messaggio ['+ retVal+']');
		}
	}
	
	static	Map<Id, Z_Intervento__c>	checkInterventi(List<Z_Intervento__c>	listModInt){
		
		return new Map<Id, Z_Intervento__c>([select id, Z_Stato__c, Z_ContoAmministrativoId__c
											from	Z_Intervento__c
											where	id in:listModInt]);
	}
	
	static Map<Id, Z_ContoDeposito__c>	createMapContoDep(List<Z_ContoDeposito__c> listContDep){
		
		Map<Id, Z_ContoDeposito__c>	mapContDep	=	new Map<Id, Z_ContoDeposito__c>();
		
		for(Z_ContoDeposito__c	cd:	listContDep){
			
			mapContDep.put(cd.Z_Prodotto__c, cd);
		}
		
		return mapContDep;
	}
	
	static	List<Z_ContoDeposito__c>	checkContoDep(Account acc){
		
		return [select Z_Prodotto__c, Z_Quantita__c, Z_Impegnato__c, Z_Disponibilita__c
				from	Z_ContoDeposito__c
				where	Z_Cat__c=: acc.Id];
		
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
        PRG_RecordTypeID__c prgRT = TestMethod_Data.createPRGRecTypeId();
        insert prgRT;
        
    	List<Product2>	listProd2	= new List<Product2>();
    	
    	for(integer i=0;i<3;i++){
    		
    		listProd2.add(TestMethod_Data.createProdotto('Name '+i, 'prodCode'+i, true));
    	}
    	
    	insert listProd2;
	}
	
}