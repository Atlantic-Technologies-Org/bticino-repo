/* Trigger che allinea i campi Call Center di Partita Iva e Codice Fiscale
 * in seguito ad una modifica dei corrispondenti campi 'effettivi' */
 
 //Classe di test: 
trigger Account_AI_AU_Aggiorna_PIva_CodFisc_CC on Account (before insert,before update) {

    if(gestioneParcoUtenti.isRunParcoClienti()) return;
    String currentUser = UserInfo.getUserName();
	Boolean skipPIVA_CF_Control = (currentUser.contains('bic-batch-user@bticino.it'));
    if (!WFCAFGUtilities.stop && (!TriggerUtilities.isDisableForUser() || TriggerUtilities.isBypassTrigger))
    {
    	system.debug('*********************Entrato_1');
        Account acc = Trigger.new[0];           
                 
		//system.debug('BOBH2O acc.z_stato_cliente__c '+ acc.z_stato_cliente__c );
		
		if (acc.z_stato_cliente__c == cost.cliAttivo)
		{
			system.debug('*********************Entrato_2'); 
			Boolean cdfok, cdfCCok;
			String  cdfErrMsg = 'Codice Fiscale Non corretto';
	
			String usrRoleName = AccountUtilities.getUserRoleName();
			
			String siglaNaz = acc.BillingCountry;
			if (acc.Z_Descrizione_Nazione__c <> null) { 
				system.debug('*********************Entrato_3');
				Z_Nazione__c naz = AccountUtilities.getNazioneById(acc.Z_Descrizione_Nazione__c);
				siglaNaz = naz.Z_Codice__c;
			} 
			
			if (siglaNaz == 'IT') {
				system.debug('*********************Entrato_4');
				// Controllo CheckDigit CDF gestito da tutti
				if (acc.Z_Codice_Fiscale__c != null && acc.Z_Codice_Fiscale__c != ''){
					system.debug('*********************Entrato_5');
					cdfok = AccountUtilities.checkCodiceFiscale(acc.Z_Codice_Fiscale__c);
					if (!cdfok && !Test.isRunningTest() && !skipPIVA_CF_Control) {acc.Z_Codice_Fiscale__c.addError(cdfErrMsg); }
				}
				
				// Controllo CheckDigit P.IVA
		        String pIvaok = AccountUtilities.checkVATfull(acc.Z_Partita_IVA__c);
		        String ErrMsg = 'ATTENZIONE: la Partita IVA non è corretta!';
		        
		        // Controllo Flag Pubblica Amministrazione
		        IF (pIvaok != ''  && pIvaok != null ) {
		        	String pa = AccountUtilities.checkPA(acc.Z_Partita_IVA__c);
		        	if( pa != '') {acc.Z_PA__c = true;acc.Z_Data_Avvio_SFE__c = pa;}
					else {
		        		acc.Z_PA__c = false;acc.Z_Data_Avvio_SFE__c = '';
		        		system.debug('*********************Entrato_6_ELSE');  
		        	}
		        	
		        } else {acc.Z_PA__c = false;acc.Z_Data_Avvio_SFE__c = '';}
		        
		
		        // Se il cliente è FATTURABILE - lo si verifica per i dati cerved perché se è fatturabile non vengono mai sbiancati i campi
		        if(!acc.Z_Stato_Fatt__c) {
		        
		            if(trigger.isUpdate) {
		                Account accOld = Trigger.old[0];
		                if(pIvaok != accOld.Z_Partita_IVA__c || acc.Z_Partita_IVA__c != accOld.Z_Partita_IVA__c) {
		                    
		                    // Verifico la correttezza della PIVA
		                    if(acc.Z_Partita_IVA__c != '' && acc.Z_Partita_IVA__c != null && acc.BillingCountry == 'IT' && acc.BillingState <> 'RSM' ) {
		                        if(pIvaok == '' && !Test.isRunningTest() && !skipPIVA_CF_Control) {acc.Z_Partita_IVA__c.addError(ErrMsg );}
								else {acc.Z_Partita_IVA__c = pIvaok;}
		                    }                 
		                }
		            
		            } //if(pIvaok != accOld.Z_Partita_IVA__c ||
		            else {
		                 system.debug('*********************Entrato_8');             
		                // Verifico la correttezza della PIVA
		                if(acc.Z_Partita_IVA__c != '' && acc.Z_Partita_IVA__c != null && acc.BillingCountry == 'IT' && acc.BillingState <> 'RSM' ) {
		                    if(pIvaok == '' && !Test.isRunningTest() && !skipPIVA_CF_Control) {acc.Z_Partita_IVA__c.addError(ErrMsg );
		                    } else {
		                        // Imposto Partita Iva completa di IT
		                        acc.Z_Partita_IVA__c = pIvaok;
		                    }
		                }    
		            }//else
		        } //if(!acc.Z_Stato_Fatt__c)
		        
		        else {
		            // Se il cliente NON è FATTURABILE
		            if(trigger.isUpdate) {
		            	Account accOld = Trigger.old[0];
		            	
		            	// Controllo CheckDigit CDF gestito da tutti
						if (acc.Z_Codice_Fiscale__c != null && acc.Z_Codice_Fiscale__c != ''){
							//system.debug('############### 5 CDF CLIENTE NON NULL e NON Vuoto');
							cdfok = AccountUtilities.checkCodiceFiscale(acc.Z_Codice_Fiscale__c);
							if (!cdfok && !Test.isRunningTest() && !skipPIVA_CF_Control) {acc.Z_Codice_Fiscale__c.addError(cdfErrMsg); }
						}
		            	
		            	
		            	                    
		                if(pIvaok != accOld.Z_Partita_IVA__c || acc.Z_Partita_IVA__c != accOld.Z_Partita_IVA__c) {               
		                    // Verifico la correttezza della PIVA
		                    if(acc.Z_Partita_IVA__c != '' && acc.Z_Partita_IVA__c != null && acc.BillingCountry == 'IT' && acc.BillingState <> 'RSM' ) {
		                        if(pIvaok == '' && !Test.isRunningTest() && !skipPIVA_CF_Control) {acc.Z_Partita_IVA__c.addError(ErrMsg );}
								else {acc.Z_Partita_IVA__c = pIvaok;}
		                    } //if(acc.z_partita_iva__c
		                  
		                } //if(pIvaok != accOld.Z_Partita_IVA__c ||
	         
		                    
		                // In caso di modifica della P.IVA o CF da parte di un utente diverso da STC
					    // verranno azzerati i campi della sezione "Informazioni Partita Iva"
					    
					    if( !usrRoleName.startsWith(cost.RUOLO_STC) && acc.BillingCountry == 'IT' ) {
								//system.debug('############### RAMONA CLIENTE CON RUOLO NON STC');
														
								if((acc.Z_Partita_IVA__c != accOld.Z_Partita_IVA__c && acc.Z_Partita_IVA__c != accOld.Z_CV_PIva__c)  || (acc.Z_Codice_Fiscale__c != accOld.Z_Codice_Fiscale__c && acc.Z_Codice_Fiscale__c != acc.Z_CV_CodFisc__c))
								{
									acc.Z_CV_CodFisc__c = '';acc.Z_CV_CodFonte__c = '';
									acc.Z_CV_DataAggInfo__c = null;acc.Z_CV_DataCessazione__c = null;
									acc.Z_CV_DataInizioAttivita__c = null;acc.Z_CV_Denominazione__c = '';
									acc.Z_CV_DescCodAteco__c = '';acc.Z_CV_DescStatoAttivita__c = '';
									acc.Z_CV_Fonte__c = '';acc.Z_CV_NatGiur__c = '';
									acc.Z_CV_Operativa__c = '';acc.Z_CV_PIva__c = '';acc.Z_CV_CodAteco__c = '';
								} //if((acc.Z_Partita_IVA__c != accOld.Z_Partita_IVA__c
							}    //if( !usrRoleName.startsWith(cost.RUOLO_STC) && acc.BillingCountry == 'IT' )
		                      
		            }//if(trigger.isUpdate)
		            else {
		            	
	                    // Verifico la correttezza della PIVA
	                    if(acc.Z_Partita_IVA__c != '' && acc.Z_Partita_IVA__c != null && acc.BillingCountry == 'IT' && acc.BillingState <> 'RSM' ) {
	                       
	                        if(pIvaok == '' && !Test.isRunningTest() && !skipPIVA_CF_Control) {acc.Z_Partita_IVA__c.addError(ErrMsg );}
							else {
	                            // Imposto Partita Iva completa di IT
	                            acc.Z_Partita_IVA__c = pIvaok;
	                        }
	                    }
	                    acc.Z_Partita_IVA_CC__c = acc.Z_Partita_IVA__c;
		            }//else
		        }  //else 
			} //if (siglaNaz == 'IT')
		}	
	}
}