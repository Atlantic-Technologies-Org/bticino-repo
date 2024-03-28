@isTest
private class Test_WebServices {

	//09/06/2011: ABorsani: creato metodo
	//	Copre le classi: WS_AnagPortali
	//					 WSAnagPortaliProf_ExposeAnag_SOAPAnag
	//					 WS_AnagPortali_MHWeb
	// N.B. essendo la versione 20.0, le chiamate avvengono anche sui dati reali,
	//pertanto possono avere esito differente da quanto previsto
    //09/06/2011: ABorsani: creato metodo
	//	Copre le classi: WS_AnagPortali
	//					 WSAnagPortaliProf_ExposeAnag_SOAPAnag
	//					 WS_AnagPortali_MHWeb
	//
    /*static testMethod void AnagraficaByCodServizio() {
    	
        Account acc=TestMethod_Data.createAccount();
        acc.Z_Classe_MyHome__c = 'A';
        insert acc;
        
        //Recupero il codice servizio dell'account e la classe MyHome
        acc =[select id,Z_Codice_Servizi__c,Z_Classe_MyHome__c from Account where id= :acc.Id];
        //system.debug('$$$ acc '+acc);
        
        Contact con = TestMethod_Data.creaContact();
        con.AccountId=acc.Id;
        insert con;
        
        //02/05/2012:ABorsani: genrazione codice servizi manuale al posto del metodo
        //Imposto il nuovo codice servizio del contatto a causa del trigger       
        //con=new Contact(Id=con.Id,Z_Codice_Servizi_Contatto__c=WS_Sfdc2Galyleo.getCodiceServizi());
        con=new Contact(Id=con.Id,Z_Codice_Servizi_Contatto__c='98');
        //system.debug('$$$ con '+con);
        update con;
        
        
        //Creo un lead
        Lead l=TestMethod_Data.creaLead();
        //02/05/2012:ABorsani: commentata istruzione per messa in disuso metodo che restituisce codice servizi
        //l.Z_Codice_Servizi__c = WS_Sfdc2Galyleo.getCodiceServizi();
        l.Z_Codice_Servizi__c = '99';
        insert l;
        //system.debug('$$$ lead '+l);
        

        Test.startTest();
        
        //10/04/2012:ABorsani: test ws parametrico delle anagrafiche
        String inputWsParam = getInputWSAnagPortali('aa','-1');
        WS_AnagPortali.AnagRequest reqAnagPort = new WS_AnagPortali.AnagRequest(inputWsParam);
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        //Chiamo il metodo, per il portale professionisti, senza passare alcun parametro
        WSAnagPortaliProf_ExposeAnag_SOAPAnag.AnagraficaByCodServizio(null);
        
        //Chiamo il metodo per verificare un account
        //14/07/2011:ABorsani: codice Portale diventa obbligatorio e può valere 1 o 2 0 3
        WSAnagPortaliProf_ExposeAnag_SOAPAnag.AnagRequest ar = new 
        			WSAnagPortaliProf_ExposeAnag_SOAPAnag.AnagRequest(Integer.valueOf(acc.Z_Codice_Servizi__c),0);
        WSAnagPortaliProf_ExposeAnag_SOAPAnag.AnagraficaByCodServizio(ar);
        
        //10/04/2012:ABorsani: test ws parametrico delle anagrafiche
        reqAnagPort.inputString = getInputWSAnagPortali(acc.Z_Codice_Servizi__c,'3');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        //Richiamo il metodo dal portale professionisti
        ar.CodPortale = 1;
        WSAnagPortaliProf_ExposeAnag_SOAPAnag.AnagraficaByCodServizio(ar);
        
        //10/04/2012:ABorsani: test ws parametrico delle anagrafiche
        reqAnagPort.inputString = getInputWSAnagPortali('','1');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        //05/11/2012:ABorsani: test ws parametrico per account per ogni portale
        reqAnagPort.inputString = getInputWSAnagPortali(acc.Z_Codice_Servizi__c,'1');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        reqAnagPort.inputString = getInputWSAnagPortali(acc.Z_Codice_Servizi__c,'2');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        reqAnagPort.inputString = getInputWSAnagPortali(acc.Z_Codice_Servizi__c,'3');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        //Simulo la chiamata dal portale myHome
        ar.CodPortale = 2;
        WSAnagPortaliProf_ExposeAnag_SOAPAnag.AnagraficaByCodServizio(ar);
        
        //10/04/2012:ABorsani: test ws parametrico delle anagrafiche
        reqAnagPort.inputString = getInputWSAnagPortali('','2');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        //05/11/2012:ABorsani: test ws parametrico delle anagrafiche
        reqAnagPort.inputString = getInputWSAnagPortali(con.Z_Codice_Servizi_Contatto__c,'1');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        reqAnagPort.inputString = getInputWSAnagPortali(con.Z_Codice_Servizi_Contatto__c,'2');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        reqAnagPort.inputString = getInputWSAnagPortali(con.Z_Codice_Servizi_Contatto__c,'3');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        reqAnagPort.inputString = getInputWSAnagPortali(l.Z_Codice_Servizi__c,'1');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        reqAnagPort.inputString = getInputWSAnagPortali(l.Z_Codice_Servizi__c,'2');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        reqAnagPort.inputString = getInputWSAnagPortali(l.Z_Codice_Servizi__c,'3');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        //Chiamo il metodo per verificare un contatto
        ar.CodServizio = Integer.valueOf(con.Z_Codice_Servizi_Contatto__c);
        ar.CodPortale = 1;
        //system.debug('$$$ ar.CodServizio '+ar.CodServizio);
        WSAnagPortaliProf_ExposeAnag_SOAPAnag.AnagraficaByCodServizio(ar);
        
        //10/04/2012:ABorsani: test ws parametrico delle anagrafiche
        reqAnagPort.inputString = getInputWSAnagPortali(con.Z_Codice_Servizi_Contatto__c,'1');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        //Simulo la chiamata dal portale myHome
        ar.CodPortale = 2;
        WSAnagPortaliProf_ExposeAnag_SOAPAnag.AnagraficaByCodServizio(ar);
        
        //10/04/2012:ABorsani: test ws parametrico delle anagrafiche
        reqAnagPort.inputString = getInputWSAnagPortali(con.Z_Codice_Servizi_Contatto__c,'2');
        WS_AnagPortali.AnagResponse(reqAnagPort);
        
        //Chiamo il metodo per verificare un lead
        ar.CodServizio = Integer.valueOf(l.Z_Codice_Servizi__c);
        ar.CodPortale = 1;
        //system.debug('$$$ ar.CodServizio '+ar.CodServizio);
        WSAnagPortaliProf_ExposeAnag_SOAPAnag.AnagraficaByCodServizio(ar);

		//10/04/2012:ABorsani: test ws parametrico delle anagrafiche
        reqAnagPort.inputString = getInputWSAnagPortali(l.Z_Codice_Servizi__c,'1');
        WS_AnagPortali.AnagResponse(reqAnagPort);

        //Chiamo il metodo per verificare un record che NON esiste
        ar.CodServizio = 1;
        WSAnagPortaliProf_ExposeAnag_SOAPAnag.AnagraficaByCodServizio(ar);
        
        //Chiamo il metodo, per il portale MHWeb, senza passare alcun parametro
        WS_AnagPortali_MHWeb.AnagraficaByCodServizio(null);
        
        //Codice portale NON valido
        WS_AnagPortali_MHWeb.AnagRequest arMHWeb = new WS_AnagPortali_MHWeb.AnagRequest(acc.Z_Codice_Servizi__c,0); 
        WS_AnagPortali_MHWeb.AnagraficaByCodServizio(arMHWeb);
        
        //Account Valido Portale 1
        arMHWeb = new WS_AnagPortali_MHWeb.AnagRequest(acc.Z_Codice_Servizi__c,1); 
        WS_AnagPortali_MHWeb.AnagraficaByCodServizio(arMHWeb);
        
        ////Account Valido Portale 2
        arMHWeb.CodPortale = 2;
        WS_AnagPortali_MHWeb.AnagraficaByCodServizio(arMHWeb);
        
        //Contatto Valido portale 1
        arMHWeb.CodServizio = con.Z_Codice_Servizi_Contatto__c;
        arMHWeb.CodPortale= 1;
        WS_AnagPortali_MHWeb.AnagraficaByCodServizio(arMHWeb);
        
        //Contatto Valido portale 2
        arMHWeb.CodServizio = con.Z_Codice_Servizi_Contatto__c;
        arMHWeb.CodPortale= 2;
        WS_AnagPortali_MHWeb.AnagraficaByCodServizio(arMHWeb);
        
        //Lead Valido Portale 1
        arMHWeb.CodServizio = l.Z_Codice_Servizi__c;
        arMHWeb.CodPortale= 1;
        WS_AnagPortali_MHWeb.AnagraficaByCodServizio(arMHWeb);
        
        //Lead Valido Portale 2
        arMHWeb.CodServizio = l.Z_Codice_Servizi__c;
        arMHWeb.CodPortale= 2;
        WS_AnagPortali_MHWeb.AnagraficaByCodServizio(arMHWeb);
        
        
        Test.stopTest();
		
    }*/
    
    static String getInputWSAnagPortali(String codServizio, String codPortale){
    	
    	VariabiliStatiche.stopAccountDuplicateCheck = false;
    	
    	XmlStreamWriter wrt = new XmlStreamWriter();
		wrt.writeStartDocument(null, '1.0');
        wrt.writeProcessingInstruction('target', 'data');
		wrt.writeStartElement(null, 'input', null);
		
		wrt.writeStartElement(null, 'codServizio', null);
		wrt.writeCharacters(codServizio);
		wrt.writeEndElement();	//codServizio

		wrt.writeStartElement(null, 'codPortale', null);
		wrt.writeCharacters(codPortale);
		wrt.writeEndElement();	//codPortale
		
    	wrt.writeEndElement();	//intput	
    	wrt.writeEndDocument();
	
		return wrt.getXmlString();
    }
    
    //14/07/2011: ABorsani: creato metodo
	static testmethod void WS_MyHome()
	{
		//Creo un cliente
		Account acc = TestMethod_Data.createAccount();
		insert acc;
		WFCAFGUtilities.stop = false;
		
		String idImpEsist = '-1';
		String codServiziNonEsist = '-1';
		String idImpNonEsist = '-10';
		String idFunzMH_1 = '-1';
		String idFunzMH_2 = '-2';
		String idFunzMHNonEsist = '-9';
		
		//Recupero il codice servizio dell'account
		acc = [select id,Z_Codice_Servizi__c from Account where id= : acc.Id];
		
		
		
		
		//********** MyHome_Update_Port_Soap_Impianti_Update ******
		
		//Creazione asset
		MyHome_Update_Port_Soap_Impianti_Update.Add asset = new MyHome_Update_Port_Soap_Impianti_Update.Add(
															integer.valueOf(acc.Z_Codice_Servizi__c),
															0,'false','false','descr',0,integer.valueOf(idImpEsist),0);
		
		MyHome_Update_Port_Soap_Impianti_Update.Update_Impianti(asset);
		
		//Aggiornamento asset
		MyHome_Update_Port_Soap_Impianti_Update.Update_Impianti(asset);
		
		//Aggiorno l'asset senza incrementare il numero della versione
		MyHome_Update_Port_Soap_Impianti_Update.Update_Impianti(asset);
		
		//Richiamo il metodo per un account inesistente
		asset.Cod_Servizio = -1;
		MyHome_Update_Port_Soap_Impianti_Update.Update_Impianti(asset);
		
		//Interrogazione asset
		MyHome_Update_Port_Soap_Impianti_Update.Query q = new MyHome_Update_Port_Soap_Impianti_Update.Query(integer.valueOf(acc.Z_Codice_Servizi__c));
		MyHome_Update_Port_Soap_Impianti_Update.Query_Impianti(q);
		
		//Richiamo il metodo per un account inesistente
		q.Cod_Servizio = -1;
		MyHome_Update_Port_Soap_Impianti_Update.Query_Impianti(q);
		
		
		
		
		
		//********** MyHome_Add_SOAP_PunteggiAdd ******
		
		//Specifico un punteggio su un account inesistente
		MyHome_Add_SOAP_PunteggiAdd.Add points = new MyHome_Add_SOAP_PunteggiAdd.Add(Integer.valueOf(codServiziNonEsist),10);
		MyHome_Add_SOAP_PunteggiAdd.Insert_Punteggi(points);
		
		//Specifico un punteggio sull'account creato
		points.COD_SERVIZIO = integer.valueOf(acc.Z_Codice_Servizi__c);
		MyHome_Add_SOAP_PunteggiAdd.Insert_Punteggi(points);





		//********** MyHome_add_SOAP_FunzioniImpianti ******

		//Creazione funzionalità impianti
		List<Z_MH_Funzionalit__c> listFunzMH = new List<Z_MH_Funzionalit__c>();
		listFunzMH.add(new Z_MH_Funzionalit__c(Z_Codice__c = idFunzMH_1,Z_Versione__c = 0));
		listFunzMH.add(new Z_MH_Funzionalit__c(Z_Codice__c = idFunzMH_2,Z_Versione__c = 0));
		insert listFunzMH;
		
		//Definisco le funzionalità da associare all'impianto
		List<MyHome_add_SOAP_FunzioniImpianti.Add> list_mhFI= new List<MyHome_add_SOAP_FunzioniImpianti.Add>();
		list_mhFI.add(new MyHome_add_SOAP_FunzioniImpianti.Add(idImpNonEsist,idFunzMH_1)); //id impianto e id funzione

		//Richiamo il metodo con un id impianto inesistente
		MyHome_add_SOAP_FunzioniImpianti.Insert_FI(list_mhFI);
		
		//Richiamo il metodo con un funzionalità inesistenti
		list_mhFI.clear();
		list_mhFI.add(new MyHome_add_SOAP_FunzioniImpianti.Add(idImpEsist,idFunzMHNonEsist)); //id impianto e id funzione
		MyHome_add_SOAP_FunzioniImpianti.Insert_FI(list_mhFI);
		
		//Richiamo il metodo con id impianti e funzionalità esistenti in modo alternato
		list_mhFI.clear();
		list_mhFI.add(new MyHome_add_SOAP_FunzioniImpianti.Add(idImpEsist,idFunzMHNonEsist)); //id impianto e id funzione
		list_mhFI.add(new MyHome_add_SOAP_FunzioniImpianti.Add(idFunzMHNonEsist,idFunzMH_1)); //id impianto e id funzione
		MyHome_add_SOAP_FunzioniImpianti.Insert_FI(list_mhFI);
		
		//Richiamo il metodo con un funzionalità esistenti
		list_mhFI.clear();
		list_mhFI.add(new MyHome_add_SOAP_FunzioniImpianti.Add(idImpEsist,idFunzMH_1)); //id impianto e id funzione
		list_mhFI.add(new MyHome_add_SOAP_FunzioniImpianti.Add(idImpEsist,idFunzMH_1)); //duplicato valore id impianto e id funzione
		list_mhFI.add(new MyHome_add_SOAP_FunzioniImpianti.Add(idImpEsist,idFunzMH_2)); //id impianto e id funzione
		list_mhFI.add(new MyHome_add_SOAP_FunzioniImpianti.Add(idImpEsist,idFunzMH_2)); //duplicato id impianto e id funzione
		MyHome_add_SOAP_FunzioniImpianti.Insert_FI(list_mhFI);
		 
		//Specifico id impianto inesistente 
		MyHome_add_SOAP_FunzioniImpianti.Query queryFI = new MyHome_add_SOAP_FunzioniImpianti.Query(idImpNonEsist);
		MyHome_add_SOAP_FunzioniImpianti.Query_FI(queryFI);
		
		//Specifico un id impianto esistente 
		queryFI.id_impianto = idImpEsist;
		MyHome_add_SOAP_FunzioniImpianti.Query_FI(queryFI);




		//********** Copertura di tutti i ws in caso di cliente NON attivo ******

		//Disattivo il cliente e richiamo i metodi "Update_Impianti", "Query_Impianti", "Insert_Punteggi", "Query_FI"
		update new Account(Id= acc.Id,Z_Stato_Cliente__c= Cost.anagClienteNonAttivo);
		
		asset.Cod_Servizio = integer.valueOf(acc.Z_Codice_Servizi__c);
		MyHome_Update_Port_Soap_Impianti_Update.Update_Impianti(asset);
		
		q.Cod_Servizio = integer.valueOf(acc.Z_Codice_Servizi__c);
		MyHome_Update_Port_Soap_Impianti_Update.Query_Impianti(q);
		
		MyHome_Add_SOAP_PunteggiAdd.Insert_Punteggi(points);
		
		MyHome_add_SOAP_FunzioniImpianti.Query_FI(queryFI);
	}
	
	//14/07/2011: ABorsani: creato metodo
	//10/04/2012: ABorsani: testata classe "WS_MHPro_BIC"
	static testMethod void WS_MyHome_Update_SOAP_Trasferimenti()
	{
	
		//Creo un cliente di origine
		Account acc = TestMethod_Data.createAccount();
		insert acc;
		WFCAFGUtilities.stop = false;

		/*Dario Buitta 2023-09-20 Pulizia
		//10/04/2012:ABorsani: Inizio test classe "WS_MHPro_BIC" - Parte 1 di 2
		WS_MHPro_BIC.Request req = new WS_MHPro_BIC.Request(0, null, //false,
        				null,acc.Id //,'abcd','mail@test.com');
		WS_MHPro_BIC.updateCliente(req);
		
		//req.cod_Servizi = acc.Z_Codice_Servizi__c; 
		WS_MHPro_BIC.updateCliente(req);
		//10/04/2012:ABorsani: Fine test classe "WS_MHPro_BIC" - Parte 1 di 2
		*/
		WFCAFGUtilities.stop = false;
		
		//Creo un cliente di destinazione
		Account accTo = TestMethod_Data.createAccount();
		accTo.Name = 'Test acc name 2';
		accTo.BillingStreet = ' via test 2';
		accTo.Z_Macrocategoria__c = Cost.MACROCAT_EU;
		insert accTo;
		WFCAFGUtilities.stop = false;
		
		String idImpEsist = '-1';
		String codServiziNonEsist = '-1';
		String idImpNonEsist = '-10';
		
		//Recupero il codice servizio dell'account
		acc = [select id,Z_Codice_Servizi__c from Account where id= : acc.Id];
		
		//Recupero il codice servizio dell'account a cui sarà trasferito l'impianto
		accTo = [select id,Z_Codice_Servizi__c from Account where id= : accTo.Id];
		
		//Creazione asset
		MyHome_Update_Port_Soap_Impianti_Update.Add asset = new MyHome_Update_Port_Soap_Impianti_Update.Add(
															integer.valueOf(acc.Z_Codice_Servizi__c),
															0,'false','false','descr',0,integer.valueOf(idImpEsist),0);
		
		MyHome_Update_Port_Soap_Impianti_Update.Update_Impianti(asset);
		
		
		//Specifico un impianto NON esistente
		MyHome_update_SOAP_Trasferimenti.Transfer tr = new MyHome_update_SOAP_Trasferimenti.Transfer(
																					integer.valueOf(idImpNonEsist),
																					integer.valueOf(codServiziNonEsist),
																					integer.valueOf(codServiziNonEsist));
		MyHome_update_SOAP_Trasferimenti.Transfer(tr);
		
		//Richiamo il metodo con impianto esistente e account di origine NON esistente
		tr.Id_Impianto = integer.valueOf(idImpEsist);
		MyHome_update_SOAP_Trasferimenti.Transfer(tr);
		
		//Richiamo il metodo con account di origine esistente e account di destinazione NON esistente
		tr.Cod_service_from = integer.valueOf(acc.Z_Codice_Servizi__c);
		tr.Cod_service_to	=  integer.valueOf(codServiziNonEsist);
		MyHome_update_SOAP_Trasferimenti.Transfer(tr);
		
		//Richiamo il metodo con tutti dati riferiti a entità esistenti
		tr.Cod_service_to = integer.valueOf(accTo.Z_Codice_Servizi__c);
		MyHome_update_SOAP_Trasferimenti.Transfer(tr);
		
		//Ritrasferisco l'impianto sul cliente originale
		tr.Cod_service_from = integer.valueOf(accTo.Z_Codice_Servizi__c);
		tr.Cod_service_to = integer.valueOf(acc.Z_Codice_Servizi__c);
		MyHome_update_SOAP_Trasferimenti.Transfer(tr);
		
		//Trasferisco l'impianto sul cliente stesso
		tr.Cod_service_from = integer.valueOf(acc.Z_Codice_Servizi__c);
		tr.Cod_service_to = integer.valueOf(acc.Z_Codice_Servizi__c);
		MyHome_update_SOAP_Trasferimenti.Transfer(tr);
		
		//Disattivo il cliente e richiamo il metodo per coprire i casi rimanenti
		update new Account(Id= acc.Id,Z_Stato_Cliente__c= Cost.anagClienteNonAttivo);
		
		//10/04/2012:ABorsani: Inizio test classe "WS_MHPro_BIC" - Parte 2 di 2
		//req.cod_Servizi = acc.Z_Codice_Servizi__c; 
		//WS_MHPro_BIC.updateCliente(req);  /*Dario Buitta 2023-09-20 Pulizia
		//10/04/2012:ABorsani: Fine test classe "WS_MHPro_BIC" - Parte 2 di 2
		
		//Trasferisco l'impianto sul cliente stesso
		tr.Cod_service_from = integer.valueOf(acc.Z_Codice_Servizi__c);
		tr.Cod_service_to = integer.valueOf(acc.Z_Codice_Servizi__c);
		MyHome_update_SOAP_Trasferimenti.Transfer(tr);
		
		//Ritrasferisco l'impianto sull'account destinatario
		tr.Cod_service_from = integer.valueOf(acc.Z_Codice_Servizi__c);
		tr.Cod_service_to = integer.valueOf(accTo.Z_Codice_Servizi__c);
		MyHome_update_SOAP_Trasferimenti.Transfer(tr);
		
		//Ritrasferisco l'impianto sull'account di origine
		tr.Cod_service_from = integer.valueOf(accTo.Z_Codice_Servizi__c);
		tr.Cod_service_to = integer.valueOf(acc.Z_Codice_Servizi__c);
		MyHome_update_SOAP_Trasferimenti.Transfer(tr);
		
	}
	
	//26/02/2013:ABorsani: creato metodo di test
	// Copre classe 
	//				WS_BlogProfessionisti
	//				Normalization
	//

/*
	static testMethod void Blog_Professionisti(){
		
		//Creazione nuovo utente
		User us = TestMethod_Data.createUser();
		us.profileId = UserInfo.getProfileId();
		
		Z_CAP__c cap;
		 Z_Nazione__c nazione;
		 
		system.runAs(us){
		
			//Creo il cap, la nazione e il codice oggetto per l'entità account
		    cap = TestMethod_Data.createCAP();
		    insert cap;
		    
		    nazione = TestMethod_data.createNazione();
		    insert nazione;
		    
		    Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		    insert codOgg;
		    
		    Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		    
		    //Z_Notifiche_Trigger__c
		}
		
		//Creazione account
		Account acc = TestMethod_Data.createAccount();
		insert acc;
		WFCAFGUtilities.stop = false;
		
		//Recupero il codice servizi dell'account
		acc = [select id, Z_Codice_Servizi__c from Account where id=:acc.Id];
		
		//Creazione richiesta con codice servizi inesistente
		WS_BlogProfessionisti.Request req = new WS_BlogProfessionisti.Request('12345678',4,'nome',
													'cognome','test@mail.it',true,'mia mansione');
		WS_BlogProfessionisti.ImpostaRichiestaNewsletter(req);
		
		//Creazione di due contatti con la stessa email
		List<Contact> listCon = new List<Contact>();
		for(integer i=0;i<2;i++)
			listCon.add(new Contact(AccountId=acc.Id, Z_Nominativo_Principale__c=false,
									Email='same@email.it', firstName='firstName'+i,
									lastName='lastName'+i, 
									Z_Codice_Servizi_Contatto__c=acc.Z_Codice_Servizi__c));	
		
		insert listCon;
		WFCAFGUtilities.stop = false;
		
		//richiamo il ws nel caso ci siano più contatti con la stessa mail 
		//(ad es. nominativi senza mail, ovvero no@email.it)
		req.mail = 'same@email.it';
		req.nome = 'firstName';
		req.cognome = 'lastName';
		req.CodServizio = acc.Z_Codice_Servizi__c;
		WS_BlogProfessionisti.ImpostaRichiestaNewsletter(req); //Aggiornamento primo contatto trovato, a seguito di più contatti
																// con la stessa mail
		
		req.nome = 'nome';
		req.cognome = 'cognome';
		WS_BlogProfessionisti.ImpostaRichiestaNewsletter(req); //Inserimento del contatto a seguito di più contatti con la stessa mail
		
		//req.mail = 'new@email.it';
		//WS_BlogProfessionisti.ImpostaRichiestaNewsletter(req); //Aggiornamento del contatto identificato dalla mail
		
		//Creazione di un nuovo contatto poiché nè la mail né nome e cognome riescono a identificare un contatto
		req.mail='same@email.it';
		req.nome='test nome';
		req.cognome='test cognome';
		WS_BlogProfessionisti.ImpostaRichiestaNewsletter(req);
		
		//Ripetezione richiesta con stessa mail per identificare il contatto
		// tramite mail
		WS_BlogProfessionisti.ImpostaRichiestaNewsletter(req);
		
		//Ripetezione richiesta con nuova mail per identificare il contatto
		// tramite nome e cognome
		req.mail = 'other@mail.it';
		WS_BlogProfessionisti.ImpostaRichiestaNewsletter(req);
		
		//Richiesta con codice portale NON valido
		req.CodPortale = -1;
		WS_BlogProfessionisti.ImpostaRichiestaNewsletter(req);
		
		//Richiesta con dati mancanti
		req.CodPortale = 4;
		req.mail = null;
		WS_BlogProfessionisti.ImpostaRichiestaNewsletter(req);
			
  		Test.startTest();
  		
  		//Creo un lead e lo cerco
  		Lead lea = TestMethod_Data.creaLead();
  		lea.Z_Codice_Servizi__c='codServ';
  		insert lea;
  		
  		//Genera eccezione in fase di conversione del lead causa indirizzo
  		// non specificato sul lead
  		req.CodServizio = 'codServ';
  		req.mail='fake@mail.com';
  		WS_BlogProfessionisti.ImpostaRichiestaNewsletter(req);
  		
  		
  		//Aggiorno il lead con indirizzo valido
  		lea.Street 		= 'x';
  		lea.PostalCode 	= cap.Name;
  		lea.City 		= cap.Z_Localit__c;
  		lea.State		= cap.Z_Provincia__c;
  		lea.Country 	= nazione.Name;
		update lea;
  		
  		//La conversione del lead va a buon fine
  		WS_BlogProfessionisti.ImpostaRichiestaNewsletter(req);
  		
  		Test.stopTest();
  		
	}
	
	//13/03/2013:ABorsani: creato metodo di test 
	static testmethod void WS_UpdateDatiPortali(){
	
		//Creazione nuovo utente
		User us = TestMethod_Data.createUser();
		us.profileId = UserInfo.getProfileId();
		
		Z_CAP__c cap;
		Z_Nazione__c nazione;
		 
		system.runAs(us){
		
			//Creo il cap, la nazione e il codice oggetto per l'entità account
		    cap = TestMethod_Data.createCAP();
		    insert cap;
		    
		    nazione = TestMethod_data.createNazione();
		    insert nazione;
		    
		    Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		    insert codOgg;
		    
		    Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		    
		    //Z_Notifiche_Trigger__c
		}
		
		//Creazione account
		Account acc = TestMethod_Data.createAccount();
		insert acc;
		WFCAFGUtilities.stop = false;
		
		//Recupero il codice servizi dell'account
		acc = [select id, Z_Codice_Servizi__c, Z_Stato_Cliente__c, Z_Stato_Fatt__c 
			   from Account where id=:acc.Id];
		
		//Creazione di due contatti con la stessa email
		List<Contact> listCon = new List<Contact>();
		for(integer i=0;i<2;i++)
			listCon.add(new Contact(AccountId=acc.Id, Z_Nominativo_Principale__c=false,
									Email='same@email.it', firstName='firstName'+i,
									lastName='lastName'+i, 
									Z_Codice_Servizi_Contatto__c=acc.Z_Codice_Servizi__c));	
		
		insert listCon;
		WFCAFGUtilities.stop = false;
		
		//Invocazione WS con contatto inesistente
		WS_UpdateDatiPortali.Request req = new WS_UpdateDatiPortali.Request('12345678',4,'nome',
												'cognome','test@mail.it','test@mail.it','mia mansione','architetto');
		
		WS_UpdateDatiPortali.UpdateDatiPortali(req);
		
		//Non valorizzo un parametro
		req.CodServizio=null;
		WS_UpdateDatiPortali.UpdateDatiPortali(req);
		
		//Cerco il contatto corretto
		Contact tmpCon 	= listCon[0];
		req.Nome 		= tmpCon.firstName;
		req.cognome 	= tmpCon.lastName;
		req.CodServizio = tmpCon.Z_Codice_Servizi_Contatto__c;
		req.MailOld 	= tmpCon.Email;
		
		WS_UpdateDatiPortali.UpdateDatiPortali(req);
		
		//Identifico il contatto per nome anziché per mail
		req.MailOld 	= 'fakeEmail';
		WS_UpdateDatiPortali.UpdateDatiPortali(req);
		
		//Non trovo il contatto causa nome errato
		req.nome = '123456';
		WS_UpdateDatiPortali.UpdateDatiPortali(req);
		
		//Disattivo l'account NON fatturabile e ricerco il contatto
		acc.Z_Stato_Cliente__c 	= Cost.cliNonAttivo;
		acc.Z_Stato_Fatt__c 	= true;
		update acc;
		WS_UpdateDatiPortali.UpdateDatiPortali(req);
	}
*/	
}