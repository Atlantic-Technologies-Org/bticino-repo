@isTest
private class Test_WFCA
{
    private static Integer j = 0;


    private static testMethod void testWFCA()
    {
    	//try{
    	
    	//01/03/2016:ABorsani:generazione account
    	List<Account> listAcc = new List<Account>();
    	Account tmpAcc;
    	for(integer i=0;i<20;i++){
    		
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
    	
    	//01/03/2016:ABorsani: estraggo solo i clienti creati
        Account[] accs = [select Id,RecordTypeId,Name,Z_IDCLiente__c,owner.UserRole.Name,Z_Sede_Principale__c,Z_Codice_Fiscale__c,
                                    Z_Partita_IVA__c,Z_Posta_Elettronica__c,Z_Region__c,Z_Flag_Gruppo__c,Z_Gruppo__c,Z_Riferimento_Codifica__c,
                                    Z_Flag_Consorzio__c,Z_Consorzio__c,Z_Codice_Servizi__c,Z_Classe_MyHome__c,
                                    NumberOfEmployees,
                                    // Roberto 14/10/2016 Z_Cliente_Seguito__c,
                                    // Roberto 16/05/2017 per dismissione Z_Coordinate_Geografiche_X__c, Z_Coordinate_Geografiche_Y__c,
                                    Z_Rifiuta_Dati_Sell_Out__c,website,
                                    description,Z_Macrocategoria__c,Z_Stato_Fatt__c,BillingPostalCode,BillingCountry,
                                    Z_Da_Prospect__c,BillingStreet,BillingCity,BillingState,Phone,Fax,Z_Name_Norm__c,Z_BillingStreet_Norm__c,
                                    Z_BillingCity_Norm__c,Z_Phone_Norm__c 
                          from Account
                          	////11/04/2011:ABorsani: aggiunta condizione z_Stato_Cliente__c= :Cost.cliAttivo
                         	// where Z_Region__c = '01' and z_Stato_Cliente__c= :Cost.cliAttivo and Z_IDCliente__c <> null 
                         	// limit 20
                         where id in :listAcc
                         ];
        //ID fileId = [select Id from Z_WF_File__c limit 1].Id;     Dario Buitta 2023-08-02 Pulizia

		integer i=0;
		
        // Test inserimento Account con punteggio di somiglianza 0
system.debug('$$$ rec1');
        /*Dario Buitta 2023-08-02 Pulizia
        Z_WF_Record__c rec1 = createTestRecord('I',true,null,2,accs);
        //rec1.Z_WF_File__c = fileId;   Dario Buitta 2023-08-02 Pulizia
		rec1.Z_Email_Contatto__c += ''+i;
		rec1.Z_Email__c +=''+i;
		rec1.Z_Ragione_Sociale__c +=''+i;
		rec1.Z_Cognome__c	+=''+i;
		i++;
        insert rec1;*/

        // Test inserimento Account con punteggio di somiglianza diverso da 0
system.debug('$$$ rec2');
        //Z_WF_Record__c rec2 = createTestRecord('I',false,null,2,accs);
        //rec2.Z_WF_File__c = fileId;
        //insert rec2;

        // Test inserimento Lead con punteggio di somiglianza 0
system.debug('$$$ rec3');
        /*Dario Buitta 2023-08-02 Pulizia
        Z_WF_record__c rec3 = createTestRecord('I',true,null,10,accs);
        //rec3.Z_WF_File__c = fileId;   Dario Buitta 2023-08-02 Pulizia
        rec3.Z_Email_Contatto__c += ''+i;
		rec3.Z_Email__c +=''+i;
		rec3.Z_Ragione_Sociale__c +=''+i;
		rec3.Z_Cognome__c	+=''+i;
		i++;
        insert rec3;*/

         // Test inserimento Lead con punteggio di somiglianza diverso da 0
system.debug('$$$ rec6');
        /*Dario Buitta 2023-08-02 Pulizia
        Z_WF_record__c rec6 = createTestRecord('I',false,null,10,accs);
        //rec6.Z_WF_File__c = fileId;   Dario Buitta 2023-08-02 Pulizia
        rec6.Z_Email_Contatto__c += ''+i;
		rec6.Z_Email__c +=''+i;
		rec6.Z_Ragione_Sociale__c +=''+i;
		rec6.Z_Cognome__c	+=''+i;
		i++;
        insert rec6;*/

        // Test modifica Cliente-Sede-Contatto
system.debug('$$$ rec4');
        /*Dario Buitta 2023-08-02 Pulizia
        Z_WF_record__c rec4 = createTestRecord('M',true,'CSC',2,accs);
        //rec4.Z_WF_File__c = fileId;   Dario Buitta 2023-08-02 Pulizia
		rec4.Z_Email_Contatto__c += ''+i;
		rec4.Z_Email__c +=''+i;
		rec4.Z_Ragione_Sociale__c +=''+i;
		rec4.Z_Cognome__c	+=''+i;
		i++;
        insert rec4;*/

        // Test modifica Cliente-Sede
system.debug('$$$ rec5');
        /*Dario Buitta 2023-08-02 Pulizia
        Z_WF_record__c rec5 = createTestRecord('M',true,'CS',2,accs);
        //rec5.Z_WF_File__c = fileId;   Dario Buitta 2023-08-02 Pulizia
		rec5.Z_Email_Contatto__c += ''+i;
		rec5.Z_Email__c +=''+i;
		rec5.Z_Ragione_Sociale__c +=''+i;
		rec5.Z_Cognome__c	+=''+i;
		i++;
        insert rec5;*/
        
        //C
        
        // Test modifica Cliente (Lead)
system.debug('$$$ rec7');
		//01/03/2016:ABorsani:commentato
        //Z_WF_record__c rec7 = createTestRecord('M',true,'C',10,accs);
        //rec7.Z_WF_File__c = fileId;
		//rec7.Z_Email_Contatto__c += ''+i;
		//rec7.Z_Email__c +=''+i;
		//i++;
        //insert rec7;
        
        // Test annullamento Lead
system.debug('$$$ rec8');
        /*Dario Buitta 2023-08-02 Pulizia
        Z_WF_record__c rec8 = new Z_WF_record__c();

        // rec8.Z_WF_File__c = fileId;  Dario Buitta 2023-08-02 Pulizia
        rec8.Z_Codice_Sistema_Provenienza__c = 1;
        rec8.Z_Codice_Provvisorio_Cliente__c = null;
        rec8.Z_Codice_Provvisorio_Sede__c = null;
        rec8.Z_Codice_Provvisorio_Contatto__c = null;
        rec8.Z_Flag_Operazione__c = 'A';
        rec8.Z_Codice_Cliente_Salesforce__c = '10000091';
        rec8.Z_Email_Contatto__c += 'emailCont@test.com'+i;
		rec8.Z_Email__c +='fakemail@test.com'+i;
		rec8.Z_Ragione_Sociale__c +=''+i;
		rec8.Z_Cognome__c	+=''+i;
        insert rec8;*/
        
        Test.startTest();
        
        // richiamati solo per poter validare
        // CodificaCliente
system.debug('$$$ per validare');
        CodificaCliente.getCodiceSede(accs[0].Id);
        // CodiceWebGG
        CodiceWebGG.getCodiceWebGG();
            Contact c = [select AccountId 
            			 from Contact 
            			 where account.Z_Macrocategoria__c = 'GG' and
            			 //11/04/2011:ABorsani: aggiunta condizione account.z_Stato_Cliente__c= :Cost.cliAttivo
            			 		account.z_Stato_Cliente__c= :Cost.cliAttivo 
            			 limit 1];
        CodiceWebGG.setCodiceWebGG(c);
            c = [select AccountId 
            	 from Contact 
            	 where account.Z_Macrocategoria__c <> 'GG' and
            	 //11/04/2011:ABorsani: aggiunta condizione account.z_Stato_Cliente__c= :Cost.cliAttivo
            			 		account.z_Stato_Cliente__c= :Cost.cliAttivo 
            	 limit 1];
        //CodiceWebGG.setCodiceWebGG(c);
        // StringUtilities
        StringUtilities.Pad('a','0',10,false);
        // Score
        Score.CalculateScore(accs[1],true);
        Score.evaluateCase(accs[0],null,accs[0].Z_Name_Norm__c,accs[0].Z_BillingStreet_Norm__c+accs[0].Z_BillingCity_Norm__c,accs[0].Z_Phone_Norm__c); // punteggio 29
        Score.evaluateCase(accs[0],null,accs[0].Z_Name_Norm__c,accs[0].Z_BillingStreet_Norm__c+accs[0].Z_BillingCity_Norm__c,'0438970021'); // punteggio 14
        Score.evaluateCase(accs[0],null,accs[0].Z_Name_Norm__c,'viaxcittày',accs[0].Z_Phone_Norm__c); // punteggio 16
        Score.evaluateCase(accs[0],null,accs[0].Z_Name_Norm__c,'viaxcittày','0438970021'); // punteggio 2
        Score.evaluateCase(accs[0],null,'ragsocX',accs[0].Z_BillingStreet_Norm__c+accs[0].Z_BillingCity_Norm__c,accs[0].Z_Phone_Norm__c); // punteggio 18
        Score.evaluateCase(accs[0],null,'ragsocX',accs[0].Z_BillingStreet_Norm__c+accs[0].Z_BillingCity_Norm__c,'0438970021'); // punteggio 4
        Score.evaluateCase(accs[0],null,'ragsocX','viaxcittày',accs[0].Z_Phone_Norm__c); // punteggio 6
        // AccountUtilities
        // CI DEVE ESSERE ALMENO UN UTENTE DIY
        //Account accDIY = [select BillingState,Z_Region__c,OwnerId from Account where Z_Macrocategoria__c = 'DIY' limit 1];
        //AccountUtilities.setOwnerAndRegion(accDIY);
        AccountUtilities.setRegion(accs[0]);
        AccountUtilities.mapAccount(accs[0],accs[1]);
        AccountUtilities.willBeDuplicate(accs[0],accs[0],true,14);
        testAreAccsEqual();
        //ListUtilities
        Account[] accList = new Account[]{new Account(Name = 'Primo nome',Z_Numero_Sedi__c = 2),new Account(Name = 'Secondo nome',Z_Numero_Sedi__c = 1),
        								  new Account(Name = 'Terzo nome',Z_Numero_Sedi__c = 3),new Account(Name = 'Quarto nome',Z_Numero_Sedi__c = 4)};
        ListUtilities.ListSort(accList,'Name');
        ListUtilities.ListSort(accList,'Z_Numero_Sedi__c');
        //TriggerUtilities
        TriggerUtilities.isBicUser();
        //WFCAFGUtilities
        WFCAFGUtilities.setStop(true);
        //WFCAUtilities
        //WFCAUtilities.UpMapRecordToLead(rec7,new Lead());
        //    Z_WF_File__c f = new Z_WF_File__c(Id = fileId);
        //WFCAUtilities.ForegroundApprove(rec2,f);
        //WFCAUtilities.ForegroundDeny(rec2,f);
        
        Test.stopTest();
        
        //DateUtilities
        DateUtilities.getDate('6/6/2009');
        DateUtilities.getDateCode('6/6/2009');
        //Account_BU_Notifica_FTC
        Account accToUp = new Account();
        for(Account acc : [select Id,Name,Z_IDCLiente__c,owner.UserRole.Name,Z_Sede_Principale__c,Z_Riferimento_Codifica__c,Z_Da_Prospect__c,BillingStreet,BillingCity,
        						  BillingState,Phone,Z_Name_Norm__c,Z_BillingStreet_Norm__c,Z_BillingCity_Norm__c,Z_Phone_Norm__c 
        				   from Account 
        				   //11/04/2011:ABorsani: aggiunta condizione z_Stato_Cliente__c= :Cost.cliAttivo
        				   where Z_IDCliente__c <> null AND owner.UserRole.Name LIKE 'FTC%' and z_Stato_Cliente__c= :Cost.cliAttivo limit 1])
        {
            if (acc.owner.UserRole.Name.startsWith(Cost.FTC_STARTS_WITH))
            {
                accToUp = acc;
                break;
            }
        }
        accToUp.Name = 'XXX';
        accToUp.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        accToUp.Z_MacroCat__c=Cost.MACROCAT_GG;
        
        accToUp.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        accToUp.sede_invio_extrasconto__c = true;
        accToUp.sede_invio_NC__c = true;
        accToUp.Z_Flag_SedeOmaggio__c = true;
        update accToUp;
        
        //01/06/2017:ABorsani:commentato per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        ////MarchioAccount_BI_BU_Calcola_Macrocategoria
        //Z_WF_Record__c rec9 = createTestRecord('I',true,null,1,accs);
        //rec9.Z_WF_File__c = fileId;
        //rec9.Z_Categoria_Bticino__c = '210';
    	////}catch(exception e){}
    	//
        ////try
        ////{
        //    insert rec9;
        ////}
        ////catch (Exception e)
        ////{}
        
    }

/*
    // Marchi (posto qui per aumentare la percentuale di copertura e perché in Test_WFCAFG si ottengono già troppe righe)
    private static testMethod void testMarchiAzioniVietate()
    {
    	//03/04/2013:ABorsani: commentatto per mancanza dati riga 176 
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
    	//Creazione cliente e impostazione alcuni campi
		Account acc = TestMethod_Data.createAccount();
		acc.Z_Region__c='01';
		acc.Z_Stato_Fatt__c = true;
		acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
		// 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_GG;
		
        acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
		insert acc;
		WFCAFGUtilities.stop = false;
		
		//07/12/2011:Aborsani: aggiungo un contatto
		Contact con = TestMethod_Data.creaContact();
		con.AccountId = acc.Id;
		con.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
		con.Z_Cod_Abilitazione_Web_GG__c = '1';
		con.Z_Nominativo_Principale__c = false; //Necessario per poter effettuare la cancellazione
		insert con;
		WFCAFGUtilities.stop = false;
		
		// Cancellazione e spostamento di un nominativo con codice web GG attivo
        try
        {
            delete con;   //Fallisce a causa del controllo del trigger
        }
        catch (Exception e){}
		WFCAFGUtilities.stop = false;
		
		// //07/12/2011:ABorsani: commentato precedente metodo di test
		
        //Contact[] cs = [select Id,AccountId from Contact where Z_Cod_Abilitazione_Web_GG__c <> null AND AccountId <> null limit 2];

        //Contact c1 = cs[0],c2 = cs[1];
        //// Cancellazione e spostamento di un nominativo con codice web GG attivo
        //try
       	//{
        //    delete c1;
        //}
        //catch (Exception e)
        //{}

       // c1.AccountId = c2.AccountId;
      //  try
       // {
       //     update c1;
       // }
       // catch (Exception e)
        //{}
    
    }

    /*Dario Buitta 2023-08-02 Pulizia
    private static Z_WF_Record__c createTestRecord(String flag,Boolean punteggio0,String casiModifica,Integer provenienza,Account[] accs)
    {
        Z_WF_Record__c rec = new Z_WF_Record__c();

        if (flag == 'I' && punteggio0)
        {
            rec.Z_Codice_Cliente_Salesforce__c = null;
            rec.Z_Codice_Sede_Salesforce__c = null;
            rec.Z_Codice_Contatto_Salesforce__c = null;
            rec.Z_Ragione_Sociale__c = getUniqueAccountName(accs);
            rec.Z_Indirizzo__c = getUniqueAccountStreet(accs);
            rec.Z_Telefono__c = getUniqueAccountPhone(accs);
        }
        else if (flag == 'I' && !punteggio0)
        {
            rec.Z_Codice_Cliente_Salesforce__c = null;
            rec.Z_Codice_Sede_Salesforce__c = null;
            rec.Z_Codice_Contatto_Salesforce__c = null;
                Integer r = Math.mod(Integer.valueOf(String.valueOf(Math.random()).substring(2,3)),accs.size());
            rec.Z_Ragione_Sociale__c = accs[r].Name;
            rec.Z_Indirizzo__c = accs[r].BillingStreet;
            rec.Z_Telefono__c = accs[r].Phone;
        }
        else if (flag == 'M' && casiModifica == 'CSC')
        {
            String[] idCliente = getExistingCode(provenienza);
            rec.Z_Codice_Cliente_Salesforce__c = idCliente[0];
            rec.Z_Codice_Sede_Salesforce__c = idCliente[1];
            rec.Z_Codice_Contatto_Salesforce__c = idCliente[2];
            rec.Z_Ragione_Sociale__c = getUniqueAccountName(accs);
            rec.Z_Indirizzo__c = getUniqueAccountStreet(accs);
            rec.Z_Telefono__c = getUniqueAccountPhone(accs);
        }
        else if (flag == 'M' && casiModifica == 'CS')
        {
            String[] idCliente = getExistingCode(provenienza);
            rec.Z_Codice_Cliente_Salesforce__c = idCliente[0];
            rec.Z_Codice_Sede_Salesforce__c = idCliente[1];
            rec.Z_Codice_Contatto_Salesforce__c = null;
            rec.Z_Ragione_Sociale__c = getUniqueAccountName(accs);
            rec.Z_Indirizzo__c = getUniqueAccountStreet(accs);
            rec.Z_Telefono__c = getUniqueAccountPhone(accs);
        }
        else if (flag == 'M' && casiModifica == 'C')
        {
            String[] idCliente = getExistingCode(provenienza);
system.debug('idCliente: ' + idCliente);
            rec.Z_Codice_Cliente_Salesforce__c = idCliente[0];
            rec.Z_Codice_Sede_Salesforce__c = null;
            rec.Z_Codice_Contatto_Salesforce__c = null;
            rec.Z_Ragione_Sociale__c = getUniqueAccountName(accs);
            rec.Z_Indirizzo__c = getUniqueAccountStreet(accs);
            rec.Z_Telefono__c = getUniqueAccountPhone(accs);
        }

        rec.Z_Flag_Operazione__c = flag;
        rec.Z_Codice_Sistema_Provenienza__c = provenienza;
        rec.Z_Codice_Provvisorio_Cliente__c = '1234';
        rec.Z_Codice_Provvisorio_Sede__c = '001';
        rec.Z_Codice_Provvisorio_Contatto__c = '1';
        rec.Z_Cap__c = '20052';
        rec.Z_Localit__c = 'Monza'; // rimane la stessa per garantire il fatto che venga assegnato il territorio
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

    private static String getUniqueAccountName(Account[] accs)
    {
        Integer i = 1;
        Boolean done = false;
        String name = 'Test Name ' + j++;
        Set<String> nameSet = new Set<String>();

        for (Account acc : accs)
            nameSet.add(acc.Name);

        while (!done)
        {
            name += i;

            Integer count = 0;

            for (String accName : nameSet)
            {
                count++;

                if (count < nameSet.size())
                {
                    if (name == accName)
                    {
                        i++;
                        break;
                    }
                }
                else
                {
                    done = true;
                    break;
                }
            }
        }

        return name;
    }

    private static String getUniqueAccountStreet(Account[] accs)
    {
        Integer i = 1;
        Boolean done = false;
        String street= 'Test Street' + j++;
        Set<String> streetSet = new Set<String>();

        for (Account acc : accs)
            streetSet.add(acc.BillingStreet);

        while (!done)
        {
            street += i;

            Integer count = 0;

            for (String accStreet : streetSet)
            {
                count++;

                if (count < streetSet.size())
                {
                    if (street == accStreet)
                    {
                        i++;
                        break;
                    }
                }
                else
                {
                    done = true;
                    break;
                }
            }
        }

        return street;
    }

    private static String getUniqueAccountPhone(Account[] accs)
    {
        Boolean done = false;
        String phone = '099/1234' + j++;
        Set<String> phoneSet = new Set<String>();

        for (Account acc : accs)
            phoneSet.add(acc.Phone);

        while (!done)
        {
            phone += String.valueOf(Math.random()).substring(2,3);

            Integer count = 0;

            for (String accPhone : phoneSet)
            {
                count++;

                if (count < phoneSet.size())
                {
                    if (phone == accPhone)
                        break;
                }
                else
                {
                    done = true;
                    break;
                }
            }
        }

        return phone;
    }

    /*Dario Buitta 2023-08-03 Pulizia
    private static String[] getExistingCode(Integer provenienza)
    {
        Set<String> sCreaLead = new Set<String>();

        for(Z_Provenienza__c p : [select Name from Z_Provenienza__c where Z_Crea_Lead__c = true])
            sCreaLead.add(p.Name);

        if (!sCreaLead.contains(String.valueOf(provenienza)))
        {
            Contact x = [select Z_Id_Contatto__c,account.Z_IDCliente__c from Contact where Z_Nominativo_Principale__c = true limit 1];
            String[] codes = x.account.Z_IDCliente__c.split('-');
            return new String[]{codes[0],codes[1],x.Z_Id_Contatto__c};
        }
        else
        {
        	//03/04/2013:ABorsani: commentato per mancanza dati riga 492
            String[] toReturn = new List<String>();
            //toReturn.add([select Z_Id_Lead__c from Lead where Z_Id_Lead__c like '10%-001' AND Status = 'Aperto' limit 1].Z_Id_Lead__c.split('-')[0]);
            return toReturn;
        }
    }*/

    private static void testAreAccsEqual()
    {
        // tutti i casi di areAccsEqual
        Account a1 = new Account(Name = 'XXX');
        Account a2 = new Account(Name = 'YYY');
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.Z_Codice_Fiscale__c = 'GGLLRT84E13M089P';
        a2.Z_Codice_Fiscale__c = 'GGLLSS88E06A089P';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.Z_Partita_IVA__c = '12345678900';
        a2.Z_Partita_IVA__c = '12345678987';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.BillingStreet = 'via XXX';
        a2.BillingStreet  = 'via YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.BillingCity = 'città XXX';
        a2.Billingcity  = 'città YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.BillingPostalCode = 'CAP XXX';
        a2.BillingPostalCode  = 'CAP YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.BillingState = 'Prov XXX';
        a2.BillingState  = 'Prov YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.BillingCountry = 'Stato XXX';
        a2.BillingCountry  = 'Stato YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.Phone = 'Tel XXX';
        a2.Phone = 'Tel YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.Fax = 'Fax XXX';
        a2.Fax = 'Fax YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.Z_Posta_Elettronica__c = 'email XXX';
        a2.Z_Posta_Elettronica__c = 'email YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.BillingCountry = 'Stato XXX';
        a2.BillingCountry  = 'Stato YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.Z_Region__c = 'region XXX';
        a2.Z_Region__c = 'region YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.Z_Flag_Gruppo__c = true;
        a2.Z_Flag_Gruppo__c = false;
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.Z_Gruppo__c = '001R000000GbpCC';
        a2.Z_Gruppo__c = '001R000000GbpC7';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.Z_Flag_Consorzio__c = true;
        a2.Z_Flag_Consorzio__c = false;
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.Z_Consorzio__c = '001R000000GbpCC';
        a2.Z_Consorzio__c = '001R000000GbpC7';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.Z_Codice_Servizi__c = 'Codice Servizi XXX';
        a2.Z_Codice_Servizi__c = 'Codice Servizi YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.Z_Classe_MyHome__c = 'Classe XXX';
        a2.Z_Classe_MyHome__c = 'Classe YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.NumberOfEmployees = 2;
        a2.NumberOfEmployees  = 4;
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        // Roberto 14/10/2016 
        // a1.Z_Cliente_Seguito__c = true; 
        // a2.Z_Cliente_Seguito__c = false;
        
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.Z_Rifiuta_Dati_Sell_Out__c = true;
        a2.Z_Rifiuta_Dati_Sell_Out__c = false;
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.website = 'XXX';
        a2.website = 'YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        // Roberto 16/05/2017 per dismissione 
        //a1.Z_Coordinate_Geografiche_Y__c= 'XXX';
        //a2.Z_Coordinate_Geografiche_Y__c= 'YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        // Roberto 16/05/2017 per dismissione 
        //a1.Z_Coordinate_Geografiche_X__c= 'XXX';
        //a2.Z_Coordinate_Geografiche_X__c= 'YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.description = 'XXX';
        a2.description = 'YYY';
        AccountUtilities.areAccsEqual(a1,a2);
    }

}