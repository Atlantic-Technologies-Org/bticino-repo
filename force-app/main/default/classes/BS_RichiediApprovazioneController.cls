global class BS_RichiediApprovazioneController {

    public User currentUser;
    public Map<Id, UserRole> allRoles;
    public Map<Id,UserRole> roleResp;


    public BS_RichiediApprovazioneController(Id idUser){
        currentUser = [SELECT Id, Name, UserRoleId, Z_Coordinatore__c FROM User WHERE Id=:idUser];
        allRoles = new Map<Id, UserRole>([SELECT ParentRoleId, Name, Id, (SELECT Id, Name, UserRoleId, UserRole.Name FROM Users WHERE isActive=true) FROM UserRole]);
    }
    
    public void responsiblesHierarchy(){
        if(string.isNotBlank(currentUser.UserRoleId)){
            UserRole ruoloUtente = allRoles.get(currentUser.UserRoleId);
            if(ruoloUtente.ParentRoleId!=null){roleResp = loadParentsRole(allRoles.get(ruoloUtente.ParentRoleId));}
        }
    }
    
    Map<Id,UserRole> loadParentsRole(UserRole role){
    	Map<Id,UserRole> roleResp = (role.ParentRoleId==null? new Map<Id,UserRole>():loadParentsRole(allRoles.get(role.ParentRoleId)));							        
        roleResp.put(role.Id,role);return roleResp;
    }

    public Boolean haveResponsables(){return roleResp!=null;}

    public User getUserRespByRole(String idRole){
    	User retUs;  
        if(roleResp.containsKey(idRole)){try{retUs = roleResp.get(idRole).Users[0];}catch(Exception e){}}
		return retUs;
    }
    
    public User getUserRespByRole(String idRole, String idUser){
    	User retUs;
        if(roleResp.containsKey(idRole)){ Map<Id, User> mapUs = new Map<Id, User>(roleResp.get(idRole).Users);retUs = mapUs.get(idUser);}
        return retUs;
    }
    public User getUserByRole(String idRole){
    	User retUs;try{retUs = allRoles.get(idRole).Users[0];}catch(Exception e){}
        return retUs;
    }
    
    public User getUserByRoleAndId(String idRole, String idUser){
    	User retUs;if(allRoles.containsKey(idRole)){Map<Id, User> mapUs = new Map<Id, User>(allRoles.get(idRole).Users);retUs = mapUs.get(idUser);}return retUs;
    }

    public String getPrefixUserRoleName(String name){integer index=name.indexOf('-'); return index>0? name.substring(0,index): name;}

    public void setApprovers(Trattativa__c tratt, List<String> idUserApproverOrder,List<String> approverOrderRoleName, integer countApprovers){
		for(integer i=0;i<idUserApproverOrder.size();i++){
            if(i<5 || i<countApprovers){
                if(i==0){tratt.Approvatore_1__c = idUserApproverOrder.get(i);tratt.Ruolo_Approv1__c = approverOrderRoleName.get(i);}
                else if(i==1){tratt.Approvatore_2__c = idUserApproverOrder.get(i);tratt.Ruolo_Approv2__c = approverOrderRoleName.get(i);}
                else if(i==2){tratt.Approvatore_3__c = idUserApproverOrder.get(i);tratt.Ruolo_Approv3__c = approverOrderRoleName.get(i);}
                else if(i==3){tratt.Approvatore_4__c = idUserApproverOrder.get(i);tratt.Ruolo_Approv4__c = approverOrderRoleName.get(i);}
                else if(i==4){tratt.Approvatore_5__c = idUserApproverOrder.get(i);tratt.Ruolo_Approv5__c = approverOrderRoleName.get(i);}   
            } if(i==5 || i==countApprovers){break;}
        } 
    }

    @auraEnabled
    public static Trattativa__c getTrattativa(Id parameterId){
        return [SELECT Id,OwnerId,Name,Fase__c,NumeroRigheMDN__c,Tipo_Trattativa__c,Famiglia_Articolo__c
                ,Modalita_Recupero__c,RigheMDNScontoGG__c,Recupero_Stimato__c,Approvatore_MKO1__c,Approvatore_MKO2__c
                ,Approvatore_MKO3__c,Approvatore_MKO4__c,Approvatore_MKO5__c,Approvatore_MKO6__c,Approvatore_MKO7__c
                ,Approvatore_MKO8__c,Ruolo_Approv1__c,Ruolo_Approv2__c,Ruolo_Approv3__c,Ruolo_Approv4__c,Ruolo_Approv5__c
                ,Approvatore_1__c,Approvatore_2__c,Approvatore_3__c,Approvatore_4__c,Approvatore_5__c,ProdottiDisabilitati__c
                ,CampaignId__r.EndDate,CampaignId__c,CampaignId__r.IsActive,CampaignId__r.Status
                FROM Trattativa__c 
                WHERE Id=:parameterId];
    }

    @auraEnabled
    public static String approva(Trattativa__c tratt){
        String retVal = '';
        retVal= checkValidCampaign(tratt);
        if(retVal == '') {
            retVal = isValidForApproval(tratt);
        }
        system.debug('retVal 1 ' + retVal);

        if(retVal == ''){
            retVal = checkInvalidRigheMDN(tratt);
        }

        system.debug('retVal 2 ' + retVal);
        if(retVal == ''){
            Decimal valore = 0;
            for(Z_Righe_MDN__c row : [SELECT Id, Recupero_Stimato__c FROM Z_Righe_MDN__c WHERE Trattativa__c=:tratt.id]){
                valore+= row.Recupero_Stimato__c!=null?row.Recupero_Stimato__c:0 ;
            }
            //Decimal valore = tratt.Recupero_Stimato__c;

            List<Z_Soglia_Approvazione__c> soglieSuperate = getSoglieApprov(tratt, valore);
            system.debug('###MIRKOSIMONE::soglieSuperate::'+soglieSuperate);
            Map<String,String> 	mapApprovers = new Map<String,String>();        
            resetApprovatori(tratt);         
            checkHierchicalApprovers(tratt, soglieSuperate, mapApprovers);
            checkMKO(tratt, mapApprovers);             
            update tratt;
            Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            req.setObjectId(tratt.Id);
            if(!Test.isRunningTest()) {
                Approval.process(req);
            }
        }     
        return retVal;
    }
    
    public static String isValidForApproval(Trattativa__c tratt){
        String ret = '';   
        if(tratt.Fase__c != '02'){ //'09'
            if(tratt.NumeroRigheMDN__c >= 1){
                if(tratt.RigheMDNScontoGG__c == 0){
                    if(tratt.Recupero_Stimato__c <= 0 && tratt.Tipo_Trattativa__c != '11'){
                        ret = 'Non è possibile richiedere l\'approvazione di una trattativa con recupero NON positivo.';
                    }
                }
                else{
                    if(tratt.Tipo_Trattativa__c != '08' && tratt.Tipo_Trattativa__c != '11'  && tratt.Tipo_Trattativa__c != '01'){ /*BICSWITCHON - aggiunta oneshot*/
                        ret = 'Almeno una riga MDN non possiede lo sconto GG: contattare l\'amministratore di sistema';
                    }
                }
            }
            else{
                ret = 'Non è possibile richiedere l\'approvazione di una trattativa senza righe MDN.';
            } 
        }
        else{  ret = 'La trattativa è già stata sottoposta ad approvazione. Attendere l\'esito della richiesta da parte degli approvatori designati.'; }
        return ret;
    }
    
    public static String checkInvalidRigheMDN(Trattativa__c tratt){
        String ret = '';
        Boolean missCond = false;
        String righeMsg = '';
        String recupero = '';

        List<Z_Righe_MDN__c> listRighe = [SELECT id, Z_Prodotto__r.ProductCode,Recupero_Stimato__c,Z_Sconto_Base__c,Z_Sconto__c
                                          FROM Z_Righe_MDN__c
                                          WHERE Trattativa__c=:tratt.Id AND Recupero_Stimato__c<=0];
        
        List<AggregateResult> listDupl = [SELECT count(Id) tot, Z_Prodotto__c prdId, Z_Prodotto__r.ProductCode prdCode
                                          FROM Z_Righe_MDN__c
                                          WHERE Trattativa__c=:tratt.Id
                                          GROUP BY Z_Prodotto__c, Z_Prodotto__r.ProductCode
                                          HAVING count(Id)>1];
        
        List<AggregateResult> listQty  = [SELECT Z_Prodotto__c, Z_Prodotto__r.ProductCode prdCode
                                          FROM Z_Righe_MDN__c
                                          WHERE Trattativa__c=:tratt.Id
                                          AND Z_Quantit_Target__c=0
                                          GROUP BY Z_Prodotto__c, Z_Prodotto__r.ProductCode];

        for(Z_Righe_MDN__c myRiga: listRighe){if(myRiga.Z_Sconto_Base__c!=myRiga.Z_Sconto__c){recupero += (String.isNotBlank(recupero)? '<br/> ':'')+myRiga.Z_Prodotto__r.ProductCode; missCond = true;}  }
        if(missCond){righeMsg += (String.isNotBlank(recupero)?'<br/><b>Recuperi nulli o negativi:</b><br/>'+recupero:'');}
        
        if(tratt.Famiglia_Articolo__c=='Articolo'){
            String errMsgDupl = '';
            String errMsgQta = '';
            
            for(AggregateResult myAR:listDupl){errMsgDupl += (String.isNotBlank(errMsgDupl)? ' <br/> ':'')+(String) myAR.get('prdCode') + ' [qta='+ myAR.get('tot') +'] ';missCond = true; }
            errMsgDupl = String.isNotBlank(errMsgDupl)? '<br/><b>Articoli duplicati: </b><br/>'+errMsgDupl: '';
            righeMsg += (String.isNotBlank(errMsgDupl) && String.isNotBlank(righeMsg)?'<br/>':'')+(String.isNotBlank(errMsgDupl)?errMsgDupl:'');

            for(AggregateResult myAR: listQty){errMsgQta += (String.isNotBlank(errMsgQta)? '<br/>':'')+(String) myAR.get('prdCode');missCond = true;}            
            errMsgQta = String.isNotBlank(errMsgQta)? '<br/><b>Articoli con quantità nulla:</b><br/>'+errMsgQta: '';
            righeMsg += (String.isNotBlank(errMsgQta) && String.isNotBlank(righeMsg)?'<br/>':'')+ (String.isNotBlank(errMsgQta)?errMsgQta:'');            
        }

        if(missCond){ret = 'Non è possibile procedere con l\'invio in approvazione, per i seguenti motivi:<br/>'+righeMsg; }                  
        return ret;
    }
    
    public static List<Z_Soglia_Approvazione__c> getSoglieApprov(Trattativa__c tratt, decimal valore){
    	Id userRoleId = UserInfo.getUserRoleId();
		Id userId = UserInfo.getUserId();
        Map<Id, Z_Soglia_Approvazione__c> mapSoglie = new Map<Id, Z_Soglia_Approvazione__c>();

	    List<Z_Soglia_Approvazione__c> listSoglie = [SELECT Z_Valore_dal__c, Z_Valore_al__c, Z_Utente_MKO__c, Z_MDN__c,
                                                        Z_Id_Ruolo__c,Z_Solo_Responsabili__c, Z_UtenteRich__c, Z_Id_Ruolo_Rich__c
                                                        FROM Z_Soglia_Approvazione__c
                                                        WHERE Z_Valore_dal__c<:valore 
                                                        AND Z_MDN__c=:tratt.Tipo_Trattativa__c
                                                        AND (
                                                            Z_Id_Ruolo_Rich__c = null
                                                            OR (Z_Id_Ruolo_Rich__c= :userRoleId and Z_UtenteRich__c=null)
                                                            OR (Z_Id_Ruolo_Rich__c= :userRoleId and Z_UtenteRich__c=:userId)
                                                        )
                                                        ORDER BY Z_Valore_dal__c,Z_Id_Ruolo_Rich__c NULLS LAST,Z_UtenteRich__c NULLS LAST];
        mapSoglie.putAll(listSoglie);
        system.debug('listSoglie ' + listSoglie);
        return mapSoglie.values();
    }

    public static void resetApprovatori(Trattativa__c tratt){
        
        tratt.Approvatore_MKO1__c = null;
        tratt.Approvatore_MKO2__c = null;
        tratt.Approvatore_MKO3__c = null;
        tratt.Approvatore_MKO4__c = null;
        tratt.Approvatore_MKO5__c = null;
        tratt.Approvatore_MKO6__c = null;
        tratt.Approvatore_MKO7__c = null;
        tratt.Approvatore_MKO8__c = null;
        tratt.Ruolo_Approv1__c = null;
        tratt.Ruolo_Approv2__c = null;
        tratt.Ruolo_Approv3__c = null;
        tratt.Ruolo_Approv4__c = null;
        tratt.Ruolo_Approv5__c = null;
        tratt.Approvatore_1__c = null;
        tratt.Approvatore_2__c = null;
        tratt.Approvatore_3__c = null;
        tratt.Approvatore_4__c = null;
        tratt.Approvatore_5__c = null;
    }

    public static void checkHierchicalApprovers(Trattativa__c tratt,List<Z_Soglia_Approvazione__c> soglieSuperate,Map<String,String> mapApprovers){
        BS_RichiediApprovazioneController apprMgr = new BS_RichiediApprovazioneController(tratt.OwnerId);
        apprMgr.responsiblesHierarchy();
        getApproversFromSoglie(tratt, soglieSuperate, apprMgr, mapApprovers);
    }
    public static void getApproversFromSoglie(Trattativa__c tratt,List<Z_Soglia_Approvazione__c> soglieSuperate,BS_RichiediApprovazioneController apprMgr,Map<String,String> mapApprovers){
    	List<String> idUserApproverOrder = new List<String>();
        Set<Id> setIdUserApprover =	new Set<Id>();
        List<String> approverOrderRoleName =	new List<String>();
    	User utente;
    	Id 	userId = UserInfo.getUserId();
        Id ruoloRichId; 
        Id userRichId;
    	Map<decimal, Map<Id,Id>> mapSogliaUserRich = new Map<decimal, Map<Id, Id>>();
        for(Z_Soglia_Approvazione__c mySoglia: soglieSuperate){
            utente = findApprover(mySoglia, apprMgr);
            ruoloRichId = mySoglia.Z_Id_Ruolo_Rich__c;
            if(ruoloRichId!=null){
                if(!mapSogliaUserRich.containsKey(mySoglia.Z_Valore_dal__c)){mapSogliaUserRich.put(mySoglia.Z_Valore_dal__c, new Map<Id,Id>{ruoloRichId => mySoglia.Z_UtenteRich__c});}
                else{
                    Map<Id,Id> tmpMap = mapSogliaUserRich.get(mySoglia.Z_Valore_dal__c);
                    if(!tmpMap.containsKey(ruoloRichId)){tmpMap.put(ruoloRichId, mySoglia.Z_UtenteRich__c);}
                    else{userRichId = tmpMap.get(ruoloRichId);if(userRichId!=mySoglia.Z_UtenteRich__c){break;}}
                }        
            }           
            if(utente!=null){addApprover(utente, apprMgr, mapApprovers, idUserApproverOrder, approverOrderRoleName, setIdUserApprover);}
        }
        system.debug('###MIRKOSIMONE::idUserApproverOrder::'+idUserApproverOrder);
        system.debug('###MIRKOSIMONE::mapApprovers::'+mapApprovers);    
        apprMgr.setApprovers(tratt,idUserApproverOrder,approverOrderRoleName,mapApprovers.size());
    }
    public static User findApprover(Z_Soglia_Approvazione__c soglia, BS_RichiediApprovazioneController apprMgr){  	
    	User utente;                         
        if(!soglia.Z_Solo_Responsabili__c){
            if(soglia.Z_Utente_MKO__c==null){utente= apprMgr.getUserByRole(soglia.Z_Id_Ruolo__c);}
            else{utente= apprMgr.getUserByRoleAndId(soglia.Z_Id_Ruolo__c, soglia.Z_Utente_MKO__c);}                          
        }
        else if(apprMgr.haveResponsables()){
            if(soglia.Z_Utente_MKO__c==null){utente= apprMgr.getUserRespByRole(soglia.Z_Id_Ruolo__c);}
            else{utente= apprMgr.getUserRespByRole(soglia.Z_Id_Ruolo__c, soglia.Z_Utente_MKO__c);}
        }
        return utente;
    }
    public static void addApprover(User utente, BS_RichiediApprovazioneController apprMgr,Map<String,String> mapApprovers,List<String> idUserApproverOrder,List<String> approverOrderRoleName,Set<Id> setIdUserApprover){

        if(!setIdUserApprover.contains(utente.Id)){

            Id cooId = apprMgr.currentUser.Z_Coordinatore__c;
            Id approvId = utente.Id;
            if(utente.UserRole.Name.startsWith(Cost.RUOLO_COO) && cooId!=null){if(!setIdUserApprover.contains(cooId)){mapApprovers.put(approvId, cooId);idUserApproverOrder.add(cooId);setIdUserApprover.add(cooId);}}
            else{mapApprovers.put(approvId,approvId);idUserApproverOrder.add(approvId);setIdUserApprover.add(approvId);}
            approverOrderRoleName.add(apprMgr.getPrefixUserRoleName(utente.UserRole.Name));
        }
    }

    public static void checkMKO(Trattativa__c tratt, Map<String, String> mapApprovers){
        System.debug('checkMKO mapApprovers ' + mapApprovers);
        Utility__c ut = Utility__c.getInstance();
        String indirizzomail = ut.EmailNotificaApprovatori__c;

        List<Z_Righe_MDN__c> righe = [SELECT Z_Id_MKO__c,ID_ApprovatorePromo__c, Z_Da_Approvare__c  FROM  Z_Righe_MDN__c WHERE Trattativa__c=:tratt.Id AND (Z_Da_Approvare__c=true OR ID_ApprovatorePromo__c!=null)];
        Map<String,String> idMKO_Map = new Map<String,String>();

        for(Z_Righe_MDN__c myRiga: righe){
            if(string.isNotBlank(myRiga.ID_ApprovatorePromo__c) && myRiga.Z_Id_MKO__c != myRiga.ID_ApprovatorePromo__c && !idMKO_Map.containsKey(myRiga.ID_ApprovatorePromo__c) && !mapApprovers.containsKey(myRiga.ID_ApprovatorePromo__c)){
                idMKO_Map.put(myRiga.ID_ApprovatorePromo__c,myRiga.ID_ApprovatorePromo__c);
            }
            if(string.isNotBlank(myRiga.Z_Id_MKO__c) && myRiga.Z_Da_Approvare__c && !idMKO_Map.containsKey(myRiga.Z_Id_MKO__c) && !mapApprovers.containsKey(myRiga.Z_Id_MKO__c)){
                idMKO_Map.put(myRiga.Z_Id_MKO__c,myRiga.Z_Id_MKO__c);
            }
        }
        
        List<String> idMKO_List = idMKO_Map.values();
		integer mkoSize = idMKO_List.size();

        if(mkoSize>0){tratt.Approvatore_MKO1__c = idMKO_List.get(0);}
        if(mkoSize>1){tratt.Approvatore_MKO2__c = idMKO_List.get(1);}
        if(mkoSize>2){tratt.Approvatore_MKO3__c = idMKO_List.get(2);}
        if(mkoSize>3){tratt.Approvatore_MKO4__c = idMKO_List.get(3);}
        if(mkoSize>4){tratt.Approvatore_MKO5__c = idMKO_List.get(4);}
        if(mkoSize>5){tratt.Approvatore_MKO6__c = idMKO_List.get(5);}
        if(mkoSize>6){tratt.Approvatore_MKO7__c = idMKO_List.get(6);}  
        if(mkoSize>7){tratt.Approvatore_MKO8__c = idMKO_List.get(7);}       

        if(mkoSize>8){
			String[] toAddresses = new String[] {indirizzomail};
			Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
			mail.setToAddresses(toAddresses);mail.setSaveAsActivity(false);mail.setSenderDisplayName('Bticino Admin');mail.setSubject('Trattativa '+tratt.Name+' - id: '+tratt.Id);mail.setPlainTextBody(ut.testoEmailNotificaApprovatoriMKO__c);
			Messaging.SendEmailResult[] resultMail = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
        }
    }

    public static String checkValidCampaign(Trattativa__c tratt){
        String ret = '';
        String profileName = [SELECT id,Name FROM Profile where Id =:UserInfo.getProfileId()].Name;//BICSWIT-856 MRicotta

        if(tratt.CampaignId__c != null ){
            if((tratt.CampaignId__r.EndDate<System.today() || tratt.CampaignId__r.IsActive == false || tratt.CampaignId__r.Status != 'Aperta') && !profileName.contains('System Administrator') && !profileName.contains('Amministratore del sistema')) {
                ret = Label.Impossibile_Mandare_in_Approvazione;
            }
        }
        List<Z_Righe_MDN__c> righemdn = [SELECT Id, Name, Promozione__c, Promozione__r.EndDate FROM Z_Righe_MDN__c WHERE Trattativa__c = :tratt.Id AND Promozione__c != null AND (Promozione__r.EndDate < TODAY OR Promozione__r.IsActive = FALSE OR Promozione__r.Status != 'Aperta')];
        if(righemdn.size() > 0 && !profileName.contains('System Administrator') && !profileName.contains('Amministratore del sistema') ){
            ret = Label.Impossibile_Mandare_in_Approvazione_Righe;
            Integer count = 0;
            for(Z_Righe_MDN__c row : righemdn){
                count+=1;
                ret+='\n'+row.Name;
                if(count<righemdn.size()){
                    ret+=',';
                }
            }
        }
        return ret;
    }
}