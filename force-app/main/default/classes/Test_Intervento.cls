/**
 * Autore: Rosa Pepe
 * Data: 13-01-2012
 * 
 * Classe che contiene i metodi di test relativi ai trigger dell'oggetto intervento.
 */
@isTest
private class Test_Intervento {
	/*
	Questo metodo di test copre i seguenti Trigger:
		-	Intervento_AU_Approvazione
		- 	Intervento_AU_CopiaSpese
		- 	Intervento_AU_ImportoFattura
		- 	Intervento_BI_BU_ContoAmm
		- 	Intervento_BI_BU_AccountCAT
		- 	Intervento_BU_RifiutoApprovazione
		- 	BuonoPrepagato_BU_CheckModInt
		- 	DDT_AU_AggiornaModuloIntervento
		- 	DDT_BI_BU_AccountCAT
		- 	Ordine_BI_BU_AccountCAT
		- 	Ordine_BU_CheckModInt
	*/
    static testMethod void test_Intervento_AU_CopiaSpese() {
		
    	//recordType Ordine è contenuto in utility
		Utility__c ut = Utility__c.getInstance();
		RecordType rtOrd=[Select Id 
						  from RecordType 
						  where DeveloperName=:ut.RTSostAnticipata__c AND SobjectType ='Z_Ordine__c'];  
		  	
    	Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
    	Account a=TestMethod_Data.createAccount();
    	//a.Z_Macrocategoria__c=Cost.MACROCAT_CAT;
        a.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
    	insert a;
    	
    	Contact c=TestMethod_Data.creaContact();
    	c.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	c.AccountId=a.Id;
    	insert c;
    	
    	User testUser=TestMethod_Data.createUser();
        testUser.ProfileId=profId;
        testUser.Username='test@copiaspese.it';
    	testUser.ContactId=c.Id;
    	testUser.Z_CAT_Titolare__c=true;
    	
    	//altro utente per cambiare owner a ddt
    	Contact c2=TestMethod_Data.creaContact();
    	c2.LastName	= c2.LastName + '_1';	
    	c2.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	c2.AccountId=a.Id;
    	insert c2;
    	
    	User testUser2=TestMethod_Data.createUser();
        testUser2.ProfileId=profId;
        testUser2.Username='test@ddtAccountcat.it';
        testUser2.ContactId=c2.Id;
        testUser2.CommunityNickname='456';
        insert testUser2;
        
    	//creo una lista di interventi da inserire
	    Z_Intervento__c intervento=Test_CreazioneIntervento.creaIntervento();
	    Z_Intervento__c intervento2=intervento.clone();
	    intervento2.Z_Num_Intervento_Man__c ='0002';
    	List<Z_Intervento__c> lint=new List<Z_Intervento__c>();
    	lint.add(intervento);
    	lint.add(intervento2);
    	
    	//creo una lista di buoniPrepagati da inserire. Li inserisco senza legarli ai moduli intervento.
    	Z_BuonoPrepagato__c bp=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp1=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp1.Z_Sequenza__c=1.0;
    	bp1.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp2=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp2.Z_Sequenza__c=2.0;
    	bp2.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp3=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp3.Z_Sequenza__c=3.0;
    	bp3.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp4=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp4.Z_Sequenza__c=4.0;
    	bp4.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp5=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp5.Z_Sequenza__c=5.0;
    	bp5.Z_ModuloIntervento__c=null;
    	List<Z_BuonoPrepagato__c> lbp=new List<Z_BuonoPrepagato__c>{bp1,bp2,bp3,bp4,bp5};
    	
    	Z_DDT__c ddt= Test_CreazioneIntervento.creaDDT();
    	ddt.Z_Stato__c=Cost.DIY_REGION_STARTS_WITH;
    	Z_RigaDDT__c rigaddt=Test_CreazioneIntervento.creaRigaDDT();
    	//creo un ordine
    	Z_Ordine__c o=Test_CreazioneIntervento.creaOrdine();
    	system.runAs(testUser){
       
	        insert lint;
	        
	        insert lbp;
	        
	        //aggiungo un ddt, inserisco una riga ddt associando un'intervento e aggiorno ddt con lo stato chiuso per far scattare il trigger DDT_AUAggModInt
	        ddt.OwnerId=testUser.Id;
	        insert ddt;
	        
	        rigaddt.Z_DDT__c=ddt.Id;
	        rigaddt.Z_ModuloIntervento__c=intervento.Id;
	        system.debug('//////// riga ddt: '+rigaddt);
	        insert rigaddt;
	        ddt.Z_Stato__c=Cost.DDT_STAGE_Chiuso;
	        ddt.OwnerId=testUser2.Id;
	        update ddt;
    	}
		
        system.runAs(testUser){
        
	        intervento.Z_Stato__c=Cost.ModInt_STAGE_RIFIUTATO;
	        
	        update intervento;
	         // aggiungo un ordine, lo associo ad un intervento e poi aggiorno l'ordine rimuovendo l'intervento!
			o.Z_ModuloIntervento__c=intervento.id;
			o.OwnerId=testUser.Id;
			insert o;
			o.Z_ModuloIntervento__c=null;
			o.OwnerId=testUser2.Id;
			o.RecordTypeId=rtOrd.Id;
			update o;
	        intervento.Z_Stato__c='';
	        
	        //lego i buoni prepagati ai moduli intervento
	        bp1.Z_ModuloIntervento__c=intervento.id;
	        bp2.Z_ModuloIntervento__c=intervento.id;
	        update lbp;
	        
	        //simulo la rimozione del buono dal Modulo intervento
	         for(Z_BuonoPrepagato__c b:lbp){
	         	b.Z_ModuloIntervento__c=null;
	         }
	         update lbp;
	         //delete bp4;
	         delete lbp;
	         
	         //13/06/2012:ABorsani: test trigger Intervento_AU_Approvazione
	         List<Utility__c> listUt = [select id from Utility__c];
	         delete listUt;
	         
	         try{
	         	//Fallisce perchè non esiste il custom setting
	         	intervento.Z_Stato__c = Cost.ModInt_STAGE_APPROVATO;
	         	update intervento;
	         }catch(Exception e){}
	         
	         //13/02/2018:ABorsani:sostituzione per bug undelete
	         //system.debug('$$$ listUt current '+listUt);
	         //undelete listUt;
	         Utility__c utCS = TestMethod_Data.createUtilityCS();
	         insert utCS;
	         //
	         
	         //Provo ad associare al modulo un ordine che NON sia di Sostituzione Anticipata
	         o = o.clone(false);
	         o.OwnerId = testUser.Id;
	         o.Z_ModuloIntervento__c= intervento.Id;
	         
	         RecordType rtReso = [Select Id 
								  from RecordType 
								  where DeveloperName=:ut.RTReso__c];
	         o.RecordTypeId = rtReso.Id;
	         insert o;
	         
	         try{
	         	//Fallisce perchè il modulo è associato ad un ordine 
	         	// diverso da sostituzione anticipata
	         	update intervento;
	         }catch(Exception e){}
	         
	         o.RecordTypeId = rtOrd.Id;
			 update o;
			 
			 //Approvo l'intervento
	         update intervento;
        }
    	
    } 
    
	/*
	Questo metodo di test copre la seguente Classe:
	- ClonaModuloController= 96%
	*/
   public static testmethod void test_ClonaModulo()
	{
		Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser=TestMethod_Data.createUser();
        testUser.ProfileId=profId;
        testUser.Username='test@clonamodulo.it';
    	Account a=TestMethod_Data.createAccount();
    	//a.Z_Macrocategoria__c=Cost.MACROCAT_CAT;
        a.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
    	insert a;
    	Contact c=TestMethod_Data.creaContact();
    	c.LastName	= c.LastName + '_2';	
    	c.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	c.AccountId=a.Id;
    	insert c;
    	testUser.ContactId=c.Id;
    	testUser.Z_CAT_Titolare__c=true;
    	system.runAs(testUser){
	    	Z_Intervento__c intervento=Test_CreazioneIntervento.creaIntervento();
	    	insert intervento;
	    	Z_Intervento__c clone=new Z_Intervento__c();
	    	
			// Istanzio controllore
	        PageReference pageRef = Page.clonaModulo;
	        Test.setCurrentPage(pageRef);
	        ApexPages.currentPage().getParameters().put('modID', intervento.Id);
	       
	        ClonaModuloController that = new ClonaModuloController(new Apexpages.StandardController(intervento));
	        that.customClone();
	        
	        Approvazione_ModInt.ApproveModInt(intervento.id);
    	}
	}
	
	/*
	Questo metodo di test copre la seguente Classe:
	- ConsoleBuoni= 77%
	*/
	static testMethod void test_consoleBuoni() {
    	//recordType Ordine è contenuto in utility
		Utility__c ut = Utility__c.getInstance();
		RecordType rtOrd=[Select Id from RecordType where DeveloperName=:ut.RTSostAnticipata__c AND SobjectType ='Z_Ordine__c'];  
		  	
    	Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser=TestMethod_Data.createUser();
        testUser.ProfileId=profId;
        testUser.Username='test@consBuoni.it';
    	Account a=TestMethod_Data.createAccount();
    	//a.Z_Macrocategoria__c=Cost.MACROCAT_CAT;
        a.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
    	insert a;
    	Contact c=TestMethod_Data.creaContact();
    	c.LastName	= c.LastName + '_3';	
    	c.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	c.AccountId=a.Id;
    	insert c;
    	testUser.ContactId=c.Id;
    	testUser.Z_CAT_Titolare__c=true;

    	//creo una lista di interventi da inserire
	    Z_Intervento__c intervento=Test_CreazioneIntervento.creaIntervento();
	    Z_Intervento__c intervento2=intervento.clone();
	    intervento2.Z_Num_Intervento_Man__c ='0002';
    	List<Z_Intervento__c> lint=new List<Z_Intervento__c>();
    	lint.add(intervento);
    	lint.add(intervento2);
    	//creo una lista di buoniPrepagati da inserire. Li inserisco senza legarli ai moduli intervento.
    	Z_BuonoPrepagato__c bp=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp1=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp1.Z_Sequenza__c=1.0;
    	bp1.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp2=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp2.Z_Sequenza__c=2.0;
    	bp2.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp3=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp3.Z_Sequenza__c=3.0;
    	bp3.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp4=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp4.Z_Sequenza__c=4.0;
    	bp4.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp5=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp5.Z_Sequenza__c=5.0;
    	bp5.Z_ModuloIntervento__c=null;
    	List<Z_BuonoPrepagato__c> lbp=new List<Z_BuonoPrepagato__c>{bp1,bp2,bp3,bp4,bp5};
    	
    
    	system.runAs(testUser){
       
        insert lint;
        
        insert lbp;
        //ConsoleBuoni
        ConsoleBuoni cb=new ConsoleBuoni();
       // cb.name='test';
        cb.create();
        cb.search();
        cb.deleteBuoni();   
        cb.search();
        PageReference p= cb.closePage();
        
        }
    	
    }	
    
    
    /*
	Questo metodo di test copre le seguenti classi:
	- DDT_Handler
	- StampaDDT
	*/
	static testMethod void test_ddtController() {
		
    	//recordType Ordine è contenuto in utility
		Utility__c ut = Utility__c.getInstance();
		RecordType rtOrd=[Select Id from RecordType where DeveloperName=:ut.RTSostAnticipata__c AND SobjectType ='Z_Ordine__c'];  
		  	
    	Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
		//Creazione account CAT
    	Account a=TestMethod_Data.createAccount();
    	//a.Z_Macrocategoria__c=Cost.MACROCAT_CAT;
        a.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
    	insert a;
    	
    	//Creazione contatto
    	Contact c=TestMethod_Data.creaContact();
    	c.LastName	= c.LastName + '_4';	
    	c.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	c.AccountId=a.Id;
    	insert c;
    	
    	//Creazione utenza partner portal
    	User testUser=TestMethod_Data.createUser();
        testUser.ProfileId=profId;
        testUser.Username='test@ddtContr.it';
    	testUser.ContactId=c.Id;
    	testUser.Z_CAT_Titolare__c=true;

    	//creo una lista di interventi da inserire
	    Z_Intervento__c intervento=Test_CreazioneIntervento.creaIntervento();
	    Z_Intervento__c intervento2=intervento.clone();
	    intervento2.Z_Num_Intervento_Man__c ='0002';
    	List<Z_Intervento__c> lint=new List<Z_Intervento__c>();
    	lint.add(intervento);
    	lint.add(intervento2);
    	  
    	  
    	system.runAs(testUser){
       
	        insert lint;
	        
	        //Creazione di un prodotto di tipo Macrofamiglia
	        Product2 macrofamiglia = new Product2();
	        macrofamiglia.Name = 'My Macrofamiglia';
	        macrofamiglia.ProductCode = 'CIV.';
	        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
	        insert macrofamiglia;
	        
	        //Creazione articoli sostituiti 
	        List<Z_ArticoloSostituito__c> listArtSos = new List<Z_ArticoloSostituito__c>();
	        Z_ArticoloSostituito__c artSos;
	        for(integer i=0;i<4;i++){
	        	
	        	artSos=new Z_ArticoloSostituito__c ();
		    	artSos.Z_Installato__c=macrofamiglia.id;
		    	artSos.Z_Stato__c = Cost.ArtSost_Stato_DaSpedire;
		    	artSos.Z_ModuloIntervento__c = lint[Math.mod(i, 2)].Id;
		    	artSos.Z_Smontato__c = macrofamiglia.id;
		    	
		    	listArtSos.add(artSos);
	        	
	        } //for(integer i=0;i<2;i++)
	         
	        insert listArtSos;
	        
	        //Approvazione modulo intervento
	        intervento.Z_Stato__c = Cost.ModInt_STAGE_APPROVATO;
	        update intervento;
	        
	        List<Z_DDT__c> listDDT = new List<Z_DDT__c>();
	        
	        Z_DDT__c tmpDDT;
	        for(integer i=0;i<2;i++){
	        	
	        	tmpDDT = Test_CreazioneIntervento.creaDDT();
	        	
	        	if(Math.mod(i, 2) == 0)
	    			tmpDDT.Z_Stato__c=Cost.ModInt_STAGE_BOZZA;
	    		else
	    			tmpDDT.Z_Stato__c='my status';
	    			
		     	tmpDDT.OwnerId=testUser.Id;
		       
	        	listDDT.add(tmpDDT);
	        } //for(integer i=0;i<2;i++)
	        
	         insert listDDT;
	         
	        
	        //Creazione righe DDT
	        List<Z_RigaDDT__c> listRigheDDT = new List<Z_RigaDDT__c>();
	        Z_RigaDDT__c tmpRigaDDT;
	        for(integer i=0;i<2;i++){
	        	
	        	tmpRigaDDT = new Z_RigaDDT__c();
		        tmpRigaDDT.Z_Articolo__c = listArtSos[Math.mod(i, 2)].Id;
		        tmpRigaDDT.Z_ModuloIntervento__c = lint[Math.mod(i, 2)].Id;
		        tmpRigaDDT.Z_NonReintegrabile__c = false;
		        tmpRigaDDT.Z_Prodotto__c = macrofamiglia.Id;
		        tmpRigaDDT.Z_Quantita__c = 1;
		        tmpRigaDDT.Z_DDT__c = listDDT[Math.mod(i, 2)].Id;
	        	
	        	listRigheDDT.add(tmpRigaDDT);
	        } //for(integer i=0;i<2;i++)
	        
	        insert listRigheDDT;
	        

	        //Test associazione DDT modulo
	        PageReference pageRef = Page.DDTPage;
	        Test.setCurrentPage(pageRef);
	        ApexPages.currentPage().getParameters().put('ddt', listDDT[0].Id);
	       
	        DDTController that = new DDTController();
	
	       	that.saveAll();
	       	
	       	//Seleziono un modulo intervento che ho trovato
	       	List<DDTController.ModuloGroup> listModGr = that.listModGr;
	       	listModGr[0].selected = true;
	       	listModGr[0].isLinked = false;
	       	 
	       	system.debug('$$$ listModGr[0] '+listModGr[0]); 
	       	//Associo il modulo al DDT
	       	that.saveAll();
	       
	       	//23/02/2012:ABorsani: istruzione per test stampa DDT
	       	Savepoint sp = Database.setSavepoint();
	       
	       	//Disassocio il DDT al modulo
	        listModGr[0].selected = false;
	        listModGr[0].isLinked = true;
	        that.saveAll();
	           	
	       	that.closePage();
	        
	        listDDT[0].Z_Stato__c = Cost.DDT_STAGE_CHIUSO;
	        update listDDT[0];
	        
	        //Richiamo la classe con il ddt chiuso
	        that = new DDTController();

			DDT_Handler.closeDDT(listDDT[0].Id);			

			//23/02/2012:ABorsani: stampa DDT
			pageRef = Page.stampaDDT;
	        Test.setCurrentPage(pageRef);
	        StampaDDT stDDT = new StampaDDT(new ApexPages.Standardcontroller(listDDT[0]));
	        ApexPages.currentPage().getParameters().put('ddt', listDDT[0].Id);

			Database.rollback(sp);
			
			pageRef = Page.stampaDDT;
	        Test.setCurrentPage(pageRef);
	        ApexPages.currentPage().getParameters().put('ddt', listDDT[0].Id);
	        stDDT = new StampaDDT(new ApexPages.Standardcontroller(listDDT[0]));
	       	
	       	//29/07/2015:SAnastasi: PPM Luglio 2015 - ticket 82369 
	       	List<ID> ddtIDs = new List<ID>();
	       	DDTCost__c ddt_CS = DDTCost__c.getInstance();
	       	List<RecordType> ddt_RTs =[select id from RecordType where DeveloperName=:ddt_CS.RT_UPS__c];
	       	
	       	if(!ddt_RTs.isEmpty()){
	       		Z_DDT__c ddtUPS = listDDT[0].clone(false);
	       		ddtUPS.RecordTypeId 		= ddt_RTs[0].Id;
	       		insert ddtUPS;
	       		
	       		//List<ID> ddtIDs = new List<ID>();
	        	DDT_Handler.RicevutoMateriale(ddtIDs);
	        	//ddtIDs.add(listDDT[0].Id);
	        	ddtIDs.add(ddtUPS.Id);
	        	DDT_Handler.RicevutoMateriale(ddtIDs);
    		}
	    	
	    	ddtIDs.clear();
	    	ddtIDs.add(listDDT[0].Id);
	    	DDT_Handler.RicevutoMateriale(ddtIDs);
	        //
	       
	        DDT_Handler.closeDDT(listDDT[0].Id);
	        DDT_Handler.closeDDT(null);
	        
	        //26/03/2013:ABorsani: il primo DDT lo trasformo in SA per coprire il metodo
	        //						DDT_Handler.closeDDT
	        
	        //Recupero il custom setting per il nome del tipo record "DDT Ordine SA"
	        DDTCost__c ddtCS = DDTCost__c.getInstance();
	    	
	    	List<RecordType> listRT_DDT =[select id from RecordType where DeveloperName=:ddtCS.RT_SostAnt__c];
	    	if(!listRT_DDT.isEmpty()){	
	    
	    		Z_DDT__c ddtSA = listDDT[0].clone(false);
	    		
	    		//Imposto il tipo record e forzo il campo Destinazione a null
	        	ddtSA.RecordTypeId 		= listRT_DDT[0].Id;
	        	ddtSA.Z_Destinazione__c = null;
	        	ddtSA.Z_Stato__c		= 'my status';
	        	insert ddtSA;
	        	
	        	//Fallisce perché il campo Destinazione non è valorizzato
	        	DDT_Handler.closeDDT(ddtSA.Id);
	    	}
	    	
	       	//Copro il caso di un ddt inesistente
	        stDDT = new StampaDDT(new ApexPages.Standardcontroller(new Z_DDT__c()));
    	}
    	
	}
    
     /*
	Questo metodo di test copre la seguente Classe:
	- OrdiniController= 91%
	*/
	static testMethod void test_OrdiniController() {
    	//recordType Ordine è contenuto in utility
		Utility__c ut = Utility__c.getInstance();
		RecordType rtOrd=[Select Id from RecordType where DeveloperName=:ut.RTSostAnticipata__c AND SobjectType ='Z_Ordine__c'];  
		  	
    	Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser=TestMethod_Data.createUser();
        testUser.ProfileId=profId;
        testUser.Username='test@ordinicontr.it';
    	Account a=TestMethod_Data.createAccount();
    	//a.Z_Macrocategoria__c=Cost.MACROCAT_CAT;
        a.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
    	insert a;
    	Contact c=TestMethod_Data.creaContact();
    	c.LastName	= c.LastName + '_5';	
    	c.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	c.AccountId=a.Id;
    	insert c;
    	testUser.ContactId=c.Id;
    	testUser.Z_CAT_Titolare__c=true;

    	
	  	
	  	RecordType rto = [SELECT Id FROM RecordType WHERE DeveloperName =: ut.RTSostAnticipata__c];
    	
    	
    
    	system.runAs(testUser){
        Z_Intervento__c intervento=Test_CreazioneIntervento.creaIntervento();
        insert intervento;
        system.debug('$$$ intervento.id: '+intervento.id);
        Z_Ordine__c o=Test_CreazioneIntervento.creaOrdine();
        
    	// aggiungo un ordine, lo associo ad un intervento e poi aggiorno l'ordine rimuovendo l'intervento!
		o.Z_ModuloIntervento__c=null;
		o.Z_Stato__c = 'Approvato';
		o.OwnerId=testUser.Id;
		o.RecordTypeID=rto.Id;
		//o.Z_CAT__c =intervento.Z_CAT__c;
		insert o;
		
		Z_RigaOrdine__c ro=Test_CreazioneIntervento.creaRigaOrdine();
		ro.Z_Ordine__c=o.id;
		insert ro;
		
		system.debug('$$$ ordine: '+o);
		//o.Z_ModuloIntervento__c=null;
		//o.OwnerId=testUser2.Id;
		//o.RecordTypeId=rtOrd.Id;
		//update o;
		
        PageReference pageRef = Page.ordineModulo;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('modulo', intervento.Id);
       
        OrdiniController that = new OrdiniController();
       
        that.toLink=o.id;
		that.linkOrder();
		that.toUnlink=o.id;
		that.unlinkOrder();
	
       	Pagereference p=that.closePage();
       	//testare RigheOrdineController
      /* 	pageRef = Page.righeOrdineCAT;
        Test.setCurrentPage(pageRef);
       	ApexPages.currentPage().getParameters().put('ordine', o.Id);
       	RigheOrdineController rord_c=new RigheOrdineController();
       	rord_c.search();
       	rord_c.addRighe();
       	rord_c.deleteRiga();
        //	rord_c.saveAll();
       	Pagereference por=rord_c.closePage();
        */
        
        
        }
    	
    }	
    
    
     
     /*
	Questo metodo di test copre la seguente Classe:
	- TariffaClonaController= 84%
	- TariffaController= 88%
	*/
	static testMethod void test_ClonaTariffa() {
    	//recordType Ordine è contenuto in utility
		Utility__c ut = Utility__c.getInstance();
		//RecordType rtOrd=[Select Id from RecordType where DeveloperName=:ut.RTSostAnticipata__c AND SobjectType ='Z_Ordine__c'];  
		  	
    	Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser=TestMethod_Data.createUser();
        testUser.ProfileId=profId;
        testUser.Username='test@tariffa.it';
    	Account a=TestMethod_Data.createAccount();
    	//a.Z_Macrocategoria__c=Cost.MACROCAT_CAT;
        a.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
    	insert a;
    	Contact c=TestMethod_Data.creaContact();
    	c.LastName	= c.LastName + '_6';	
    	c.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	c.AccountId=a.Id;
    	insert c;
    	testUser.ContactId=c.Id;
    	testUser.Z_CAT_Titolare__c=true;
    
    	system.runAs(testUser){
       		Z_Tariffa__c tar= Test_CreazioneIntervento.creaTariffa('Analogico','Intervento Standard');
       		insert tar;
/*
    public static Z_Tariffa__c creaTariffa(String tipoInterv, String tipoAssist){
    	
    	return new Z_Tariffa__c(Z_TipoServizio__c		=	tipoAssist,
								Z_ValidaDal__c			=	date.today(),
								Z_ValidaAl__c			=	date.today()+1,
								Z_TipologiaIntervento__c=	tipoInterv);
    	
    } 
*/       		
       		PageReference pageRef = Page.clonaTariffa;
       		Test.setCurrentPage(pageRef);
        	ApexPages.currentPage().getParameters().put('tariffa', tar.Id);
       		TariffaClonaController tc=new TariffaClonaController(new Apexpages.StandardController(tar));
       		tc.selectAll();
       		tc.fromAll();
       		tc.toAll();
       		tc.deselectAll();
       		PageReference p= tc.cloneAll();
       		p=tc.closePage();
       		
       		TariffaController tcontr=new TariffaController();
       		tcontr.selectAll();
       		tcontr.saveAll();
       		tcontr.deselectAll();
       		PageReference p2= tc.closePage();
       		
        }
    	
    }	
	
	
	/*
	- SelezionaBuoni =89%
	*/
	 static testMethod void test_selezionaBuoni() {
    	//recordType Ordine è contenuto in utility
		Utility__c ut = Utility__c.getInstance();
		RecordType rtOrd=[Select Id from RecordType where DeveloperName=:ut.RTSostAnticipata__c AND SobjectType ='Z_Ordine__c'];  
		  	
    	Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser=TestMethod_Data.createUser();
        testUser.ProfileId=profId;
        testUser.Username='test@selezBuoni.it';
    	Account a=TestMethod_Data.createAccount();
    	//a.Z_Macrocategoria__c=Cost.MACROCAT_CAT;
    	a.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
    	insert a;
    	Contact c=TestMethod_Data.creaContact();
    	c.LastName	= c.LastName + '_7';	
    	c.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	c.AccountId=a.Id;
    	insert c;
    	testUser.ContactId=c.Id;
    	testUser.Z_CAT_Titolare__c=true;
    	
    	//altro utente per cambiare owner a ddt
    	Contact c2=TestMethod_Data.creaContact();
    	c2.LastName	= c2.LastName + '_8';	
    	c2.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	c2.AccountId=a.Id;
    	insert c2;
    	 User testUser2=TestMethod_Data.createUser();
        testUser2.ProfileId=profId;
        testUser2.Username='test@ddtAccountcat.it';
        testUser2.ContactId=c2.Id;
        testUser2.CommunityNickname='456';
        insert testUser2;
    	//creo una lista di interventi da inserire
	    Z_Intervento__c intervento=Test_CreazioneIntervento.creaIntervento();
	    Z_Intervento__c intervento2=intervento.clone();
	    intervento2.Z_Num_Intervento_Man__c ='0002';
    	List<Z_Intervento__c> lint=new List<Z_Intervento__c>();
    	lint.add(intervento);
    	lint.add(intervento2);
    	//creo una lista di buoniPrepagati da inserire. Li inserisco senza legarli ai moduli intervento.
    	Z_BuonoPrepagato__c bp=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp1=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp1.Z_Sequenza__c=1.0;
    	bp1.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp2=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp2.Z_Sequenza__c=2.0;
    	bp2.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp3=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp3.Z_Sequenza__c=3.0;
    	bp3.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp4=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp4.Z_Sequenza__c=4.0;
    	bp4.Z_ModuloIntervento__c=null;
    	Z_BuonoPrepagato__c bp5=Test_CreazioneIntervento.creaBuonoPrepagato();
    	bp5.Z_Sequenza__c=5.0;
    	bp5.Z_ModuloIntervento__c=null;
    	List<Z_BuonoPrepagato__c> lbp=new List<Z_BuonoPrepagato__c>{bp1,bp2,bp3,bp4,bp5};
    	
    	
    	system.runAs(testUser){
       
        insert lint;
        
        insert lbp;
       	
       // Istanzio controllore
       intervento.Z_OrigineServizio__c= Cost.ModInt_OrigServiz_Buoni;
       update intervento;
	        PageReference pageRef = Page.SelezionaBuoni;
	        Test.setCurrentPage(pageRef);
	        ApexPages.currentPage().getParameters().put('moduloID', intervento.Id);
	       
	        SelezionaBuoni that = new SelezionaBuoni(new Apexpages.StandardController(intervento));
	        that.search();
	       // that.isBlocked=false;
	        that.toLink=bp1.id;

	        that.linkBuono();
	        that.toUnlink=bp1.Id;
	        that.unlinkBuono();
	       	pageRef=that.closePage();
			
			Approvazione_ModInt.ApproveModInt(intervento.id);
			Approvazione_ModInt.RichiamaApproveModInt(intervento.id);
			Approvazione_ModInt.CheckModuloIntervento(intervento.id);
			Approvazione_ModInt.CheckGaranzia(intervento.id);
			Approvazione_ModInt.RichiamaApproveModInt(intervento.id);
    	}
	 }
	 
	 
	 /*
	- CreaModulo =80%
	*/
	 static testMethod void test_creaModulo() {
    	//recordType Ordine è contenuto in utility
		Utility__c ut = Utility__c.getInstance();
		Z_Nazione__c CodNaz= [select Id from Z_Nazione__c where Z_Codice__c='IT' limit 1];  
			
    	Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser=TestMethod_Data.createUser();
        testUser.ProfileId=profId;
        testUser.Username='test@creaModulo.it';
    	Account a=TestMethod_Data.createAccount();
    	//a.Z_Macrocategoria__c=Cost.MACROCAT_CAT;
        a.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
    	a.Z_Descrizione_Nazione__c=codNaz.Id;
    	insert a;
    	Contact c=TestMethod_Data.creaContact();
    	c.LastName	= c.LastName + '_9';	
    	c.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	c.AccountId=a.Id;
    	insert c;
    	testUser.ContactId=c.Id;
    	testUser.Z_CAT_Titolare__c=true;
    	
    	//altro utente per cambiare owner a ddt
    	Contact c2=TestMethod_Data.creaContact();
    	c2.LastName	= c2.LastName + '_10';	
    	c2.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	c2.AccountId=a.Id;
    	insert c2;
    	    	//creo una lista di interventi da inserire
	    
	    
    	system.runAs(testUser){
       		Z_Intervento__c intervento=Test_CreazioneIntervento.creaIntervento();
       		//intervento.RecordTypeId= Test_CreazioneIntervento.getRecType_Amministratore().id;
       		insert intervento;
       		
	        PageReference pageRef = Page.CreaModulo;
	        Test.setCurrentPage(pageRef);
	        ApexPages.currentPage().getParameters().put('accId', a.Id);
	        
	        CreaModulo that = new CreaModulo(new Apexpages.StandardController(a));
	        that.modIntSelected= Cost.ModInt_RtName_Analogico;
	       	//List<SelectOption> lista=that.getTipiModuli();
	       	PageReference p=that.save();
	       	p=that.cancel();
	       // that.isBlocked=false;
	        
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
		
		Server__c servCS = TestMethod_Data.createServerCS();
		insert servCS;
		
		//Creazione custom setting per escludere campagna privacy contatto
		TestMethod_Data.createCampaignCustomSetting();
		
		Utility__c utCS = TestMethod_Data.createUtilityCS();
		insert utCS;
		
		DefaultCAT__c dc = TestMethod_Data.createDefCatCS();
		insert dc;
	}
}