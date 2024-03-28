@isTest
public class Test_OrdineServizio {

	//Copre la classe FatturazioneODS
	static testmethod void FatturazioneODS(){

		Account acc = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
		acc.sede_invio_NC__c=true;
		acc.Z_Flag_SedeOmaggio__c=true;
		acc.sede_invio_extrasconto__c=true;
        insert acc;
        WFCAFGUtilities.stop = false;
        
        //Generazione ODS
		Z_OrdineServizio__c ods = TestMethod_Data.createODS(acc, 'tipo ods');
		insert ods;
		
		//Accesso pagina fatturazione ODS		
		ApexPages.StandardSetController stdSetCtrl = new ApexPages.StandardSetController(new List<Z_RigaOrdineServizio__c>());
        
		stdSetCtrl.setSelected([select id, Z_RichiestaFatturazione__c, Z_Prodotto__c, Z_Prezzo_di_Listino__c, Z_Ordine_di_servizio__c, Z_Importo__c, Z_Desc_Prodotto__c, Name, Z_ImportoFatturabile__c 
								from Z_RigaOrdineServizio__c
								where Z_Ordine_di_servizio__c=:ods.Id]);
        ApexPages.currentPage().getParameters().put('Id',ods.Id);	//02/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
		Test.startTest();
		FatturazioneODS fattOdsCtrl = new FatturazioneODS(stdSetCtrl);
		
		//Generazione Acconto con importo superiore a quello della riga
		fattOdsCtrl.listFattODS[0].fattOds.Z_ImportoFattura__c = 50;
		fattOdsCtrl.listFattODS[0].fattOds.Z_Acconto__c = true;
		fattOdsCtrl.salva();
		
		//Impostazione importo negativo
		fattOdsCtrl.listFattODS[0].fattOds.Z_ImportoFattura__c = -1;
		fattOdsCtrl.salva();
		
		//Impostazione saldo
		fattOdsCtrl.listFattODS[0].fattOds.Z_ImportoFattura__c = 0;
		fattOdsCtrl.listFattODS[0].fattOds.Z_Acconto__c = false;
		fattOdsCtrl.salva();
		
		//Accesso alla pagina con StandardSetController nullo
		fattOdsCtrl = new FatturazioneODS(null);
		
		Test.stopTest();
	}
	
	//Copre la classe OrdineServAssociaImp e il metodo OrdServizio_Handler.annullaODS
	static testMethod void ODS_Impianti_Annullamento(){
		
		//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        //Creo un cliente NON GG
		Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
		acc.Z_Macrocategoria_BT__c 	= Cost.MACROCAT_CAT+' - CENTRI ASSISTENZA TECNICA';
		acc.sede_invio_NC__c=true;
		acc.Z_Flag_SedeOmaggio__c=true;
		acc.sede_invio_extrasconto__c=true;
		// 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        //acc.Z_MacroCat__c=Cost.MACROCAT_CAT;
        acc.Z_MacroCat__c= Cost.MACROCAT_IQ;
		acc.Z_Categoria_BT__c		= Cost.MACROCAT_CAT; 
        insert acc;
        WFCAFGUtilities.stop = false;
        
        //Generazione ODS
		Z_OrdineServizio__c ods = TestMethod_Data.createODS(acc, 'tipo ods');
		insert ods;
		
		//16/12/2015:ABorsani:aggiunta try-catch per coprire errore future della callout in fase di cancellazione ODS
		try{
			
		Test.startTest();
		
		//Testo il caso di ods nullo
		OrdineServAssociaImp osai = new OrdineServAssociaImp(null);
		
		//Testo il caso di stato non valido
		ApexPages.Standardcontroller stdCtrl = new ApexPages.Standardcontroller(ods);
		osai = new OrdineServAssociaImp(stdCtrl);
		
		//Imposto stato registrato per soddisfare condizioni pagina
		update new Z_OrdineServizio__c(Id=ods.Id, Stato__c=Cost.ODS_REGISTRATO);
		
		//Riaccedo alla pagina senza che ci sia un impianto
		osai = new OrdineServAssociaImp(stdCtrl);
		
		//Generazione impianti multipli per il richiedente
		List<Asset> listImpianti = new List<Asset>();
		for(integer i=0;i<3;i++)
			listImpianti.add(TestMethod_Data.createImpiantoNOContratto(acc, acc));
		insert listImpianti;
		
		osai = new OrdineServAssociaImp(stdCtrl);
		
		//Provo ad associare all'ODS un impianto senza selezionare almeno una voce 
		osai.AssociaImpianto();
		
		//Selezione di un solo impianto
		for(OrdineServAssociaImp.custImpianto custImp: osai.listCustImp){
			custImp.selected = true;
			break;
		}
		osai.AssociaImpianto();
		
		//Ripeto nuovamente l'operazione per ulteriore copertura
		osai.AssociaImpianto();
		
		//*** Inizio Copertura OrdServizio_Handler.annullaODS ***
		
		//Utente non abilitato al pulsante
		OrdServizio_Handler.annullaODS(new List<Id>{ods.Id});
		
		//Generazione UserPermission, abilitando il flag
		UserPermission__c upCS = TestMethod_Data.createUserPermissionCustomSetting();
		upCS.Z_AnnullaODS__c = true;
		update upCS;
		
		//Utente abilitato al pulsante ma stato ODS NON valido
		OrdServizio_Handler.annullaODS(new List<Id>{ods.Id});
		
		//Imposto lo stato su Preventivato
		update new Z_OrdineServizio__c(Id=ods.Id, Stato__c=Cost.ODS_PREVENTIVATO);
		
		OrdServizio_Handler.annullaODS(new List<Id>{ods.Id});
		
		//*** Fine Copertura OrdServizio_Handler.annullaODS ***
		
		//Cancello l'ods e provo ad ripetere l'operazione
		delete ods;
		
			osai.AssociaImpianto();
		
		
		Test.stopTest();
		
		}catch(Exception e){}
	}
	
	// Copre
	//	-	trigger OrdServizio_BI_BU_Caricamento_Dati_Dettaglio
	// -	classe Util_ods
	static testMethod void Test_GeneraImpiantoODS() {
        
		Account acc 	= TestMethod_Data.createSimpleAccountInsertRequiredObjects();
		acc.sede_invio_NC__c=true;
		acc.Z_Flag_SedeOmaggio__c=true;
		acc.sede_invio_extrasconto__c=true;
		Account accInst = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
		accInst.sede_invio_NC__c=true;
		accInst.Z_Flag_SedeOmaggio__c=true;
		accInst.sede_invio_extrasconto__c=true;
		accInst.Name 	= 'acc Inst';
		
		Account accBT	= TestMethod_Data.createSimpleAccountInsertRequiredObjects();
		accBT.Name		= 'acc BT';
		accBT.sede_invio_NC__c=true;
		accBT.Z_Flag_SedeOmaggio__c=true;
		accBT.sede_invio_extrasconto__c=true;
		insert new List<Account>{acc, accInst, accBT};
        WFCAFGUtilities.stop = false;
        
        //Imposto l'id cliente dell'installatore generico e del cliente BT
        accInst.Z_IDCliente__c = Cost.CLINONACRM;
        accBT.Z_IdCliente__c = Cost.IDClienteBT;
        update new List<Account>{accInst, accBT};
        WFCAFGUtilities.stop = false;

		Id pricebookId = Test.getStandardPricebookId();
		PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
		cs.StandardPricebookID__c=pricebookId;
		insert cs;

		TestMethod_Data.createCampaignCustomSetting();

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);
        
        //Creazione contatto
        Contact cont = TestMethod_Data.creaContact();
        cont.Z_MacroCat__c = acc.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        cont.AccountId = acc.Id;
        insert cont;
        
        //Generazione ODS
		Z_OrdineServizio__c ods 		= TestMethod_Data.createODS(acc, Cost.ODS_TIPOSERV_UM_EXC);
		ods.Z_Serial_Number__c			= date.today().format();
		ods.Z_Cliente_Proprietario__c 	= true;
		insert ods;
        
        Test.startTest();
        
        //Aggiornamento flag ods per generazione ods
        ods.Stato__c 				= Cost.ODS_PREVENTIVATO;
        ods.Z_Scheda_Ricevuta__c	= true;
        update ods;
        
        //Generazione ods KEORT
        ods 							= TestMethod_Data.createODS(acc, Cost.ODS_TIPOSERV_UM_MESINFUNZ);
        ods.Z_Selezione_Articolo_Servizio__c = Cost.ODS_KEORT_ART1;
		ods.Z_Serial_Number__c			= date.today().format();
		ods.Z_Cliente_Proprietario__c 	= true;
		ods.Z_Servizio__c				= listProd1[0].Id;
        insert ods;
        
        //Copertura metodo
        Util_ODS.GeneraImpianto(new List<Z_OrdineServizio__c>{ods},null);
        
        Test.stopTest();
    }
    
}