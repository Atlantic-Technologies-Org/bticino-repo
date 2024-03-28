@isTest
private class Test_ParcoClienti{

    private static testMethod void testParcoClienti()
    {
        /*
         *  Test di gestioneParcoClienti
         */
        // Basta creare un'istanza del controllore in quanto costituisce l'intera classe
        gestioneParcoClienti gpc = new gestioneParcoClienti();
        gpc.pageRegion_FTC();
        gpc.pageFTC_FTC();
        gpc.pageFTC_Region();
        
        /*
         *  Test di gestioneParcoClienti_FTC_KAP
         */
         // Creo l'istanza per coprire il costruttore
         gestioneParcoClienti_FTC_KAP gpcfk = new gestioneParcoClienti_FTC_KAP();
         
         // Richiamo il metodo che popola i valori della picklist contenente i territori
         gpcfk.getItems();
         
         // Richiamo il metodo che reindirizza alla pagina di trasferisciClientiRegionFTC ...
         // ... passando via URL l'info della region selezionata
         gpcfk.openGestione();

        /*
         *  Test di trasferisciClientiFTCFTC come RM cosicché funzionino bene le valorizzazioni basate sul ruolo
         */
        User us = [select Name,UserName from User where isActive = true AND UserRole.Name = 'RVM-M1' limit 1];

        System.runAs(us)
        {
            // Creo l'istanza per coprire il costruttore
            trasferisciClientiFTCFTC tcff = new trasferisciClientiFTCFTC();
            trasferisciClientiFTCFTC.fakeTest();
            // Richiamo il metodo che valorizza la select che identifica il FTC di partenza
            tcff.getFTCToSelect();
            
            // Simulo la selezione del FTC di partenza da parte dell'RM
            tcff.selFTC = '005200000019Ndk'; // Ottone Bruno - FTC-GG-R01
            String test = tcff.selFTC_Name;
            // A questo punto il codice preleva i clienti del FTC e ...
            // ... presenta l'elenco degli FTC a cui possibile assegnarli
            tcff.getAccountWrappers();
            tcff.getFTC();

            // Simulo l'assegnazione di un cliente ad un altro FTC
            if(tcff.list_acc_wrapper.size()>0)
            tcff.list_acc_wrapper[0].newFTC = '005200000019Nds'; // Villani Marco - FTC-GG-R01

            // Cambio titolare
            tcff.changeOwner();

            // Altri metodi
            // Questo sempre per ultimo
            tcff.cancel();
        }

        /*
         *  Test di trasferisciClientiFTCRegion
         */
        User rm;

        //25/05/2010:ABorsani: rimosso ruolo DIY perchè l'utente è disattivato
        //String[] ruoli = new String[] {'RM-R01','FTC-GG-R01','DIY','SEG-R01','FTC-KAP'};
        String[] ruoli = new String[] {'RVM-M1','FTC-GG-M1','SEG-M1'};

        List<User> listUser = [select Name,UserName,userroleId,userrole.name from User where isActive = true AND UserRole.Name in :ruoli];

        for(User u : listUser){
            System.runAs(u)
            {
                // Creo l'istanza per coprire il costruttore
                trasferisciClientiRegionFTC tcrf = new trasferisciClientiRegionFTC();
            }
            if (u.userrole.name == 'RVM-M1')
                rm = u;
        }

    }
    
    static testmethod void trasferisciClientiRM() {
        User u = [select Id from User where isActive = true AND UserRole.Name = 'RM-MSE' limit 1];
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
        accgg.Z_Stato_Fatt__c = true;
        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'MIlano';
        accgg.Z_Provincia_sede_legale__c = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accgg;
        trasferisciClientiFTCRegion test = new trasferisciClientiFTCRegion();
        System.runAs(u) // come RM
        {
            // Creo l'istanza per coprire il costruttore
            trasferisciClientiFTCRegion tcfr = new trasferisciClientiFTCRegion();
            trasferisciClientiFTCRegion.fakeTest();
            tcfr.getFTC();

            // Richiamo il metodo che valorizza la select che identifica il FTC di partenza
            //tcfr.getFTC();

            //20/09/2011:ABorsani: sostituita istruzione in quanto l'id specificato
            //                     appartiene ad un utente disattivo
            //// Simulo la selezione del FTC di partenza da parte dell'RM
            //tcfr.selFTC = '005200000019Nds'; // Marco Villani - FTC-GG-R01
            tcfr.selFTC = [select id from User 
                            where isActive = true and UserRole.Name = 'FTC-GG-M1' limit 1][0].id;
            System.debug(tcfr.selFTC_Name);
            // A questo punto il codice preleva i clienti del FTC
            tcfr.getAccountWrappers();

            // Simulo l'assegnazione di un cliente alla region
            if(tcfr.list_acc_wrapper.size()>0)
            tcfr.list_acc_wrapper[0].is_selected = true;

            // Cambio titolare
            tcfr.changeOwner();

            // Altri metodi
            // Questo sempre per ultimo
            tcfr.cancel();
        }
    }    
    
    //21/07/2010:ABorsani: creato metodo di test
    private static testmethod void testTrasfClientiRegionFTC()
    {
        /*
         *  Test di trasferisciClientiRegionFTC
         */
        String[] ruoli = new String[] {'RVM-M1','FTC-GG-M1','SEG-M1'};
        
        List<User> listUser = [select Name,UserName from User where isActive = true AND UserRole.Name in :ruoli];

        for(User u : listUser)
            System.runAs(u)
            {
                // Creo l'istanza per coprire il costruttore
                trasferisciClientiRegionFTC tcrf = new trasferisciClientiRegionFTC();
            }
    }

    private static testMethod void testRM ()
    {
    User rm = [select Name,UserName from User where isActive = true AND UserRole.Name = 'RVM-M1' limit 1];
    System.runAs(rm) // come RM
        {
            // Creo l'istanza per coprire il costruttore
            trasferisciClientiRegionFTC tcrf = new trasferisciClientiRegionFTC();

            // Richiamo il metodo che valorizza le select
            //tcrf.getFTC();
            tcrf.getAree();

            // Simulo la selezione del FTC da parte del RM
            tcrf.selFTC = '005200000019Ndy'; // Davide Bernardi - FTC-MKT-R01

            // Simulo la selezione di un territorio
            tcrf.selProv = '04T200000008uLx'; // R01-PMN-Torino-TO

            // A questo punto il codice preleva i clienti della region filtrandoli in base ai seguenti valori
            tcrf.ragSoc = 'elc';
            tcrf.codCli = '';
            tcrf.provincia = '';
            tcrf.citta = '';
            //tcrf.getAccountWrappers();

            // Simulo l'assegnazione di un cliente al FTC
            //tcrf.list_acc_wrapper[0].is_selected = true;

             // Cambio titolare
            tcrf.changeOwner();

            // Altri metodi e variabili
            String name = tcrf.selFTC_Name;
            String provName = tcrf.selProv_Name;
            Boolean no_rec = tcrf.no_records;

            // Questo sempre per ultimo
            tcrf.cancel();
        }
    }


    private static testMethod void testWSUserTerritory(){
    	
        Account[] accs = [select Id from Account limit 10];

        List<Id> accs_id = new List<Id>();

        for (Account acc : accs)
            accs_id.add(acc.Id);

        User u = [select Id from User where isActive = true limit 1];
        
        WebService_UserTerritory.doRoolBack(accs_id,u.id);
    }

    private static testMethod void perValidare(){
    	
		system.debug('$$$ perValidare');
		Account[] accs = [select Name,Z_MacroCat__c,Z_IDCLiente__c,owner.UserRole.Name,Z_Sede_Principale__c,Z_Riferimento_Codifica__c,Z_Da_Prospect__c,
								BillingStreet,BillingCity,BillingState,Phone,Z_Name_Norm__c,Z_BillingStreet_Norm__c,Z_BillingCity_Norm__c,Z_Phone_Norm__c
   							from Account
                         where Z_IDCliente__c <> null AND Z_Numero_Sedi__c <> null AND BillingStreet <> null AND
                         		Phone <> null AND BillingCity <> null AND Name <> null AND Z_Name_Norm__c <> null AND
                         		Z_BillingCity_Norm__c <> null AND Z_BillingStreet_Norm__c <> null AND Z_Phone_Norm__c <> null
                         limit 2];
    	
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
        /*Contact cToIns = new Contact();
        cToIns.FirstName = 'John';
        cToIns.LastName = 'Doe';
        cToIns.Z_Da_Prospect__c = true;
        cToIns.Z_MacroCat__c = accs[0].Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        cToIns.AccountId = accs[0].Id;
        insert cToIns;*/
        
        Contact cToIns = TestMethod_Data.creaContact(accs[0]);
        cToIns.Z_Da_Prospect__c = true;
        insert cToIns;
        
        //Account_BU_Notifica
        Account accToUp = new Account();
        for(Account acc : [select Id,Name,Z_IDCLiente__c,owner.UserRole.Name,Z_Sede_Principale__c,Z_Riferimento_Codifica__c,Z_Da_Prospect__c,
        							BillingStreet,BillingCity,BillingState,Phone,Z_Name_Norm__c,Z_BillingStreet_Norm__c,Z_BillingCity_Norm__c,Z_Phone_Norm__c
        					from Account
        					where Z_IDCliente__c <> null AND owner.UserRole.Name LIKE 'FTC%'
        					limit 1])
            if (acc.owner.UserRole.Name.startsWith(Cost.FTC_STARTS_WITH)){
            	
                accToUp = acc;
                break;
            }
            
        accToUp.Name = 'XXX';
        accToUp.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        accToUp.Z_MacroCat__c=Cost.MACROCAT_GG;
        
        accToUp.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        
        // WFCAUtilities.stopNotificaFTC = false; Dario Buitta 2023-08-02 Pulizia
        accToUp.sede_invio_extrasconto__c = true;
        accToUp.sede_invio_NC__c = true;
        accToUp.Z_Flag_SedeOmaggio__c = true;
        update accToUp;

    }

    /*Dario Buitta 2023-08-02 Pulizia
    public static Z_WF_Record__c createRec(Account[] accs){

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

    // Contact

    /*Dario Buitta 2023-08-02 Pulizia
    private static testMethod void testMarchiAggiornaMacrocat()
    {
        delete [select Id
        		from Z_Marchio_Account__c
        		where Z_Id_Account__c <> null AND
        				Z_Id_Account__r.Z_Macrocategoria__c = 'GG'
        		limit 1];
    }*/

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