/* CLASSE BATCH utilizzata in Gestione Parco Utenti per aggiornare gli utenti che sono
 * Titolari o Venditori Associati dei CLIENTI COINVOLTI nei PROGETTI ancora APERTI.
 * Lo stesso BATCH aggiorna l'utente sorgente con il destinatario o aggiunge questo nei
 * TEAM AZIONE dei soli progetti in cui sono stati aggiornati i clienti coinvolti.
 */
global class BatchGestioneParco_PRGCliCoinv implements Database.batchable<sObject>, Database.Stateful{ 

    public String               page;
    public String               query;
    public String               email;
    public String               IDftc;
    public String               IDrm;
    public List<Account>        accSel{get; set;}
    public String               accName;
    public List<String>         lAccName;
    public String               accId;
    global Integer				numCC;
    global Integer				numTAz;
    global Integer				totNumCC;
    global Integer				totNumTAz;
    public Z_GestioneParcoClienti_BATCH__c gpc;
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        
        // Reset variabili globali di totalizzazione
        totNumCC = 0;
		totNumTAz = 0;
				
        for(Account acc : accSel) {
            if(accId == null) {
                accId = '\''+acc.Id+'\',';
                accName = acc.Name+'\',';
            } else {
                accId += '\''+acc.Id+'\',';
                accName += acc.Name+'\',';
            }    
        }
        accId = accId.substring(0,accId.length() - 1);
        
        // Recupero solamente l'elenco dei Clienti che si stanno spostando e ragiono 1 alla volta avendo lanciato il BATCH con valore = 1
        query = 'Select Name, Id From Account Where Id IN ('+accId+')';

        return Database.getQueryLocator(query); 
    }

    global void execute(Database.BatchableContext BC, List<Account> ccList){

		// Reset variabili globali parziali
        numCC = 0;
		numTAz = 0;
				
		// Recupero i Clienti Coinvolti da aggiornare 
		Set<String>	SetId;
		SetId = new Set<String>();
		for(Account cc: ccList)
            SetId.add(cc.Id);
		List<Z_Clienti_Coinvolti__c> lCC = new List<Z_Clienti_Coinvolti__c>();
		lCC = [Select Z_Account__c, Z_Account__r.Name, Z_Progetto__c, Z_Progetto__r.OwnerId, Z_Titolare_Cliente__c, Z_Utente__c 
			   from Z_Clienti_Coinvolti__c
			   where Z_Account__c IN :SetId and Z_Progetto__r.Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSO];

        // Nei 3 casi possibili ricavo la lista dei CLIENTI COINVOLTI nei progetti aperti in cui è presente
        // uno dei clienti 'accId' per volta, cioé quelli selezionati dalla classe chiamante il BATCH
										   
        // Se cambio parco da REGION a FTC
        if(page == '/apex/cambioParcoRegionFTC') {           

            List<Z_Clienti_Coinvolti__c> ccListUpd = new List<Z_Clienti_Coinvolti__c>();
            if(!lCC.isEmpty()) {
                for(Z_Clienti_Coinvolti__c cc : lCC) {
                
                    // Aggiorno sempre il campo del Titolare con quello nuovo
                    cc.Z_Titolare_Cliente__c = IDftc;
                    
                    // Aggiorno il Venditore Associato
                    if(cc.Z_Utente__c == null)
                        cc.Z_Utente__c = IDftc;
                    else
                        if(cc.Z_Utente__c == IDrm) // L'RM non dovrebbe mai esserci qui!!!
                            cc.Z_Utente__c = IDftc;   
                    
                    ccListUpd.add(cc);
                    numCC++;
                }
                
                // Aggiorno i CLIENTI COINVOLTI
                update ccListUpd;
                
                // Cerco e aggiorno i TEAM AZIONE (che sicuramente non sono PLAYER in quanto RM)
                List<Z_Team_Azione__c> lTAz = new List<Z_Team_Azione__c>();
                List<Z_Team_Azione__c> lTAzDest = new List<Z_Team_Azione__c>();
                for(Z_Clienti_Coinvolti__c cc : lCC) {
                	
                	lTAz = [Select Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, Name, Id From Z_Team_Azione__c
                			Where Z_Progetto__c = :cc.Z_Progetto__c and Z_Utente__c = :IDrm];
                	
                	// Se esiste nel Team l'utente Sorgente RM allora lo cancello e poi...
                	if(!lTAz.isEmpty()) {                		
                		delete lTAz;
                	}

                	// ... inserisco quello FTC Destinatario solo se questo non è già presente nel Team
            		lTAzDest = [Select Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, Name, Id From Z_Team_Azione__c
                				Where Z_Progetto__c = :cc.Z_Progetto__c and Z_Utente__c = :IDftc];
                	if(lTAzDest.isEmpty()) {
	            		Z_Team_Azione__c tAz = new Z_Team_Azione__c();
	            		tAz.Z_Progetto__c = cc.Z_Progetto__c;
	            		tAz.Z_Utente__c = IDftc;
	            		tAz.Z_Ruolo_Venditore__c = Cost.TEAM_AZIONE_TEAM;	            		
	            		insert tAz;
	            		numTAz++; 
                	}              	
                }
            }
                        
        }
  
        // Se cambio parco da FTC a REGION
        if(page == '/apex/cambioParcoFTCRegion') {
        
            List<Z_Clienti_Coinvolti__c> ccListUpd = new List<Z_Clienti_Coinvolti__c>();
            if(!lCC.isEmpty()) {
                for(Z_Clienti_Coinvolti__c cc : lCC) {
                
                    // Aggiorno sempre il campo del Titolare con quello nuovo RM
                    cc.Z_Titolare_Cliente__c = IDrm;    
                    
                    // Aggiorno sempre il Venditore Associato con il Titolare del Progetto corrispondente
                    cc.Z_Utente__c = cc.Z_Progetto__r.OwnerId;
                    
                    ccListUpd.add(cc);
                    numCC++;  
                }
                
                // Aggiorno i CLIENTI COINVOLTI
                update ccListUpd; 
            }
            
            // Cerco e aggiorno i TEAM AZIONE (tranne i PLAYER)
            List<Z_Team_Azione__c> lTAz = new List<Z_Team_Azione__c>();
            for(Z_Clienti_Coinvolti__c cc : lCC) {
            	
            	lTAz = [Select Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, Name, Id From Z_Team_Azione__c
            			Where Z_Progetto__c = :cc.Z_Progetto__c and Z_Utente__c = :IDftc and
                		Z_Ruolo_Venditore__c != :Cost.TEAM_AZIONE_PLAYER];
            	
            	// Se esiste nel Team l'utente Sorgente allora lo cancello e...
            	if(!lTAz.isEmpty()) {
            		delete lTAz;
            		numTAz++;	
            	}
            		
            	// ...non inserisco il destinatario in quanto RM
          	
            }
            
        }
        
        // Se cambio parco da FTC a FTC
        if(page == '/apex/cambioParcoFTCFTC') {
        
        	List<Z_Clienti_Coinvolti__c> ccListUpd = new List<Z_Clienti_Coinvolti__c>();
            if(!lCC.isEmpty()) {
            	for(Z_Clienti_Coinvolti__c cc : lCC) {
            	
            		// Aggiorno sempre il campo del Titolare con quello nuovo
                    cc.Z_Titolare_Cliente__c = IDftc;
                    
                    // Aggiorno il Venditore Associato tranne se è un FTC diverso dall'FTC Titolare
                    if(cc.Z_Utente__c == null || cc.Z_Utente__c == IDrm)
                        cc.Z_Utente__c = IDftc;
                    
                    ccListUpd.add(cc);
                    numCC++;	
            	}
            	
            	// Aggiorno i CLIENTI COINVOLTI
                update ccListUpd;	
                
                // Cerco e aggiorno i TEAM AZIONE (tranne i PLAYER)
                List<Z_Team_Azione__c> lTAz = new List<Z_Team_Azione__c>();
                List<Z_Team_Azione__c> lTAzDest = new List<Z_Team_Azione__c>();
                for(Z_Clienti_Coinvolti__c cc : lCC) {
                	
                	lTAz = [Select Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, Name, Id From Z_Team_Azione__c
                			Where Z_Progetto__c = :cc.Z_Progetto__c and Z_Utente__c = :IDrm and
                			Z_Ruolo_Venditore__c != :Cost.TEAM_AZIONE_PLAYER];
                	
                	// Se esiste nel Team l'utente Sorgente FTC allora lo cancello e poi...
                	if(!lTAz.isEmpty()) {
                		delete lTAz;
                	}

                	// ... inserisco quello FTC Destinatario solo se questo non è già presente nel Team
                	lTAzDest = [Select Z_Utente__c, Z_Ruolo_Venditore__c, Z_Progetto__c, Name, Id From Z_Team_Azione__c
                				Where Z_Progetto__c = :cc.Z_Progetto__c and Z_Utente__c = :IDftc];
                	if(lTAzDest.isEmpty()) {
	            		Z_Team_Azione__c tAz = new Z_Team_Azione__c();
	            		tAz.Z_Progetto__c = cc.Z_Progetto__c;
	            		tAz.Z_Utente__c = IDftc;
	            		tAz.Z_Ruolo_Venditore__c = Cost.TEAM_AZIONE_TEAM;
	            		insert tAz; 
	            		numTAz++;    
                	}           	
                }               
            }	
        }
	
		// Totalizzo
		totNumCC += numCC;
		totNumTAz += numTAz;		
    }

    global void finish(Database.BatchableContext info){
    
        // Recupero i dati del batch
        AsyncApexJob a = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email
                          FROM AsyncApexJob WHERE Id = :info.getJobId()];

        // Invio una email di conferma a chi ha eseguito l'aggiornamento SOLO se il numero dei Batch eseguiti è > 0
        if(a.TotalJobItems > 0 && (totNumCC > 0 || totNumTAz > 0)) {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            //email = 'alberto.franzini@bticino.it';
            //String[] toAddresses = new String[] {a.CreatedBy.Email, email};             
            String[] toAddresses = new String[] {a.CreatedBy.Email};       
            mail.setToAddresses(toAddresses);
            //mail.setReplyTo(email);
            mail.setSenderDisplayName('Batch Processing CLIENTI COINVOLTI');
            mail.setSubject('GESTIONE PARCO - esecuzione Batch: ' + a.Status);
            mail.setPlainTextBody('Aggiornamento Parco Clienti: il Batch Apex dei Clienti Coinvolti/Team Azione ha processato ' + a.TotalJobItems + ' batches con '+ a.NumberOfErrors + ' errori. '+
                                  'Sono stati aggiornati '+totNumCC+' Venditori Associati e/o Titolari dei Clienti Coinvolti: ' + lAccName + ' nei Progetti in cui questi erano presenti e '+totNumTAz+' di corrispondenti Team Azione.');       
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
        
        // Abbasso il flag che indica che questo batch sui Cl. Coinv. è terminato
        gpc = new Z_GestioneParcoClienti_BATCH__c();
                                       			  			  
        gpc = [select Id, Z_UserId__c, Z_flag_Aggiornam_Cli_Nom_ATTIVO__c, Z_flag_Batch_PRG_CC_ATTIVO__c, Z_flag_Batch_PRG_TAz_ATTIVO__c 
			   from Z_GestioneParcoClienti_BATCH__c 
   			   where Z_UserId__c = :UserInfo.getUserId()];
        gpc.Z_flag_Batch_PRG_CC_ATTIVO__c = FALSE;	
        update gpc;	         
    }
    
}