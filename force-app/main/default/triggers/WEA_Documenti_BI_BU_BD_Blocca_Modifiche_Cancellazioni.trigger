/* Trigger che impedisce la modifica o cancellazione di un Documento WEA da parte di un
 * utente di profilo Z_AMM_LOG che non sia CLE, altrimenti solo gli AMM possono farlo.
 * In caso di utente con ruolo SEG possono cancellare/modificare solo quelli inseriti da loro */
trigger WEA_Documenti_BI_BU_BD_Blocca_Modifiche_Cancellazioni on Z_WEA_Documenti__c (before insert,before update,before delete) {

    if ( TriggerUtilities.isDisableForUser() == false ) {
       
        Z_WEA_Documenti__c docWEA = Trigger.isDelete ? Trigger.Old[0] : Trigger.New[0];    
     	String uR = [Select Id, Name From UserRole Where Id = :UserInfo.getUserRoleId()].Name;
        User us = [Select Id, Name, Z_region_Utente__c, Alias, Profile.Name From User Where Id = :UserInfo.GetUserId()];
        // Ricavo gli utenti abilitati 
        //User uCLE = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTECLE];
        //User uCLEx = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTECLEX];
        //User uGDP = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTEGDP];
        //User uGDPe = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTEGDPE];
        //User uSabri = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTESABRI];
        //User uAMM = [Select Id, Name, Z_region_Utente__c, Alias, Profile.Name From User Where Profile.Name = :Cost.Profile_Name_Amm];

        /* Utente DCIMSE
        String profIdMSE = [Select Id From Profile Where Name = :Cost.DCI_MSE_PROFILE_NAME].Id;
        List<User> luMSE = new List<User>();
        luMSE = [Select Id, Name From User Where profileId = :profIdMSE];
        Boolean isUteMSE = false;
        if(!luMSE.isEmpty()) {
            for(User u : luMSE) {
                if(UserInfo.getUserId()==u.Id)    isUteMSE = true; 
            }
        }
        
        // Utente STCBOWEA
        String profId = [Select Id From Profile Where Name = :Cost.STC_BO_WEA_PROFILE_NAME].Id;
        List<User> luSTCBOWEA = new List<User>();
        luSTCBOWEA = [Select Id, Name From User Where profileId = :profId];
        Boolean isUteSTCBOWEA = false;
        if(!luSTCBOWEA.isEmpty()) {
            for(User u : luSTCBOWEA) {
                if(UserInfo.getUserId()==u.Id)    isUteSTCBOWEA = true; 
            }
        } */

        // Utente SEGRETARIA
        Boolean isUteSEGR = false;
        if(uR.startsWith('SEG-')){
            isUteSEGR = true;
        }
        
        // Recupero eventuale Processo di Approvazione per l'Account in questione
        List<ProcessInstance> lpi = [SELECT CreatedDate, TargetObject.Name, CreatedById, CreatedBy.Name
                                     FROM ProcessInstance 
                                     WHERE TargetObject.Id=:docWEA.Account__c and TargetObject.Type='Account' and Status='Pending'
                                     ORDER BY createdBy.Name,CreatedDate];
        
        // Per gli UTENTI NON ABILITATI
        // UserInfo.getUserId() != uAMM.Id - uR != Cost.RUOLO_DSI
        userPermission__c upcs = userPermission__c.getInstance();
        if(!upcs.AbilitaDocWea__c && us.Profile.Name != Cost.Profile_Name_Amm && !isUteSEGR  ) {
        //if(us.Profile.Name != Cost.Profile_Name_Amm && UserInfo.getUserId() != uCLE.Id && UserInfo.getUserId() != uCLEx.Id && UserInfo.getUserId() != uGDPe.Id
        //   && UserInfo.getUserId() != uGDP.Id && UserInfo.getUserId() != uSabri.Id && !isUteMSE && !isUteSEGR && !isUteSTCBOWEA) {                   
            // Se l'Account è IN PROCESSO DI APPROVAZIONE
            if(!lpi.isEmpty()) { docWEA.addError('ATTENZIONE: impossibile eseguire il salvataggio perché il cliente è bloccato in un processo di approvazione!') ;} /*else {
                // Se l'Account è in ANAGRAFICA BASE gli utenti non abilitati non vedono l'elenco correlato
            }*/
        } else {
            // Per gli UTENTI ABILITATI - tranne AMM
            //if(uR != Cost.RUOLO_DSI) {
            //User u = [Select Id, Name, Z_region_Utente__c, Alias, Profile.Name From User Where Id = :UserInfo.GetUserId()];
            if(us.Profile.Name != Cost.Profile_Name_Amm) {
            
                // In ANAGRAFICA BASE gli utenti abilitati NON potranno mai MODIFICARE o CANCELLARE qualsiasi record
                if(lpi.isEmpty()) {
                    if(trigger.isDelete || trigger.isUpdate) { docWEA.addError('ATTENZIONE: Non avete i privilegi per Modificare/Cancellare il Documento!');}
                    // In ANAGRAFICA BASE solo GDPE può INSERIRE dei records e SOLO per documenti di tipo 'Evidenza Controllo SOX'
                    // prendendo l'ID o gli ID più recente/i processato/i
                    Account acc = [Select Id, RecordTypeId From Account Where Id = :docWEA.Account__c];
                    String recType = [Select Id, Name From RecordType Where Id = :acc.RecordTypeId].Name;
                    if(trigger.isInsert) {

                        //BICSWT-702
                        if(trigger.isBefore && docWEA.Z_Utente_Inseritore__c==null){ docWEA.Z_Utente_Inseritore__c = UserInfo.getFirstName()+' '+UserInfo.getLastName(); }
                        // Al primo step (cioé prima dell'Invio in Approvazione) in ANAGRAFICA WEA solo SEG e Utenti STCBOWEA 
                        // e GDPE potranno INS i Documenti Wea
                        if(recType == 'Anagrafica Base') {
                        	if(!upcs.AbilitaDOCWEA_ESTERO__c) {
                            //if(UserInfo.getUserId() != uGDPe.Id) {
                                docWEA.addError('ATTENZIONE-1: Non avete i privilegi per Inserire il Documento!');
                            } else {
                                if(docWEA.Z_Tipo_Documenti__c != 'Evidenza Controllo SOX' && docWEA.Z_Tipo_Documenti__c != 'Altro' ) {docWEA.addError('ATTENZIONE-2: potete Inserire solo Documenti del Tipo EVIDENZA CONTROLLO SOX o di tipo ALTRO!');}
                            }  
                        } else if(recType == 'Anagrafica WEA') {
                        	if(!isUteSEGR && !upcs.AbilitaDocWea__c)  {
                            //if(!isUteSTCBOWEA && !isUteSEGR && UserInfo.getUserId() != uGDPe.Id && UserInfo.getUserId() != uSabri.Id) {
                                docWEA.addError('ATTENZIONE-3: Non avete i privilegi per Inserire il Documento!');
                            }
                        } else { docWEA.addError('ATTENZIONE-4: Non avete i privilegi per Inserire il Documento!'); }
                    }
                } else {
                
                    // In INSERT verifico che il PROCESSO DI APPROVAZIONE 'PENDENTE' sia il proprio, in UPD/DEL agisce già il controllo di sistema
                    if(trigger.isInsert) {
                        List<ProcessInstanceWorkitem> lpiW = new List<ProcessInstanceWorkitem>();
                        for(ProcessInstance pi : lpi) {
                            lpiW = [Select ProcessInstanceId, OriginalActorId, CreatedById, ActorId 
                                    From ProcessInstanceWorkitem 
                                    Where ProcessInstanceId = :pi.Id and ActorId = :UserInfo.getUserId()];
                        }
                         
                        if(lpiW.isEmpty()) {
                            docWEA.addError('ATTENZIONE: impossibile eseguire il salvataggio perché il cliente è bloccato in un processo di approvazione!');
                        }

                        //BICSWT-702
                        if(trigger.isBefore && docWEA.Z_Utente_Inseritore__c==null){ docWEA.Z_Utente_Inseritore__c = UserInfo.getName(); }
                    }


                    // In ANAGRAFICA WEA gli utenti abilitati potranno MODIFICARE solo I PROPRI RECORD ma NON CANCELLARLI
                    if(trigger.isDelete || (trigger.isUpdate && docWEA.CreatedById != UserInfo.GetUserId())) {
                        docWEA.addError('ATTENZIONE: Non avete i privilegi per Cancellare il Documento, né potete Modificarlo se non vi appartiene!');
                    } else {
                        // Se l'utente è SEGRETARIA o STC_BO_WEA ha le scelte di Tipo Doc e Utente obbligatorie
                        // ????? if((trigger.isInsert || trigger.isUpdate) && (isUteSEGR || isUteSTCBOWEA)) {
                        if((trigger.isInsert || trigger.isUpdate) && (isUteSEGR || !upcs.AbilitaDocWea__c)) {	
                            if(docWea.Z_Tipo_Documenti__c != Cost.DOCWEA_CARTA_INTESTATA) {
                                docWea.Z_Tipo_Documenti__c = Cost.DOCWEA_CARTA_INTESTATA;
                                docWEA.addError('ATTENZIONE: non potete selezionare un Tipo Documento diverso da Pdf Carta Intestata!');
                            } else if(docWea.Z_Utente_Inseritore__c != UserInfo.getName()) {
                                docWea.Z_Utente_Inseritore__c = UserInfo.getName();
                                docWEA.addError('ATTENZIONE: non potete selezionare un Utente diverso da '+UserInfo.GetName()+'!');               
                            }
                        }
                    } 
                }
            }  
        }

        // Se Account in WEA ma NON IN APPROVAZIONE: Condizioni di blocco - utente diverso da BTCLE e DSI
        /*String profId = [Select Id From Profile Where Name = :Cost.STC_BO_WEA_PROFILE_NAME].Id;
        List<User> luSTCBOWEA = new List<User>();
        luSTCBOWEA = [Select Id, Name From User Where profileId = :profId];
        Boolean isUteSTCBOWEA = false;
        if(!luSTCBOWEA.isEmpty()) {
            for(User u : luSTCBOWEA) {
                if(UserInfo.getUserId()==u.Id)    isUteSTCBOWEA = true; 
            }
        }
        if(uR != Cost.RUOLO_DSI && UserInfo.getUserId() != uCLE.Id && UserInfo.getUserId() != uCLEx.Id && UserInfo.getUserId() != uGDP.Id 
           && UserInfo.getUserId() != uGDPe.Id && !isUteSTCBOWEA && UserInfo.getUserId() != uSabri.Id && !isUteMSE) {
            if(uR.startsWith('SEG-') && docWEA.CreatedById != UserInfo.GetUserId()) {
                docWEA.addError( 'Attenzione: Non avete i privilegi per Modificare o Cancellare Documenti WEA e loro specifiche che non siano stati inseriti da voi!');                             
            }
            else
                docWEA.addError( 'Attenzione: Non avete i privilegi per Modificare o Cancellare Documenti WEA e loro specifiche!');             
        }*/

    }
}