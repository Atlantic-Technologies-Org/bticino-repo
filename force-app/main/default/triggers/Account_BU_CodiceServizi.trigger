/**
*   Autore:         Andrea Borsani
*   Data creazione: 29/08/2011
*   Modifica:       05/11/2011: ABorsani
*   Descrizione:    In caso di variazione del codice servizi, in base alla macrocategoria dell'account
*                   viene calcolato il codice servizi sui contatti.
*
*                   Se macrocategoria è uguale a CAT o AGE  --> il codice servizi sui contatti diventa 
*                                                               sequenziale rispetto a quello sull'account
*                   Se macrocategoria è diversa da CAT e AGE --> il codice servizi sui contatti corrisponde 
*                                                               a quello dell'account
*                   Se il cliente è BT                       --> sui contatti rimane tutto invariato
*
*   Batch size:     1 record
**/
trigger Account_BU_CodiceServizi on Account (before update) {

 if (!TriggerUtilities.isDisableForUser()) {

    // 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
    if(gestioneParcoUtenti.isRunParcoClienti()) return;

    if (!WFCAFGUtilities.stop && !VariabiliStatiche.runCodiceServizi){
        
        Account acc = Trigger.new[0];
        
        if(acc.Z_Codice_Servizi__c!= Trigger.old[0].Z_Codice_Servizi__c)
            if(acc.Z_Codice_Servizi__c==null)
                acc.addError('Specificare un codice servizi');
            else
            {
                if(acc.Z_Partita_IVA__c!=Cost.Bticino_PIVA){
                    
                    VariabiliStatiche.runCodiceServizi = true;
                    
                     List<Contact> listCon = [select id, Z_Codice_Servizi_Contatto__c 
                                             from Contact
                                             where accountid= :acc.Id];
                                             
                    //12/01/2016 - Rotatori - Modifica campo Macrocategoria con Macrocategoria 2016
                    //if(acc.Z_Macrocategoria__c!= Cost.MACROCAT_CAT && acc.Z_Macrocategoria__c!= Cost.MACROCAT_AGE)
                    if(acc.Z_MacroCat__c!= Cost.MACROCAT_CAT && acc.Z_MacroCat__c!= Cost.MACROCAT_AGE)
                    {
                        system.debug('$$$ NON CAT-AGE acc.Z_Codice_Servizi__c '+acc.Z_Codice_Servizi__c);
                        for(Contact c: listCon)
                            c.Z_Codice_Servizi_Contatto__c = acc.Z_Codice_Servizi__c;
                    }
                    else
                        //12/01/2016 - Rotatori - Modifica campo Macrocategoria con Macrocategoria 2016
                        //if(acc.Z_Macrocategoria__c== Cost.MACROCAT_CAT || acc.Z_Macrocategoria__c== Cost.MACROCAT_AGE)
                        if(acc.Z_MacroCat__c== Cost.MACROCAT_CAT || acc.Z_MacroCat__c== Cost.MACROCAT_AGE)
                        {
                            integer index = 1;
                            for(Contact c: listCon)
                                c.Z_Codice_Servizi_Contatto__c = ''+(Decimal.valueOf(acc.Z_Codice_Servizi__c)+index++);
                        } //if(acc.Z_Macrocategoria__c== Cost.MACROCAT_CAT || acc.Z_Macrocategoria__c== Cost.MACROCAT_AGE)
                    
                    if(!listCon.isEmpty())
                        update listCon;
                    VariabiliStatiche.runCodiceServizi = false;
                }
                /*
                //04/11/2011:ABorsani:commentata versione precedente
                // In caso di variazione del codice servizi, lo inserisce nell'entità Z_CodiceServizi__c
                //  ed aggiorna i contatti col nuovo valore
                
                try
                {
                    CodiceServizi.deleteCodiceServizi(Trigger.oldMap.get(acc.Id).Z_Codice_Servizi__c);
                    CodiceServizi.setCodiceServizi(acc.Z_Codice_Servizi__c);
                }catch(Exception e){   
                    acc.addError(SystemMessage.getWellFormedMessage(e));
                }
                
                //Aggiornamento codice servizi sui contatti
                List<Contact> listCon = [select id, Z_Codice_Servizi_Contatto__c 
                                         from Contact
                                         where accountid= :acc.Id];
                                         
                for(Contact c: listCon)
                    c.Z_Codice_Servizi_Contatto__c = acc.Z_Codice_Servizi__c;
                
                VariabiliStatiche.runCodiceServizi = true;
                update listCon;
                VariabiliStatiche.runCodiceServizi = false;*/
            } //else di if(acc.Z_Codice_Servizi__c==null)
    } //if (!WFCAFGUtilities.stop && !VariabiliStatiche.runCodiceServizi){
   }
}