/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */

@isTest
private class Test_WFCAFG
{
    // Inserimento sede principale
    private static testMethod void testWFCAFG_1()
    {
    WFCAFGUtilities.stop=false;
//system.debug('clienti testWFCAFG: ' + accs);
//system.debug('# clienti testWFCAFG: ' + accs.size());

        Account acc1 = new Account();
        acc1.Name = 'TestAccount1';
        acc1.Z_Sede_Principale__c = true;
        acc1.BillingStreet = 'Via Test 11';
        acc1.BillingCity = 'Monza';
        acc1.BillingState = 'MB';
        acc1.BillingPostalCode = '20052';
        acc1.BillingCountry = 'IT';
        acc1.Phone = '0438/970021';
system.debug('acc1 :' + acc1);

        try
        {
system.debug('$$$ acc1');
            insert acc1;
        }
        catch(Exception e)
        {}
    }
    
// Inserimento sede principale doppia
    private static testMethod void testWFCAFG_1_bis()
    {
        Account acc = [select Id,Name,Phone from Account where Phone <> null limit 1];

    WFCAFGUtilities.stop=false;
//system.debug('clienti testWFCAFG: ' + accs);
//system.debug('# clienti testWFCAFG: ' + accs.size());

        Account acc1_bis = new Account();
        acc1_bis.Name = acc.Name;
        acc1_bis.Z_Sede_Principale__c = true;
        acc1_bis.BillingStreet = 'Via Test 11 bis';
        acc1_bis.BillingCity = 'Milano' ;
        acc1_bis.BillingState = 'MI';
        acc1_bis.BillingPostalCode = '20100';
        acc1_bis.BillingCountry = 'IT';
        acc1_bis.Phone = acc.Phone;
system.debug('acc1_bis :' + acc1_bis);

        try
        {
system.debug('$$$ acc1_bis');
            insert acc1_bis;
        }
        catch(Exception e)
        {}
    }

    // Inserimento sede secondaria
    private static testMethod void testWFCAFG_2()
    {
    WFCAFGUtilities.stop=false;
        Account[] accs = [select Id from Account where Z_Numero_Sedi__c <> null limit 1];

        Account acc2 = new Account();
        acc2.Name = 'TestAccount2';
        acc2.Z_Sede_Principale__c = false;
            acc2.Z_Riferimento_Codifica__c = accs[0].Id;
        acc2.BillingStreet = 'Via Test 12';
        acc2.BillingCity = 'Milano';
        acc2.BillingState = 'MI';
        acc2.BillingPostalCode = '20100';
        acc2.BillingCountry = 'IT';
        acc2.Phone = '0438/970022';
system.debug('acc2 :' + acc2);

        try
        {
system.debug('$$$ acc2');
            insert acc2;
        }
        catch(Exception e)
        {}
    }

    // Inserimento sede principale con riferimento codifica -> ERRORE
    private static testMethod void testWFCAFG_3()
    {
    WFCAFGUtilities.stop=false;
        Account[] accs = [select Id from Account where Z_Numero_Sedi__c <> null limit 1];

        Account acc3 = new Account();
        acc3.Name = 'TestAccount3';
        acc3.Z_Sede_Principale__c = true;
            acc3.Z_Riferimento_Codifica__c = accs[0].Id;
        acc3.BillingStreet = 'Via Test 12';
        acc3.BillingCity = 'Milano';
        acc3.BillingState = 'MI';
        acc3.BillingPostalCode = '20100';
        acc3.BillingCountry = 'IT';
        acc3.Phone = '0438/970022';
system.debug('acc3 :' + acc3);

        try
        {
system.debug('$$$ acc3');
            insert acc3;
        }
        catch (Exception e)
        {}
    }

    // Inserimento sede secondaria senza riferimento codificca -> ERRORE
    private static testMethod void testWFCAFG_4()
    {
    WFCAFGUtilities.stop=false;
        Account acc4 = new Account();
        acc4.Name = 'TestAccount4';
        acc4.Z_Sede_Principale__c = false;
            acc4.Z_Riferimento_Codifica__c = null;
        acc4.BillingStreet = 'Via Test 12';
        acc4.BillingCity = 'Milano';
        acc4.BillingState = 'MI';
        acc4.BillingPostalCode = '20100';
        acc4.BillingCountry = 'IT';
        acc4.Phone = '0438/970022';
system.debug('acc4 :' + acc4);

        try
        {
system.debug('$$$ acc4');
            insert acc4;
        }
        catch (Exception e)
        {}
    }

    // Inserimento da prospect
    private static testMethod void testWFCAFG_5()
    {
    WFCAFGUtilities.stop=false;
        Account acc5 = new Account();
        acc5.Name = 'TestAccount5';
        acc5.Z_Sede_Principale__c = true;
            acc5.Z_Riferimento_Codifica__c = null;
        acc5.Z_Da_Prospect__c = true;
        acc5.BillingStreet = 'Via Test 15';
        acc5.BillingCity = 'Milano';
        acc5.BillingState = 'MI';
        acc5.BillingPostalCode = '20100';
        acc5.BillingCountry = 'IT';
        acc5.Phone = '0438/970025';
system.debug('acc5 :' + acc5);

        try
        {
system.debug('$$$ acc5');
            insert acc5;
        }
        catch (Exception e)
        {}
    }

    // Inserimento da in una region diversa da quella di appartenenza
    private static testMethod void testWFCAFG_6()
    {
        User us = [select Name,Username from User where IsActive = true AND (NOT UserRole.Name LIKE '%-R%') limit 1];
WFCAFGUtilities.stop=false;
        System.runAs(us)
        {
            Account acc6 = new Account();
            acc6.Name = 'TestAccount6';
            acc6.Z_Sede_Principale__c = true;
                acc6.Z_Riferimento_Codifica__c = null;
            acc6.Z_Da_Prospect__c = true;
            acc6.BillingStreet = 'Via Test 15';
            acc6.BillingCity = 'Milano';
            acc6.BillingState = 'MI';
            acc6.BillingPostalCode = '20100';
            acc6.BillingCountry = 'IT';
            acc6.Phone = '0438/970025';
system.debug('$$$ acc6 :' + acc6);
    
            try
            {
system.debug('acc6');
                insert acc6;
            }
            catch (Exception e)
            {}
        }
    }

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

// Aggiornamento cliente esistente cambiando provincia provincia nella stessa region
// Non è possibile testare il cambiamento di region perché le regole di assegnazione territori non possono essere innescate via Apex
    private static testMethod void testWFCAFG_10()
    {
        // Seleziono un cliente ed il suo titolare nella region 02
        Account acc = [select Id from Account where Z_Sede_Principale__c = true AND BillingState <> 'MI' AND Z_Region__c = '02' limit 1];
system.debug('DBacc10: ' + acc);

    WFCAFGUtilities.stop = false;
        Account acc10 = acc;
        acc10.Name = 'TestAccount10';
        acc10.Z_Sede_Principale__c = true;
        acc10.Z_Riferimento_Codifica__c = null;
        acc10.BillingStreet = 'Via Test 15';
        acc10.BillingCity = 'Milano' ;
        acc10.BillingState = 'MI';
        acc10.BillingPostalCode = '20100';
        acc10.BillingCountry = 'IT';
        acc10.Phone = '0438/970025';
system.debug('acc10: ' + acc10);

        try
        {
system.debug('$$$ acc10');
            update acc10;
        }
        catch(exception e)
        {}
    }

// Aggiornamento cliente esistente abbassando il flag Z_Sede_Principale__c
// Aggiornamento cliente esistente abbassando il flag Z_Sede_Principale__c e modificando Z_Riferimento_Codifica__c
// Non è possibile testare il cambiamento di region perché le regole di assegnazione territori non possono essere innescate via Apex
    private static testMethod void testWFCAFG_12()
    {
        Account acc = [select Id from Account where Z_Sede_Principale__c = true AND BillingCountry <> null limit 1];

        // Abbassamento flag Z_Sede_Princiapale__c
    WFCAFGUtilities.stop = false;
        Account acc12 = acc;
        acc12.Z_Sede_Principale__c = false;
system.debug('acc12: ' + acc12);

        try
        {
system.debug('$$$ acc12');
            update acc12;
        }
        catch (Exception e)
        {}

        // Abbassamento flag Z_Sede_Principale__c e modifica Z_Riferimento_Codifica__c
        WFCAFGUtilities.stop = false;
        acc12.Z_Sede_Principale__c = false;
        acc12.Z_Riferimento_Codifica__c = '001R000000GsmPU';
        
        try
        {
            update acc12;
        }
        catch (Exception e)
        {}
    }

	/* 19/09/2012:ABorsani: commentato perché la prima query NON restituisce valori 
	
	// Aggiornamento cliente esistente spostandolo sotto lo stesso cliente
	// Aggiornamento cliente esistente spostando una sede principale non unica
	    private static testMethod void testWFCAFG_13()
	    {
	        Account accP = [select Z_IDCliente__c from Account where Z_Sede_Principale__c = true AND BillingCountry <> null AND (NOT Z_IDCliente__c LIKE '%-001') AND (NOT Z_IDCliente__c LIKE '9999-%') AND Z_IDCliente__c <> null limit 1];
	system.debug('accP: ' + accP);
	            String accP_ID = accP.Z_IDCliente__c.split('-')[0];
	        Account accS = [select Z_IDCliente__c from Account where Z_Sede_Principale__c = false AND BillingCountry <> null AND Z_IDCliente__c LIKE :accP_ID + '%' limit 1];
	
	        // Spostamento sotto lo stesso cliente (sia sede principale sia secondaria)
	        accS.Z_Riferimento_Codifica__c = accP.Id;
	        accP.Z_Riferimento_Codifica__c = accS.Id;
	system.debug('accP: ' + accP);
	system.debug('accS: ' + accS);
	
	        try
	        {
	system.debug('$$$ accS');
	        WFCAFGUtilities.stop = false;
	            update accS;
	        WFCAFGUtilities.stop = false;
	            update accP;
	        }
	        catch (Exception e)
	        {}
	
	        // Spostamento sede non unica
	     WFCAFGUtilities.stop = false;
	        accP.Z_Riferimento_Codifica__c = '001R000000GsmPU';
	
	        try
	        {
	            update accP;
	        }
	        catch (Exception e)
	        {}
	    }
		*/
// Aggiornamento cliente esistente elevandolo a sede principale
    private static testMethod void testWFCAFG_14()
    {
        // Seleziono un cliente ed il suo titolare nella region 02
        Account acc = [select Id from Account where Z_Sede_Principale__c = false limit 1];

    WFCAFGUtilities.stop = false;
        Account acc14 = acc;
        acc14.Z_Sede_Principale__c = true;
system.debug('acc14: ' + acc14);

        try
        {
system.debug('$$$ acc14');
            update acc14;
        }
        catch(exception e)
        {}
    }

// Aggiornamento cliente esistente spostandolo sotto un altro cliente ...
// ... prima uno normale e poi bticino (riclassifica)
    private static testMethod void testWFCAFG_15()
    {
        // Seleziono un cliente ed il suo titolare nella region 02
        Account acc = [select Id from Account where Z_Sede_Principale__c = false limit 1];

        // Spostamento sotto cliente normale
    WFCAFGUtilities.stop = false;
        Account acc15 = acc;
        acc15.Z_Riferimento_Codifica__c = '001R000000GsmPU';
system.debug('acc15: ' + acc15);

        try
        {
system.debug('$$$ acc15');
            update acc15;
        }
        catch(exception e)
        {}
        
        // Spostamento sotto bticino (riclassifica)
    WFCAFGUtilities.stop = false;
        acc15.Z_Riferimento_Codifica__c = '001R000000H2LfT';

        try
        {
            update acc15;
        }
        catch(exception e)
        {}
    }

    // Simulazione della fase finale della declassifica di un cliente (WF di estensione)
    /*private static testMethod void testWFCAFG_16()
    {
        // Seleziono un cliente in declassifica
        Account acc = [select Id from Account where RecordTypeId = :Cost.RECORD_TYPE_DEC limit 1];

        acc.RecordTypeId = Cost.RECORD_TYPE_CAB;

        update acc;
    }*/

/* 03/04/2013:ABorsani: commentato perché non restituisce dati
    // Lead
    private static testMethod void testLeadModificheVietate()
    {
    	
        // Modifiche vietate
        Lead l = [select Id from Lead where Status = 'Aperto' limit 1];
        l.Company = 'XXX';
        l.FirstName = 'XXX';
        l.LastName = 'XXX';
        l.Salutation = 'XXX';

        try
        {
            update l;
        }
        catch (Exception e)
        {}
        
    }
*/
/* 03/04/2013:ABorsani: commentato perché non restituisce dati

    private static testMethod void testLeadTrasferisciMarchio()
    {
    	
        // Trasferisci marchio dopo la conversione
        
        // Ricavo un lead che abbia un marchio account
        Z_Marchio_Account__c ma = [select Z_Id_Lead__c from Z_Marchio_Account__c where Z_Id_Lead__c <> null AND Z_Id_Account__c = null limit 1];
        //Lead l = [select Id from Lead where Status = 'Aperto' AND PostalCode <> null limit 1];
        Lead l = new Lead (Id = ma.Z_Id_Lead__c);
        l.City = 'Milano';
        l.PostalCode = '20100';
        l.State = 'MI';

        update l;

        //Lead l_bis = [select Id from Lead where Status = 'Aperto' AND PostalCode <> null limit 1];
        Database.LeadConvert lc = new database.LeadConvert();
        lc.setLeadId(l.id);
        //LeadStatus convertStatus = [Select Id, MasterLabel from LeadStatus where IsConverted=true limit 1];
        lc.setConvertedStatus('Seguito');
        
        Database.LeadConvertResult lcr = Database.convertLead(lc);
    }
*/
    private static testMethod void perValidare()
    {
system.debug('$$$ perValidare');

		//01/03/2016:ABorsani:generazione account
        //Account[] accs = [select Id,RecordTypeId,Name,Z_IDCLiente__c,owner.UserRole.Name,Z_Sede_Principale__c,Z_Codice_Fiscale__c,
        //                            Z_Partita_IVA__c,Z_Posta_Elettronica__c,Z_Region__c,Z_Flag_Gruppo__c,Z_Gruppo__c,Z_Riferimento_Codifica__c,
        //                            Z_Flag_Consorzio__c,Z_Consorzio__c,Z_Codice_Servizi__c,Z_Classe_MyHome__c,
        //                            NumberOfEmployees,Z_Cliente_Seguito__c,Z_Rifiuta_Dati_Sell_Out__c,website,Z_Coordinate_Geografiche_Y__c,
        //                            Z_Coordinate_Geografiche_X__c,description,Z_Macrocategoria__c,Z_Stato_Fatt__c,BillingPostalCode,BillingCountry,
        //                            Z_Da_Prospect__c,BillingStreet,BillingCity,BillingState,Phone,Fax,Z_Name_Norm__c,Z_BillingStreet_Norm__c,
        //                            Z_BillingCity_Norm__c,Z_Phone_Norm__c from Account
        //                  where Z_IDCliente__c <> null AND Z_Region__c = '01' limit 20];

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

		Account[] accs =[select Id,RecordTypeId,Name,Z_IDCLiente__c,owner.UserRole.Name,Z_Sede_Principale__c,Z_Codice_Fiscale__c,
                                    Z_Partita_IVA__c,Z_Posta_Elettronica__c,Z_Region__c,Z_Flag_Gruppo__c,Z_Gruppo__c,Z_Riferimento_Codifica__c,
                                    Z_Flag_Consorzio__c,Z_Consorzio__c,Z_Codice_Servizi__c,Z_Classe_MyHome__c,
                                    NumberOfEmployees,
                                    // Roberto 14/10/2016 Z_Cliente_Seguito__c, 
                                    // Roberto 16/05/2017 per dismissione Z_Coordinate_Geografiche_X__c, Z_Coordinate_Geografiche_Y__c,
                                    Z_Rifiuta_Dati_Sell_Out__c,website,
                                    description,Z_Macrocategoria__c,Z_Stato_Fatt__c,BillingPostalCode,BillingCountry,
                                    Z_Da_Prospect__c,BillingStreet,BillingCity,BillingState,Phone,Fax,Z_Name_Norm__c,Z_BillingStreet_Norm__c,
                                    Z_BillingCity_Norm__c,Z_Phone_Norm__c, Z_Macrocat__c
               from Account
               where id in :listAcc];

    WFCAFGUtilities.stop = false;
        // StringUtilities
        StringUtilities.Pad('a','0',10,false);
        // Score
        /*Dario Buitta 2023-08-02 Pulizia
        Score.CalculateScore(createRec(accs));*/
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
        testareAccsEqual();
        AccountUtilities.setOwnerAndRegion(accs[0]);
        AccountUtilities.mapAccount(accs[0],accs[1]);
        AccountUtilities.willBeDuplicate(accs[0],accs[0],true,14);
        AccountUtilities.isAccGG(accs[0].Id);
        //TriggerUtilities
        TriggerUtilities.isBicUser();
        //WFCAFGUtilities
        WFCAFGUtilities.setStop(false);
        //ListUtilities
        Account[] accList = new Account[]{new Account(Name = 'Primo nome',Z_Numero_Sedi__c = 2),new Account(Name = 'Secondo nome',Z_Numero_Sedi__c = 1),new Account(Name = 'Terzo nome',Z_Numero_Sedi__c = 3),new Account(Name = 'Quarto nome',Z_Numero_Sedi__c = 4)};
        ListUtilities.ListSort(accList,'Name');
        ListUtilities.ListSort(accList,'Z_Numero_Sedi__c');
        //WFCAUtilities
        /*Dario Buitta 2023-08-02 Pulizia
            Z_WF_Record__c rec = createRec(accs);
        WFCAUtilities.InsMapRecordToAccount(rec);
        WFCAUtilities.UpMapRecordToAccount(rec,accs[0]);
        WFCAUtilities.InsMapRecordToContact(rec);
        WFCAUtilities.UpMapRecordToContact(rec,new Contact());
        WFCAUtilities.InsMapRecordToLead(rec);
        WFCAUtilities.UpMapRecordToLead(rec,new Lead());*/
            /*Z_WF_Record__c recInTable = [select Z_WF_File__c,Z_Codice_Sistema_Provenienza__c,Z_Ragione_Sociale__c,Z_Cognome__c from Z_WF_Record__c  where Z_Stato__c = 'In attesa' limit 1];
                recInTable.Z_Categoria_Bticino__c = '980 - Petrolifero';
            Z_WF_File__c fInTable = new Z_WF_File__c(Id = recInTable.Z_WF_File__c);
        WFCAUtilities.ForegroundApprove(recInTable,fInTable);*/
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
        //a1.Z_Cliente_Seguito__c = true;
        //a2.Z_Cliente_Seguito__c = false;
        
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
        // a1.Z_Coordinate_Geografiche_Y__c= 'XXX';
        // a2.Z_Coordinate_Geografiche_Y__c= 'YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        // Roberto 16/05/2017 per dismissione 
        // a1.Z_Coordinate_Geografiche_X__c= 'XXX';
        // a2.Z_Coordinate_Geografiche_X__c= 'YYY';
        AccountUtilities.areAccsEqual(a1,a2);
        a2 = a1.clone();
        a1.description = 'XXX';
        a2.description = 'YYY';
        AccountUtilities.areAccsEqual(a1,a2);
    }

}