/**
 * Autore: 			Rosa Pepe
 * Data: 			18-01-2012
 * Descrizione:		Classe di test per la classe DisplayMovimenti 
 * 					Copre anche le classi:
 * 					- SearchContoDeposito
 * 					- RigheModuloController
 * 					- WS_MagazziniService
 *
 * Modifica:		25/01/2017:ABorsani: revisione metodi di test
 *
 */
@isTest
public class Test_DisplayMovimenti {
    
    static testMethod void Test_SearchContoDeposito(){
    	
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
					   limit 1];
		
		Test.startTest();
		system.runAs(us){
			
			//Creazione modulo intervento
			Z_Intervento__c modInt;
			modInt 				= Test_CreazioneIntervento.creaIntervento();
			modInt.Z_Stato__c 	= Cost.ModInt_STAGE_BOZZA;
			insert modInt;
			
			//Recupero prodotto
			Product2 prd = [select id
							from Product2
							limit 1];
			
			//Creazione articolo sostituito
			Z_ArticoloSostituito__c artSost = Test_CreazioneIntervento.createArticoloSost(modInt, prd, prd);
			insert artSost;
			
			//Inserimento prodotto in conto deposito
			Z_ContoDeposito__c cd =  Test_CreazioneIntervento.createContDeposito(acc, prd);
			insert cd;
			
			//Copertura classe SearchContoDeposito
	   	    SearchContoDeposito sc = new SearchContoDeposito();
	   	    sc.findContoDeposito();
	   	    sc.callWS();
	   	    sc.cancel();
	   	    
	   	    List<SelectOption> l = sc.getElencoCat();
	   	    sc.prodInfo='4';
	   	    sc.findContoDeposito();
	   	    sc.callWS();
	   	    sc.cancel();
		}
		
		Test.stopTest();
    }
    
    //Copertura classe RigheModuloController e Util_ContoDeposito
    static testMethod void Test_RigheModuloController(){
    	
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
					   limit 1];
		
		Test.startTest();
		system.runAs(us){
			
			//Creazione modulo intervento
			Z_Intervento__c modInt;
			modInt 				= Test_CreazioneIntervento.creaIntervento();
			modInt.Z_Stato__c 	= Cost.ModInt_STAGE_BOZZA;
			insert modInt;
			
			//Recupero prodotti
			List<Product2> listPrd = [select id
										from Product2
										limit 2];
			Product2 prd 			= listPrd[0],
					prdNoContDep 	= listPrd[1];
			
			//Creazione articolo sostituito
			Z_ArticoloSostituito__c artSost = Test_CreazioneIntervento.createArticoloSost(modInt, prd, prd);
			insert artSost;
			
			//Inserimento prodotto in conto deposito
			Z_ContoDeposito__c cd =  Test_CreazioneIntervento.createContDeposito(acc, prd);
			insert cd;
			
			//Generazione eccezione senza specificare parametri
			RigheModuloController rmc = new RigheModuloController();
			
			//Accesso alla classe RigheModuloController con dati validi
			Map<String, String> mapParams = ApexPages.currentPage().getParameters();
			mapParams.put(RigheModuloController.paramModId, modInt.Id); 
	   	    mapParams.put(RigheModuloController.paramOwnId, us.Id);
	   	    
	   	    rmc = new RigheModuloController();
	   	    
	   	    //Tentativo inserimento articolo senza specificare articolo
	   	    rmc.saveArticolo();
	   	    
	   	    //Tentativo inserimento articolo con articolo "da spedire" NON incluso nel conto deposito
	   	    RigheModuloController.CustomArticolo custArt = rmc.custArt;
	   	    artSost = custArt.art;	   	    
	   	    artSost.Z_Installato__c	= prdNoContDep.id;
	    	artSost.Z_Stato__c		= Cost.ArtSost_Stato_DaSpedire;
	    	artSost.Z_Difettosita__c='test';
	   	    rmc.saveArticolo();
	   	    
	   	    //Inserimento articolo sostituito "da spedire" presente nel conto deposito
	   	    custArt = rmc.custArt;
	   	    artSost = custArt.art;	   	    
	   	    artSost.Z_Installato__c	= prd.id;
	    	artSost.Z_Smontato__c	= prd.id;
	    	artSost.Z_Stato__c		= Cost.ArtSost_Stato_DaSpedire;
	    	artSost.Z_Difettosita__c='test';
	   	    rmc.saveArticolo();
	   	    
	   	    //Inserimento articolo sostituito "da tenere" senza specificare lo smontato per copertura codice
	   	    custArt = rmc.custArt;
	   	    artSost = custArt.art;	   	    
	   	    artSost.Z_Installato__c	= prd.id;
	   	    artSost.Z_Smontato__c 	= null;
	    	artSost.Z_Stato__c		= Cost.ArtSost_Stato_DaTenere;
	    	artSost.Z_Difettosita__c='test';
	   	    rmc.saveArticolo();
	   	    
	   	    //Inserimento articolo sostituito "da spedire senza reintegro" senza specificare lo smontato per copertura codice
	   	    custArt = rmc.custArt;
	   	    artSost = custArt.art;	   	    
	   	    artSost.Z_Installato__c	= prd.id;
	   	    artSost.Z_Smontato__c 	= null;
	    	artSost.Z_Stato__c		= Cost.ArtSost_Stato_DaSpedireNoReintegro;
	    	artSost.Z_Difettosita__c='test';
	   	    rmc.saveArticolo();
	   	    
	   	    //Copertura variabili metodi vari
	   	    custArt = rmc.custArt;
	   	    artSost = custArt.art;
	   	    String s = custArt.codice;
	   	    s = rmc.toDel;
	   	    s = rmc.copyCode;
	   	    s = rmc.keyLine;
	   	    
	   	    //Copertura variabile codice
	   	    artSost.Z_Installato__c	= prd.id;
	   	    s = custArt.codice;
	   	    
	   	    rmc.copyProd();
	   	    rmc.closePage();
	   	    rmc.removeArticoli();
	   	 	rmc.ricalcDisp();
		}
		
		Test.stopTest();
    }
    
    //Copertura classe Display Movimenti e WS_MagazziniService
    static testMethod void Test_DisplayMovim(){
    	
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
					   limit 1];
		
		system.runAs(us){
			
			//Creazione modulo intervento
			Z_Intervento__c modInt;
			modInt 				= Test_CreazioneIntervento.creaIntervento();
			modInt.Z_Stato__c 	= Cost.ModInt_STAGE_BOZZA;
			insert modInt;
			
			//Recupero prodotto
			Product2 prd = [select id
							from Product2
							limit 1];
			
			//Creazione articolo sostituito
			Z_ArticoloSostituito__c artSost = Test_CreazioneIntervento.createArticoloSost(modInt, prd, prd);
			insert artSost;
			
			//Inserimento prodotto in conto deposito
			Z_ContoDeposito__c cd =  Test_CreazioneIntervento.createContDeposito(acc, prd);
			insert cd;
			
			//Copertura classe DisplayMovimenti
			Map<String, String> mapParams = apexPages.currentPage().getParameters();
	   	    mapParams.put('param', '123'); //testo il tentativo di vedere i movimenti di un altro CAT
	        DisplayMovimenti dm = new DisplayMovimenti();
	        
	   	    mapParams.put('param', acc.Id); 
	   	    mapParams.put('art', prd.Id); 
	   	    dm = new DisplayMovimenti();
	   	    
	   	    Test.startTest();
	   	    //Aggiungo mock
	   	    Test.setMock(webServiceMock.class, new Mock_WebService());
	   	    dm = new DisplayMovimenti();
	   	    
			//Copertura dei vari casi di restituizione del web service
	   	    String errorCode='1';
	   	    String isTest = 'true';
	   	    
	        mapParams.put('param', acc.Id); 
	   	    mapParams.put('art', prd.Id); 
	   	    mapParams.put('errCode', errorCode); 
	   	    mapParams.put('isTest', isTest); 
	   	    dm = new DisplayMovimenti();
	   	    
	        errorCode='2';
	        mapParams.put('param', acc.Id); 
	   	    mapParams.put('art', prd.Id); 
	   	    mapParams.put('errCode', errorCode); 
	   	    mapParams.put('isTest', isTest); 
	   	    dm = new DisplayMovimenti();
	   	   	
	        errorCode='3';
	        mapParams.put('param', acc.Id); 
	   	    mapParams.put('art', prd.Id); 
	   	    mapParams.put('errCode', errorCode); 
	   	    mapParams.put('isTest', isTest); 
	   	    dm = new DisplayMovimenti();
	   	    
	   	    errorCode='0';
	        mapParams.put('param', acc.Id); 
	   	    mapParams.put('art', prd.Id); 
	   	    mapParams.put('errCode', errorCode); 
	   	    mapParams.put('isTest', isTest); 
	   	    dm = new DisplayMovimenti();

		}
		
		Test.stopTest();
    }
    
    class Mock_WebService implements WebServiceMock{
    	
    	public void doInvoke(Object stub, Object request, Map<String, Object> response,
           						String endpoint, String soapAction, String requestName,
           						String responseNS, String responseName, String responseType){

			Object objResponse;
		
			//WS che restituisce i movimenti in base al prodotto e al CAT
			if(request instanceof WS_MagazziniService.getMovimenti){
				
				WS_MagazziniService.getMovimentiResponse resp = new WS_MagazziniService.getMovimentiResponse();
				List<WS_MagazziniService.movimenti> retValue = new List<WS_MagazziniService.movimenti>();
				
				WS_MagazziniService.movimenti mov = new WS_MagazziniService.movimenti();
				mov.codiceErrore 		= 0;
        		mov.dataMovimento 		= dateTime.now();
        		mov.descrizioneCausale 	= 'my descr';
        		mov.numeroBolla 		= 'num bolla';
        		mov.quantita     		= 5;
				retValue.add(mov);

				system.debug('$$$ retValue '+retValue);
				resp.retValue = retValue;
				
				objResponse = resp;
			}
			
			system.debug('$$$ objResponse '+objResponse);
	        response.put('response_x', objResponse); 
   		}
    }   
    
    @testSetup
    static void generateData(){
    	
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
        //*** IMPOSTO NUMERO CONTO DEPOSITO ***
        acc.Z_ContoDeposito__c = '10';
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
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();
		
		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		//Creazione listini
		List<Pricebook2> listPb = new List<Pricebook2>();
		Pricebook2 pbGG = TestMethod_Data.createPricebook(Cost.LISTINO_RR+'1');
		Pricebook2 pbRR = TestMethod_Data.createPricebook(Cost.LISTINO_GG+'1');
		listPb.add(pbGG);
		listPB.add(pbRR);
		insert listPB;

		listPB.add(0, new Pricebook2(Id=Test.getStandardPricebookId()));
		PricebookEntry tmpPbe;
		List<PricebookEntry> listPbes = new List<PricebookEntry>();
		
		//Inserimento articoli a listino
		for(Product2 prod: listProd5)
            for(Pricebook2 pb: listPb){
                
                tmpPbe = new PricebookEntry(Product2Id=prod.Id,Pricebook2Id=pb.Id,UnitPrice=1, 
                                            useStandardprice=false,IsActive=true);
                listPbes.add(tmpPbe);
                    
            } //for(Pricebook2 pb: listPbs)

        insert listPbes;
        
        DefaultCAT__c defCS = Test_CreazioneIntervento.createDefaultCatCS();
        insert defCS;
    	
    }

}