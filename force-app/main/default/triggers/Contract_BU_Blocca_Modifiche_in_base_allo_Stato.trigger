/*
 * Trigger che IMPEDISCE le MODIFICHE al contratto IN BASE al suo STATO:
 * - Scaduto o Cessato: impossibile modificare qualunque campo
 * - Attivato: non è possibile modificare i campi Date, n° contratto...
 * - Bozza: non è possibile modificare il Cliente (occorre usare apposito pulsante),
 *          per UM occorre il Serial Number e non deve essere già usato in un altro contratto Attivato
 */
trigger Contract_BU_Blocca_Modifiche_in_base_allo_Stato on Contract (before update) {

	//09/06/2014:ABorsani:aggiunto controllo per consentire l'esecuzione dal portale e-Commerce
    if(TriggerUtilities.isDisableForUser() == false || UserPermission__c.getInstance().Z_BypassDisattivaTrigger__c) {

        Contract c = Trigger.New[0];
        
        // Solo se sono in MODIFICA
        if(trigger.isUpdate) {
            
            // Recupero i valori attuali del contratto
            Contract cOld = Trigger.Old[0];
			
            /*
            Contract contratto = [Select Id, Status, Z_Ser_Number__c, Z_Provincia_Impianto__c, Z_Nome_Titolare_Impianto__c, Z_Localita_Impianto__c, 
                                  Z_Indirizzo_Impianto__c, Z_Impianto__c, Z_Data_Scadenza__c, Z_Data_Acquisto__c, Z_Cognome_Titolare_Impianto__c, 
                                  Z_Codice_Prodotto__c, Z_CAP_Impianto__c, StartDate, Name, EndDate, ContractNumber, AccountId, 
                                  Z_Flag_Pagamento_Effettuato__c, Z_Codice_Prodotto_Manuale__c, Z_Serial_Number_UM__c, Z_Contratto_Origine__c,
                                  Z_Num_Intervento_I_Manut__c, Z_Num_Intervento_II_Manut__c, Z_Data_Prima_Manutenzione__c, Z_Data_Seconda_Manutenzione__c,
                                  Z_Alert_prima_Manutenzione__c, Z_Alert_seconda_Manutenzione__c, Z_Fax_Inviato__c, Z_Trattativa_Rinnovo_Chiusa__c            
                                  from Contract 
                                  where Id = :cOld.Id limit 1];
           
            system.debug('$$$ contratto '+contratto);
			*/
            system.debug('$$$ contr old '+cOld);
            if(cOld.Status  == Cost.CONTRACT_STATUS_SCADUTO) {
            
                if(c.Z_Num_Intervento_I_Manut__c != cOld.Z_Num_Intervento_I_Manut__c ||
                   c.Z_Num_Intervento_II_Manut__c != cOld.Z_Num_Intervento_II_Manut__c ||
                   c.Z_Data_Prima_Manutenzione__c != cOld.Z_Data_Prima_Manutenzione__c ||
                   c.Z_Data_Seconda_Manutenzione__c != cOld.Z_Data_Seconda_Manutenzione__c ||
                   c.Z_Alert_prima_Manutenzione__c != cOld.Z_Alert_prima_Manutenzione__c ||
                   c.Z_Alert_seconda_Manutenzione__c != cOld.Z_Alert_seconda_Manutenzione__c ||
                   c.Z_Num_Chiamate_Sollecito__c != cOld.Z_Num_Chiamate_Sollecito__c ||
                   c.Z_Fax_Inviato__c != cOld.Z_Fax_Inviato__c ||
                   c.Z_Flag_Pagamento_Effettuato__c != cOld.Z_Flag_Pagamento_Effettuato__c ||
                   c.Z_Trattativa_Rinnovo_Chiusa__c != cOld.Z_Trattativa_Rinnovo_Chiusa__c) {
                   // Posso modificare solo i dati di Manutenzione e di Sollecito/Rinnovo anche se il Contratto è SCADUTO
                } else 
                    c.addError('Attenzione: non è possibile modificare un contratto Scaduto!');
            }
            else
                if(cOld.Status == Cost.CONTRACT_STATUS_CESSATO) {
                    c.addError('Attenzione: non è possibile modificare un contratto Cessato!');
                }
            else
                if(cOld.Status == Cost.CONTRACT_STATUS_ATTIVATO) {
                    if(c.StartDate != cOld.StartDate) {
                        c.addError('Attenzione: non è possibile modificare la Data di Inizio se il contratto è Attivato!');
                    }
                    if(c.Z_Data_Scadenza__c != cOld.Z_Data_Scadenza__c) {
                        c.addError('Attenzione: non è possibile modificare la Data di Scadenza se il contratto è Attivato!');
                    }
                    if(c.Z_Data_Acquisto__c != cOld.Z_Data_Acquisto__c) {
                        c.addError('Attenzione: non è possibile modificare la Data di Acquisto se il contratto è Attivato!');
                    }
                    if(c.Z_Serial_Number_UM__c != cOld.Z_Serial_Number_UM__c) {
                        c.addError('Attenzione: non è possibile modificare il Serial Number se il contratto è Attivato!');
                    }
                    if(c.Z_Codice_Prodotto__c != cOld.Z_Codice_Prodotto__c) {
                        c.addError('Attenzione: non è possibile modificare il Contratto/Servizio se il contratto è Attivato!');
                    }
                    if(c.Z_Flag_Pagamento_Effettuato__c != cOld.Z_Flag_Pagamento_Effettuato__c) {
                        c.addError('Attenzione: non è possibile modificare il Flag di Pagamento Effettuato se il contratto è Attivato!');
                    }
                }
            else
                if(cOld.Status == Cost.CONTRACT_STATUS_BOZZA) {
                    
                    if(!VariabiliStatiche.runRegistrazioneClienteACrm) {
                        if(c.AccountId != cOld.AccountId) {
                            c.addError('Attenzione: sul Contratto non è possibile modificare la Ragione Sociale del Cliente a CRM!'+
                                       ' Utilizzare l\'apposito pulsante sull\'Impianto corrispondente.');
                        }
                    }               
    
                    // Contratto di Tipo UM
                    /* if(c.Z_Tipologia__c.contains('UM')) { R.S. - 20151230 Eliminazione Tipologia Contratto */
                        /* INIZIO - R.S. - 20151230 Eliminazione Tipologia Contratto (controllo sostituito con validation rule)
                        // Verifico di aver inserito Serial Number
                        if(c.Z_Serial_Number_UM__c == null) {
                            c.addError('Attenzione: è necessario inserire il Serial Number UM per contratti di Tipo Ups - Metasystem.');
                        }
                        FINE - R.S. - 20151230 Eliminazione Tipologia Contratto */
                        
                        /* 20/12/2016:ABorsani:commentato per consentire rinnovi ma senza attivarli
                        // Verifico che il Serial Number non sia già utilizzato in un contratto ATTIVO a meno che si stia Rinnovando/Clonando il Contratto
                        if(c.Z_Serial_Number_UM__c != null && c.Z_Contratto_Origine__c == null) {
                            List<Contract> lc = [Select Z_Serial_Number_UM__c, Z_Impianto__r.Z_Cod_Impianto__c, Z_Impianto__r.Name, 
                                                 Z_Impianto__c, Z_Codice_Prodotto__c, Name, Id, Z_Contratto_Origine__c
                                                 From Contract c
                                                 Where Z_Serial_Number_UM__c = :c.Z_Serial_Number_UM__c 
                                                 and Id != :c.Id 
                                                 and Status = 'Attivato'];
                            if(!lc.isEmpty()) {
                                for(Contract cc : lc) {
                                    c.addError('ATTENZIONE: impossibile procedere perché il Serial Number UM specificato è già utilizzato '+
                                               'nel Contratto: '+cc.Name+' relativo all\'Impianto: '+cc.Z_Impianto__r.Name+' - cod. '+cc.Z_Impianto__r.Z_Cod_Impianto__c);
                                }
                            }
    
                        }
    
                        // Non controllo il Contratto/Servizio perché viene verificato in fase di Attivazione
                        
                        // For Test
                        Boolean forTest = false;
                        forTest = true;
                        */
      
                    /* } R.S. - 20151230 Eliminazione Tipologia Contratto */
                }
        }

    }
}