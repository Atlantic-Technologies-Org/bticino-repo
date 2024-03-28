@isTest
public class Test_Account {

    /*
     *TRIGGER:
     * Account_AU_Notifica_Segretaria
     */

    static testMethod void Account_AU_Notifica_Segretaria()
    {
        Test.startTest();

        Z_Cap__c cap = [select  id, Name, Z_Localit__c, Z_provincia__c
                        from    Z_Cap__c
                        limit   1];

        //Creazione cliente
        Account accNonFatt = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert accNonFatt;

        Account acc = [Select   Name, Z_Partita_IVA__c, Z_Codice_Fiscale__c, BillingStreet, BillingCity,
                                BillingPostalCode, BillingState, BillingCountry
                        From    Account
                        Where   Z_Stato_Fatt__c=false
                        limit   1];

        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'a';
        acc.Z_Partita_IVA__c = '09482541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA VITTORIA 8';
        acc.BillingCity = 'Varese';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Posta_Elettronica__c = 'prova@bticino.it';
		acc.KYC_FatturatoPotenziale__c=1;
        update acc;

        Test.stopTest();
    }

    /* Modifica Alberto 11.05.2010
     *
     * TRIGGER:
     * Account_BI_BU_Cappario
     */

    static testMethod void Account_BI_BU_Cappario_Insert()
    {
    try{
        Account acc = new Account();

        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';

        // Modifica per Sede Legale
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
		acc.KYC_FatturatoPotenziale__c=1;
        insert acc;
        } catch(System.Exception e) { }
    }

    /* Modifica Alberto 15.10.2010
     *
     * TRIGGER:
     * Account_AI_Deduplica
     */
    static testMethod void Account_AI_Deduplica_Test1()
    {
        // Commentato per deploy Account_AI_AU_Aggiorna_PIva_CodFisc_CC - AF:14.05.2013
        /*
        Account acc = new Account();

        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'abb';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Sede_Principale__c = FALSE;
        acc.Z_Posta_Elettronica__c = 'provaxxx@bticino.it';
        acc.Z_Riferimento_Codifica__c = [select Id from Account where Z_Sede_Principale__c = TRUE and RecordTypeId = :Cost.RECORD_TYPE_CAB limit 1].Id;
        acc.Z_Macrocategoria_BT__c='EU - ENTI E UTENTI';
        acc.Z_Categoria_BT__c='850 - ENTI DELLO STATO';
        insert acc;
        */
    }

    /* Modifica Alberto 15.10.2010
     *
     * TRIGGER:
     * Account_AI_Deduplica
     */
    static testMethod void Account_AI_Deduplica_Test2()
    {
        Account acc2 = new Account();

        try{
            acc2.Z_Da_Prospect__c = TRUE;
            acc2.Z_Stato_Fatt__c = true;
            acc2.Name = 'b';
            acc2.Z_Partita_IVA__c = '00182541111';
            acc2.Z_Codice_Fiscale__c = '';
            acc2.BillingStreet = 'VIA RIPROVA 69';
            acc2.BillingCity = 'VARESE';
            acc2.BillingPostalCode = '21100';
            acc2.BillingState = 'VA';
            acc2.BillingCountry = 'IT';
            acc2.Z_Sede_Principale__c = TRUE;
            acc2.Z_Posta_Elettronica__c = 'prova@bticino.it';
            acc2.Z_Riferimento_Codifica__c = [select Id from Account where Z_Sede_Principale__c = TRUE limit 1].Id;
            acc2.Z_Canale_Territori__c = cost.CANALE_TERRITORI_STC;
            acc2.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
            // 12/01/2016	-	Rotatori	-	Aggiunto Z_MacroCat__c
            	acc2.Z_MacroCat__c=Cost.MACROCAT_GG;
            acc2.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
            acc2.KYC_FatturatoPotenziale__c=1;
            insert acc2;
        }catch(System.Exception e) {            }
    }

    static testMethod void Account_BI_BU_Cappario_Update()
    {
        try{
            Account acc2 = [Select Z_Descrizione_Nazione__c, Name, Z_Partita_IVA__c, Z_Codice_Fiscale__c, BillingStreet, BillingCity, BillingPostalCode, BillingState, BillingCountry From Account Where Z_Stato_Fatt__c=false limit 1];

            acc2.Z_Stato_Fatt__c = true;
            acc2.Name = 'c';
            acc2.Z_Partita_IVA__c = '00182541005';
            acc2.Z_Codice_Fiscale__c = '';
            acc2.BillingStreet = 'VIA PROVA 27';
            acc2.BillingCity = 'VARESE';
            acc2.BillingPostalCode = '21100';
            acc2.BillingState = 'MI';
            acc2.BillingCountry = 'IT';
			acc2.KYC_FatturatoPotenziale__c=1;
            update acc2;
            } catch (Exception e) {
            }
    }

    /* Modifica Alberto 27.10.2010
     *
     * TRIGGER:
     * Account_AU_WEA_UpdateBanca, Account_AU_WEA_Update_MacroFam, Account_AU_WEA_Update_Dest
     */
    static testMethod void Account_AU_WEA_Test()
    {
        try{
            Account acc = [Select Id, Z_WEA_Avviato__c From Account where Z_WEA_Avviato__c = TRUE limit 1];
            acc.Z_WEA_Avviato__c = false;
            acc.KYC_FatturatoPotenziale__c=1;
            update acc;
        } catch(exception e) {}

    }

    /* Modifica Alberto 27.10.2010
     *
     * TRIGGER:
     * Account_BU_Start_WEA
     */
    static testMethod void Account_BU_Start_WEA_Test()
    {
        try{
            Account acc = [Select Id, Z_Partita_IVA__c, Name, Z_Codice_Fiscale__c, BillingCity , BillingPostalCode, BillingState, BillingStreet From Account where Z_Stato_Fatt__c = FALSE limit 1];
            acc.Z_Partita_IVA__c = '0';
            acc.Name = 'Prova';
            acc.BillingCountry = 'IT';
            acc.KYC_FatturatoPotenziale__c=1;
            update acc;

            Account accNew = New Account();
            accNew.Name = 'Prova New';
            accNew.KYC_FatturatoPotenziale__c=1;
            Update accNew;
        } catch(exception e) {}
    }

    /* Modifica Alberto 01.12.2010
     *
     * TRIGGER:
     * Account_BU_Disattiva_Cliente
     */
    //
    //  13/06/2012:ABorsani: il metodo di test copre
    //  - Trigger: Account_BU_Disattiva_Cliente
    //
    /*
    static testMethod void Account_BU_Disattiva_Cliente()
    {
        // Creo un account Attivo e abbasso il flag WFCAFGUtilities.stop
        Account acc = TestMethod_Data.createAccount();
        acc.Z_Stato_Fatt__c = false;
        acc.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
        insert acc;
        WFCAFGUtilities.stop = false;

        Account accSec = TestMethod_Data.createAccount();
        accSec.Z_Stato_Fatt__c = true;
        accSec.Name = 'Prova Sede secondaria';
        accSec.Z_Riferimento_Codifica__c=acc.Id;
        accSec.Z_Sede_Principale__c=false;
        insert accSec;

        WFCAFGUtilities.stop = false;

        try{
            // Disattivo il cliente senza successo perché ci sono sedi secondarie attive
            acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
            update acc;
        }catch(Exception e){}
        WFCAFGUtilities.stop = false;

        //Creo un account CAT e il relativo utente
        Account accCAT  = TestMethod_Data.createAccount();
        accCAT.Name = 'accCAT';
        accCAT.Z_Macrocategoria__c = Cost.MACROCAT_CAT;
        insert accCAT;
        WFCAFGUtilities.stop = false;

        Contact conCAT  = TestMethod_Data.creaContact();
        conCAT.AccountId = accCAT.Id;
        insert conCAT;
        WFCAFGUtilities.stop = false;

        Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;

        User catUser        = TestMethod_Data.createUser();
        catUser.UserName    = 'TestUser'+System.currentTimeMillis()+'@test.com';
        catUser.ProfileId   = profId;
        catUser.ContactId   = conCAT.Id;
        catUser.Z_CAT_Titolare__c=true;

        List<Z_Intervento__c> listModInt= new List<Z_Intervento__c>();
        system.runAs(catUser){

            Z_Intervento__c modInt;
            for(integer i=0;i<2;i++){
                //Creo un modulo intervento sull'account
                modInt = Test_CreazioneIntervento.creaIntervento();
                modInt.Z_Installatore__c = acc.Id;
                if(i==1)
                    modInt.Z_Num_Intervento_Man__c =''+System.currentTimeMillis();
                listModInt.add(modInt);
            }
            insert listModInt;

        }

        //Disattivo la sede secondaria recuperando il cliente tramite select
        // altrimenti viene identificato uno spostamento di un cliente sotto
        // la stessa sede
        accSec = [select id,Z_Stato_Cliente__c from Account where id = :accSec.Id];
        accSec.Z_Stato_Cliente__c = Cost.cliNonAttivo;
        update accSec;
        WFCAFGUtilities.stop = false;

        test.startTest();

        try{
            // Disattivo il cliente senza successo perché ci sono moduli NON prefatturati
            acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
            update acc;
        }catch(Exception e){}
        WFCAFGUtilities.stop = false;

        //Cancello i modulo intervento
        delete listModInt;

        //Creo un contatto sul cliente
        Contact conPrinc = TestMethod_Data.creaContact();
        conPrinc.AccountId = acc.Id;
        insert conPrinc;
        WFCAFGUtilities.stop = false;

        try{
            // Disattivo il cliente senza successo perché l'account risulta essere associato
            // ad almeno un contatto
            acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
            acc.Z_Stato_Fatt__c = true;
            update acc;
        }catch(Exception e){}
        WFCAFGUtilities.stop = false;



        //Riattivo il cliente
        acc.Z_Stato_Cliente__c = Cost.cliAttivo;
        acc.Z_Stato_Fatt__c = false;
        update acc;
        WFCAFGUtilities.stop = false;

        //Creo un account che avrà come sede invio MO l'account principale
        Account accSedeMO = TestMethod_Data.createAccount();
        accSedeMO.Name = 'accSedeMO';
        accSedeMO.Z_Sede_MO__c = acc.Id;
        insert accSedeMO;
        WFCAFGUtilities.stop = false;

        try{
            // Disattivo il cliente senza successo perché l'account risulta essere sede MO
            acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
            update acc;
        }catch(Exception e){}
        WFCAFGUtilities.stop = false;

        //Trasformo il cliente principale in GG per poter creare la trattativa
        acc.Z_Macrocategoria__c = Cost.MACROCAT_GG;
        acc.Z_Stato_Cliente__c = Cost.cliAttivo;
        acc.Z_Stato_Fatt__c = false;
        update acc;
        WFCAFGUtilities.stop = false;

        //Creo una trattativa sul cliente
        Opportunity opp= TestMethod_Data.createOppty04();
        opp.AccountId = acc.Id;
        insert opp;

         try{
            // Disattivo il cliente senza successo perché l'account risulta essere associato
            // ad almeno una trattativa
            acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
            acc.Z_Stato_Fatt__c = true;
            update acc;
        }catch(Exception e){}
        WFCAFGUtilities.stop = false;

        //Creo un tkt sull'account principale
        Case tkt = TestMethod_Data.createCase();
        tkt.AccountId = acc.Id;
        insert tkt;

         try{
            // Disattivo il cliente senza successo perché l'account risulta essere associato
            // ad almeno un ticket NON chiuso
            acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
            acc.Z_Stato_Fatt__c = true;
            update acc;
        }catch(Exception e){}
        WFCAFGUtilities.stop = false;

        test.stopTest();
    }
    */

    // 16/05/2013:AFranzini
    // Copertura trigger: Account_BI_BU_Aggiorna_Macrocategoria
    static testMethod void Account_BI_BU_Aggiorna_Macrocategoria_Test(){

        Account accBT = TestMethod_Data.createAccount();
        //accBT.Z_Macrocategoria_BT__c=null;
        accBT.KYC_FatturatoPotenziale__c=1;
        insert accBT;
        WFCAFGUtilities.stop = false;

        Account accLG = TestMethod_Data.createAccount();
        accLG.Name='ACC LG';
        // 12/01/2016	-	Rotatori	-	Aggiunto Z_MacroCat__c
        accLG.Z_MacroCat__c=null;
        accLG.Z_Macrocategoria_BT__c=null;

        accLG.Z_Macrocategoria_LG__c=Cost.MACROCAT_GG;
        accLG.Z_Categoria_LG__c='GG - GROSSISTI CLASSIFICATI';
        accLG.KYC_FatturatoPotenziale__c=1;
        insert accLG;
        Account accCM = TestMethod_Data.createAccount();
        accCM.Name='ACC CM';
        // 12/01/2016	-	Rotatori	-	Aggiunto Z_MacroCat__c
        accCM.Z_MacroCat__c=null;
        accCM.Z_Macrocategoria_BT__c=null;
        accCM.Z_Macrocategoria_LG__c=null;
        accCM.Z_Macrocategoria_CM__c=Cost.MACROCAT_GG;
        accCM.Z_Categoria_CM__c='GG - GROSSISTI CLASSIFICATI';
        accCM.KYC_FatturatoPotenziale__c=1;
        insert accCM;
        Account accZUC = TestMethod_Data.createAccount();
        accZUC.Name='ACC ZUC';
        accZUC.KYC_FatturatoPotenziale__c=1;
        // 12/01/2016	-	Rotatori	-	Aggiunto Z_MacroCat__c
        accZUC.Z_MacroCat__c=null;
        accZUC.Z_Macrocategoria_BT__c=null;
        accZUC.Z_Macrocategoria_LG__c=null;
        accZUC.Z_Macrocategoria_CM__c=null;
        accZUC.Z_Macrocategoria_ZUC__c=Cost.MACROCAT_GG;
        accZUC.Z_Categoria_ZUC__c='GG - GROSSISTI CLASSIFICATI';

        Test.startTest();
        insert accZUC;
        
        
        Account accMSE = TestMethod_Data.createAccount();
        accMSE.Name='ACC MSE';
        // 12/01/2016	-	Rotatori	-	Aggiunto Z_MacroCat__c
        accMSE.Z_MacroCat__c=null;
        accMSE.Z_Macrocategoria_BT__c=null;
        accMSE.Z_Macrocategoria_LG__c=null;
        accMSE.Z_Macrocategoria_CM__c=null;
        accMSE.Z_Macrocategoria_ZUC__c=null;
        accMSE.Z_Macrocategoria_MSE__c=Cost.MACROCAT_GG;
        accMSE.Z_Categoria_MSE__c='GG - GROSSISTI CLASSIFICATI';
        accMSE.KYC_FatturatoPotenziale__c=1;
        insert accMSE;

        Test.stopTest();
    }

    // 22/04/2013:AFranzini
    // Copertura trigger: Account_BU_Cambio_titolare_in_disattivazione
    // Copertura trigger: Account_AI_AU_Aggiorna_PIva_CodFisc_CC
    static testMethod void Account_BU_Cambio_titolare_in_disattivazione_Test(){

        Z_Nazione__c naz = [Select Name, Id From Z_Nazione__c where Name = 'Italia'];
        Account acc = TestMethod_Data.createAccountNonFatt1();
        acc.Z_Descrizione_Nazione__c = naz.Id;
        acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 12/01/2016	-	Rotatori	-	Aggiunto Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_GG;

        acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        acc.KYC_FatturatoPotenziale__c=1;
        insert acc;
        Account acc2 = [select id,Z_Stato_Cliente__c from Account where id = :acc.Id];
        acc2.Z_Stato_Cliente__c = Cost.cliNonAttivo;
        acc2.KYC_FatturatoPotenziale__c=1;
        update acc2;

    }

    //  14/06/2012:ABorsani: il metodo di test copre
    //  - Classe:  bicFutureClass
    static testMethod void bicFutureClass(){

         //Creazione cliente
        Account acc= TestMethod_Data.createAccount();
        acc.name='TEST ACCOUNT '+system.currentTimeMillis();
        acc.Z_Macrocategoria__c=Cost.MACROCAT_GG;
        // 12/01/2016	-	Rotatori	-	Aggiunto Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_GG;
		acc.KYC_FatturatoPotenziale__c=1;
        acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        acc.Z_Stato_Fatt__c= true;
        insert acc;
        WFCAFGUtilities.stop = false;

        //test per copertura della classe BicFutureClass
        bicFutureClass.AccountUpdate( acc.id );

    }

    /* Modifica Alberto 17.05.2011
     *
     * TRIGGER:
     * Account_AU_AD_AUD_Disattivazione_Aggiorna_Numero_Sedi
     */
    static testMethod void Account_AU_AD_AUD_Disattivazione_Aggiorna_Numero_Sedi_Test ()
    {
        try{
            Account acc = new Account();
            acc.Z_Stato_Fatt__c = true;
            acc.Name = 'a';
            acc.Z_Partita_IVA__c = '09482547777';
            acc.Z_Codice_Fiscale__c = '';
            acc.BillingStreet = 'VIA DEI MILLE 10';
            acc.BillingCity = 'Varese';
            acc.BillingPostalCode = '21100';
            acc.BillingState = 'VA';
            acc.BillingCountry = 'IT';
            acc.Z_Stato_Fatt__c=false ;
            acc.Z_Posta_Elettronica__c = 'provaDisattivaz@bticino.it';
            acc.Z_Stato_Cliente__c = 'Attivo';
			acc.KYC_FatturatoPotenziale__c=1;
            insert acc;

            // Cancello quel cliente
            delete acc;

            // Ripristino quel cliente
            undelete acc;

        } catch (Exception e) {
            system.Debug('ALB Errore - '+e);
        }
    }

    /* Modifica Alberto 19.05.2011
     *
     * TRIGGER:
     * Account_AU_Sede_Principale
     */
    static testMethod void Account_AU_Sede_Principale_Test ()
    {
        test.startTest();
        try{
            // Creo un account Attivo che sia Sede Principale con Riferimento Codifica nullo e abbasso il flag WFCAFGUtilities.stop
            Account acc = new Account();
            acc.Z_Stato_Fatt__c = true;
            acc.Name = 'Prova Sede Secondaria';
            acc.Z_Partita_IVA__c = '00000041111';
            acc.Z_Codice_Fiscale__c = 'adbv4564eee';
            acc.BillingStreet = 'VIA pippo 27';
            acc.BillingCity = 'VARESE';
            acc.BillingPostalCode = '21100';
            acc.BillingState = 'VA';
            acc.BillingCountry = 'IT';
            acc.Z_Stato_Cliente__c = 'Attivo';
            acc.Z_Sede_Principale__c=true;
            acc.KYC_FatturatoPotenziale__c=1;
            insert acc;

            WFCAFGUtilities.stop = false;

            // Forzo il Riferimento Codifica
            acc.Z_Riferimento_Codifica__c=[select Id from Account where Z_Sede_Principale__c = TRUE and Z_Stato_Cliente__c = 'Attivo' and RecordTypeId = :Cost.RECORD_TYPE_CAB limit 1].Id;
            acc.KYC_FatturatoPotenziale__c=1;
            update acc;

        } catch (Exception e) {
            system.Debug('$$$ Errore - '+e);
        }

        try{
            // Creo una Sede Secondaria con un Riferimento Codifica Attivo e abbasso il flag WFCAFGUtilities.stop
            //WFCAFGUtilities.stop = false;
            Account accSec = new Account();
            accSec.Z_Stato_Fatt__c = true;
            accSec.Name = 'Prova Sede secondaria';
            accSec.Z_Partita_IVA__c = '00000041100';
            accSec.Z_Codice_Fiscale__c = 'adbv4564qwe';
            accSec.BillingStreet = 'VIA non faccio 27';
            accSec.BillingCity = 'VARESE';
            accSec.BillingPostalCode = '21100';
            accSec.BillingState = 'VA';
            accSec.BillingCountry = 'IT';
            accSec.Z_Stato_Cliente__c = 'Attivo';
            accSec.Z_Posta_Elettronica__c = 'pippo@bticino.it';
            accSec.Z_Riferimento_Codifica__c=[select Id from Account where Z_Sede_Principale__c = TRUE and Z_Stato_Cliente__c = 'Attivo' and Z_Posta_Elettronica__c != null and RecordTypeId = :Cost.RECORD_TYPE_CAB limit 1].Id;
            accSec.Z_Sede_Principale__c=false;
            accSec.KYC_FatturatoPotenziale__c=1;
            try {
                insert accSec;
            } catch (Exception e) {
                system.Debug('ALB Errore - '+e);
            }
            WFCAFGUtilities.stop = false;

            // Imposto quel cliente come Sede Principale forzandogli il cliente 9999-000
            Account a9999 = new Account();
            a9999 = [select Id from Account where Z_IDCliente__c = '9999-000'];
            accSec.Z_Riferimento_Codifica__c=a9999.Id;
            update accSec;

            // Cambio il Riferimento Codifica con un cliente Sede Principale attivo e diverso da prima
            Account accPrinc = new Account();
            accPrinc=[select Id from Account where Z_Sede_Principale__c = TRUE and Z_Stato_Cliente__c = 'Attivo'
                      and RecordTypeId = :Cost.RECORD_TYPE_CAB and Id != :accSec.Z_Riferimento_Codifica__c
                      and BillingState != :accSec.BillingState limit 1];
            accSec.Z_Riferimento_Codifica__c=accPrinc.Id;
            update accSec;

        } catch (Exception e) {
            system.Debug('$$$ Errore - '+e);
        }

        try{
            // Seleziono una Sede Secondaria attiva non fatturabile e abbasso il flag WFCAFGUtilities.stop
            //WFCAFGUtilities.stop = false;

            Account accSec = new Account();
            accSec = [select Id, Z_Sede_Principale__c, Z_Riferimento_Codifica__c
                      from Account where Z_Sede_Principale__c = FALSE and Z_Stato_Fatt__c = FALSE and Z_Stato_Cliente__c = 'Attivo' limit 1];

            WFCAFGUtilities.stop = false;

            // Imposto quella sede come sede principale forzando il flag corrispondente
            Account a9999 = new Account();
            a9999 = [select Id from Account where Z_IDCliente__c = '9999-000'];
            accSec.Z_Posta_Elettronica__c = 'pippopluto@bticino.it';
            accSec.Z_Sede_Principale__c=true;
            try {
                update accSec;
            } catch (Exception e) {
                system.Debug('ALB Errore - '+e);
            }

        } catch (Exception e) {
            system.Debug('$$$ Errore - '+e);
        }

        try{
            // Controllo che non si esca fuori Region
            Account acc = new Account();
            acc = [select Id, Z_Sede_Principale__c, Z_Riferimento_Codifica__c, Z_Canale_Territori__c, BillingState
                      from Account where Z_Sede_Principale__c = TRUE and Z_Stato_Fatt__c = FALSE and Z_Stato_Cliente__c = 'Attivo' limit 1];

            WFCAFGUtilities.stop = false;

            acc.BillingCity = 'MILANO';
            acc.BillingState = 'MI';
            acc.BillingPostalCode = '20100';
            acc.BillingCountry = 'IT';

            try {
                update acc;
            } catch (Exception e) {
                system.Debug('ALB Errore Region - '+e);
            }

        } catch (Exception e) {
            system.Debug('$$$ Errore - '+e);
        }
        test.stopTest();

    }

    /*---------------------------------------------------------------------------------*/
    // TEST METHOD della CLASSE: creaAccount - Alberto 15.10.2010
    /*---------------------------------------------------------------------------------*/
    /*
     * CONDIZIONI
     * Istanzio il costruttore dell'Account, forzo i campi obbligatori e salvo
     * Aggiungo i campi obbligatori del Nominativo e salvo
     * Richiamo i metodi Salva-Nuovo e Annulla
     */
    /*public static testmethod void creaAccountTest() {
        try{

            PageReference pageRef = Page.creaAccount;
            Test.setCurrentPage(pageRef);
            creaAccount that = new creaAccount(new ApexPages.StandardController(new Account()));

            that.acc.Name = 'CLI PROVA';
            that.acc.BillingStreet = 'VIA';
            that.acc.Z_Canale_Territori__c = 'DCI - Direzione Commerciale Italia';
            that.acc.BillingCity = 'VARESE';
            that.acc.Z_Partita_IVA__c = '0123456789';
            that.acc.BillingState = 'VA';
            that.acc.BillingPostalCode = '21100';
            that.acc.BillingCountry = 'IT';
            that.Save();

            that.nom.Z_Qualifica_Contatto__c = [Select Id, Name from Z_Qualifica_Contatto__c where Name = 'TITOLARE'].Id;
            that.nom.LastName = 'Cognome';
            that.Save();

            that.SaveAndNew();
            that.Cancel();

        } catch(System.Exception e) {
        }
    }*/

    /*---------------------------------------------------------------------------------*/
    // TEST METHOD della CLASSE: ClonaCliente - Alberto 23.06.2011
    /*---------------------------------------------------------------------------------*/
    /*
     * CONDIZIONI
     */
    @IsTest
    public static void clonaClienteTest() {

        try {
            // Caso Cliente sede principale
           /* Account accOrig = [Select AccountNumber, BillingCity, BillingCountry, BillingPostalCode, BillingState, BillingStreet,
                               Description, Fax, Id, Name, OwnerId, ParentId, Phone, RecordTypeId, Sic, Site, Website,
                               Z_Canale__c, Z_Canale_Territori__c, Z_CAP_Sede_Legale__c, Z_CdS__c, Z_Classe_MyHome__c,
                               //  Roberto 14/10/2016 Z_Cliente_Seguito__c,
                               Z_ClienteOriginale__c, Z_Codice_Fiscale__c, Z_Codice_listino_estero__c, Z_Codice_NAD__c, Z_Codice_Servizi__c,
                               Z_Consorzio__c, Z_Descrizione_Nazione__c, Z_Flag_Consorzio__c, Z_Flag_Gruppo__c, Z_Flag_SedeOmaggio__c,
                               Z_Frequentazione_GG__c, Z_Gruppo__c, Z_IDCliente__c, Z_Indirizzo_sede_legale__c, Z_Localita_sede_legale__c,
                               Z_Macrocategoria__c, Z_Numero_Sedi__c, Z_Numero_sedi_Non_Attive__c, Z_Partita_IVA__c, Z_Partita_IVA_Consorzio__c,
                               Z_Partita_IVA_sede_legale__c, Z_Provincia_sede_legale__c, Z_Rag_Soc_Comm__c, Z_Ragione_Sociale_sede_legale__c,
                               Z_Referente__c, Z_Region__c, Z_Riferimento_Codifica__c, Z_Rifiuta_Dati_Sell_Out__c, Z_RM_WEA__c, Z_Sede_MO__c,
                               Z_Sede_Principale__c, Z_Settimana_scadenza_OM__c, Z_Stato_Cliente__c, Z_Stato_Fatt__c,
                               // Roberto 20/10/2016 Z_Spedizioniere__c,
                               Z_Territori_Non_Attivo__c, Z_Tipo_Cliente__c, Z_Tipo_Variazione_in_WEA__c, Z_Titolare_Non_Attivo__c, Z_WEA_Avviato__c,
                               Z_WFE_Approvato__c,Z_MacroCat__c from Account where Z_Stato_Cliente__c = 'Attivo' limit 1];
                               // 12/01/2016	-	Rotatori	-	Aggiunto nella query Z_MacroCat__c*/

            /* //AF - 10.05.2013
            List<Z_Marchio_Account__c> marOrig = [Select Id, Name, OwnerId, Z_Categoria__c, Z_Codice_Importanza__c, Z_Id_Account__c, Z_Id_Lead__c,
                                                  Z_Macrocategoria__c, Z_Marchio__c from Z_Marchio_Account__c
                                                  Where Z_Marchio_Account__c.Z_Id_Account__c = :accOrig.id];
            */

            Account acc = new Account();

            acc.Z_Stato_Fatt__c = true;
            acc.Name = 'b';
            acc.Z_Partita_IVA__c = '00182541005';
            acc.Z_Codice_Fiscale__c = '';
            acc.BillingStreet = 'VIA PROVA 27';
            acc.BillingCity = 'VARESE';
            acc.BillingPostalCode = '21100';
            acc.BillingState = 'VA';
            acc.BillingCountry = 'IT';

            // Modifica per Sede Legale
            acc.Z_CAP_Sede_Legale__c = '21019';
            acc.Z_Localita_sede_legale__c = 'VARESE';
            acc.Z_Provincia_sede_legale__c = 'VA';
            acc.BillingCountry = 'IT';
            acc.KYC_FatturatoPotenziale__c=1;
            insert acc;

            PageReference pageRef = Page.ClonaCliente;
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('id', acc.Id);
            ClonaCliente that = new ClonaCliente(new ApexPages.StandardController(acc));
            that.startIns();
            that.accClone.BillingCity = 'VARESE';
            that.accClone.BillingState = 'VA';
            that.accClone.BillingPostalCode = '21100';
            that.accClone.BillingStreet = 'Via Non so, 1';
            that.nom.FirstName = 'NNN';
            that.nom.LastName = 'LLL';
            //that.nom.Z_Qualifica_Contatto__c = [Select Id, Name from Z_Qualifica_Contatto__c Where Name = 'TITOLARE'].Id;
            that.save();
            that.cancel();

            // Caso Cliente NON sede principale
            /*Account accOrigNoPrinc = [Select AccountNumber, BillingCity, BillingCountry, BillingPostalCode, BillingState, BillingStreet,
                                       Description, Fax, Id, Name, OwnerId, ParentId, Phone, RecordTypeId, Sic, Site, Website,
                                       Z_Canale__c, Z_Canale_Territori__c, Z_CAP_Sede_Legale__c, Z_CdS__c, Z_Classe_MyHome__c,
                                       // Roberto 14/10/2016 Z_Cliente_Seguito__c,
                                       Z_ClienteOriginale__c, Z_Codice_Fiscale__c, Z_Codice_listino_estero__c, Z_Codice_NAD__c, Z_Codice_Servizi__c,
                                       Z_Consorzio__c, Z_Descrizione_Nazione__c, Z_Flag_Consorzio__c, Z_Flag_Gruppo__c, Z_Flag_SedeOmaggio__c,
                                       Z_Frequentazione_GG__c, Z_Gruppo__c, Z_IDCliente__c, Z_Indirizzo_sede_legale__c, Z_Localita_sede_legale__c,
                                       Z_Macrocategoria__c, Z_Numero_Sedi__c, Z_Numero_sedi_Non_Attive__c, Z_Partita_IVA__c, Z_Partita_IVA_Consorzio__c,
                                       Z_Partita_IVA_sede_legale__c, Z_Provincia_sede_legale__c, Z_Rag_Soc_Comm__c, Z_Ragione_Sociale_sede_legale__c,
                                       Z_Referente__c, Z_Region__c, Z_Riferimento_Codifica__c, Z_Rifiuta_Dati_Sell_Out__c, Z_RM_WEA__c, Z_Sede_MO__c,
                                       Z_Sede_Principale__c, Z_Settimana_scadenza_OM__c, Z_Stato_Cliente__c, Z_Stato_Fatt__c,
                                       // 20/10/2016 Roberto Z_Spedizioniere__c,
                                       Z_Territori_Non_Attivo__c, Z_Tipo_Cliente__c, Z_Tipo_Variazione_in_WEA__c, Z_Titolare_Non_Attivo__c, Z_WEA_Avviato__c,
                                       Z_WFE_Approvato__c from Account where Z_Stato_Cliente__c = 'Attivo' and Z_Sede_Principale__c = false limit 1];*/
            /* //AF - 10.05.2013
            List<Z_Marchio_Account__c> marOrigNoPrinc = [Select Id, Name, OwnerId, Z_Categoria__c, Z_Codice_Importanza__c, Z_Id_Account__c, Z_Id_Lead__c,
                                                          Z_Macrocategoria__c, Z_Marchio__c from Z_Marchio_Account__c
                                                          Where Z_Marchio_Account__c.Z_Id_Account__c = :accOrigNoPrinc.id];
            */

            Account acc2 = new Account();

            acc2.Z_Stato_Fatt__c = true;
            acc2.Name = 'b';
            acc2.Z_Partita_IVA__c = '00182541005';
            acc2.Z_Codice_Fiscale__c = '';
            acc2.BillingStreet = 'VIA PROVA 27';
            acc2.BillingCity = 'VARESE';
            acc2.BillingPostalCode = '21100';
            acc2.BillingState = 'VA';
            acc2.BillingCountry = 'IT';

            // Modifica per Sede Legale
            acc2.Z_CAP_Sede_Legale__c = '21019';
            acc2.Z_Localita_sede_legale__c = 'VARESE';
            acc2.Z_Provincia_sede_legale__c = 'VA';
            acc2.BillingCountry = 'IT';
            acc2.KYC_FatturatoPotenziale__c=1;
            acc2.Z_Sede_Principale__c = false;
            acc2.ParentId = acc.Id;

            insert acc2;

            PageReference pageRef2 = Page.ClonaCliente;
            Test.setCurrentPage(pageRef2);
            ApexPages.currentPage().getParameters().put('id', acc2.Id);
            ClonaCliente that2 = new ClonaCliente(new ApexPages.StandardController(new Account()));
            that2.startIns();
            that2.accClone.BillingCity = 'VARESE';
            that2.accClone.BillingState = 'VA';
            that2.accClone.BillingPostalCode = '21100';
            that2.accClone.BillingStreet = 'Via Non so, 1';
            that2.nom.FirstName = 'NNN';
            that2.nom.LastName = 'LLL';
            that2.nom.Z_Qualifica_Contatto__c = [Select Id, Name from Z_Qualifica_Contatto__c Where Name = 'TITOLARE'].Id;
            that2.save();

        } catch(System.Exception e) {
        }
    }

    /*---------------------------------------------------------------------------------*/
    // TEST METHOD della CLASSE: CreaDestinazioneDaCliente
    /*---------------------------------------------------------------------------------*/
    /*
     * CONDIZIONI
     * Copio i dati del Cliente e li carico nella Destinazione Merce
     * Forzo il cambio di pagina e richiamo i metodi
     */
    public static testmethod void creaDestinazioneDaClienteTest() {
        try {
            Account acc = [Select Id, Name,BillingStreet,BillingCity, BillingState, BillingCountry, BillingPostalCode from Account limit 1];
            Z_Destinazioni_Merce__c destMerc = New Z_Destinazioni_Merce__c();

            destMerc.Account__c                = acc.Id;
            destMerc.Z_DM_Ragione_Sociale__c   = acc.Name;
            destMerc.Z_DM_Indirizzo__c         = acc.BillingStreet;
            destMerc.Z_DM_Cap__c               = acc.BillingPostalCode;
            destMerc.Z_DM_Localita__c          = acc.BillingCity;
            destMerc.Z_DM_Provincia__c         = acc.BillingState;

            insert destMerc;

            PageReference pageRef = Page.CreaDestinazioneDaCliente;
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('idAccount', acc.Id);
            CreaDestinazioneDaCliente that = new CreaDestinazioneDaCliente(new ApexPages.StandardController(new Account()));
            that.loadAccount();
            that.CopiaDaCliente();

        } catch(System.Exception e) {
        }
    }

    /*Dario Buitta 2023-09-20 Pulizia
    static testMethod void AccountApprovalReport() {

        Test.startTest();

        //Recupero il profilo e creo un utente
        Profile p = [select id from profile where name='Amministratore del sistema' OR name = 'System Administrator'];
        User newUser = new User(alias = 'standt', email='standarduser@testorg.com',
        emailencodingkey='UTF-8', lastname='Testing1', languagelocalekey='en_US',
        localesidkey='en_US', profileid = p.Id,
        timezonesidkey='America/Los_Angeles', username='AccApprRep@testorg.com');
        insert newUser;

        //Recupero il tipo record necessario ad avviare il processo di approvazione
        String recTypeId=[Select Id From RecordType
                          where SObjectType='Account' and name like :Cost.anagWEA].Id;

        Account actRC = TestMethod_Data.createAccount();
        insert actRC;

        //Creazione istanza account ed inserimento
        Account acc_new=new Account();
        acc_new.name='TEST ACCOUNT';
        acc_new.Z_Region__c='01';
        acc_new.BillingCountry='CH';
        acc_new.BillingPostalCode='21100';
        acc_new.BillingState='VA';
        acc_new.BillingStreet='Corso Europa';
        acc_new.BillingCity='Varese';
        acc_new.OwnerId= newUser.id;
        acc_new.Z_Partita_IVA__c='01234567890';
        acc_new.Z_Macrocategoria__c=Cost.MACROCAT_GG;
        // 12/01/2016	-	Rotatori	-	Aggiunto nella query Z_MacroCat__c
        acc_new.Z_MacroCat__c=Cost.MACROCAT_GG;

        acc_new.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        acc_new.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        acc_new.Z_Stato_Fatt__c=false;
        acc_new.ADSF__Validation_Status__c='Validated';

        //10/05/2011: obbligatoria da regola di convalida inserita da DSI
        acc_new.Z_Posta_Elettronica__c = 'email@bticino.it';

        //AlbertoF: 14.03.2012 - L'indirizzo di fatturazione è obbligatorio per i clienti Italia
        acc_new.Z_Ragione_Sociale_Fatturazione__c = 'xxx';
        acc_new.Z_Indirizzo_Fatturazione__c = 'yyy';
        acc_new.Z_CAP_Fatturazione__c = '123';
        acc_new.Z_Localita_Fatturazione__c = 'www';
        acc_new.Z_Provincia_Fatturazione__c = 'VA';
        acc_new.Z_Partita_IVA_Fatturazione__c = '890';
		acc_new.KYC_FatturatoPotenziale__c=1;
        acc_new.recordTypeId= recTypeId;
        acc_new.sede_invio_NC__c = true;//BICSWT-997
        acc_new.sede_invio_extrasconto__c = true;//BICSWT-997
        acc_new.Z_Flag_SedeOmaggio__c = true;//BICSWT-997
        acc_new.Z_Riferimento_Codifica__c = actRC.Id; //RChinnici: BICSWT-1234
        insert acc_new;

        acc_new.ADSF__Validation_Status__c='Validated';
        acc_new.BillingCountry='CH';
        update acc_new;

        system.debug('ALB - acc:'+[select id,recordTypeId,ADSF__Validation_Status__c,billingcountry from account
                                    Where Id = :acc_new.Id]);

        //Avvio il processo di approvazione
        Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
        req.setObjectId(acc_new.Id);
        //Approval.process(req);


        PageReference pageRef= Page.AccountApprovalReport;
        Test.setCurrentPage(pageRef);



        AccountApprovalReport aar= new AccountApprovalReport();

        Test.stopTest();

    }

    /*
    static testMethod void Approvazione_Cliente()
    {
        test.startTest();
        //Creo un account e lo associo al tipo record "Anagarafica WEA"
        Account acc = TestMethod_Data.createAccount();
        RecordType recType_AnagWEA = TestMethod_Data.getRecType_AnagWEA();
        acc.RecordTypeId = recType_AnagWEA.Id;

        //AlbertoF: 14.03.2012 - L'indirizzo di fatturazione è obbligatorio per i clienti Italia
        acc.Z_Ragione_Sociale_Fatturazione__c = 'xxx';
        acc.Z_Indirizzo_Fatturazione__c = 'yyy';
        acc.Z_CAP_Fatturazione__c = '123';
        acc.Z_Localita_Fatturazione__c = 'www';
        acc.Z_Provincia_Fatturazione__c = 'VA';
        acc.Z_Partita_IVA_Fatturazione__c = '890';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 12/01/2016	-	Rotatori	-	Aggiunto nella query Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_GG;

        acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
		acc.KYC_FatturatoPotenziale__c=1;
        insert acc;

        //Provo a richiamare la richiesta di approvazione senza avere nulla da approvare
        Approvazione_Cliente.ApproveAcc(acc.Id);

        //Creo una destinazione merce
        Z_Destinazioni_Merce__c destMerce = TestMethod_Data.createDestinazioni_Merce();
        destMerce.Account__c = acc.Id;
        insert destMerce;

        //Inoltro la richiesta di approvazione
        Approvazione_Cliente.ApproveAcc(acc.Id);

        //Copro la parte rimanente della classe, avendo già mandato in approvazione il cliente
        Approvazione_Cliente.ApproveAcc(acc.Id);
        test.stopTest();

    }


    static testMethod void Approvazione_Cliente2()
    {
        test.startTest();
        //Creo un account e lo associo al tipo record "Anagarafica WEA"
        Account acc = TestMethod_Data.createAccount();
        RecordType recType_AnagWEA = TestMethod_Data.getRecType_AnagWEA();
        acc.RecordTypeId = recType_AnagWEA.Id;

        //AlbertoF: 14.03.2012 - L'indirizzo di fatturazione è obbligatorio per i clienti Italia
        acc.Z_Ragione_Sociale_Fatturazione__c = 'xxx';
        acc.Z_Indirizzo_Fatturazione__c = 'yyy';
        acc.Z_CAP_Fatturazione__c = '123';
        acc.Z_Localita_Fatturazione__c = 'www';
        acc.Z_Provincia_Fatturazione__c = 'VA';
        acc.Z_Partita_IVA_Fatturazione__c = '890';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 12/01/2016	-	Rotatori	-	Aggiunto nella query Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_GG;

        acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        acc.KYC_FatturatoPotenziale__c=1;
        acc.Z_Flag_Indirizzo_Fatturazione__c = true;
        insert acc;

        //Provo a richiamare la richiesta di approvazione senza avere nulla da approvare
        Approvazione_Cliente.ApproveAcc(acc.Id);



        //Creo una destinazione merce
        Z_Destinazioni_Merce__c destMerce = TestMethod_Data.createDestinazioni_Merce();
        destMerce.Account__c = acc.Id;
        insert destMerce;
        List<Z_Destinazioni_Merce__c> dmList = new  List<Z_Destinazioni_Merce__c>();
        dmList.add(destMerce);

        List<Z_Richiesta_Sconti_GG__c> lRscList = new List<Z_Richiesta_Sconti_GG__c>();
        lRscList.add(new Z_Richiesta_Sconti_GG__c (Z_AccountId__c=acc.Id,Z_Canale_Vendita__c='GG'));
        insert lRscList;

        Approvazione_Cliente.setCanaleVendita(acc,dmList,lRscList);

        String ruoli = 'AMM,CIT-M1';
        Set<Id> setIdRole = new Set<Id>();
        Approvazione_Cliente.recuperaRuoli(ruoli,setIdRole);
        test.stopTest();

    }
    */
    // 22/09/2011: ABorsani: creato metodo
    static testMethod void Account_BU_CodiceServizi(){


        //Creazione cliente e impostazione alcuni campi
        Account acc = TestMethod_Data.createAccount();
        acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 12/01/2016	-	Rotatori	-	Aggiunto nella query Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_GG;

        acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        acc.Z_Region__c='01';
        insert acc;
        WFCAFGUtilities.stop = false;

        //07/12/2011:Aborsani: aggiungo un contatto
        Contact c = TestMethod_Data.creaContact();
        c.AccountId = acc.Id;
        c.Z_MacroCat__c	=	acc.Z_MacroCat__c;	//29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
        insert c;

        WFCAFGUtilities.stop = false;

        test.startTest();

        //Imposto un codice servizi (1 sola cifra anziché 8) affinchè non risulti duplicato
        acc = [select id,Z_Codice_Servizi__c from Account where id= :acc.Id];
        acc.Z_Codice_Servizi__c = '-12345';
        update acc;
        WFCAFGUtilities.stop = false;

        /*
            /07/12/2011:Aborsani: commenatata in quanto è cambiata la gestione del CS
            try{
            //Recupero un codice servizi esistente
            Account accNew = [select Z_Codice_Servizi__c from Account where id <> : acc.Id limit 1];
            //Provo ad assegnare un codice servizi esistente
            acc.Z_Codice_Servizi__c = accNew.Z_Codice_Servizi__c;
            update acc;
            WFCAFGUtilities.stop = false;
        }catch(Exception e){}
        */

        try{
            //Provo a rimuovere un codice servizi
            acc.Z_Codice_Servizi__c = null;
            update acc;
        }catch(Exception e){}


        //Imposto la macrocategoria CAT all'account
        acc.Z_Codice_Servizi__c = '2';
        //acc.Z_Macrocategoria__c = Cost.MACROCAT_CAT;
        acc.Z_Macrocategoria__c= Cost.MACROCAT_IQ;

        // 12/01/2016	-	Rotatori	-	Aggiunto nella query Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;
        update acc;

        test.stopTest();
    }

    //07/12/2011:ABorsani: questo test copre una parte della classe Score
    //                     in quanto il resto viene coperto da altri test
    static testMethod void Score(){

         //Provo ad inserire un cliente duplicato
        Account acc= TestMethod_Data.createAccount();
        acc.name = 'my rag sociale';
        acc.Z_Region__c = '01';
        acc.Phone = '123456';
        acc.OwnerId = UserInfo.getUserId();
        acc.Z_Partita_IVA__c = '12345678900';
        acc.Z_Macrocategoria__c = Cost.MACROCAT_GG;
        // 12/01/2016	-	Rotatori	-	Aggiunto nella query Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_GG;
        acc.Z_Stato_Fatt__c = false;

        List<String> caps = new List<String>{'0'};

        //List<String> inMod = new List<String>{};
        Set<String> inMod = new Set<String>{};
        List<String> inCod = new List<String>{};
        boolean zone = true; //Filtro sui cap
        boolean recent = true;
        boolean code = false;   //Nessun codice di attivazione specificato

        Score.CalculateAccountCATScoreSFBI(acc, caps, inmod, incod, zone, recent, code);

        code = true;
        Score.CalculateAccountCATScoreSFBI(acc, caps, inmod, incod, zone, recent, code);

        /*Z_Progetto__c prg = new Z_Progetto__c();
        prg.Name            = 'my prg';
        prg.Z_citta__c      = 'Varese';
        prg.Z_Provincia__c  ='VA';
        prg.Z_Nome_Bando__c ='my bando';

        Score.CalculatePrgScoreSFBI(prg);*/
    }

    //A.Franzini:12.02.2014
    /*---------------------------------------------------------------------------------*/
    // TEST METHOD della CLASSE - CLONA BANCA
    /*---------------------------------------------------------------------------------*/
    /*
     * CONDIZIONI
     * Creo un cliente e gli inserisco una banca
     * Seleziono quella banca e richiamo i metodi
     * Uso il secondo costruttore per verificare una doppia selezione
     */
    public static testmethod void metodoTestClonaBanca() {

        try {

            // Creo un cliente installatore
            Account acc = TestMethod_Data.createAccount();
            acc.Name='ACCa1 for createImpianto';
            acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;

            // 12/01/2016	-	Rotatori	-	Aggiunto nella query Z_MacroCat__c
            acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

            acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
            acc.Z_Stato_Fatt__c = true;
            acc.Z_Partita_IVA__c = '1122334455';
            acc.Z_Codice_Fiscale__c = '1122334455';
            acc.BillingStreet = 'VIA test1';
            insert acc;

            // Inserisco una Banca
            Z_Banca_Cliente_Fatturabile__c BancaFatt = New Z_Banca_Cliente_Fatturabile__c ();
            BancaFatt.Name = 'BANCA';
            BancaFatt.Z_IBAN__c = '  IT0034567889939931';
            BancaFatt.Z_Account__c = acc.Id;
            insert BancaFatt;

            // Creo la lista delle banche selezionate e ci metto quella che ho creato
            List<Z_Banca_Cliente_Fatturabile__c> lBancaFatt = New List<Z_Banca_Cliente_Fatturabile__c>();
            lBancaFatt.add(BancaFatt);

            // Richiamo la pagina e lancio i metodi
            PageReference pageRef = Page.ClonaBanca;
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('idAccount', BancaFatt.Z_Account__c);
            ClonaBanca that = new ClonaBanca(new ApexPages.StandardController(new Z_Banca_Cliente_Fatturabile__c()));
            that.loadBanche();
            that.CreaNuovaBanca();
            that.selected = lBancaFatt;
            that.ClonaBanca();
            that.BackToAccount();

            // Richiamo il metodo con il secondo controllore
            ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(Database.getQueryLocator([SELECT Id FROM Z_Banca_Cliente_Fatturabile__c Where Id = :BancaFatt.Id]));
            ClonaBanca that2 = new ClonaBanca(ssc);
            that2.ClonaBanca();

        } catch(System.Exception e) {
            // none
            system.debug('ALB - err: '+ e);
        }
    }

    //A.Franzini:12.02.2014
    /*---------------------------------------------------------------------------------*/
    // TEST METHOD della CLASSE - CLONAMACROFAMIGLIA
    /*---------------------------------------------------------------------------------*/
    /*
     * CONDIZIONI
     * Creo un cliente e gli inserisco una macrofamiglia
     * Seleziono quella macrofamiglia e richiamo i metodi
     * Uso il secondo costruttore per verificare una doppia selezione
     */
    public static testmethod void metodoTestClonaMacrof() {
        try {

            // Creo un cliente installatore
            Account acc = TestMethod_Data.createAccount();
            acc.Name='ACC2 for ClonaMacrof';
            acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;

            // 12/01/2016	-	Rotatori	-	Aggiunto nella query Z_MacroCat__c
            acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

            acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
            acc.Z_Stato_Fatt__c = true;
            acc.Z_Partita_IVA__c = '222333444555';
            acc.Z_Codice_Fiscale__c = '222333444555';
            acc.BillingStreet = 'VIA test2';
            insert acc;

            // Inserisco una Macrofamiglia
            Z_Macrofamiglia_Fatturata__c mFam = new Z_Macrofamiglia_Fatturata__c();
            //mFam.Name = 'MT-XXX';
            mFam.Z_Account__c = acc.Id;
            mFam.Z_Operazione__c = 'Nuova Macrofamiglia';
            mFam.Z_Macrofamiglia__c = 'CIVILE (CIV.)';
            mFam.Z_FTC_Assegnato__c = [Select Id From User Where Alias = 'ADOMAS'].Id;
            insert mFam;

            // Creo la lista delle MacroFam selezionate e ci metto quella che ho creato
            List<Z_Macrofamiglia_Fatturata__c> lmF = New List<Z_Macrofamiglia_Fatturata__c>();
            lmF.add(mFam);

            // Richiamo la pagina e lancio i metodi
            PageReference pageRef = Page.ClonaMacroFam;
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('idAccount', acc.Id);
            ClonaMacroFamiglia that = new ClonaMacroFamiglia(new ApexPages.StandardController(new Z_Macrofamiglia_Fatturata__c()));
            that.loadMacroFam();
            that.CreaNuovaMacroFam();
            that.selected = lmF;
            that.ClonaMacroFamiglia();
            that.BackToAccount();

            // Richiamo il metodo con il secondo controllore
            ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(Database.getQueryLocator([SELECT Id FROM Z_Macrofamiglia_Fatturata__c Where Id = :mFam.Id]));
            ClonaMacroFamiglia that2 = new ClonaMacroFamiglia(ssc);
            that2.ClonaMacroFamiglia();

        } catch(System.Exception e) {
            // None
            system.debug('ALB - err: '+ e);
        }
    }

    //A.Franzini:12.02.2014
    /*---------------------------------------------------------------------------------*/
    // TEST METHOD della CLASSE - CREADESTINAZIONEDACLIENTE
    /*---------------------------------------------------------------------------------*/
    /*
     * CONDIZIONI
     * Creo un cliente e gli inserisco una destMerce
     * Seleziono quella destMerce e richiamo i metodi
     * Uso il secondo costruttore per verificare una doppia selezione
     */
    public static testmethod void metodoTestCreaDestMerce() {
        try {
            // Creo un cliente installatore
            Account acc = TestMethod_Data.createAccount();
            acc.Name='ACC3 for CreaDestMerce';
            acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;

            // 12/01/2016	-	Rotatori	-	Aggiunto nella query Z_MacroCat__c
            acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

            acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
            acc.Z_Stato_Fatt__c = true;
            acc.Z_Partita_IVA__c = '666677778888';
            acc.Z_Codice_Fiscale__c = '666677778888';
            acc.BillingStreet = 'VIA test3';
            insert acc;

            // Inserisco una Destinazione Merce
            Z_Destinazioni_Merce__c destMerc = New Z_Destinazioni_Merce__c();
            destMerc.Account__c                = acc.Id;
            destMerc.Z_DM_Ragione_Sociale__c   = acc.Name;
            destMerc.Z_DM_Indirizzo__c         = acc.BillingStreet;
            destMerc.Z_DM_Cap__c               = acc.BillingPostalCode;
            destMerc.Z_DM_Localita__c          = acc.BillingCity;
            destMerc.Z_DM_Provincia__c         = acc.BillingState;
            destMerc.Z_DM_Fax__c               = acc.Fax;
            destMerc.Z_DM_Partita_IVA__c       = acc.Z_Partita_IVA__c;
            destMerc.Z_DM_Codice_Fiscale__c    = acc.Z_Codice_Fiscale__c;
            insert destMerc;

            // Creo la lista delle DestMerce selezionate e ci metto quella che ho creato
            List<Z_Destinazioni_Merce__c> ldm = New List<Z_Destinazioni_Merce__c>();
            ldm.add(destMerc);

            // Richiamo la pagina e lancio i metodi
            PageReference pageRef = Page.CreaDestinazioneDaCliente;
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('idAccount', acc.Id);
            CreaDestinazioneDaCliente that = new CreaDestinazioneDaCliente(new ApexPages.StandardController(new Z_Destinazioni_Merce__c()));
            that.loadAccount();
            that.CopiaDaCliente();
            that.CreaNuovaDestinazione();
            that.selected = ldm;
            that.ClonaDestinazione();
            that.BackToAccount();

            // Richiamo il metodo con il secondo controllore
            ApexPages.StandardSetController ssc = new ApexPages.StandardSetController(Database.getQueryLocator([SELECT Id FROM Z_Destinazioni_Merce__c Where Id = :destMerc.Id]));
            CreaDestinazioneDaCliente that2 = new CreaDestinazioneDaCliente(ssc);
            that2.CreaNuovaDestinazione();

        } catch(System.Exception e) {
            // None
            system.debug('ALB - err: '+ e);
        }
    }


	static testMethod void test_TriggerUtilities(){

  		TriggerUtilities.isBicUser();
  		TriggerUtilities.isDisableForUser();
  		TriggerUtilities.isBypassTrigger = null;
  		boolean a = TriggerUtilities.isBypassTrigger;

	}
    
    static testmethod void Test_CheckAccount() {

        // Creo un cliente installatore
        Account acc 				= TestMethod_Data.createAccount();
        acc.Name					= 'ACCa1 for createImpianto';
        acc.Z_Macrocategoria_BT__c	= Cost.MACROCATEGORIA_IQ;
        acc.Z_MacroCat__c			= Cost.MACROCAT_IQ;
        acc.Z_Categoria_BT__c		= '100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c 		= true;
        acc.Z_Partita_IVA__c 		= '1122334455';
        acc.Z_Codice_Fiscale__c 	= '1122334455';
        acc.BillingStreet 			= 'VIA test1';
		acc.KYC_FatturatoPotenziale__c  =   1;
        acc.Z_Tipo_Variazione_in_WEA__c = Cost.WEA_VariazWEA_NuovaDest;
        acc.Z_WEA_Avviato__c        = true;
        insert acc;
        

        Test.startTest();
    
        List<PicklistEntry> listPE = TestMethod_Data.getPicklistEntryByField(Z_Destinazioni_Merce__c.Z_DM_TIPO_CLIENTE__c);
    
        Z_Destinazioni_Merce__c destMerce;
        List<Z_Destinazioni_Merce__c> listDM = new List<Z_Destinazioni_Merce__c>();
    
        //Creo una destinazione merce
        for(integer i=0; i<1; i++){
        
            destMerce						= TestMethod_Data.createDestinazioni_Merce();
            destMerce.Account__c			= acc.Id;
            destMerce.Z_DM_TIPO_CLIENTE__c	= listPE[i].getValue();
            listDM.add(destMerce);
        }
        insert listDM;
    
        update new Account( Id                              = acc.Id,
                            recordTypeId 				    = AccountHandler.recTypeWeaId,
                            ADSF__Validation_Status__c 	    = 'Validated',
                            KYC_FatturatoPotenziale__c	    = 10,
                            Z_CheckAreaAmm__c			    = true,
                            Z_MacroArea__c				    = 'M1',
                            Z_AreaAmm__c				    = 'M1',
                            ApprovatoreAreaAmministrazione__c = UserInfo.getUserId(),
                            Z_WEA_Avviato__c                = false
        );
        
    	Test.stopTest();
     }

    static String recTypeAnagWEAId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Anagrafica_WEA').getRecordTypeId();

    static testMethod void sendToApprovalWEA(){

        Test.startTest();

        system.runAs(new User(id=UserInfo.getUserId())){
            UserPermission__c up = TestMethod_Data.createUserPermissionCS();
            up.Anagrafica_WEA_IT__c = true;
            insert up;
        }

        Z_Cap__c cap = [select  id, Name, Z_Localit__c, Z_provincia__c
                        from    Z_Cap__c
                        limit   1];

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.RecordTypeId 	            =   recTypeAnagWEAId;
        acc.KYC_FatturatoPotenziale__c 	= 10000000;
        acc.Z_Partita_IVA__c 		    = '1122334455';
        acc.Z_Codice_Fiscale__c 	    = '1122334455';
        acc.ADSF__Validation_Status__c  ='Validated';
        //acc.Z_MacroArea__c              = 'M1';
        //acc.Z_AreaAmm__c                = 'M1';
        acc.ApprovatoreAreaAmministrazione__c = UserInfo.getUserId();
        insert acc;

        Z_Destinazioni_Merce__c destMerc = New Z_Destinazioni_Merce__c(
                    Account__c                = acc.Id,
                    Z_DM_Ragione_Sociale__c   = acc.Name,
                    Z_DM_Indirizzo__c         = acc.BillingStreet,
                    Z_DM_Cap__c               = acc.BillingPostalCode,
                    Z_DM_Localita__c          = acc.BillingCity,
                    Z_DM_Provincia__c         = acc.BillingState
        );

        insert destMerc;

        try{
        system.debug('### result '+Approvazione_Cliente.ApproveAcc(acc.Id));
        }catch(Exception e){}
        
        Test.stopTest();
    }

    @testSetup
    public static void generateData(){

        riassegnazioneAccountFTC2RVM__c mc = new riassegnazioneAccountFTC2RVM__c();
        MC.Users__c = 'floriano.monteduro@bticino.com;federico.marelli@bticino.com';
        mc.accountMacroCat__c = 'EC;CFI;GD;IT';
        insert mc;

        //Rchinnici:14/02/2022, cambio ruolo
        TestMethod_Data.setCurrUserToProfile('STC-BO');
        //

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
        GestioneParcoClienti__c gpc = new GestioneParcoClienti__c();
        gpc.flag_disattiva_trigger_e_reg_conv__c = false;  //RChinnici:09/02/2022, messo a true

        insert gpc;
        Emailtemplate emTempl;

        system.runAs(new User(Id=userInfo.getUserId())){
            //creazione email template
            emTempl = TestMethod_Data.createEmailTemplate('MyFakeDevName');
            insert emTempl;
        }

        //Inserimento custom setting email
        Email__c emCS = TestMethod_Data.createEmailCustomSetting();
        emCS.MailErrInvioPrivacy__c = emTempl.developerName;
        update emCS;

        DefaultCAT__c defCat = TestMethod_Data.createDefCatCS();
        insert defCat;

    }
}