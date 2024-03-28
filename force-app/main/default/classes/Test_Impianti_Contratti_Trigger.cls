@isTest(SeeAllData=true)
//@isTest
private class Test_Impianti_Contratti_Trigger {

    /* ********************************** *
     * Test dei TRIGGER degli Impianti    *
     * ********************************** */

    //AlbertoF:06.09.2013
    static testMethod void testTriggerIMPCON_01() {

        /* Test TRIGGER:
         * Asset_BI_BU_Deduplica
         * Asset_AI_Aggiorna_Nome_Impianto
         */
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC1 for Asset_BI_BU_Deduplica';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '7778889997';
        acc.Z_Codice_Fiscale__c = '7778889997';
        acc.BillingStreet = 'VIA test777';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for Asset_BI_BU_Deduplica';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        accFin.Z_Partita_IVA__c = '9998887779';		//13/01/2016 - Rotatori - acc change in accFin
        accFin.Z_Codice_Fiscale__c = '9998887779';	//13/01/2016 - Rotatori - acc change in accFin
        accFin.BillingStreet = 'VIA test777 Fin';	//13/01/2016 - Rotatori - acc change in accFin
        insert accFin;

        // Inserisco un Impianto senza nome
        Asset imp0 = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        imp0.Name = 'Impianto xxx';
        system.debug('ALB - imp0: '+imp0);
        try {
            insert imp0;
        } catch (Exception e) {
            system.debug('ALB imp0 - '+e);
        }

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }

        // Inserisco un Impianto senza Contratto e gli aggiungo la località
        Asset imp2 = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp2;
        } catch (Exception e) {
            system.debug('ALB imp2 - '+e);
        }

        // Inserisco la località
        imp2.Z_Localita_Impianto__c = 'XXX';
        update imp2;

        // Inserisco un Impianto senza Contratto con Cliente Finale non fatturabile
        accFin = [select Id, Z_IDCliente__c from Account where Z_IDCliente__c = :Cost.CLINONACRM];  // Cli 7777-001
        Asset imp3 = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp3;
        } catch (Exception e) {
            system.debug('ALB imp3 - '+e);
        }

        // Cambio utenti
        String profileIdSTCFO = [Select Name, Id From Profile Where Name = 'Z_STC_FO'].Id;

        User usSTCFO = TestMethod_Data.createUser();
		usSTCFO.ProfileId = profileIdSTCFO;
        //User uSTCFO = [Select Id From User Where ProfileId = :profileIdSTCFO and isActive = true limit 1];

        System.RunAs(usSTCFO){
            try {
                // Inserisco un Impianto senza Contratto
                Asset impu = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
                try {
                    insert impu;
                } catch (Exception e) {
                    system.debug('ALB impu - '+e);
                }
            } catch (Exception e) {
                system.debug('ALB uSTCFO - '+e);
            }
        }

        String profileIdSTCBO = [Select Name, Id From Profile Where Name = 'Z_STC_BO'].Id;
        User usSTCBO = TestMethod_Data.createUser();
		usSTCBO.ProfileId = profileIdSTCBO;
        //User usSTCBO = [Select Id From User Where ProfileId = :profileIdSTCBO and isActive = true limit 1];
        System.RunAs(usSTCBO){
            try {
                // Inserisco un Impianto senza Contratto
                Asset impu = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
                try {
                    insert impu;
                } catch (Exception e) {
                    system.debug('ALB impu - '+e);
                }
            } catch (Exception e) {
                system.debug('ALB uSTCBO - '+e);
            }
        }

        test.startTest();

        String profileIdDCIMSE = [Select Name, Id From Profile Where Name = 'Z_DCI_MSE'].Id;
        User usDCIMSE = TestMethod_Data.createUser();
		usDCIMSE.ProfileId = profileIdDCIMSE;
        //User usDCIMSE = [Select Id From User Where ProfileId = :profileIdDCIMSE and isActive = true limit 1];
        System.RunAs(usDCIMSE){
            try {
                // Inserisco un Impianto senza Contratto
                Asset impu = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
                try {
                    insert impu;
                } catch (Exception e) {
                    system.debug('ALB impu - '+e);
                }
            } catch (Exception e) {
                system.debug('ALB uDCIMSE - '+e);
            }
        }

        String profileIdDCI = [Select Name, Id From Profile Where Name = 'Z_DCI'].Id;
        User usDCI = TestMethod_Data.createUser();
		usDCI.ProfileId = profileIdDCI;
        //User usDCI = [Select Id From User Where ProfileId = :profileIdDCI and isActive = true limit 1];

        System.RunAs(usDCI){
            try {
                // Inserisco un Impianto senza Contratto
                Asset impu = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
                try {
                    insert impu;
                } catch (Exception e) {
                    system.debug('ALB impu - '+e);
                }
            } catch (Exception e) {
                system.debug('ALB uDCI - '+e);
            }
        }
        Test.StopTest();
    }

    //AlbertoF:08.04.2014
    static testMethod void testTriggerIMPCON_02() {

        /* Test TRIGGER:
         * Asset_BU_Verifica_Congruenze_Tipologia
         * Asset_BD_Blocca_Cancellazione
         * Contract_BU_Verifiche_per_Attivazione
         * Contract_BD_Blocca_Cancellazione
         */
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC1 for Asset_BU_Verifica_Congruenze_Tipologia';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '7878789898';
        acc.Z_Codice_Fiscale__c = '7878789898';
        acc.BillingStreet = 'VIA test78';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for Asset_BU_Verifica_Congruenze_Tipologia';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        accFin.Z_Partita_IVA__c = '9898985656';	//13/01/2016 - Rotatori - acc change in accFin
        accFin.Z_Codice_Fiscale__c = '9898985656';	//13/01/2016 - Rotatori - acc change in accFin
        accFin.BillingStreet = 'VIA test78 Fin';	//13/01/2016 - Rotatori - acc change in accFin
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = true;
        update imp;

        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.Z_Codice_Prodotto__c = [Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Serial_Number_UM__c = 'N120C45266';
        con.Z_Modello_UPS__c = [Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        try {
            insert con;
        } catch (Exception e) {
            system.debug('ALB con - '+e);
        }

        // Deseleziono la Tipologia Impianto
        //imp.Z_Tipo_Impianto_Descr__c = '';
        try {
            update imp;
        } catch (Exception e) {
            system.debug('ALB imp upd - '+e);
        }

        // Attivo il contratto con degli errori
        con.Name = '';
        con.Status = 'Attivato';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB con upd - '+e);
        }
        con.Name = 'CCC';
        con.StartDate = null;
        con.Status = 'Attivato';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB con upd - '+e);
        }
        con.Name = 'CCC';
        con.StartDate = Date.Today();
        con.Z_Data_Scadenza__c = Date.Today() - 1;
        con.Status = 'Attivato';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB con upd - '+e);
        }
        con.Name = 'CCC';
        con.StartDate = Date.Today();
        con.Z_Data_Scadenza__c = null;
        con.Status = 'Attivato';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB con upd - '+e);
        }
        con.Name = 'CCC';
        con.StartDate = Date.Today();
        con.Z_Data_Scadenza__c = Date.Today() + 90;
        con.Z_Intervallo_di_Allert__c = '';
        con.Status = 'Attivato';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB con upd - '+e);
        }
        con.Name = 'CCC';
        con.StartDate = Date.Today();
        con.Z_Data_Scadenza__c = Date.Today() + 10;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        con.Status = 'Attivato';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB con upd - '+e);
        }
        con.Name = 'CCC';
        con.StartDate = Date.Today();
        con.Z_Data_Scadenza__c = Date.Today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        con.Z_Serial_Number_UM__c = null;
        con.Status = 'Attivato';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB con upd - '+e);
        }
        con.Name = 'CCC';
        con.StartDate = Date.Today();
        con.Z_Data_Scadenza__c = Date.Today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        con.Z_Serial_Number_UM__c = 'N120C4521';
        con.Z_Modello_UPS__c = [Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con.Z_Codice_Prodotto__c = null;
        con.Status = 'Attivato';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB con upd - '+e);
        }
        con.Name = 'CCC';
        con.StartDate = Date.Today();
        con.Z_Data_Scadenza__c = Date.Today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        con.Z_Serial_Number_UM__c = 'N120C4524';
        con.Z_Codice_Prodotto__c = [Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.AccountId = null;
        con.Status = 'Attivato';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB con upd - '+e);
        }

        // Inserisco un contratto, lo attivo e poi ne provo ad inserire ed attivare un altro uguale
        Contract con1 = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con1.Z_Codice_Prodotto__c = [Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con1.Z_Serial_Number_UM__c = 'N120C45266';
        con1.Z_Modello_UPS__c = [Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con1.Z_Prodotto__c = [Select Id From Product2 limit 1].Id;
        try {
            insert con1;
        } catch (Exception e) {
            system.debug('ALB con1 - '+e);
        }
        con1.Z_Data_Scadenza__c = Date.Today() + 90;
        con1.Z_Intervallo_di_Allert__c = '15 giorni';
        con1.Status = 'Attivato';
        update con1;
        Contract con11 = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con11.Z_Codice_Prodotto__c = [Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con11.Z_Serial_Number_UM__c = 'N160C45277';
        con11.Z_Modello_UPS__c = [Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con11.Z_Prodotto__c = [Select Id From Product2 limit 1].Id;
        try {
            insert con11;
        } catch (Exception e) {
            system.debug('ALB con11 - '+e);
        }
        con11.Z_Data_Scadenza__c = Date.Today() + 90;
        con11.Z_Intervallo_di_Allert__c = '15 giorni';
        con11.Status = 'Attivato';
        try {
            update con11;
        } catch (Exception e) {
            system.debug('ALB con11 upd - '+e);
        }

        // Inserisco un contratto e provo a cancellarlo come altro utente
        Contract con2 = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con2.Z_Codice_Prodotto__c = [Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con2.Z_Serial_Number_UM__c = 'N120C45777';
        con2.Z_Modello_UPS__c = [Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con2.Name = 'Contratto per Cancellazione';
        try {
            insert con2;
        } catch (Exception e) {
            system.debug('ALB con - '+e);
        }
        system.debug('ALB canc 1 con2: '+con2);
        con2.StartDate = Date.Today();
        con2.Z_Data_Scadenza__c = Date.Today() + 90;
        con2.Z_Intervallo_di_Allert__c = '15 giorni';
        con2.Status = 'Attivato';
        //12/02/2016:ABorsani:valorizzo codice prodotto
        con2.Z_Prodotto__c = con2.Z_Codice_Prodotto__c;
        //
        update con2;
        system.debug('ALB canc 2 con2: '+con2);
        User u1 = [select id from User where alias='mmurg'];
        System.RunAs(u1){
            try {
                delete con2;
                system.debug('ALB canc 3 con2: '+con2);

            } catch (Exception e) {
                system.debug('ALB con del - '+e);
            }
        }

        // Cancello l'Impianto
        try {
            delete imp;
        } catch (Exception e) {
            system.debug('ALB con del - '+e);
        }

    }

    static testMethod void testTriggerIMPCON_03() {

        /* Test TRIGGER:
         * Contract_BI_BU_Calcola_Data_Invio_Avviso_Scadenza_e_Data_Cessazione_e_Date_Manutenzioni
         * Contract_BI_BU_Verifica_Serial_Number_UM_e_Aggiorna_Modello_UPS_e_Prodotto
         * Contract_BU_Blocca_Modifiche_in_base_allo_stato
         */
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC1 for Contract_BI_BU_Calcola';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '4455445544';
        acc.Z_Codice_Fiscale__c = '4455445544';
        acc.BillingStreet = 'VIA test44';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for Contract_BI_BU_Calcola';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        accFin.Z_Partita_IVA__c = '5544554455';			//13/01/2016 - Rotatori - acc change in accFin
        accFin.Z_Codice_Fiscale__c = '5544554455';		//13/01/2016 - Rotatori - acc change in accFin
        accFin.BillingStreet = 'VIA test55 Fin';		//13/01/2016 - Rotatori - acc change in accFin
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = true;
        update imp;

        // Inserisco un Contratto UM per verificare l'utilizzo del SN
        Contract con2 = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con2.Z_Codice_Prodotto__c = [Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con2.Z_Serial_Number_UM__c = 'N120C4526';
        //try {
            insert con2;
        //} catch (Exception e) {
        //    system.debug('ALB con - '+e);
        //}
        con2.StartDate = Date.Today();
        con2.Z_Intervallo_di_Allert__c = '15 giorni';
        con2.Z_Data_Scadenza__c = Date.Today() + 25;
        con2.Z_Data_Acquisto__c = Date.Today();
        con2.Status = 'Bozza';
        update con2;

        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.Z_Codice_Prodotto__c = [Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Serial_Number_UM__c = 'N120C4527';
        try {
            insert con;
        } catch (Exception e) {
            system.debug('ALB con - '+e);
        }

        // Blocco modifiche in base allo stato
        con.StartDate = Date.Today();
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        con.Z_Data_Scadenza__c = Date.Today() + 25;
        con.Z_Serial_Number_UM__c = null;
        con.Z_Data_Acquisto__c = Date.Today();
        con.Status = 'Bozza';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Serial_Number_UM__c = 'N120C4528';
        update con;

        test.StartTest();

        // Inserisco un SN con un Modello UPS che non esiste
        con.Z_Serial_Number_UM__c = 'N12WW4528';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }

        test.StopTest();

        con.StartDate = Date.Today() + 10;
        con.Z_Data_Scadenza__c = Date.Today() + 35;
        con.Z_Data_Acquisto__c = Date.Today() + 1;
        con.Z_Serial_Number_UM__c = 'N120C4529';
        con.Z_Modello_UPS__c = [Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con.Status = 'Attivato';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        try {
            con.Z_Serial_Number_UM__c = 'N120C45210';
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Serial_Number_UM__c = 'N120C4529';
        con.Z_Data_Scadenza__c = Date.Today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Data_Acquisto__c = Date.Today() + 10;
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Data_Acquisto__c = Date.Today() + 1;
        con.Z_Data_Scadenza__c = Date.Today() + 35;
        con.Z_Intervallo_di_Allert__c = '30 giorni';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Intervallo_di_Allert__c = '45 giorni';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Intervallo_di_Allert__c = '60 giorni';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Intervallo_di_Allert__c = '75 giorni';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Intervallo_di_Allert__c = '90 giorni';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Data_Prima_Manutenzione__c = Date.Today() + 90;
        con.Z_Data_Seconda_Manutenzione__c = Date.Today() + 90;
        con.Z_Alert_prima_Manutenzione__c = '15 giorni';
        con.Z_Alert_Seconda_Manutenzione__c = '15 giorni';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Alert_prima_Manutenzione__c = '30 giorni';
        con.Z_Alert_Seconda_Manutenzione__c = '30 giorni';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Alert_prima_Manutenzione__c = '45 giorni';
        con.Z_Alert_Seconda_Manutenzione__c = '45 giorni';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Alert_prima_Manutenzione__c = '60 giorni';
        con.Z_Alert_Seconda_Manutenzione__c = '60 giorni';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Alert_prima_Manutenzione__c = '75 giorni';
        con.Z_Alert_Seconda_Manutenzione__c = '75 giorni';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }
        con.Z_Alert_prima_Manutenzione__c = '90 giorni';
        con.Z_Alert_Seconda_Manutenzione__c = '90 giorni';
        try {
            update con;
        } catch (Exception e) {
            system.debug('ALB upd con - '+e);
        }

    }

    //AlbertoF:10.09.2013
    static testMethod void testTriggerIMPCON_04() {

        /* Test TRIGGER:
         * Contract_BI_BU_Recupero_Funzioni_e_Indirizzo_Impianto
         * Funzioni_Impianti_MH_BI_BU_Controlla_Inserimenti
         * Contract_AI_BD_AUD_Aggiorna_Tipo_Contratto_su_asset
         */
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC1 for Contract_BI_BU_Recupero_Funzioni';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '6664446667';
        acc.Z_Codice_Fiscale__c = '6664446667';
        acc.BillingStreet = 'VIA test67';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for Contract_BI_BU_Recupero_Funzioni';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        accFin.Z_Partita_IVA__c = '4446664445';		//13/01/2016 - Rotatori - acc change in accFin
        accFin.Z_Codice_Fiscale__c = '4446664445';	//13/01/2016 - Rotatori - acc change in accFin
        accFin.BillingStreet = 'VIA test45 Fin';	//13/01/2016 - Rotatori - acc change in accFin
        insert accFin;

        // Inserisco un Impianto MH senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome';
        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = true;
        imp.Z_Localita_Impianto__c = 'LLL';
        imp.Z_Indirizzo_Impianto__c = 'III';
        imp.Z_Provincia_Impianto__c = 'PPP';
        imp.Z_CAP_Impianto__c = 'CCC';
        update imp;

        // Recupero l'Id delle varie Funzioni e le carico tra quelle dell'impianto
        List<Z_MH_Funzionalit__c> lFunz = [Select Z_Codice__c, Id From Z_MH_Funzionalit__c Where Z_Tipo_Impianto__c = 'MH'];
        List<Z_MH_Funzioni_Impianti__c> lfImpTot = new List<Z_MH_Funzioni_Impianti__c>();
        for(Z_MH_Funzionalit__c lf : lFunz) {
            Z_MH_Funzioni_Impianti__c fImp = new Z_MH_Funzioni_Impianti__c();
            fImp.Z_Asset__c = imp.Id;
            fImp.Z_Tipo_Impianto__c = 'MH';
            fImp.Z_Funzione__c = lf.Id;
            lfImpTot.add(fImp);
        }
        insert lfImpTot;

        // Inserisco un Impianto ST senza Contratto
        Asset imp2 = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp2;
        } catch (Exception e) {
            system.debug('ALB imp2 - '+e);
        }
        //imp2.Z_Tipo_Impianto_Descr__c = 'ST - Sistemi Terziari';
        imp2.Z_Cliente_Finale__c = accFin.Id;
        imp2.Z_Flag_Installatore_Titolare__c = true;
        imp2.Z_Localita_Impianto__c = 'WWW';
        imp2.Z_Indirizzo_Impianto__c = 'EEE';
        imp2.Z_Provincia_Impianto__c = 'QQQ';
        imp2.Z_CAP_Impianto__c = 'RRR';
        update imp2;

        // Recupero l'Id delle varie Funzioni e le carico tra quelle dell'impianto
        List<Z_MH_Funzionalit__c> lFunz2 = [Select Z_Codice__c, Id From Z_MH_Funzionalit__c Where Z_Tipo_Impianto__c = 'ST'];
        List<Z_MH_Funzioni_Impianti__c> lfImpTot2 = new List<Z_MH_Funzioni_Impianti__c>();
        for(Z_MH_Funzionalit__c lf2 : lFunz2) {
            Z_MH_Funzioni_Impianti__c fImp2 = new Z_MH_Funzioni_Impianti__c();
            fImp2.Z_Asset__c = imp2.Id;
            fImp2.Z_Tipo_Impianto__c = 'ST';
            fImp2.Z_Funzione__c = lf2.Id;
            lfImpTot2.add(fImp2);
        }
        insert lfImpTot2;

        // Inserisco un Contratto MH
        Contract con = TestMethod_Data.createContrattoInst(imp, 'MH - Canono MyHome');
        con.Z_Codice_Prodotto__c = [Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        try {
            insert con;
        } catch (Exception e) {
            system.debug('ALB con - '+e);
        }
        con.StartDate = Date.Today();
        update con;

        // Inserisco un Contratto ST
        Contract con2 = TestMethod_Data.createContrattoInst(imp2, 'ST - Commissioning Diretto');
        con.Z_Codice_Prodotto__c = [Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        try {
            insert con2;
        } catch (Exception e) {
            system.debug('ALB con2 - '+e);
        }
        con2.StartDate = Date.Today() + 10;
        update con2;

        // Recupero l'Id di una Funzione già esistente e provo a caricarla nell'impianto ST
        List<Z_MH_Funzionalit__c> lFunz3 = [Select Z_Codice__c, Id From Z_MH_Funzionalit__c Where Z_Tipo_Impianto__c = 'ST'];
        List<Z_MH_Funzioni_Impianti__c> lfImpTot3 = new List<Z_MH_Funzioni_Impianti__c>();
        for(Z_MH_Funzionalit__c lf3 : lFunz3) {
            Z_MH_Funzioni_Impianti__c fImp3 = new Z_MH_Funzioni_Impianti__c();
            fImp3.Z_Asset__c = imp2.Id;
            fImp3.Z_Tipo_Impianto__c = 'ST';
            fImp3.Z_Funzione__c = lf3.Id;
            lfImpTot3.add(fImp3);
        }
        try {
            insert lfImpTot3;
        } catch (Exception e) {
            system.debug('ALB lfImpTot3 - '+e);
        }
        Z_MH_Funzioni_Impianti__c fi = [Select Id, Z_Funzione__c From Z_MH_Funzioni_Impianti__c Where Z_Asset__c = :imp2.Id limit 1];
        try {
            update fi;
        } catch (Exception e) {
            system.debug('ALB fi - '+e);
        }

        // Cancello un contratto
        delete con2;
    }


    static testMethod void testTriggerIMPCON_05() {

        /* Test TRIGGER:
         * Sollecito_Contratto_AI_AU_AD_AUD_Aggiorna_Totale_e_Ultima_Data
         */
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC1 for Sollecito_Contratto';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '8888999989';
        acc.Z_Codice_Fiscale__c = '8888999989';
        acc.BillingStreet = 'VIA test88';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for Sollecito_Contratto';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        accFin.Z_Partita_IVA__c = '9999888899';		//13/01/2016 - Rotatori - acc change in accFin
        accFin.Z_Codice_Fiscale__c = '9999888899';	//13/01/2016 - Rotatori - acc change in accFin
        accFin.BillingStreet = 'VIA test99 Fin';	//13/01/2016 - Rotatori - acc change in accFin
        insert accFin;

        // Inserisco un Impianto MH senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome';
        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = true;
        update imp;

        // Inserisco un Contratto MH
        Contract con = TestMethod_Data.createContrattoInst(imp, 'MH - Canono MyHome');
        con.Z_Codice_Prodotto__c = [Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        try {
            insert con;
        } catch (Exception e) {
            system.debug('ALB con - '+e);
        }
        con.StartDate = Date.Today();
        update con;

        // Inserisco un Sollecito
        Z_Sollecito_Contratto__c sollCo = new Z_Sollecito_Contratto__c();
        sollCo.Z_Contratto__c = con.Id;
        sollCo.Z_Data_Sollecito__c = Date.Today();
        sollCo.Z_Note__c = 'XXX';
        insert sollCo;

        sollCo.Z_Data_Sollecito__c = Date.Today() + 10;
        update sollCo;

        delete sollCo;
    }

		/*
    // A.Franzini:23.04.2014
    static testMethod void testTriggerIMPCON_06() {

        
        // Creo un cliente
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC1 for Account_BU_Disattiva_Cliente';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '8888999900';
        acc.Z_Codice_Fiscale__c = '8888999900';
        acc.BillingStreet = 'VIA test00';
        insert acc;

        // Creo un altro cliente
        Account acc2 = TestMethod_Data.createAccount();
        acc2.Name='ACC2 for Account_BU_Disattiva_Cliente';
        acc2.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        acc2.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc2.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc2.Z_Stato_Fatt__c = true;
        acc2.Z_Partita_IVA__c = '8888999911';
        acc2.Z_Codice_Fiscale__c = '8888999911';
        acc2.BillingStreet = 'VIA test11';
        insert acc2;

        // Inserisco un Nominativo per quel cliente
        Contact con = TestMethod_Data.createNom(acc);
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert con;

        // Inserisco un Progetto per quel cliente e poi lo tolgo per proseguire
        Z_Progetto__c prg = [Select Id, Z_Stato_dell_Opportunit__c From Z_Progetto__c
                             Where Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSO limit 1];
        prg.Z_Account__c = acc.Id;
        prg.z_nazione__c='IT';
        prg.Trimestre_primo_ordine__c = 'Q3 - 2025';
        update prg;

        WFCAFGUtilities.stop = false;

        // DISATTIVO
        acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
        try {
            update acc;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        prg.Z_Account__c = acc2.Id;
        update prg;

        // Inserisco un impianto per quel cliente e poi lo tolgo
        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for Asset_BI_BU_Deduplica';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = true;
        accFin.Z_Partita_IVA__c = '9998887779';
        accFin.Z_Codice_Fiscale__c = '9998887779';
        accFin.BillingStreet = 'VIA test777 Fin';
        insert accFin;

        // Creo un altro cliente finale
        Account accFin2 = TestMethod_Data.createAccount();
        accFin2.Name='ACC1 FIN2 for Asset_BI_BU_Deduplica';
        accFin2.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        accFin2.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin2.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin2.Z_Stato_Fatt__c = true;
        accFin2.Z_Partita_IVA__c = '9998887772';
        accFin2.Z_Codice_Fiscale__c = '9998887772';
        accFin2.BillingStreet = 'VIA test777 Fin2';
        insert accFin2;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            imp.Status = '1';
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }

        WFCAFGUtilities.stop = false;

        // DISATTIVO ACC
        acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
        try {
            update acc;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        imp.AccountId = acc2.Id;
        try{
        update imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }

        // DISATTIVO CFI
        accFin.Z_Stato_Cliente__c = Cost.cliNonAttivo;
        try {
            update accFin;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        imp.Z_Cliente_Finale__c = accFin2.Id;
        try{
        update imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }

        Test.startTest();

        // Inserisco un TKT con il cliente da disattivare e lo DISATTIVO. ESudo 30/08/17, added condition to bypass trigger Caso_BI_BU_Controllo_Campi
        Case tkt = [Select Id,CaseNumber from Case where status != :Cost.Caso_Status_Chiuso and ( not Z_Caso_oggetto__c like '%ZED%' ) limit 1];
        tkt.AccountId = acc.Id;
        update tkt;
        acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
        try {
            update acc;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        tkt.AccountId = acc2.Id;
        update tkt;

        // Inserisco il cliente come Sede Invio MO di un altro cliente e DISATTIVO questo
        acc2.Z_Sede_MO__c = acc.Id;
        try{
        update acc2;
        } catch(exception exc){
            system.debug('ES errore test - '+exc);
        }
        acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
        try {
            update acc;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        acc2.Z_Sede_MO__c = null;
        update acc2;

        Test.stopTest();
    }*/
}