/* CLASSE BATCH utilizzata in Gestione Parco Utenti per aggiornare gli utenti che sono
 * Venditori Associati nel TEAM AZIONE dei PROGETTI ancora APERTI.
 */
global class BatchGestioneParco_PRGTeamAz implements Database.batchable<sObject>{ 

    public String               query;
    public String               email;
    public String               IDftc;
    public String               IDrm;
    public List<Account>        accSel{get; set;}
    public String               accName;
    public List<String>         lAccName;
    public String               accId;
    global Z_GestioneParcoClienti_BATCH__c gpc;
    
    global Database.QueryLocator start(Database.BatchableContext BC){

        gpc = new Z_GestioneParcoClienti_BATCH__c();
        List<Z_GestioneParcoClienti_BATCH__c> gpcBatchList = [select Id, Z_UserId__c, Z_flag_Aggiornam_Cli_Nom_ATTIVO__c, Z_flag_Batch_PRG_CC_ATTIVO__c, Z_flag_Batch_PRG_TAz_ATTIVO__c 
												  			  from Z_GestioneParcoClienti_BATCH__c 
                                       			  			  where Z_UserId__c = :UserInfo.getUserId()];
        if(!gpcBatchList.isEmpty()) {
            gpcBatchList[0].Z_flag_Batch_PRG_TAz_ATTIVO__c = true;
            update gpcBatchList[0]; 
        } else {       
            gpc.Z_flag_Batch_PRG_TAz_ATTIVO__c = true; 
            gpc.Z_UserId__c = UserInfo.getUserId();
            insert gpc;
        }

        // NON aggiorno il TITOLARE perché questa operazione sarà effettuata a parte su richiesta
        query = 'Select Id, IsDeleted, Z_Progetto__c, Z_Ruolo_Venditore__c, Z_Utente__c from Z_Team_Azione__c'+
                ' where Z_Ruolo_Venditore__c != '+'\''+Cost.TEAM_AZIONE_PLAYER+'\''+' and Z_Utente__c = '+'\''+IDrm+'\''+
                ' and Z_Progetto__r.Z_Stato_dell_Opportunit__c != '+'\''+Cost.PROGETTO_STATO_CHIUSO+'\'';       
        system.debug('ALB - query TA: '+query);
        return Database.getQueryLocator(query); 
    }

    global void execute(Database.BatchableContext BC, List<Z_Team_Azione__c> taList){
        
        // Ricavo i TEAM AZIONE dei progetti aperti in cui è presente il vecchio titolare e li aggiorno con il nuovo (tranne se è il Player)
        // ATTENZIONE: non dovrebbero essercene se il vecchio titolare è l'RM.
        List<Z_Team_Azione__c> taListUpd = new List<Z_Team_Azione__c>();

        // Occorre verificare se il venditore nuovo è già presente in Team Azione nel qual caso lo cancello
        List<Z_Team_Azione__c> taListDel = new List<Z_Team_Azione__c>(); 
        
        // Aggiorno i TEAM AZIONE
        if(!taList.isEmpty()) {       
            for(Z_Team_Azione__c ta : taList) {
            
                List<Z_Team_Azione__c> tazList = [select Id, Z_Progetto__c from Z_Team_Azione__c 
                                                  where Z_Progetto__c = :ta.Z_Progetto__c and Z_Utente__c = :IDftc];
                if(tazList.isEmpty()) {
                    ta.Z_Utente__c = IDftc;
                    taListUpd.add(ta);
                } else {
                    taListDel.add(ta);
                }
            }           
            update taListUpd;
            delete taListDel;
        }  
    }

    global void finish(Database.BatchableContext info){
    
        // Recupero i dati del batch
        AsyncApexJob a = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email
                          FROM AsyncApexJob WHERE Id = :info.getJobId()];
                                  
        // Invio una email di conferma a chi ha eseguito l'aggiornamento SOLO se il numero dei Batch è > 0
        if(a.TotalJobItems >0) {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {a.CreatedBy.Email, email};        
            mail.setToAddresses(toAddresses);
            //mail.setReplyTo(email);
            mail.setSenderDisplayName('Batch Processing TEAM AZIONE');
            mail.setSubject('Batch Processing TEAM AZIONE' + a.Status);
            mail.setPlainTextBody('Il Batch Apex del Team Azione ha processato ' + a.TotalJobItems + ' batches con '+ a.NumberOfErrors + ' errori. '+
                                  'Sono stati aggiornati i Venditori Associati nel Team Azione dei Progetti in cui i Clienti: ' + lAccName + '  sono presenti.');       
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        } 
        
        // Abbasso il flag che indica che questo batch sui TAz è terminato
        gpc = [select Id, Z_UserId__c , Z_flag_Aggiornam_Cli_Nom_ATTIVO__c, Z_flag_Batch_PRG_CC_ATTIVO__c, Z_flag_Batch_PRG_TAz_ATTIVO__c 
			   from Z_GestioneParcoClienti_BATCH__c 
   			   where Z_UserId__c = :UserInfo.getUserId()];
        gpc.Z_flag_Batch_PRG_TAz_ATTIVO__c = FALSE;	
        update gpc;

    }
    
}