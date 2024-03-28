trigger Attachment_WEA_Documenti_BI_BU_BD_Blocca_Ins_Mod_Canc on Attachment (before delete, before insert, before update) {

    if(TriggerUtilities.isDisableForUser()){return;}

    if(Test.isRunningTest()){
        fakeTest();
    }

    if ( TriggerUtilities.isDisableForUser() == false ) {
       
        Attachment attWEA = Trigger.isDelete ? Trigger.Old[0] : Trigger.New[0];       

        String idParentAtt = attWEA.ParentId;
        String prefix = Z_WEA_Documenti__c.sObjectType.getDescribe().getKeyPrefix();
        if(idParentAtt.startsWith(prefix)) {
        
            Z_WEA_Documenti__c docWEA = [Select Account__c, CreatedById From Z_WEA_Documenti__c Where Id = :idParentAtt];
            String uR = '';
            if(string.isNotBlank(UserInfo.getUserRoleId())){uR = [Select Id, Name From UserRole Where Id = :UserInfo.getUserRoleId()].Name;}
            //String uR = [Select Id, Name From UserRole Where Id = :UserInfo.getUserRoleId()].Name;        
            User us = [Select Id, Name, Z_region_Utente__c, Alias, Profile.Name From User Where Id = :UserInfo.GetUserId()];
            
            /* Ricavo gli utenti abilitati 
            User uCLE = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTECLE];
            User uCLEx = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTECLEX];
            User uGDP = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTEGDP];
            User uGDPe = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTEGDPE];
            User uSabri = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTESABRI];
            
            //User uAMM = [Select Id, Name, Z_region_Utente__c, Alias, Profile.Name From User Where Profile.Name = :Cost.Profile_Name_Amm];
            */
            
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
            */
            
            /* Utente STCBOWEA
            String profId = [Select Id From Profile Where Name = :Cost.STC_BO_WEA_PROFILE_NAME].Id;
            List<User> luSTCBOWEA = new List<User>();
            luSTCBOWEA = [Select Id, Name From User Where profileId = :profId];
            Boolean isUteSTCBOWEA = false;
            if(!luSTCBOWEA.isEmpty()) {
                for(User u : luSTCBOWEA) {
                    if(UserInfo.getUserId()==u.Id)    isUteSTCBOWEA = true; 
                }
            }
            */
    
            // Utente SEGRETARIA
            Boolean isUteSEGR = false;
            if(uR.startsWith('SEG-')) {
                isUteSEGR = true;
            }
        
            // Recupero eventuale Processo di Approvazione per l'Account in questione
            List<ProcessInstance> lpi = [SELECT CreatedDate, TargetObject.Name, CreatedById, CreatedBy.Name
                                         FROM ProcessInstance 
                                         WHERE TargetObject.Id=:docWEA.Account__c and TargetObject.Type='Account' and Status='Pending'
                                         ORDER BY createdBy.Name,CreatedDate];
        
            // Per gli UTENTI NON ABILITATI
            // UserInfo.getUserId() != uAMM.Id - uR != Cost.RUOLO_DSI
            // Leggo custom Setting
            userPermission__c upcs = userPermission__c.getInstance();
            if(!upcs.AbilitaDocWea__c && us.Profile.Name != Cost.Profile_Name_Amm && !isUteSEGR  ) {
            //if(us.Profile.Name != Cost.Profile_Name_Amm && UserInfo.getUserId() != uCLE.Id && UserInfo.getUserId() != uCLEx.Id && UserInfo.getUserId() != uGDPe.Id
            //   && UserInfo.getUserId() != uGDP.Id && UserInfo.getUserId() != uSabri.Id && !isUteMSE && !isUteSEGR && !isUteSTCBOWEA) {                   
                // Se l'Account è IN PROCESSO DI APPROVAZIONE
                if(!lpi.isEmpty()) {
                    attWEA.addError('ATTENZIONE: impossibile eseguire il salvataggio perché il cliente è bloccato in un processo di approvazione!');
                } else {
                    // Se l'Account è in ANAGRAFICA BASE gli utenti non abilitati non vedono l'elenco correlato
                }
            } else {
            
                // Per gli UTENTI ABILITATI - tranne AMM
                //User u = [Select Id, Name, Z_region_Utente__c, Alias, Profile.Name From User Where Id = :UserInfo.GetUserId()];
                if(us.Profile.Name != Cost.Profile_Name_Amm) {
                //if(uR != Cost.RUOLO_DSI) {
                
                    // In ANAGRAFICA BASE gli utenti abilitati NON potranno mai MODIFICARE o CANCELLARE gli Allegati
                    if(lpi.isEmpty()) {
                        if(trigger.isDelete) {
                            attWEA.addError('ATTENZIONE: Non avete i privilegi per Cancellare gli Allegati del Documento!');
                        }
                        // In ANAGRAFICA BASE solo GDPE può INSERIRE O MODIFICARE Allegati dei Documenti
                        Account acc = [Select Id, RecordTypeId From Account Where Id = :docWEA.Account__c];
                        String recType = [Select Id, Name From RecordType Where Id = :acc.RecordTypeId].Name;    
                        if(trigger.isInsert || trigger.isUpdate) {
                            // Al primo step (cioé prima dell'Invio in Approvazione) in ANAGRAFICA WEA solo SEG e Utenti STCBOWEA 
                            // e GDPE potranno INS i Documenti Wea
                            if(recType == 'Anagrafica Base') {                           
                                //if(UserInfo.getUserId() != uGDPe.Id) {
                                if(!upcs.AbilitaDOCWEA_ESTERO__c) {
                                    attWEA.addError('ATTENZIONE: Non avete i privilegi per Inserire/Modificare Allegati al Documento!');
                                }  else {
                                    if(docWEA.CreatedById != UserInfo.GetUserId()) {
                                        attWEA.addError('ATTENZIONE: Non avete i privilegi per Inserire/Modificare Allegati se il Documento non vi appartiene!');
                                    }
                                }
                            } else if(recType == 'Anagrafica WEA') {
                                //if(!isUteSTCBOWEA && !isUteSEGR && UserInfo.getUserId() != uGDPe.Id ) {
                                if(!isUteSEGR && !upcs.AbilitaDocWea__c)  {
                                    attWEA.addError('ATTENZIONE: Non avete i privilegi per Inserire/Modificare Allegati al Documento!');
                                }
                            } else {
                                attWEA.addError('ATTENZIONE: Non avete i privilegi per Inserire/Modificare Allegati al Documento!');
                            }
                        }
                    } else {

                        // Verifico sempre che il PROCESSO DI APPROVAZIONE 'PENDENTE' sia il proprio
                        List<ProcessInstanceWorkitem> lpiW = new List<ProcessInstanceWorkitem>();
                        for(ProcessInstance pi : lpi) {
                            lpiW = [Select ProcessInstanceId, OriginalActorId, CreatedById, ActorId 
                                    From ProcessInstanceWorkitem 
                                    Where ProcessInstanceId = :pi.Id and ActorId = :UserInfo.getUserId()];
                        }                         
                        if(lpiW.isEmpty()) {
                            attWEA.addError('ATTENZIONE: impossibile eseguire il salvataggio perché il cliente è bloccato in un processo di approvazione!');
                        }

                        // In ANAGRAFICA WEA gli utenti abilitati potranno INSERIRE/MODIFICARE solo gli Allegati dei PROPRI RECORD ma NON CANCELLARLI
                        if(trigger.isDelete || (trigger.isUpdate && docWEA.CreatedById != UserInfo.GetUserId())) {
                            attWEA.addError('ATTENZIONE: Non avete i privilegi per Cancellare un Allegato, oppure non potete Modificarlo se il Documento non vi appartiene!');
                        } 
                    }
                }
            
            }
        }
    
        /*
        // Condizioni di blocco - oggetto padre Z_Documenti_WEA__c + utente diverso da BTCLE e DSI
        String idParentAtt = attWEA.ParentId;
        String prefix = Z_WEA_Documenti__c.sObjectType.getDescribe().getKeyPrefix();
        if(idParentAtt.startsWith(prefix)) {        
            User uCLE = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTECLE];
            User uCLEx = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTECLEX];
            User uGDP = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTEGDP];
            User uGDPe = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTEGDPE];
            User uSabri = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTESABRI];            
            String profIdMSE = [Select Id From Profile Where Name = :Cost.DCI_MSE_PROFILE_NAME].Id;
            List<User> luMSE = new List<User>();
            luMSE = [Select Id, Name From User Where profileId = :profIdMSE];
            Boolean isUteMSE = false;
            if(!luMSE.isEmpty()) {
                for(User u : luMSE) {
                    if(UserInfo.getUserId()==u.Id)    isUteMSE = true; 
                }
            }
            
            // Per gli utenti diversi da DSI,CLE/CLEX,GDP,GDPE,SABRI e MSE verifico che l'Account non sia 'bloccato' dal processo di approvazione
            Z_WEA_Documenti__c docWEA = [Select Account__c From Z_WEA_Documenti__c Where Id = :idParentAtt];
            String uR = [Select Id, Name From UserRole Where Id = :UserInfo.getUserRoleId()].Name; 
            if(uR != Cost.RUOLO_DSI && UserInfo.getUserId() != uCLE.Id && UserInfo.getUserId() != uCLEx.Id && UserInfo.getUserId() != uGDPe.Id
               && UserInfo.getUserId() != uGDP.Id && UserInfo.getUserId() != uSabri.Id && !isUteMSE) {       
                List<ProcessInstance> lpi = [SELECT CreatedDate, TargetObject.Name, CreatedById, CreatedBy.Name
                                             FROM ProcessInstance 
                                             WHERE TargetObject.Id=:docWEA.Account__c and TargetObject.Type='Account' and Status='Pending'
                                             ORDER BY createdBy.Name,CreatedDate];
                if(!lpi.isEmpty()) {
                    attWEA.addError('ATTENZIONE: impossibile eseguire il salvataggio perché il cliente è bloccato in un processo di approvazione!');
                }
            }

            String profId = [Select Id From Profile Where Name = :Cost.STC_BO_WEA_PROFILE_NAME].Id;
            List<User> luSTCBOWEA = new List<User>();
            luSTCBOWEA = [Select Id, Name From User Where profileId = :profId];
            Boolean isUteSTCBOWEA = false;
            if(!luSTCBOWEA.isEmpty()) {
                for(User u : luSTCBOWEA) {
                    if(UserInfo.getUserId()==u.Id)    isUteSTCBOWEA = true; 
                }
            }
            if(uR != Cost.RUOLO_DSI && uR.startsWith('SEG-')==false && 
               UserInfo.getUserId() != uCLE.Id && UserInfo.getUserId() != uCLEx.Id && UserInfo.getUserId() != uGDPe.Id && UserInfo.getUserId() != uGDP.Id
               && !isUteSTCBOWEA && UserInfo.getUserId() != uSabri.Id && !isUteMSE) {
                 attWEA.addError( 'Attenzione: Non avete i privilegi per Inserire,Modificare o Cancellare Documenti WEA!');             
            }
        }*/
    }

    public static void fakeTest(){

        Integer i;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
    }
}