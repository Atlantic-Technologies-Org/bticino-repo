/* Per l'iscrizione ai soli CORSI DI FORMAZIONE
 * verifica che non venga superato il numero max dei partecipanti
*/
trigger CampaignMember_BI_BU_Blocca_Iscrizione_Corsi_Formazione on CampaignMember (before insert, before update) {
  // Condizionamento ripresa dati
  if ( !TriggerUtilities.isDisableForUser() && VariabiliStatiche.runClonazioneProgetto) {
  
    List<CampaignMember> lcm = Trigger.new;
    List<CampaignMember> lcmOld = Trigger.old;

    Set<Id> setCoId = new Set<Id>();
    for(CampaignMember cm : lcm) {
        setCoId.add(cm.ContactId);
    }
                      
    Campaign camp = [Select Z_CF_Selezionato__c, Z_CF_MaxPart__c, Z_CF_Localita__c, 
                        Z_CF_DataInizioIscri__c, Z_CF_DataFineIscr__c, 
                        Name, StartDate, EndDate, NumberOfContacts, Z_CF_Durata_Corso__c, 
                        Z_CF_Posti_Disponibili__c, Type, Z_CF_Chiusura_Forzata__c
                      From Campaign
                      Where Id = :lcm[0].CampaignId];

    User u = [Select Id, Name, Alias, Profile.Name, Z_Area__c
                From User 
                Where Id = :UserInfo.GetUserId()];
       
    if(camp.Type == Cost.TIPO_CAMPAGNE){
        
        String stato;  
        for(CampaignMember cm : lcm) {
            stato = cm.Status;
        }

        String statoOld;
        if (Trigger.isupdate){    
            for(CampaignMember cmo : lcmOld) {
                statoOld = cmo.Status;
            }   
        }    
       
        // Verifico chi è l'utente inseritore
        //if(u.Alias != 'DSI' && !u.Profile.Name.contains('FTC') && !u.Profile.Name.contains('DCI')) {
        if(u.Profile.Name != Cost.Profile_Name_Amm && !u.Profile.Name.contains('FTC') 
                && !u.Profile.Name.contains('DCI')&& u.Profile.Name != 'Z_FOR'
                && u.Profile.Name != 'Z_WS_ADMIN'){
            for(CampaignMember cmR : lcm) {
                cmR.addError('ATTENZIONE: Non avete i privilegi per eseguire questa operazione!');
                break;
            }
        }//if(u.Profile.Name
        else {
            // Verifico la Region di appartenenza (lcm non è una lista perché il trigger scatta 1 per volta)
            //25/06/18 EScudo: Changed Z_Region__c with Z_MacroArea
            List<Contact> lco = [Select Id, Name, AccountId, Account.Z_MacroArea__c From Contact Where Id IN :setCoId];            
            for(Contact co : lco) {
                System.debug (' *****RAMONA - CO NAME ' + co.Name );
                //if(co.Account.Z_Region__c != u.Z_region_Utente__c.substring(1) && u.Alias != 'DSI' && u.Profile.Name != 'Z_DCI' ) {
                if ( u.Profile.Name != Cost.Profile_Name_Amm && u.Profile.Name != 'Z_DCI' && u.Profile.Name != 'Z_FOR' &&
                     u.Profile.Name != 'Z_WS_ADMIN' ) {
                    if(co.Account.Z_MacroArea__c != u.Z_Area__c ) {
                        //25/06/18 EScudo: Changed Z_Region__c with Z_MacroArea
                      //lcm[0].addError('ATTENZIONE: Operazione non eseguita. Potete iscrivere ai Corsi di Formazione solo i nominativi dei clienti della vostra Region di appartenenza! Il Nominativo '+co.name+' appartiene alla Region '+co.Account.Z_Region__c+'.');
                      lcm[0].addError('ATTENZIONE: Operazione non eseguita. Potete iscrivere ai Corsi di Formazione solo i nominativi dei clienti della vostra Area di appartenenza! Il Nominativo '+co.name+' appartiene all\'Area '+co.Account.Z_MacroArea__c+'.');
                      return;
                    }  //if(co.Account.Z_Region__c != u.Z_region_Utente__c.substring(1) )          
                } // if ( u.Profile.Name != Cost.Profile_Name_Amm && u.Profile.Name != 'Z_DCI' && u.Profile.Name != 'Z_FOR' )    
                //}
                
                // Verifico la disponibilità delle iscrizioni
                //Integer selezionati = lcm.size();
                /*Verifico lo stato con cui inserisco i nominativi. 
                  Se è uguale a "Invitato" permetto l'inserimento. 
                  Se lo stato è "Iscrizione" blocco in caso di superamento delle disponibilità. */

                System.debug (' ********** stato = ' + stato);
                //System.debug (' ********** selezionati = ' + selezionati );
                //System.debug (' ********** camp.Z_CF_Posti_Disponibili__c = ' + camp.Z_CF_Posti_Disponibili__c);
                System.debug (' *****RAMONA - && u.Profile.Name ' + u.Profile.Name);
                if (stato <> 'Invitato' && u.Profile.Name != 'Z_WS_ADMIN' &&
                u.Profile.Name != Cost.Profile_Name_Amm && 
                u.Profile.Name != 'Z_DCI' && u.Profile.Name != 'Z_FOR' ){    
                    for(CampaignMember cm : lcm) {
                        cm.addError('ATTENZIONE: è ammesso solo lo stato INVITATO!!!');
                        return;
                    }
                }
            }//for(Contact co : lco)
        }//else
    }  
    }
}