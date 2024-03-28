/**
 * @File Name          : Test_Print.cls
 * @Description        : 
 * @Author             : eclemente
 * @Group              : 
 * @Last Modified By   : eclemente
 * @Last Modified On   : 2019-6-3 15:39:31
 * @Modification Log   : 
 *==============================================================================
 * Ver         Date                     Author      		      Modification
 *==============================================================================
 * 1.0    2019-6-3 15:36:29   eclemente     Initial Version
**/
@isTest
private class Test_Print {

    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della CLASSE: PrintAccountWEA    
    /*---------------------------------------------------------------------------------*/       
    /*     
    * CONDIZIONI     
    * Recupero un Account in Anagrafica WEA         
    * Inserisco una destinazione merce per l'account selezionato
    * Inserisco una macrofamiglia per l'account selezionato
    * Inserisco una Banca Cliente Fatturabile per l'account selezionato
    * Inserisco una Nota per l'account selezionato
    * Stampo     
    */    
    
    public static testmethod void printAccountWEATest(){
    	  
    	Test.startTest();
    	
        // Recupero un account in recordType WEA
        RecordType r = [Select Id, Name from RecordType where Name = 'Anagrafica WEA']; 
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT'; 
        insert nazione;
        
        Account acc = new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test';
        acc.Z_Partita_IVA__c = '00182541005';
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
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Macrocategoria__c='ST';
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        acc.Z_MacroArea__c ='M1';
        acc.Z_IDCliente__c = '3143986-001';
        acc.RecordTypeId = r.Id;
        acc.KYC_FatturatoPotenziale__c = 10;
        acc.Z_Posta_Elettronica__c = 'test@gmail.com';
        acc.KYC_FatturatoPotenziale__c=1200;
        insert acc;

        acc.Z_Gruppo__c = [Select Id, Name from Account where Z_Flag_Gruppo__c = true limit 1].Id; 
        acc.Z_Consorzio__c = [Select Id, Name from Account where Z_Flag_Consorzio__c = true limit 1].Id;
        acc.Z_Descrizione_Nazione__c = [Select Id, Name from Z_Nazione__c limit 1].Id;
        //acc.OwnerId = [Select Id, LastName, Name from User where LastName = 'ADORNO'].Id;
        update acc;
        
        // Inserisco una Nota per l'account selezionato
        Note n = new Note();
        n.ParentId = acc.Id;
        n.Title = 'Prova Print WEA';
        n.Body = 'WEA WEA WEA';
        insert n;
        
        // Stampo                                                      
        PageReference pageRef = Page.PrintAccountWEA;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id', acc.Id);
        ApexPages.StandardController sc = new ApexPages.standardController(acc);
        PrintAccountWEA that = new PrintAccountWEA(sc);         
        
        // Stampo Richiesta Sconti
        ScontiGGPrint that1 = new ScontiGGPrint(sc);    
           
        Test.stopTest();
    }
    
    public static testmethod void printAccountWEATest_2(){
    	
    	//Estrazione account
    	Account acc = [select id
    					from Account
    					where recordType.Name= 'Anagrafica WEA'
    					limit 1];
    	
    	// Inserisco una destinazione merce per l'account selezionato            
        list<Z_Destinazioni_Merce__c> listDestMerce = [select id, Name
        									 		from Z_Destinazioni_Merce__c];           

    	
    	// Inserisco una macrofamiglia per l'account selezionato
        List<Z_Macrofamiglia_Fatturata__c> listMacroFamTratt = [select id, Name
        									 from Z_Macrofamiglia_Fatturata__c]; 

        // Inserisco una Banca Cliente Fatturabile per l'account selezionato
        List<Z_Banca_Cliente_Fatturabile__c> listBancaFatt = [select id, Z_ID_BA__c
        									 from Z_Banca_Cliente_Fatturabile__c]; 
    	
    	//Generazione allegati WEA per ognuno degli elenchi correlati dell'account
    	List<Z_WEA_Documenti__c> listDocWEA = new List<Z_WEA_Documenti__c>();
    	Z_WEA_Documenti__c docWEA;
    	String val;
    	for(integer i=0; i<7; i++){
    		docWEA = new Z_WEA_Documenti__c(Account__c=acc.Id);
    		
    		if(i>5){
    			val = '';
    			for(Z_Banca_Cliente_Fatturabile__c bcf: listBancaFatt)
    				val += (String.isNotBlank(val)?';':'')+ bcf.Z_ID_BA__c;
    			docWEA.Z_ID_BA__c = val;
    		}
    		else
	    		if(i>4){
	    			val = '';
	    			for(Z_Macrofamiglia_Fatturata__c mft: listMacroFamTratt)
	    				val += (String.isNotBlank(val)?';':'')+ mft.Name;
	    			docWEA.Z_ID_MF__c = val;
	    		}
    		else
	    		if(i>3){
	    			val = '';
	    			for(Z_Destinazioni_Merce__c dm: listDestMerce)
	    				val += (String.isNotBlank(val)?';':'')+ dm.Name;
	    			docWEA.Z_ID_DM__c = val;
	    		}
    		else
	    		if(i>2)
	    			docWEA.Z_ID_DM__c = listDestMerce[0].Name;
    		else
    			if(i>1)
    				docWEA.Z_ID_MF__c = listMacrofamTratt[0].Name;
    		else
    			if(i>0)
    				docWEA.Z_ID_BA__c = listBancaFatt[0].Z_ID_BA__c;
    		
    		listDocWEA.add(docWEA);	
    	}
    	
    	insert listDocWEA;
    	
    	ApexPages.StandardController sc = new ApexPages.standardController(acc);
        PrintAccountWEA that = new PrintAccountWEA(sc);
    }


    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della CLASSE: PrintAccount    
    /*---------------------------------------------------------------------------------*/       
    /*     
    * CONDIZIONI     
    * Recupero un Account in Anagrafica         
    * Inserisco un Nominativo merce per l'account selezionato
    * Inserisco un Codice Bic Esic per l'account selezionato
    * Stampo     
    */    
    public static testmethod void printAccountTest(){
    	
    	Test.startTest();
        system.debug('ALB Print Base Start');
        // Recupero un account in recordType BASE
        // Roberto 18/10/2016 
        //RecordType r = [Select Id, Name from RecordType where Name = 'Anagrafica Base']; 
        Account acc = [Select Id, OwnerId, Name, Z_Stato_Cliente__c, Z_IDCliente__c, Z_Riferimento_Codifica__c, Z_Rifiuta_Dati_Sell_Out__c, 
        						// Roberto 14/10/2016 Z_Cliente_Seguito__c,
        						// Roberto 16/05/2017 per dismissioni campi Z_Coordinate_Geografiche_X__c, Z_Coordinate_Geografiche_Y__c,
						        Z_Canale_Territori__c, Z_Region__c, Z_Partita_IVA__c, Z_Codice_Fiscale__c, Z_Flag_Gruppo__c, Z_Gruppo__c, Z_Flag_Consorzio__c,
						        Z_Consorzio__c, Z_Stato_Fatt__c, Z_Sede_Principale__c, BillingCity, BillingCountry, BillingPostalCode, BillingState, BillingStreet,  
						        Z_Descrizione_Nazione__c, Phone, Website, Fax, Z_Posta_Elettronica__c,  
						        Z_Codice_Servizi__c, Z_Classe_MyHome__c, Z_Macrocategoria__c, NumberOfEmployees, Description, CreatedById, LastModifiedById,
						        Z_CdS__c, Z_Codice_listino_estero__c
						from Account limit 1];
		//				where RecordTypeId = :r.Id and IsDeleted = false limit 1];
        
        acc.Z_Gruppo__c = [Select Id, Name from Account where Z_Flag_Gruppo__c = true limit 1].Id; 
        acc.Z_Consorzio__c = [Select Id, Name from Account where Z_Flag_Consorzio__c = true limit 1].Id;
        acc.Z_Descrizione_Nazione__c = [Select Id, Name from Z_Nazione__c limit 1].Id;
        //acc.OwnerId = [Select Id, LastName, Name from User where LastName = 'ADORNO'].Id;
        update acc;

        // Inserisco un Nominativo per l'Account selezionato
        Contact c = new Contact();
        c.FirstName = 'Prova';
        c.LastName = 'Stampa';
        c.AccountId = acc.Id;
        //c.Z_Qualifica_Contatto__c = [Select Id, Name from Z_Qualifica_Contatto__c where Name = 'TITOLARE'].Id;
        c.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        c.Z_Nominativo_Principale__c = true;
        insert c;

        // Inserisco un Codice Bic Esic
        Z_Codice_Cliente_Bic_Esic__c cod = new Z_Codice_Cliente_Bic_Esic__c();
        cod.Id_Account__c = acc.Id;
        cod.Z_Codice_Cliente_Bic__c = acc.Z_IDCliente__c;
        cod.Z_Codice_Cliente_Esic__c = '800000';
        insert cod;
                    
        // Stampo                                                      
        PageReference pageRef = Page.PrintAccount;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idAcc', acc.Id);
        PrintAccount that = new PrintAccount();
    
    	Test.stopTest();
    }

    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della CLASSE: PrintAccountCompleta   
    /*---------------------------------------------------------------------------------*/       
    /*     
    * CONDIZIONI     
    * Recupero un Account in Anagrafica         
    * Inserisco un Nominativo merce per l'account selezionato
    * Inserisco un Codice Bic Esic per l'account selezionato
    * Inserisco un Marchio per l'account selezionato  //AF - 10.05.2013
    * Inserisco un TeamMember per l'account selezionato
    * Inserisco un Impianto per l'account selezionato
    * Inserisco un Preventivo per l'account selezionato
    * Stampo     
    */    
    public static testmethod void printAccountCompletaTest() 
    {
    
        system.debug('ALB Print Completa Start');
        
        
        // Recupero un account in recordType BASE
        // Roberto 18/10/2016
        //RecordType r = [Select Id, Name from RecordType where Name = 'Anagrafica Base']; 
        //system.debug('record type: ' + r.id + '; ' + r.name);
        //list<account> acclist = new list<account>([Select Id, RecordTypeId, IsDeleted
		//			    from Account]);
        //system.debug('#####acclist: ' + acclist);
      	//				// Roberto 14/10/2016 Z_Cliente_Seguito__c,
      	// Roberto 16/05/2017 per dismissione campi Z_Coordinate_Geografiche_X__c, Z_Coordinate_Geografiche_Y__c, 
        Account acc = [Select Id, OwnerId, Name, Z_Stato_Cliente__c, Z_IDCliente__c, Z_Riferimento_Codifica__c, Z_Rifiuta_Dati_Sell_Out__c,
					        Z_Canale_Territori__c, Z_Region__c, Z_Partita_IVA__c, Z_Codice_Fiscale__c, Z_Flag_Gruppo__c, Z_Gruppo__c, Z_Flag_Consorzio__c,
					        Z_Consorzio__c, Z_Stato_Fatt__c, Z_Sede_Principale__c, BillingCity, BillingCountry, BillingPostalCode, BillingState, BillingStreet,  
					        Z_Descrizione_Nazione__c, Phone, Website, Fax, Z_Posta_Elettronica__c, 
					        Z_Codice_Servizi__c, Z_Classe_MyHome__c, Z_Macrocategoria__c, NumberOfEmployees, Description, CreatedById, LastModifiedById,
					        Z_CdS__c, Z_Codice_listino_estero__c
					    from Account limit 1];
		//			    where RecordTypeId =: r.Id and IsDeleted = false limit 1];
        
        acc.Z_Gruppo__c = [Select Id, Name from Account where Z_Flag_Gruppo__c = true limit 1].Id; 
        acc.Z_Consorzio__c = [Select Id, Name from Account where Z_Flag_Consorzio__c = true limit 1].Id;
        acc.Z_Descrizione_Nazione__c = [Select Id, Name from Z_Nazione__c limit 1].Id;
        //acc.OwnerId = [Select Id, LastName, Name from User where LastName = 'ADORNO'].Id;
        update acc;

		WFCAFGUtilities.setStop(true);
	
		Test.startTest();
		
        // Inserisco un Nominativo per l'Account selezionato
        Contact c = new Contact();
        c.FirstName = 'Prova';
        c.LastName = 'Stampa';
        c.AccountId = acc.Id;
        //c.Z_Qualifica_Contatto__c = [Select Id, Name from Z_Qualifica_Contatto__c where Name = 'TITOLARE'].Id;
        c.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        c.Z_Nominativo_Principale__c = true;
        insert c;

        // Inserisco un Codice Bic Esic
        Z_Codice_Cliente_Bic_Esic__c cod = new Z_Codice_Cliente_Bic_Esic__c();
        cod.Id_Account__c = acc.Id;
        cod.Z_Codice_Cliente_Bic__c = acc.Z_IDCliente__c;
        cod.Z_Codice_Cliente_Esic__c = '800000';
        insert cod;
        
        // Inserisco un Marchio
        /* //AF - 10.05.2013
        Z_Marchio_Account__c mar = new Z_Marchio_Account__c();
        mar.Z_Id_Account__c = acc.Id;
        mar.Z_Macrocategoria__c = 'EU - ENTI E UTENTI';
        mar.Z_Categoria__c = '250 - INDUSTRIE GENERICHE';
        mar.Z_Marchio__c = [Select Id, Name from Z_Marchio__c where Name = 'BT'].Id;
        insert mar;
        */
		
        // Inserisco un TeamMember
        AccountTeamMember accM = new AccountTeamMember();
        accM.AccountId = acc.Id;
        accM.UserId = [Select Id, Name from User where LastName = 'ADORNO'].Id;
        insert accM;
        
        // Inserisco gli Impianti
        Asset ass = new Asset();
        ass.AccountId = acc.Id;
        ass.Name = 'impianto 850500';
        ass.Z_Codice_Impianto__c = '1212112212';
        //ass.Z_Codice_Servizi__c = '12365';
        ass.Z_TeleAssistenza__c = true;
        ass.Z_TeleGestione__c = true;
        ass.Z_Type__c = '1';
        ass.InstallDate = Date.today();
        ass.Z_Tipo_Impianto_Descr__c = 'MH - test';
        insert ass;
                    
        // Inserisco i Preventivi
        Z_Preventivo_Testata__c prev = new Z_Preventivo_Testata__c();
        prev.Name = '150-25-369';
        prev.Z_Descr_Prev__c = 'Prev';
        prev.Z_Account__c = acc.Id;
        prev.Z_Data_Prev__c = Date.today();
        //prev.OwnerId = [Select Id, Name from User where LastName = 'ADORNO'].Id;
        prev.Z_Cod_Cliente__c = acc.Z_IDCliente__c;
        prev.Z_Rag_Soc_Tipre__c = 'Non intestato';
        prev.Z_Descr_Prev__c = 'Prova Descr';
        insert prev;
                
        // Stampo                                                     
        PageReference pageRef = Page.PrintAccountCompleta;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('id', acc.Id);
        //mapParams.put('pMarchi', '1'); //AF - 10.05.2013
        mapParams.put('pTeamCli', '1');
        mapParams.put('pImpianti', '1');       
        mapParams.put('pTrattative', '1');        
        mapParams.put('pPreventivi', '1');
        mapParams.put('pProgetti', '1');
        mapParams.put('pProgCliCoinv', '1');
        mapParams.put('pPotenz', '1');
        mapParams.put('IdAccount', acc.Id);
        
        ApexPages.StandardController sc = new ApexPages.standardController(acc);
        PrintAccountCompleta that = new PrintAccountCompleta(sc);
    
    	Test.stopTest();
    }

    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della CLASSE: selezionaDettagliStampa    
    /*---------------------------------------------------------------------------------*/       
    /*
    * CONDIZIONI
    * Recupero l'ID del Cliente da stampare
    * Forzo le scelte degli elenchi correlati da stampare
    * Stampo e Ritorno al Cliente
    */
    public static testmethod void selezionaDettagliStampaTest() 
    {
    
        // Recupero l'ID di un Cliente in Anagrafica Base
        // Modifica Roberto 18/10/2016 
        //RecordType r = [Select Id, Name from RecordType where Name = 'Anagrafica Base']; 
        Account acc = [Select Id, OwnerId, Name, Z_Stato_Cliente__c, Z_IDCliente__c 
                         from Account limit 1];
        //                where RecordTypeId = :r.Id and IsDeleted = false limit 1];

        PageReference pageRef = Page.selezionaDettagliStampa;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idAccount', acc.Id);
        SelezionaDettagliStampa that = new SelezionaDettagliStampa();

        // Forzo le scelte degli elenchi correlati
        for(SelezionaDettagliStampa.elenchiCorrelati curr: that.getElCorr()) curr.flag = true;

        that.Print();
        that.Cancel();

    }
    
    @testSetup
    static void generateData(){
    	
		//Creazione nazione
		Z_Nazione__c nazione = TestMethod_Data.createNazione();
		insert nazione;
		
		Z_CAP__c cap 	= TestMethod_Data.createCAP();
		insert cap;
		
		List<Z_Codice_Oggetto__c> listCodOgg = new List<Z_Codice_Oggetto__c>();
		
		Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
	    listCodOgg.add(codOgg);
	    
	    //Creazione codice oggetto per codice cliente bic eSic
	    listCodOgg.add(TestMethod_data.createCodiceOggetto(CodiceClienteBicEsic.codOggName, 0));
	    
	    insert listCodOgg;
		
		Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		insert codServCS;
		
		//Creazione account "Base"
		List<Account> listAcc = new List<Account>();
		
		Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.KYC_FatturatoPotenziale__c = 10;
		acc.RecordTypeId = [Select Id
							from RecordType
							where Name = 'Anagrafica Base' and sObjectType='Account'].Id;
		listAcc.add(acc);
		
		//Creazione account "WEA"
		Account accWEA = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
		accWEA.Name = 'WEA';
        accWEA.KYC_FatturatoPotenziale__c = 10;
		accWEA.RecordTypeId = [Select Id
							from RecordType
							where Name = 'Anagrafica WEA' and sObjectType='Account'].Id;
		listAcc.add(accWEA);
		
		//Creazione account gruppo
		acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
		acc.Name = 'gruppo';
        acc.KYC_FatturatoPotenziale__c = 10;
		acc.Z_Flag_Gruppo__c = true;
		listAcc.add(acc);
		
		//Creazione account consorzio
		acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
		acc.Name = 'consorzio';
        acc.KYC_FatturatoPotenziale__c = 10;
		acc.Z_Flag_Consorzio__c = true;
		listAcc.add(acc);
		
		insert listAcc;
        system.debug('###Account:' + listAcc[0].RecordTypeId + listAcc[0].isdeleted + 
                      listAcc[1].RecordTypeId + listAcc[1].isdeleted + listAcc[2].RecordTypeId + 
                      listAcc[2].isdeleted +listAcc[3].RecordTypeId + listAcc[3].isdeleted );
		WFCAFGUtilities.stop = false;
    	
    	// Inserisco una destinazione merce per l'account selezionato
    	List<Z_Destinazioni_Merce__c> listDM = new List<Z_Destinazioni_Merce__c>();
    	Z_Destinazioni_Merce__c destMerce;
    	for(integer i=0;i<3;i++){
        	destMerce = new Z_Destinazioni_Merce__c(
        				Account__c = accWEA.Id,
        				Z_Stato_DestMerce__c = false,
        				Z_DM_Indirizzo__c = 'via',
        				Z_DM_Ragione_Sociale__c = 'prova');
        	listDM.add(destMerce);
    	}
        insert listDM;
        
        // Inserisco una macrofamiglia per l'account selezionato
        List<Z_Macrofamiglia_Fatturata__c> listMF = new List<Z_Macrofamiglia_Fatturata__c>();
        Z_Macrofamiglia_Fatturata__c macroFamTratt;
        for(integer i=0;i<3;i++){
        	macroFamTratt = new Z_Macrofamiglia_Fatturata__c(
        						Z_Account__c = accWEA.Id,
        						Z_Macrofamiglia__c = 'CIVILE (CIV.)',
        						Z_Operazione__c = 'Nuova Macrofamiglia',
        						Z_FTC_Assegnato__c = userInfo.getUserId());
        	listMF.add(macroFamTratt);
        }
        insert listMF;         
        
        // Inserisco una Banca Cliente Fatturabile per l'account selezionato
        List<Z_Banca_Cliente_Fatturabile__c> listBCF = new List<Z_Banca_Cliente_Fatturabile__c>();
        Z_Banca_Cliente_Fatturabile__c bancaFatt;
        
        for(integer i=0;i<3;i++){
        	bancaFatt = new Z_Banca_Cliente_Fatturabile__c(
        				Name = 'Banca',
        				Z_Account__c = accWEA.Id,
        				Z_IBAN__c = 'IT12L1234512345123456789012',
        				Z_Operazione__c = '01-Nuova Banca',
        				Z_ABI__c = '12345',
        				Z_CAB__c = '12345',
        				Z_Numero_Conto__c = '123',
        				Z_Codice_Paese__c = 'IT',
       					Z_CIN__c = 'L');
       		listBCF.add(bancaFatt);
        }
        insert listBCF;
    	
    	//Creazione codice cliente BIC-ESIC
    	Z_Codice_Cliente_Bic_Esic__c ccbe = new Z_Codice_Cliente_Bic_Esic__c(Id_Account__c = accWEA.Id);
		insert CCBE;
		    	
		//CReazione allegato per account WEA
		Attachment att = TestMethod_Data.createAttachment(accWEA.Id);
		insert att;    	
		
    	//Creazione custom setting
    	PDFImages__c pdfCS = new PDFImages__c(logoBT__c='url');
    	insert pdfCS;

		//Creazione custom setting
		TestMethod_Data.createCampaignCustomSetting();
    }

}