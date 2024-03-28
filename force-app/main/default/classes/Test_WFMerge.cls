@isTest
private class Test_WFMerge {
	
    private static testMethod void testWFMerge1()
    {
        // Creo un'istanza del construttore con un record che risulta simile ad un cliente in anagrafica
        /*Z_WF_Match__c wfm = [Select Id,Z_Ragione_Sociale__c,Z_ID_Cliente_Sede__c,Z_ID_Lead__c,Z_Indirizzo__c,Z_Localit__c,Z_Provincia__c,Z_Posta_Elettronica__c,
                                    Z_Record__r.Id,Z_Record__r.Z_WF_File__c,Z_Record__r.Z_Stato__c,Z_Record__r.Z_Flag_Operazione__c
                             from Z_WF_Match__c
                             where Z_Record__c <> null AND Z_Record__r.Z_Stato__c = 'In attesa' AND Z_ID_Cliente_Sede__c <> null limit 1];

        ApexPages.StandardController controller = new ApexPages.StandardController(wfm);

        // Simulo la selezione di tutte le checkbox
        wfmm.ragSoc = true;
        wfmm.ind = true;
        wfmm.loc = true;
        wfmm.cap = true;
        wfmm.prov = true;
        wfmm.tel = true;
        wfmm.fax = true;
        wfmm.email = true;

        // Richiamo combine()
        wfmm.combine();*/

        WF_Match_Merge wfmm = new WF_Match_Merge();
    }
    
    private static testMethod void testWFMerge2()
    {
        // Creo un'istanza del construttore con un record che risulta simile ad un cliente in anagrafica
        /*Z_WF_Match__c wfm = [Select Id,Z_Ragione_Sociale__c,Z_ID_Cliente_Sede__c,Z_ID_Lead__c,Z_Indirizzo__c,Z_Localit__c,Z_Provincia__c,Z_Posta_Elettronica__c,
                                    Z_Record__r.Id,Z_Record__r.Z_Ragione_Sociale__c,Z_Record__r.Z_Indirizzo__c,Z_Record__r.Z_Localit__c,Z_Record__r.Z_Cap__c,Z_Record__r.Z_Provincia__c,Z_Record__r.Z_Telefono__c,Z_Record__r.Z_Fax__c,Z_Record__r.Z_Email__c,Z_Record__r.Z_WF_File__c,Z_Record__r.Z_Stato__c,Z_Record__r.Z_Flag_Operazione__c
                             from Z_WF_Match__c
                             where Z_Record__c <> null AND Z_Record__r.Z_Stato__c = 'In attesa' AND Z_ID_Lead__c <> null limit 1];

        ApexPages.StandardController controller = new ApexPages.StandardController(wfm);
        WF_Match_Merge wfmm = new WF_Match_Merge(controller);

        // Simulo la selezione di tutte le checkbox
        wfmm.ragSoc = true;
        wfmm.ind = true;
        wfmm.loc = true;
        wfmm.cap = true;
        wfmm.prov = true;
        wfmm.tel = true;
        wfmm.fax = true;
        wfmm.email = true;

        //Altri metodi
        wfmm.mapToLead(new Lead());

        // Richiamo combine()
        wfmm.combine();*/

        WF_Match_Merge wfmm = new WF_Match_Merge();
    }

    private static testMethod void perValidare()
    {
system.debug('$$$ perValidare');
       //01/03/2016:ABorsani:generazione account
        //Account[] accs = [select Name,Z_IDCLiente__c,owner.UserRole.Name,Z_Sede_Principale__c,Z_Riferimento_Codifica__c,Z_Da_Prospect__c,BillingStreet,BillingCity,BillingState,
        //							Phone,Z_Name_Norm__c,Z_BillingStreet_Norm__c,Z_BillingCity_Norm__c,Z_Phone_Norm__c from Account
        //                 where Z_IDCliente__c <> null AND Z_Numero_Sedi__c <> null AND BillingStreet <> null AND Phone <> null AND BillingCity <> null AND Name <> null 
        //						AND Z_Name_Norm__c <> null AND Z_BillingCity_Norm__c <> null AND Z_BillingStreet_Norm__c <> null AND Z_Phone_Norm__c <> null limit 2];
    	
    	
    	
    	List<Account> listAcc = new List<Account>();
    	Account tmpAcc;
    	for(integer i=0;i<2;i++){
    		
    		tmpAcc		 		= TestMethod_Data.createAccount();
    		tmpAcc.BillingStreet= 'street'+i;
    		tmpAcc.Phone		= 'phone'+i;
	        tmpAcc.Name		='ACC for creaProg'+i;
	        tmpAcc.Z_Macrocategoria_BT__c = Cost.MACROCAT_GG;
	        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
	        tmpAcc.Z_MacroCat__c		= Cost.MACROCAT_GG;
	        tmpAcc.Z_Categoria_BT__c	= 'GG - GROSSISTI CLASSIFICATI';
    		listAcc.add(tmpAcc);
    	}
    	insert listAcc;
    	
    	Account[] accs = [select Name,Z_IDCLiente__c,owner.UserRole.Name,Z_Sede_Principale__c,Z_Riferimento_Codifica__c,Z_Da_Prospect__c,BillingStreet,BillingCity,BillingState,
        							Phone,Z_Name_Norm__c,Z_BillingStreet_Norm__c,Z_BillingCity_Norm__c,Z_Phone_Norm__c, Z_Macrocat__c
        		from Account
                where id in :listAcc];
    	
    	WFCAFGUtilities.stop = false;
        //TriggerUtilities
        TriggerUtilities.isBicUser();
        //WFCAFGUtilities
        WFCAFGUtilities.setStop(false);
        //WFCAUtilities
        /*Dario Buitta 2023-08-02 Pulizia
            Z_WF_Record__c rec = createRec(accs);
        WFCAUtilities.InsMapRecordToAccount(rec);
        WFCAUtilities.UpMapRecordToAccount(rec,accs[0]);
        WFCAUtilities.InsMapRecordToContact(rec);
        WFCAUtilities.UpMapRecordToContact(rec,new Contact());
        WFCAUtilities.InsMapRecordToLead(rec);
        WFCAUtilities.UpMapRecordToLead(rec,new Lead());*/
        /*Z_WF_Record__c recInTable = [select Z_WF_File__c,Z_Codice_Sistema_Provenienza__c,Z_Ragione_Sociale__c,Z_Cognome__c
        								from Z_WF_Record__c
        								where Z_Stato__c = 'In attesa'
        								limit 1];
        								
		recInTable.Z_Categoria_Bticino__c = '980 - Petrolifero';
		Z_WF_File__c fInTable = new Z_WF_File__c(Id = recInTable.Z_WF_File__c);
        WFCAUtilities.ForegroundApprove(recInTable,fInTable);*/
        
        // CodificaCliente
        CodificaCliente.getCodiceSede(accs[0].Id);
        
        //Contact_BI_BU_Valorizza_Campi
        //22/05/2017:ABorsani:sotituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        /*Contact cToIns = new Contact(FirstName 		= 'John',
       								LastName 			= 'Doe',
        							Z_Da_Prospect__c 	= true,
        							Z_Macrocat__c		= accs[0].Z_Macrocat__c,
        							AccountId 			= accs[0].Id);
        insert cToIns;*/       
        Contact cToIns = TestMethod_Data.creaContact(accs[0]);
        cToIns.Z_Da_Prospect__c = true;
        insert cToIns;
        
        //Account_BU_Notifica
        Account accToUp = new Account();
        for(Account acc : [select Id,Name,Z_IDCLiente__c,owner.UserRole.Name,Z_Sede_Principale__c,Z_Riferimento_Codifica__c,Z_Da_Prospect__c,BillingStreet,BillingCity,
        							BillingState,Phone,Z_Name_Norm__c,Z_BillingStreet_Norm__c,Z_BillingCity_Norm__c,Z_Phone_Norm__c
        					from Account
        					where Z_IDCliente__c <> null AND
        							owner.UserRole.Name LIKE 'FTC%'
        					limit 1]){
        						
            if (acc.owner.UserRole.Name.startsWith(Cost.FTC_STARTS_WITH)){
                accToUp = acc;
                break;
            }
        }
        accToUp.Name = 'XXX';
        
        //WFCAUtilities.stopNotificaFTC = false; Dario Buitta 2023-08-02 Pulizia
        accToUp.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        accToUp.Z_MacroCat__c=Cost.MACROCAT_GG;
        
        accToUp.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        accToUp.sede_invio_extrasconto__c = true;
        accToUp.sede_invio_NC__c = true;
        accToUp.Z_Flag_SedeOmaggio__c = true;
        update accToUp;
        //SystemMessage
        SystemMessage.messageError('errore');
        SystemMessage.messageWarning('errore');
        SystemMessage.messageInfo('s','detail');
    }

    /*Dario Buitta 2023-08-02 Pulizia
    public static Z_WF_Record__c createRec(Account[] accs)
    {
        Z_WF_Record__c rec = new Z_WF_Record__c();
        rec.Z_Codice_Cliente_Salesforce__c = null;
        rec.Z_Codice_Sede_Salesforce__c = null;
        rec.Z_Codice_Contatto_Salesforce__c = null;
        rec.Z_Ragione_Sociale__c = accs[0].Name;
            rec.Z_Ragione_Sociale_Norm__c = Normalization.BasicNormalize(accs[0].Name);
        rec.Z_Indirizzo__c = accs[0].BillingStreet;
            rec.Z_Indirizzo_Norm__c = Normalization.NormalizeAddress(accs[0].BillingStreet);
        rec.Z_Telefono__c = accs[0].Phone;
            rec.Z_Telefono_Norm__c = Normalization.BasicNormalize(accs[0].Phone);
        rec.Z_Flag_Operazione__c = 'I';
        rec.Z_Codice_Sistema_Provenienza__c = 2;
        rec.Z_Codice_Provvisorio_Cliente__c = '1234';
        rec.Z_Codice_Provvisorio_Sede__c = '001';
        rec.Z_Codice_Provvisorio_Contatto__c = '1';
        rec.Z_Cap__c = '20052';
        rec.Z_Localit__c = 'Monza';
            rec.Z_Localit_Norm__c = 'monza';
        rec.Z_Provincia__c = 'MB';
        rec.Z_Nazione__c = 'IT';
        rec.Z_Region__c = '2';
        rec.Z_Partita_IVA__c = '12345678910';
        rec.Z_Ragione_Sociale_Sede__c = rec.Z_Ragione_Sociale__c;
        rec.Z_Fax__c = '02/111111';
        rec.Z_Categoria_Bticino__c  = '980 - Petrolifero';
        rec.Z_Categoria_Terraneo__c = 'XXXXXXCatTerr';
        rec.Z_Cod_Imp_Cli_Bticino__c = 'A';
        rec.Z_Cod_Imp_Cli_Terraneo__c = 'A';
        rec.Z_Email__c = 'testWFCA@it.ey.com';
        rec.Z_Codice_Servizi__c = null;
        rec.Z_Flag_Doc_Tecnica__c = false;
        rec.Z_Numero_Copie_Tecnica__c = 0;
        rec.Z_Flag_Doc_Commerciale__c = false;
        rec.Z_Numero_Copie_Commerciale__c = 0;
        rec.Z_Cognome__c = 'Gugel';
        rec.Z_Nome__c = 'Alberto';
        rec.Z_Titolo_Professionale__c = 'Signor';
        rec.Z_Indirizzo_Contatto__c = 'Indirizzo prova WFCA';
        rec.Z_Cap_Contatto__c = '20153';
        rec.Z_Localit_Contatto__c = 'Milano';
        rec.Z_Provincia_Contatto__c = 'MI';
        rec.Z_Mansione__c = 'Consulente';
        rec.Z_Telefono_Contatto__c = '02/333222116';
        rec.Z_Cellulare_Contatto__c = '334/3201541';
        rec.Z_Fax_Contatto__c = '02/333222116';
        rec.Z_Email_Contatto__c = 'testWFCA@it.ey.com';
        rec.Z_Codice_Servizi_Contatto__c = null;

        return rec;
    }*/
    
/* 03/04/2013:ABorsani: commentato perché non restituisce dati
    private static testMethod void testMarchiAzioniVietate()
    {
        Z_Marchio_Account__c ma = [select Id from Z_Marchio_Account__c where Z_Id_Lead__c <> null AND Z_Marchio__c = :Cost.MARCHIO_BT limit 1];
        ma.Z_Categoria__c = '100 - INSTALLATORI GENERICI';
        ma.Z_Macrocategoria__c = 'IQ - INSTALLATORI/QUADRISTI';
        ma.Z_Codice_Importanza__c = 'E';
        ma.Z_Marchio__c = Cost.MARCHIO_LG;

        try
        {
        WFCAFGUtilities.stop = false;
            update ma;
        }
        catch (Exception e)
        {}

        try
        {
        WFCAFGUtilities.stop = false;
            delete ma;
        }
        catch (Exception e)
        {}
        
    }
*/
	/* AF-14.05.2013
    private static testMethod void testMarchiUnivocita()
    {
        Z_Marchio_Account__c ma = [select Z_Id_Account__c,Z_Marchio__c,Z_Macrocategoria__c,Z_Categoria__c from Z_Marchio_Account__c where Z_Id_Account__c <> null AND Z_Marchio__c = :Cost.MARCHIO_BT limit 1];

        Z_Marchio_Account__c ma2 = new Z_Marchio_Account__c();
        ma2.Z_Marchio__c = ma.Z_Marchio__c;
        ma2.Z_Macrocategoria__c = ma.Z_Macrocategoria__c;
        ma2.Z_Categoria__c = ma.Z_Categoria__c;
        ma2.Z_Id_Account__c = ma.Z_Id_Account__c;

        try
        {
            insert ma2;
        }
        catch (Exception e)
        {}
    }
	*/
    // Contact
    private static testMethod void testContactAzioniVietate()
    {
        Contact[] cs = [select Id,AccountId
        				from Contact
        				where Z_Cod_Abilitazione_Web_GG__c <> null AND
        						AccountId <> null
        				limit 2];

        Contact c1 = cs[0],c2 = cs[1];
        // Cancellazione e spostamento di un nominativo con codice web GG attivo
        try
        {
            delete c1;
        }
        catch (Exception e)
        {}

        c1.AccountId = c2.AccountId;
        try
        {
            update c1;
        }
        catch (Exception e)
        {}
    }
    
    // Contact
    /* AF-14.05.2013
    private static testMethod void testMarchiAggiornaMacrocat()
    {
        delete [select Id from Z_Marchio_Account__c where Z_Id_Account__c <> null AND Z_Id_Account__r.Z_Macrocategoria__c = 'GG' limit 1];
    }
	*/
     // Account_BI_BU_Cappario
    // Inserimento cliente senza Città, CAP, provincia e nazione
    private static testMethod void testWFCAFG_7()
    {
    WFCAFGUtilities.stop=false;
        Account acc7 = new Account();
        acc7.Name = 'TestAccount7';
        acc7.Z_Sede_Principale__c = true;
            acc7.Z_Riferimento_Codifica__c = null;
system.debug('acc7: ' + acc7);

        try
        {
system.debug('$$$ acc7');
            insert acc7;
        }
        catch (Exception e)
        {}
    }

// Inserimento cliente con nazione inesistente
    private static testMethod void testWFCAFG_8()
    {
    WFCAFGUtilities.stop=false;
        Account acc8 = new Account();
        acc8.Name = 'TestAccount8';
        acc8.Z_Sede_Principale__c = true;
            acc8.Z_Riferimento_Codifica__c = null;
        acc8.BillingStreet = 'Via Test 15';
        acc8.BillingCity = 'Milano';
        acc8.BillingState = 'MI';
        acc8.BillingPostalCode = '20100';
        acc8.BillingCountry = 'ITALIA';
        acc8.Phone = '0438/970025';
system.debug('acc8: ' + acc8);

        try
        {
system.debug('$$$ acc8');
            insert acc8;
        }
        catch (Exception e)
        {}
    }

// Inserimento cliente con CAP inesistente
    private static testMethod void testWFCAFG_9()
    {
    WFCAFGUtilities.stop=false;
        Account acc9 = new Account();
        acc9.Name = 'TestAccount9';
        acc9.Z_Sede_Principale__c = true;
            acc9.Z_Riferimento_Codifica__c = null;
        acc9.BillingStreet = 'Via Test 15';
        acc9.BillingCity = 'Milano';
        acc9.BillingState = 'MI';
        acc9.BillingPostalCode = '11111';
        acc9.BillingCountry = 'ITALIA';
        acc9.Phone = '0438/970025';
system.debug('acc9: ' + acc9);

        try
        {
system.debug('$$$ acc9');
            insert acc9;
        }
        catch (Exception e)
        {}
    }

// Inserimento cliente con CAP non corrispondente alla località
    private static testMethod void testWFCAFG_11()
    {
    WFCAFGUtilities.stop=false;
        Account acc11 = new Account();
        acc11.Name = 'TestAccount11';
        acc11.Z_Sede_Principale__c = true;
            acc11.Z_Riferimento_Codifica__c = null;
        acc11.BillingStreet = 'Via Test 111';
        acc11.BillingCity = 'Monza';
        acc11.BillingState = 'MI';
        acc11.BillingPostalCode = '20100';
        acc11.BillingCountry = 'IT';
        acc11.Phone = '0438/970025';
system.debug('acc11: ' + acc11);

        try
        {
system.debug('$$$ acc11');
            insert acc11;
        }
        catch (Exception e)
        {}
    }

}