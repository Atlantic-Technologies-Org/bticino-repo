public class Allega_Documenti_WEA {

    public String                    idAccount {get;set;}
    public String                    errorTitle {get;set;}
    public String                    errorMessage {get;set;}
    public String                    errorSeverity {get;set;}
    public Boolean                   isError {get;set;}
    public Boolean                   isErroChoose {get;set;}
    public Boolean                   disattiva {get;set;}
    public Z_WEA_Documenti__c        docWea {get;set;}
    public Account                   accOrig {get;set;}
    public String                            dmOrig {get;set;}
    public String                            mfOrig {get;set;}
    public String                            baOrig {get;set;}
    List<Z_Destinazioni_Merce__c>            ldm {get;set;}
    List<Z_Macrofamiglia_Fatturata__c>       lmf {get;set;}
    List<Z_Banca_Cliente_Fatturabile__c>     lba {get;set;} 
    List<Z_Destinazioni_Merce__c>            ldmProc {get;set;}
    List<Z_Macrofamiglia_Fatturata__c>       lmfProc {get;set;}
    List<Z_Banca_Cliente_Fatturabile__c>     lbaProc {get;set;}

    public Allega_Documenti_WEA (ApexPages.StandardController stdController)
    {
        idAccount = ApexPages.currentPage().getParameters().get('id');
        accOrig = [Select Id, Name From Account Where Id = :idAccount];
        ldm = new List<Z_Destinazioni_Merce__c>();
        lmf = new List<Z_Macrofamiglia_Fatturata__c>();
        lba = new List<Z_Banca_Cliente_Fatturabile__c>();
        
        ldmProc = new List<Z_Destinazioni_Merce__c>();
        lmfProc = new List<Z_Macrofamiglia_Fatturata__c>();
        lbaProc = new List<Z_Banca_Cliente_Fatturabile__c>();
        
        docWea = new Z_WEA_Documenti__c();
        isError = false;
        errorTitle = 'ATTENZIONE';
        errorMessage = '';
        startIns();
    }

     public PageReference startIns() {
     
        // Recupero l'ID DM, ID MT e ID BA
        Integer cont = 0;
        Integer contMF = 0;
        Integer contBA = 0;
        String destM;
        String macroF;
        String bancaCF;       
        ldm = [Select Id, Name, Z_Stato_DestMerce__c, LastModifiedDate From Z_Destinazioni_Merce__c Where Account__c = :idAccount];  
        lmf = [Select Id, Name, Z_Stato_MacroFam__c, LastModifiedDate From Z_Macrofamiglia_Fatturata__c Where Z_Account__c = :idAccount]; 
        lba = [Select Id, Z_ID_BA__c, Z_Stato_Banca__c, LastModifiedDate From Z_Banca_Cliente_Fatturabile__c Where Z_Account__c = :idAccount];       
        if(!ldm.isEmpty()) {
            for(Z_Destinazioni_Merce__c dm : ldm) {
                if(dm.Z_Stato_DestMerce__c == false) {
                    cont++;
                    //destM = dm.Name;
                    //dmOrig = dm;                    
                    if(destM != null) {
                        destM += dm.Name +';';
                    } else {
                        destM = dm.Name +';';
                    }                    
                }
            }
            if(cont > 0) {
                destM = destM.subString(0,destM.length() - 1); 
                dmOrig = destM;
            } else {
                // Ricavo le destMerce esistenti e già processate
                ldmProc = [Select Id, Name, Z_Stato_DestMerce__c, LastModifiedDate From Z_Destinazioni_Merce__c 
                           Where Account__c = :idAccount Order By LastModifiedDate DESC];
            }           
        }
        if(!lmf.isEmpty()) {
            for(Z_Macrofamiglia_Fatturata__c mf : lmf) {
                if(mf.Z_Stato_MacroFam__c == false) {
                    contMF++;
                    if(macroF != null) {
                        macroF += mf.Name +';';
                    } else {
                        macroF = mf.Name +';';
                    }
                }
            }
            if(contMF > 0) {
                macroF = macroF.subString(0,macroF.length() - 1); 
                mfOrig = macroF;
            } else {
                // Ricavo le macroFam esistenti e già processate
                lmfProc = [Select Id, Name, Z_Stato_MacroFam__c, LastModifiedDate From Z_Macrofamiglia_Fatturata__c 
                           Where Z_Account__c = :idAccount Order By LastModifiedDate DESC];
            }     
        }
        if(!lba.isEmpty()) {
            for(Z_Banca_Cliente_Fatturabile__c ba : lba) {
                if(ba.Z_Stato_Banca__c == false) {
                    contBA++;
                    //bancaCF = ba.Z_ID_BA__c;
                    //baOrig = ba;
                    if(bancaCF != null) {
                        bancaCF += ba.Z_ID_BA__c +';';
                    } else {
                        bancaCF = ba.Z_ID_BA__c +';';
                    }
                }
            }
            if(contBA > 0) {
                bancaCF = bancaCF.subString(0,bancaCF.length() - 1); 
                baOrig = bancaCF;
            } else {
                // Ricavo le banche esistenti e già processate
                lbaProc = [Select Id, Name, Z_ID_BA__c, Z_Stato_Banca__c, LastModifiedDate From Z_Banca_Cliente_Fatturabile__c 
                           Where Z_Account__c = :idAccount Order By LastModifiedDate DESC];
            }          
        }
        
        // Se non esistono DM, MF e BA da processare...
        if(cont == 0 && contMF == 0 && contBA == 0) {
        
            // Solo GDPE (e DSI) può inserire anche se tutto processato perché in Anagrafica Base
            //26/06/2018:ABorsani:rimosso campo Z_Region_Utente__c in quanto non usato CRM-1073: nuova org vendita
            User us = [Select Id, Name, Alias, Profile.Name
            			From User
            			Where Id = :UserInfo.GetUserId()];
            			
            String uR = [Select Id, Name
            			From UserRole
            			Where Id = :UserInfo.getUserRoleId()].Name;
            			
            User uGDPe = [Select Id, Name
            				From User
            				Where alias = :Cost.DOCWEA_ALIAS_UTEGDPE];
            				
            //uR != Cost.RUOLO_DSI
            if(us.Profile.Name != Cost.Profile_Name_Amm && UserInfo.getUserId() != uGDPe.Id) {     
                SystemMessage.messageWarning('Impossibile inserire un documento perché non esiste una Destinazione Merce, una Banca o una Macrofamiglia Trattata non processate a cui associarlo!');
                isError = true;
                return null;
            } else {
            
                // ... se non c'é nulla di DM, MF e BA già processate nemmeno GDPE può inserire Documenti...
                if(ldmProc.isEmpty() && lmfProc.isEmpty() && lbaProc.isEmpty()) {
                    SystemMessage.messageWarning('Impossibile inserire un documento perché non esiste una Destinazione Merce, una Banca o una Macrofamiglia Trattata processate a cui associarlo!');
                    isError = true;
                    return null;
                } else {

                    // ... altrimenti recupero gli DM, MF e BA processati per ultimi e prendo il/i più recente/i
                    DateTime dtdmProc;
                    String dmName;
                    Boolean dmIsLast = false;
                    if(!ldmProc.isEmpty()) {
                        dtdmProc = ldmProc.get(0).LastModifiedDate; 
                        dmName = ldmProc.get(0).Name;  
                    }
                    DateTime dtmfProc;
                    String mfName;
                    Boolean mfIsLast = false;
                    if(!lmfProc.isEmpty()) {
                        dtmfProc = lmfProc.get(0).LastModifiedDate;  
                        mfName = lmfProc.get(0).Name;   
                    }
                    DateTime dtbaProc;
                    String baName;
                    Boolean baIsLast = false;
                    if(!lbaProc.isEmpty()) {
                        dtbaProc = lbaProc.get(0).LastModifiedDate;
                        baName = lbaProc.get(0).Z_ID_BA__c;    
                    }
                    if(dtdmProc != null && dtmfProc != null && dtbaProc != null) {
                        if(dtdmProc > dtmfProc) {
                            if(dtdmProc > dtbaProc) {
                                dmIsLast = true;
                            } else {
                                baIsLast = true;
                            }
                        } else if(dtdmProc < dtmfProc) {
                            if(dtmfProc > dtbaProc) {
                                mfIsLast = true;
                            } else {
                                baIsLast = true;
                            }
                        } else if(dtdmProc == dtmfProc) {
                            if(dtdmProc > dtbaProc) {
                                mfIsLast = true;
                                dmIsLast = true;
                            } else if(dtdmProc < dtbaProc) {
                                baIsLast = true;
                            } else if(dtdmProc == dtbaProc) {
                                mfIsLast = true;
                                dmIsLast = true;
                                baIsLast = true;
                            }
                        }
                    } else if(dtdmProc != null && dtmfProc != null && dtbaProc == null) {
                        if(dtdmProc > dtmfProc) {
                            dmIsLast = true;
                        } else if(dtdmProc < dtmfProc) {
                            mfIsLast = true;    
                        } else {
                            dmIsLast = true;
                            mfIsLast = true;
                        }
                    } else if(dtmfProc != null && dtbaProc != null && dtmfProc == null) {
                        if(dtmfProc > dtbaProc ) {
                            mfIsLast = true;
                        } else if(dtmfProc < dtbaProc ) {
                            baIsLast = true;    
                        } else {
                            mfIsLast = true;
                            baIsLast = true;
                        }
                    } else if(dtdmProc != null && dtbaProc != null && dtmfProc == null) {
                        if(dtdmProc > dtbaProc ) {
                            dmIsLast = true;
                        } else if(dtdmProc < dtbaProc ) {
                            baIsLast = true;    
                        } else {
                            dmIsLast = true;
                            baIsLast = true;
                        }
                    } else if(dtdmProc != null && dtmfProc == null && dtbaProc == null ) {
                        dmIsLast = true;
                    } else if(dtdmProc == null && dtmfProc != null && dtbaProc == null ) {
                        mfIsLast = true;
                    } else if(dtdmProc == null && dtmfProc == null &&  dtbaProc != null) {
                        baIsLast = true;
                    }

                    // Forzo i valori processati più recenti recuperati di Account, DM, MF, BA
                    if(dmIsLast) {
                        docWea.Z_ID_DM__c = dmName;
                        dmOrig = dmName;
                    }
                    if(mfIsLast) {
                        docWea.Z_ID_MF__c = mfName;
                        mfOrig = mfName;
                    }
                    if(baIsLast) {
                        docWea.Z_ID_BA__c = baName;
                        baOrig = baName;
                    }
                    docWea.Account__c = idAccount;
                    
                }
            }
        /*} else if(cont > 1 || contBA > 1) {
            SystemMessage.messageWarning('Impossibile inserire un documento perché esiste più di una Destinazione Merce o più di una Banca non processate a cui associarlo!');
            isError = true;
            return null;*/
        } else {
            // Forzo i valori recuperati di Account, DM, MF, BA
            docWea.Z_ID_MF__c = macroF;
            docWea.Z_ID_DM__c = destM;
            docWea.Z_ID_BA__c = bancaCF;
            docWea.Account__c = idAccount;
            
            // Nel caso di utente con ruolo SEG o con profilo STO BO WEA forzo il tipo documento a Carta Intestata e l'utente
            String uR = [Select Id, Name From UserRole Where Id = :UserInfo.getUserRoleId()].Name;
            String uP = [Select Id, Name From Profile Where Id = :UserInfo.getProfileId()].Name;
            if(uR.startsWith('SEG-') || uP==Cost.STC_BO_WEA_PROFILE_NAME) {
                docWea.Z_Tipo_Documenti__c = Cost.DOCWEA_CARTA_INTESTATA;
                docWea.Z_Utente_Inseritore__c = UserInfo.getName();
            }

        }

        return null;
     }

    public PageReference save() {
    
        /*
        // Per gli utenti diversi da DSI e CLE/CLEX/GDPE verifico che l'Account non sia 'bloccato' dal processo di approvazione 
        User uCLE = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTECLE];
        User uCLEx = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTECLEX];
        User uGDP = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTEGDP];
        User uGDPe = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTEGDPE];
        User uSabri = [Select Id, Name From User Where alias = :Cost.DOCWEA_ALIAS_UTESABRI];        
        String uR = [Select Id, Name From UserRole Where Id = :UserInfo.getUserRoleId()].Name;
        String profIdMSE = [Select Id From Profile Where Name = :Cost.DCI_MSE_PROFILE_NAME].Id;
        List<User> luMSE = new List<User>();
        luMSE = [Select Id, Name From User Where profileId = :profIdMSE];
        Boolean isUteMSE = false;
        if(!luMSE.isEmpty()) {
            for(User u : luMSE) {
                if(UserInfo.getUserId()==u.Id)    isUteMSE = true; 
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
        Boolean isUteSEGR = false;
        if(uR.startsWith('SEG-')) {
            isUteSEGR = true;
        }
        
        List<ProcessInstance> lpi = [SELECT Id, CreatedDate, TargetObject.Name, CreatedById, CreatedBy.Name
                                     FROM ProcessInstance 
                                     WHERE TargetObject.Id=:idAccount and TargetObject.Type='Account' and Status='Pending'
                                     ORDER BY createdBy.Name,CreatedDate];
        
        if(uR != Cost.RUOLO_DSI && UserInfo.getUserId() != uCLE.Id && UserInfo.getUserId() != uCLEx.Id && UserInfo.getUserId() != uGDP.Id
           && UserInfo.getUserId() != uGDPe.Id && UserInfo.getUserId() != uSabri.Id && !isUteMSE && !isUteSTCBOWEA && !isUteSEGR) {                   
            if(!lpi.isEmpty()) {
                errorMessage = 'ATTENZIONE: impossibile eseguire il salvataggio perché il cliente è bloccato in un processo di approvazione!';
                errorTitle = 'Inserimento Documenti WEA';
                errorSeverity = 'warning';
                disattiva = true;           
                return null;                
            }
        } else {
        
            // Verifico che il processo sia quello dell'utente
            if(!lpi.isEmpty()) {
                List<ProcessInstanceWorkitem> lpiW = new List<ProcessInstanceWorkitem>();
                for(ProcessInstance pi : lpi) {
                    lpiW = [Select ProcessInstanceId, OriginalActorId, CreatedById, ActorId 
                            From ProcessInstanceWorkitem 
                            Where ProcessInstanceId = :pi.Id and ActorId = :UserInfo.getUserId()];
                }
                if(!lpiW.isEmpty()) {
                    errorMessage = 'ATTENZIONE: impossibile eseguire il salvataggio perché il cliente è bloccato in un processo di approvazione!';
                    errorTitle = 'Inserimento Documenti WEA';
                    errorSeverity = 'warning';
                    disattiva = true;           
                    return null;
                }
            }
        }
    
        // Verifico che l'utente SEG non abbia modificato il Tipo Documento e l'Utente impostati di default
        List<UserRole> lus = [Select Id From UserRole Where Name like 'SEG-%'];
        if(!lus.isEmpty()) {        
            List<User> lu = [Select Id From User Where Id = :UserInfo.GetUserId() and UserRoleId IN :lus];
            if(!lu.isEmpty()) {
                if(docWea.Z_Tipo_Documenti__c != Cost.DOCWEA_CARTA_INTESTATA) {
                    docWea.Z_Tipo_Documenti__c = Cost.DOCWEA_CARTA_INTESTATA;
                    errorMessage = 'ATTENZIONE: non potete selezionare un Tipo Documento diverso da Pdf Carta Intestata! Premere nuovamente SALVA per proseguire.';
                    errorTitle = 'Inserimento Documenti WEA';
                    errorSeverity = 'warning';
                    isErroChoose = true;           
                    return null;
                } else if(docWea.Z_Utente_Inseritore__c != UserInfo.getName()) {
                    docWea.Z_Utente_Inseritore__c = UserInfo.getName();
                    errorMessage = 'ATTENZIONE: non potete selezionare un Utente diverso da '+UserInfo.GetName()+'! Premere nuovamente SALVA per proseguire.';
                    errorTitle = 'Inserimento Documenti WEA';
                    errorSeverity = 'warning';
                    isErroChoose = true;           
                    return null;                
                }            
            }
        }
        */
        
        // Vedi TRIGGER WEA_Documenti_BI_BU_BD_Blocca_Modifiche_Cancellazioni per gestione errori
        // Salvo la 'testata'
        try {
            insert docWea;
        } catch(Exception e) {                      
            errorMessage = 'ERRORE in Inserimento Documenti WEA: '+e;
            errorTitle = 'Inserimento Documenti WEA';
            errorSeverity = 'warning';
            disattiva = true;           
            return null;            
        } 
    
        PageReference page = new PageReference('/'+docWea.Id);
        page.setRedirect(true);
        return page;
    }

    public PageReference cancel() {
        PageReference page = new PageReference('/'+idAccount);
        page.setRedirect(true);
        return page; 
    }
}