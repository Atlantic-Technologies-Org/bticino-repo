/* TRIGGER che effettua i controlli in fase di Inserimento e Modifica */
trigger OrdServizio_BI_BU_BD_Controlli_e_Impostazioni on Z_OrdineServizio__c (before insert,before update,before delete) {

    if (!TriggerUtilities.isDisableForUser()) {

        Z_OrdineServizio__c os = Trigger.isDelete ? Trigger.Old[0] : Trigger.New[0];       
    
        // Impedisco la creazione OS in Stato = CHIUSO
        if(trigger.isInsert) {
            if(os.Stato__c==Cost.ODS_CHIUSO) {
                os.addError('ATTENZIONE: impossibile creare un Ordine di Servizio in stato Chiuso!');
                return;
            }
        } else {
            // Se l'utente NON è AMM...
            if(UserInfo.GetProfileId() != [Select Id from Profile where Id = :Cost.PROFILE_ADMIN].Id) {
        
                if(trigger.isUpdate) {
                
                    // Impedisco ogni modifica se lo Stato = ANNULLATO
                    Z_OrdineServizio__c osOld = Trigger.Old[0];
                    if(osOld.Stato__c==Cost.ODS_ANNULLATO) {
                        os.addError('ATTENZIONE: impossibile modificare un Ordine di Servizio in stato Annullato!');
                        return;
                    }
                    
                } else {
                    // Impedisco la cancellazione se lo Stato != BOZZA o PREVENTIVATO
                    if(os.Stato__c!=Cost.ODS_BOZZA && os.Stato__c!=Cost.ODS_PREVENTIVATO) {
                        os.addError('ATTENZIONE: impossibile cancellare un Ordine di Servizio in stato '+os.Stato__c+'!');
                        return;
                    }
                } 
            }   
        }
    
        // Il Tipo di Servizio è obbligatorio e determina il COD.SERVIZIO
        if(trigger.isInsert) {
        
            // Se l'inserimento NON avviene da E-COMMERCE recupero l'articolo corrispondente al Tipo Servizio
            if(os.Z_Provenienza__c != Cost.CONTRACT_PROVENIENZA_ECOMM) {
                if(os.Z_TipoServizio__c==null || os.Z_TipoServizio__c=='') {
                    os.addError('ATTENZIONE: è necessario selezionare il Tipo di Servizio!');
                    return;
                } 
                
                /* Riporto questa gestione lato BO in inserimento dell'ods sulla classe ORDSERVCONTROLLER - save()
                else {
                    // In base al Tipo di Servizio imposto il Cod. Servizio = Product2 = ARTICOLO SPECIALE
                    String artBT;
                    String numTipoOds = os.Z_TipoServizio__c;
                    List<Elenco_Articoli_per_Tipo_Ods__c> ltipoOds = Elenco_Articoli_per_Tipo_Ods__c.getall().values();
                    for(Elenco_Articoli_per_Tipo_Ods__c lartOds : ltipoOds) {
                        if(lartOds.Name == numTipoOds) {
                            artBT = lartOds.Z_Articolo_per_Tipo_Ods__c;
                        }
                    }
                    if(artBT != null && artBT != '') {                    
                        List<Product2> lPrd = [Select Id from Product2 Where ProductCode = :artBT];
                        if(!lPrd.isEmpty()) {
                            for(Product2 p : lPrd) {
                                os.Z_Servizio__c = p.Id;
                            }
                        } else {
                            os.addError('ATTENZIONE: articolo speciale non presente per il tipo ordine di servizio selezionato! Verificare il custom setting corrispondente.');
                            return;
                        }
                    } else {
                        os.addError('ATTENZIONE: articolo speciale non presente per il tipo ordine di servizio selezionato! Verificare il custom setting corrispondente.');
                        return;
                    }
                }*/
            }
        } else {
            // Il Tipo di Servizio non può essere modificato
            Z_OrdineServizio__c osOld = Trigger.Old[0];
            if(osOld.Z_TipoServizio__c!=null && os.Z_TipoServizio__c!=osOld.Z_TipoServizio__c) {
                os.addError('ATTENZIONE: il Tipo di Servizio non può essere modificato!');
                return;
            }
        }
        
        // La Provenienza del Servizio non può essere modificata
        if(trigger.isUpdate) {
            Z_OrdineServizio__c osOld = Trigger.Old[0];
            if(osOld.Z_Provenienza__c!=null && os.Z_Provenienza__c!=osOld.Z_Provenienza__c) {
                os.addError('ATTENZIONE: la Provenienza del Servizio non può essere modificata!');
                return;
            }
        }
        
        //06/11/2014:ABorsani:rimosso controllo per consentire il cambio del serial number
        //
        //// Se l'articolo BT è stato recuperato dal Serial Number ne impedisco la modifica
        //if(trigger.isUpdate) {
        //    if(os.Z_Flag_art_da_Ser_Num__c == true) {
        //        Z_OrdineServizio__c osOld = Trigger.Old[0];
        //        if(osOld.Z_Prodotto_BT__c!=null && os.Z_Prodotto_BT__c!=osOld.Z_Prodotto_BT__c) {
        //            os.addError('ATTENZIONE: l\'articolo BT non può essere modificato perché è stato recuperato dal Serial Number!');
        //            return;
        //        }
        //    }
        //}
        //
        
        // Se il Tipo di Servizio è uno di UPS il Serial Number è un campo obbligatorio
        if(os.Z_TipoServizio__c!=null && 
        	os.Z_TipoServizio__c.contains('UM -') == true) {
            if(os.Z_Serial_Number__c == null || os.Z_Serial_Number__c == '') {
                os.addError('ATTENZIONE: il Serial Number è un campo obbligatorio!');
                return;
            }
            
            // *** Verifico la correttezza del Serial Number ***

			/*  31/03/2015:ABorsani:commentato per richiesta PPM 80795
			
            // Verifico la lunghezza minima
            if(os.Z_Serial_Number__c.length() < 6) {            
                os.addError('ATTENZIONE: il Serial Number specificato non è corretto, verificare la lunghezza.');
                return;
            }
        	
            // Decodifico l'anno
            String aSN = os.Z_Serial_Number__c.substring(0,1);       
            List<String> alfab = new String[26];
            alfab[0] = 'A';
            alfab[1] = 'B';
            alfab[2] = 'C';
            alfab[3] = 'D';
            alfab[4] = 'E';
            alfab[5] = 'F';
            alfab[6] = 'G';
            alfab[7] = 'H';
            alfab[8] = 'I';
            alfab[9] = 'J';
            alfab[10] = 'K';
            alfab[11] = 'L';
            alfab[12] = 'M';
            alfab[13] = 'N';
            alfab[14] = 'O';
            alfab[15] = 'P';
            alfab[16] = 'Q';
            alfab[17] = 'R';
            alfab[18] = 'S';
            alfab[19] = 'T';
            alfab[20] = 'U';
            alfab[21] = 'V';
            alfab[22] = 'W';
            alfab[23] = 'X';
            alfab[24] = 'Y';
            alfab[25] = 'Z';
            alfab.sort();
            Integer cont = 0;
            Boolean find = false;
            for(String s : alfab) {                      
                if(s == aSN) {
                    find = true;
                    break; 
                } else 
                    cont++;                  
            }         
            if(!find) {
                os.addError('ATTENZIONE: Serial Number non corretto, controllare la prima cifra che deve essere una lettera corrispondente all\'anno di produzione.');
                return;
            }
        
            // Decodifico la settimana  
            String sSN = os.Z_Serial_Number__c.substring(1,3);  
            if(!sSN.isNumeric()) {
                os.addError('ATTENZIONE: Serial Number non corretto, controllare i caratteri corrispondenti alla settimana di produzione.');
                return;
            }
            
            // Decodifico il Modello UPS
            String modUPS = os.Z_Serial_Number__c.substring(3,5);
                
            // Decodifico il N° progressivo
            String nProgr = os.Z_Serial_Number__c.substring(5,os.Z_Serial_Number__c.length());
            if(!nProgr.isNumeric()) {
                os.addError('ATTENZIONE: Serial Number non corretto, correggere il numero progressivo '+nProgr+'.');
                return;
            }
            
            */
        }
        
    }        
}