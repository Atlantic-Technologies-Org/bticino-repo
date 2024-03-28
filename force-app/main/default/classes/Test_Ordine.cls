/**
 * 
 * Autore: Rosa Pepe
 * Data: 16-01-2012
 * 
 * Classe che contiene i metodi di test relativi ai trigger dell'oggetto Ordine.
 */
@isTest
private class Test_Ordine {
	
    //
    //Questo metodo di test copre i seguenti elementi:
    //	- Trigger 	Ordine_BU_Rifiuto
    //	- Classe		Ordine_Handler
    //	- Classe		RigheOrdineController
    //  
    static testMethod void test_Ordine() {
		
        Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        RecordType rtOrdineSostAnt=[select Id from RecordType where DeveloperName='SOSTITUZIONE' And SObjectType='Z_Ordine__c'];
        RecordType rtOrdinedep=[select Id from RecordType where DeveloperName='DEPOSITO' And SObjectType='Z_Ordine__c'];
        RecordType rtOrdineRes=[select Id from RecordType where DeveloperName='RESO' And SObjectType='Z_Ordine__c'];
        User testUser=TestMethod_Data.createUser();
        testUser.ProfileId=profId;
        testUser.Username='test@ordine.it';
        
        Account a=TestMethod_Data.createAccount();
        //a.Z_Macrocategoria__c=Cost.MACROCAT_CAT;
        a.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
        a.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        a.Z_MacroCat__c=Cost.MACROCAT_GG;
        
        a.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        insert a;
        
        Contact c		=	TestMethod_Data.creaContact();
        c.Z_MacroCat__c = 	a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        c.AccountId=a.Id;
        insert c;
        
        testUser.ContactId=c.Id;
        testUser.Z_CAT_Titolare__c=true;
        //creo un ordine
        //Z_Ordine__c o=Test_CreazioneIntervento.creaOrdine();

        Test.startTest();
        
        system.runAs(testUser){
        
        	Z_Intervento__c modInt = Test_CreazioneIntervento.creaIntervento();
        	insert modInt;
        
            Z_Ordine__c ord=Test_CreazioneIntervento.creaOrdine();
            
            ord.Z_Stato__c = Cost.ORD_STAGE_InAPPROVAZIONE;
            insert ord;
            
             //Gestisco l'errore generato dal trigger "Ordine_BD_BloccaCancellazione"
            try{
            	delete ord;
            }catch(Exception e){}
            
            ord.Z_Stato__c= Cost.ORD_STAGE_RIFIUTATO;
            ord.Z_Rifiuto_Definitivo__c=true;
            update ord;
            
            ord=Test_CreazioneIntervento.creaOrdine();
            insert ord;
            
            List<Z_Ordine__c> listOrd = [select id,Z_Stato__c from Z_Ordine__c where id=:ord.Id];
            system.debug('$$$ listOrd[0] '+listOrd[0]);
            system.debug('/////// ordine da eliminare  '+ord);
            
            
            Z_Ordine__c ord2=Test_CreazioneIntervento.creaOrdine();
    		ord2.Z_Stato__c = Cost.ORD_STAGE_InAPPROVAZIONE;
    		insert ord2;
    		
    		Ordine_Handler.closeOrdineSostAnt(ord2.id);
    		Ordine_Handler.updateRifiutoDefinitivo(ord2.id);
    		
    		//Simulo l'ordine di sostituzione anticipata
    		ord2.Z_Stato__c = Cost.ORD_STAGE_APERTO;
    		ord2.RecordTypeId=rtOrdineSostAnt.id;
    		update ord2;
    		
    		//Associo l'ordine al modulo, per testare nella chiusura dell'ordine il caso
    		ord2.Z_ModuloIntervento__c = modInt.Id;
    		ord2.Z_Stato__c = Cost.ORD_STAGE_APPROV_REND;
    		update ord2;
    		
    		Ordine_Handler.closeOrdineSostAnt(ord2.id);
    		
    		//Rimuovo il legame dell'ordine sul modulo e chiudo l'ordine
    		ord2.Z_ModuloIntervento__c = null;
    		ord2.Z_Stato__c = Cost.ORD_STAGE_APERTO;
    		update ord2;
 
    		Ordine_Handler.closeOrdineSostAnt(ord2.id);
    		Ordine_Handler.updateRifiutoDefinitivo(ord2.id);
    		
    		//Richiamo per coprire il caso dello stato "Chiuso"
    		Ordine_Handler.closeOrdineSostAnt(ord2.id);
    		    		
    		//13/06/2012:ABorsani: aggiunto metodo di test
    		//**********  Inizio test Ordine_Handler.createDDTSA
    		delete ord;
			Ordine_Handler.createDDTSA(ord.Id);
			undelete ord;
			
			//Ordine NON di sostituzione anticipata
    		Ordine_Handler.createDDTSA(ord.Id);
    		
    		//Ordine con stato diverso da "Approvato da rendere"
    		Ordine_Handler.createDDTSA(ord2.Id);
    		
    		//Aggiorno lo stato dell'ordine 
    		ord2.Z_Stato__c = Cost.ORD_STAGE_APPROV_REND;
    		update ord2;
    		//Genera eccezione perché l'ordine è stato rifiutato definitivamente
    		Ordine_Handler.createDDTSA(ord2.Id);
    		
    		//Tolgo il flag "Rifiuto Definitivo" affinché possa generare il DDT SA
    		ord2.Z_Rifiuto_Definitivo__c = false;
    		update ord2;
    		
    		List<DDTCost__c> listDDTCost = [select id from DDTCost__c];
    		delete listDDTCost;
    		//Genera eccezione perché non è stato indicato il custom setting
    		Ordine_Handler.createDDTSA(ord2.Id);
    		undelete listDDTCost;
    		
    		//Imposto la data della bolla affinché la generazione del DDT non generi eccezione
    		ord2.Z_DataBollaCliente__c = date.today();
    		update ord2;
    		
    		//Genera eccezione perché l'ordine non ha righe
    		Ordine_Handler.createDDTSA(ord2.Id);
    		
    		
    		//Creo una riga all'ordine
    		Z_RigaOrdine__c rigaOrd = new Z_RigaOrdine__c(Z_Ordine__c=ord2.Id);
    		insert rigaOrd;
    		
    		//Genera correttamente il DDT SA
    		Ordine_Handler.createDDTSA(ord2.Id);
    		//**********  Fine test Ordine_Handler.createDDTSA

			//Genero un prodotto da aggiungere sul conto deposito e per
			// inserire le righe dell'ordine
    		Product2 macrofamiglia = new Product2();
	        macrofamiglia.Name = 'My Macrofamiglia';
	        macrofamiglia.ProductCode = 'CIV.';
	        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
	        macrofamiglia.IsActive = true;
	        insert macrofamiglia;
        	
        	Pricebook2 pb=[SELECT Id FROM Pricebook2 WHERE IsStandard=true];
    		PricebookEntry pbe=new PricebookEntry();
    		pbe.Pricebook2Id=pb.id;
    		pbe.Product2Id=macrofamiglia.id;
    		pbe.CurrencyIsoCode = 'EUR';
    		pbe.UnitPrice=1.00;
    		pbe.isActive=true;
    		insert pbe;
    		
        	pb=[SELECT Id FROM Pricebook2 WHERE Name like :(Cost.LISTINO_RR+'%') and isActive=true];
    		pbe=new PricebookEntry();
    		pbe.Pricebook2Id=pb.id;
    		pbe.CurrencyIsoCode = 'EUR';
    		pbe.Product2Id=macrofamiglia.id;
    		System.debug('$$$ rosa koon '+macrofamiglia.id);
    		pbe.UnitPrice=1.00;
    		pbe.isActive=true;
    		insert pbe;
    		
    		Z_ContoDeposito__c cd=Test_CreazioneIntervento.creaContoDep();
    		cd.Z_Prodotto__c=macrofamiglia.Id;
    		cd.Z_CAT__c=a.Id;
    		cd.OwnerId=testUser.Id;
    		cd.Z_Quantita__c = 6;
    		insert cd;
    		
    		Test.stopTest();
    		
    		//************ TEST classe RigheOrdineController
    		
    		PageReference pageRef = Page.righeOrdineCAT;
       		Test.setCurrentPage(pageRef);
   	   		ApexPages.currentPage().getParameters().put('ordine', ord2.Id); 
   	   		RigheOrdineController righeOrdCtrl = new RigheOrdineController();
   	   		//Ripristino lo stato dell'ordine su aperto
    		ord2.Z_Stato__c = Cost.ORD_STAGE_APERTO;
    		update ord2;
   	   		
   	   		//Ordine di sostituzione anticipata
   	   		righeOrdCtrl = new RigheOrdineController();
   	   		//Cerco un prodotto 
   	   		righeOrdCtrl.qsearch = macrofamiglia.Name;
   	   		righeOrdCtrl.search();
   	   		
   	   		//Aggiungo il prodotto all'ordine
   	   		RigheOrdineController.CustomProd custProd = righeOrdCtrl.results[0];
   	   		custProd.selected = true;
   	   		righeOrdCtrl.addRighe();
   	   		
   	   		//Tento di riaggiungere lo stesso prodotto
   	   		righeOrdCtrl.addRighe();
   	   		
   	   		//Salvo la riga
   	   		righeOrdCtrl.SaveAll();
   	   		
   	   		//Cancello la riga selezionata
   	   		righeOrdCtrl.toDel = '1';
   	   		righeOrdCtrl.deleteRiga();
   	   		
   	   		//Provo a ricancellare la riga
   	   		righeOrdCtrl.deleteRiga();
   	   		
   	   		//Entro nella pagina con un ordine di conto deposito
   	   		ord2.RecordTypeId=rtOrdinedep.id;
   	   		update ord2;
   	   		
   	   		righeOrdCtrl = new RigheOrdineController();
   	   		//Cerco un prodotto 
   	   		righeOrdCtrl.qsearch = macrofamiglia.Name;
   	   		righeOrdCtrl.search();
   	   		
   	   		//Entro nella pagina con un ordine di reso
   	   		ord2.RecordTypeId=rtOrdineRes.id;
   	   		update ord2;
   	   		
   	   		righeOrdCtrl = new RigheOrdineController();
   	   		//Cerco un prodotto 
   	   		righeOrdCtrl.qsearch = macrofamiglia.Name;
   	   		righeOrdCtrl.search();
   	   		
   	   		//Entro nella pagina con un ordine di vendita (RT di default)
   	   		ApexPages.currentPage().getParameters().put('ordine', ord.Id); 
   	   		righeOrdCtrl = new RigheOrdineController();
   	   		righeOrdCtrl.closePage();
			
    		//Chiusura ordine
    		ord2.Z_Stato__c = Cost.ORD_STAGE_CHIUSO;
    		update ord2;
    		Ordine_Handler.closeOrdineSostAnt(ord2.Id);
			
			//Cancello l'ordine e rientro nella pagina
			delete ord;
			righeOrdCtrl = new RigheOrdineController();
        }
        
        
	}
}