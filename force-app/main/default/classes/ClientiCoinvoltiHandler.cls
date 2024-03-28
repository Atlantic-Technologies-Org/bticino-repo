public class ClientiCoinvoltiHandler {
    /*
        MMARINELLI 20181121
        Classe da richiamare nel Trigger ClientiCoinvolti
        Convogliare tutti i metodi che si chiamano nei vari trigger dell'oggetto
        in questa classe in modo da tenere un'unica classe ed un unico trigger

		Classe di Test:	TEST_ClientiCoinvoltiHandler

    */
    public static void inserisciVenditore(List<Z_Clienti_Coinvolti__c> listNew, Map<Id,Z_Clienti_Coinvolti__c> mapOld){
        //if(gestioneParcoUtenti.isRunParcoClienti()){return;}
        //if(!TriggerUtilities.isDisableForUser() || TriggerUtilities.isBypassTrigger){return;}

        map<Id,Id> mapClienteAccount    = new map<Id,Id>();
        map<Id,Account> mapClienteOwner = new map<Id,Account>();

        map<Id,String> mapCliMacroCat   = new map<Id,String>();
        map<String,String> mapMacroCatUser  = new map<String,String>();
        map<String,Id> mapUsernameId  = new map<String,Id>();
        list<String> listUsername = new list<String>();
        list<User> listUser = new list<User>();

        set<Id> accountListId           = new set<Id>();
        list<Account> accountList       = new list<Account>();

        set<Id> accWrId                 = new set<Id>();
        //list<CaseHandler.AccountWrapper> accWr      = new list<CaseHandler.AccountWrapper>();
        list<AccountWrapper> accWr      = new list<AccountWrapper>();

        list<Prg_AssegnazionePL__mdt> listAssegnazione = [SELECT Mercato__c,Username__c FROM Prg_AssegnazionePL__mdt];

        for(Prg_AssegnazionePL__mdt myAssegnazione : listAssegnazione){
            mapMacroCatUser.put(myAssegnazione.Mercato__c,myAssegnazione.Username__c);
            listUsername.add(myAssegnazione.Username__c);
        }

        if(!listUsername.isEmpty()){
            listUser = [SELECT Id,Username FROM User WHERE Username IN: listUsername];
        }

        for(User myUser : listUser){
            mapUsernameId.put(myUser.Username,myUser.Id);

        }

        System.debug('inserisciVenditore listNew ' + listNew);
        for(Z_Clienti_Coinvolti__c myCliCon: listNew){
            if(String.IsNotBlank(myCliCon.Z_Account__c)){
                mapClienteAccount.put(myCliCon.Id,myCliCon.Z_Account__c);
                accountListId.add(myCliCon.Z_Account__c);
            }
        }

        System.debug('inserisciVenditore accountListId ' + accountListId);

        if(!accountListId.isEmpty()){
            accountList = [SELECT Id,OwnerId,Z_MacroCat__c,Owner.UserRole.Name,Owner.Z_Dimissionario__c,Owner.IsActive FROM Account WHERE Id IN: accountListId];


            System.debug('inserisciVenditore accountList ' + accountList);

            for(Z_Clienti_Coinvolti__c myCliCon: listNew){
                for(Account myAccount : accountList){
                    if(myAccount.Id == mapClienteAccount.get(myCliCon.Id)){
                        mapClienteOwner.put(myCliCon.Id,myAccount);
                        mapCliMacroCat.put(myCliCon.Id,myAccount.Z_MacroCat__c);
                    }
                }
            }

            for(Z_Clienti_Coinvolti__c myCliCon: listNew){
                myCliCon.Z_Titolare_Cliente__c = mapClienteOwner.get(myCliCon.Id).OwnerId;
                if(string.isBlank(myCliCon.Z_Utente__c)){
                    //myCliCon.Z_Utente__c = mapClienteOwner.get(myCliCon.Id).OwnerId;
                    myCliCon.Z_Utente__c = UserInfo.getUserId();
                    if(!mapClienteOwner.get(myCliCon.Id).Owner.IsActive || mapClienteOwner.get(myCliCon.Id).Owner.Z_Dimissionario__c){
                        accWrId.add(mapClienteOwner.get(myCliCon.Id).Id);
                    }
                    else{
                        if(
                            !mapClienteOwner.get(myCliCon.Id).Owner.UserRole.Name.startsWith('FTC')
                            && !mapClienteOwner.get(myCliCon.Id).Owner.UserRole.Name.startsWith('COO')
                            && !mapClienteOwner.get(myCliCon.Id).Owner.UserRole.Name.startsWith('KAM')
                            && !mapClienteOwner.get(myCliCon.Id).Owner.UserRole.Name.startsWith('KAU')
                        ) {
                            if(mapCliMacroCat.get(myCliCon.Id) == 'OEM' || mapCliMacroCat.get(myCliCon.Id) == 'ST' || mapCliMacroCat.get(myCliCon.Id) == 'IMM' || mapCliMacroCat.get(myCliCon.Id) == 'AR' || mapCliMacroCat.get(myCliCon.Id) == 'EU'){
                                if(mapCliMacroCat.get(myCliCon.Id)!=null && mapMacroCatUser.get(mapCliMacroCat.get(myCliCon.Id))!=null && mapUsernameId.get(mapMacroCatUser.get(mapCliMacroCat.get(myCliCon.Id)))!=null){
                                    myCliCon.Z_Utente__c = mapUsernameId.get(mapMacroCatUser.get(mapCliMacroCat.get(myCliCon.Id)));
                                }
                            }
                            else{
                                accWrId.add(mapClienteOwner.get(myCliCon.Id).Id);
                            }
                        }
                        else{
                            myCliCon.Z_Utente__c = mapClienteOwner.get(myCliCon.Id).OwnerId;
                        }                      
                    }//fine else IsActive

                }
            }

            if(!accWrId.isEmpty()){
                //accWr = CaseHandler.getAccountWrappers(accountListId);
                accWr = getAccountWrappers(accountListId);
            }

            for(Z_Clienti_Coinvolti__c myCliCon: listNew){
                for(AccountWrapper myAccWr : accWr){
                    if(mapClienteOwner.get(myCliCon.Id).Id==myAccWr.acc.Id){
                        if(!myAccWr.coordinatori.isEmpty()){
                            myCliCon.Z_Utente__c = myAccWr.coordinatori[0].Id;
                        }
                        else{
                            myCliCon.Z_Utente__c = UserInfo.GetUserId();
                        }

                    }
                }
            }
        }
    }

    public static void generaTeamAzione(List<Z_Clienti_Coinvolti__c> listNew, Map<Id,Z_Clienti_Coinvolti__c> mapOld){

        set<Id> listProgettoId                  = new set<Id>();
        set<Id> listUtenteId                    = new set<Id>();
        list<Z_Team_Azione__c> listTA           = new list<Z_Team_Azione__c>();
        list<Z_Team_Azione__c> listTA2Create    = new list<Z_Team_Azione__c>();
        map<Id,String> mapUser                  = new map<Id,String>();

        for(Z_Clienti_Coinvolti__c myCliCon: listNew){
            if(String.isNotBlank(myCliCon.Z_Progetto__c)){
                listProgettoId.add(myCliCon.Z_Progetto__c);
            }

            if(String.isNotBlank(myCliCon.Z_Utente__c)){
                listUtenteId.add(myCliCon.Z_Utente__c);
            }

        }

        if(!listProgettoId.isEmpty()){
            listTA = [SELECT Id,Z_Progetto__c,Z_Utente__c FROM Z_Team_Azione__c WHERE Z_Progetto__c IN: listProgettoId AND Z_Utente__c IN: listUtenteId];


            for(Z_Clienti_Coinvolti__c myCliCon: listNew){
                boolean bExist = false;
                boolean bToWork = false;
                if(string.isNotBlank(myCliCon.Z_Utente__c) &&
                    ((mapOld != null && mapOld.get(myCliCon.Id).Z_Utente__c != myCliCon.Z_Utente__c) || mapOld == null)
                ){
                    bToWork = true;
                    if(listTA.isEmpty()){
                        bExist = false;
                    }
                    else{
                        for(Z_Team_Azione__c myTeam: listTA){
                            if(myCliCon.Z_Progetto__c == myTeam.Z_Progetto__c && myCliCon.Z_Utente__c == myTeam.Z_Utente__c){
                                bExist = true;
                                break;
                            }
                            else{
                                bExist = false;
                            }
                        }
                    }
                }
                if(!bExist && bToWork){
                    Z_Team_Azione__c ta     = new Z_Team_Azione__c();
                    ta.Z_Progetto__c        = myCliCon.Z_Progetto__c;
                    ta.Z_Utente__c          = myCliCon.Z_Utente__c;
                    //ta.UserNameVenditore__c = mapUser.get(myCliCon.Z_Utente__c);
                    ta.Z_Ruolo_Venditore__c = 'Team';
                    listTA2Create.add(ta);
                }
            }
            if(!listTA2Create.isEmpty()){
                insert listTA2Create;
            }

        }
    }
/*
    public static void gestisciAreaCompetenzaProgetto(List<Z_Clienti_Coinvolti__c> triggerNew,List<Z_Clienti_Coinvolti__c> triggerOld,Boolean isDelete){

        // 14.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
        if(gestioneParcoUtenti.isRunParcoClienti()) return;

        //03/05/2016:ABorsani:effettuo il bypass del trigger per le integrazioni
        if(!TriggerUtilities.isDisableForUser() || TriggerUtilities.isBypassTrigger){


            // Ricavo il cliente coinvolto corrente. Se l'evento è legato alla cancellazione (after delete, after undelete) esiste solo Trigger.Old.
            List<Z_Clienti_Coinvolti__c> ccTriggerList = triggerNew;
            if(isDelete)
                ccTriggerList = triggerOld;


            List<Z_Progetto__c> progettiToUpdate = new List<Z_Progetto__c>();
            Set<Id> setProject = new Set<Id>();
            for(Z_Clienti_Coinvolti__c cc : ccTriggerList){
                setProject.add(cc.Z_Progetto__c);
            }

            List<Z_Progetto__c> progettiList = [SELECT Id, (SELECT Z_Region__c, Fase_Ruolo__c, Z_Ruolo_Cliente__c FROM Z_Clienti_coinvolti__r WHERE Fase_Ruolo__c = 'Aggiudicatario' AND Z_Ruolo_Cliente__c IN (:Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO,:Cost.RUOLO_CLIENTE_SUBAPPALTO_IQ_AGG,:Cost.RUOLO_CLIENTE_IMPRESA_EDILE_AGG) ) FROM Z_Progetto__c WHERE Id In :setProject];

            for(Z_Progetto__c prog : progettiList){
                List<Z_Clienti_Coinvolti__c> ccList = prog.Z_Clienti_coinvolti__r;
                if(ccList.size()>0){
                    String totalRegion = '';
                    Set<String> s = new Set<String>();
                    for(Z_Clienti_Coinvolti__c cliCoinv: ccList){
                        if(cliCoinv.Z_Region__c!=null){
                            s.add(cliCoinv.Z_Region__c);
                            if(!totalRegion.contains(cliCoinv.Z_Region__c) && cliCOinv.Fase_Ruolo__c== 'Aggiudicatario' && (cliCoinv.Z_Ruolo_Cliente__c==Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO || cliCoinv.Z_Ruolo_Cliente__c==Cost.RUOLO_CLIENTE_SUBAPPALTO_IQ_AGG || cliCoinv.Z_Ruolo_Cliente__c==Cost.RUOLO_CLIENTE_IMPRESA_EDILE_AGG))
                                totalRegion+=cliCoinv.Z_Region__c+';';
                        }
                    }
                    if(String.isNotBlank(totalRegion))
                        totalRegion = totalRegion.removeEnd(';');
                    prog.Z_AreaCompetenza__c = totalRegion;
                    prog.Z_Numero_Region__c = s.size();
                }
                progettiToUpdate.add(prog);
            }

            if(progettiToUpdate.size()>0)
                update progettiToUpdate;
        }
    }
*/
    //Federica Trapani: metodo che gestisce i campi clienti coinvolti 1 e clienti coinvolti 2 di progetto.
    //all'insert del cliente coinvolto inserisce il name nel campo del progetto. Al delete lo cancella
/*
    public static void gestisciCCProgetto(List<Z_Clienti_Coinvolti__c> triggerNew, List<Z_Clienti_Coinvolti__c> triggerOld){
        if(triggerNew!=null){
            aggiornaCCProgetto(triggerNew);
        } else {
            deleteCCfromCCProgetto(triggerOld);
        }
    }
*/
/*    
    public static void aggiornaCCProgetto(List<Z_Clienti_Coinvolti__c> triggerNew){
        System.debug('triggerNew ' + triggerNew);
        Set<Id> setProject = new Set<Id>();
        Set<Id> setAccount = new Set<Id>();
        for(Z_Clienti_Coinvolti__c newCliente : triggerNew){
            setProject.add(newCliente.Z_Progetto__c);
            setAccount.add(newCliente.Z_Account__c);
        }

        Map<Id,Z_Progetto__c> mapProgetto = new Map<Id,Z_Progetto__c>();
        List<Z_Progetto__c> progettiList = [SELECT Id, Z_Clienti_Coinvolti_1__c, Z_Clienti_Coinvolti_2__c FROM Z_Progetto__c WHERE Id In :setProject];
        for(Z_Progetto__c progetto: progettiList){
            mapProgetto.put(progetto.id,progetto);
        }

        Map<Id,Account> mapAccount = new Map<Id,Account>();
        List<Account> accountList = [SELECT Id, Name FROM Account WHERE Id In :setAccount];
        for(Account acc: accountList){
            mapAccount.put(acc.id,acc);
        }

        List<Z_Progetto__c> progettiToUpdate = new List<Z_Progetto__c>();

        for(Z_Clienti_Coinvolti__c newCliente : triggerNew){
            Z_Progetto__c progettoCC = mapProgetto.get(newCliente.Z_Progetto__c);
            Account accountCC = mapAccount.get(newCliente.Z_Account__c);
            System.debug('aggiornaCCProgetto - progettoCC ' + progettoCC + ' accountCC ' + accountCC);

            if(String.isBlank(progettoCC.Z_Clienti_Coinvolti_1__c) || ((accountCC.Name).length()+(progettoCC.Z_Clienti_Coinvolti_1__c).length()+1)<=255){
                if(String.isBlank(progettoCC.Z_Clienti_Coinvolti_1__c)){
                    progettoCC.Z_Clienti_Coinvolti_1__c = accountCC.Name;
                } else {
                    progettoCC.Z_Clienti_Coinvolti_1__c = progettoCC.Z_Clienti_Coinvolti_1__c+'_'+accountCC.Name;
                }

                progettiToUpdate.add(progettoCC);

            } else if(String.isBlank(progettoCC.Z_Clienti_Coinvolti_2__c) || ((accountCC.Name).length()+(progettoCC.Z_Clienti_Coinvolti_2__c).length()+1)<=255){
                if(String.isBlank(progettoCC.Z_Clienti_Coinvolti_2__c)){
                    progettoCC.Z_Clienti_Coinvolti_2__c = accountCC.Name;
                } else {
                    progettoCC.Z_Clienti_Coinvolti_2__c = progettoCC.Z_Clienti_Coinvolti_2__c+'_'+accountCC.Name;
                }
                progettiToUpdate.add(progettoCC);
            }
        }

        if(progettiToUpdate.size()>0)
            update progettiToUpdate;
    }
*/
/*
    public static void deleteCCfromCCProgetto(List<Z_Clienti_Coinvolti__c> triggerOld){
        Set<Id> setProject = new Set<Id>();
        Set<Id> setAccount = new Set<Id>();
        for(Z_Clienti_Coinvolti__c oldCliente : triggerOld){
            setProject.add(oldCliente.Z_Progetto__c);
            setAccount.add(oldCliente.Z_Account__c);
        }

        Map<Id,Z_Progetto__c> mapProgetto = new Map<Id,Z_Progetto__c>();
        List<Z_Progetto__c> progettiList = [SELECT Id, Z_Clienti_Coinvolti_1__c, Z_Clienti_Coinvolti_2__c FROM Z_Progetto__c WHERE Id In :setProject];
        for(Z_Progetto__c progetto: progettiList){
            mapProgetto.put(progetto.id,progetto);
        }

        Map<Id,Account> mapAccount = new Map<Id,Account>();
        List<Account> accountList = [SELECT Id, Name FROM Account WHERE Id In :setAccount];
        for(Account acc: accountList){
            mapAccount.put(acc.id,acc);
        }

        List<Z_Progetto__c> progettiToUpdate = new List<Z_Progetto__c>();
        for(Z_Clienti_Coinvolti__c oldCliente : triggerOld){
            Z_Progetto__c progettoCC = mapProgetto.get(oldCliente.Z_Progetto__c);
            Account accountCC = mapAccount.get(oldCliente.Z_Account__c);
            if(String.isNotBlank(progettoCC.Z_Clienti_Coinvolti_2__c) && (progettoCC.Z_Clienti_Coinvolti_2__c).contains(accountCC.Name)){
                progettoCC.Z_Clienti_Coinvolti_2__c = ((progettoCC.Z_Clienti_Coinvolti_2__c).replaceFirst(accountCC.Name,'')).removeEnd('_');
                progettiToUpdate.add(progettoCC);
            } else if(String.isNotBlank(progettoCC.Z_Clienti_Coinvolti_1__c) && (progettoCC.Z_Clienti_Coinvolti_1__c).contains(accountCC.Name)){
                progettoCC.Z_Clienti_Coinvolti_1__c = ((progettoCC.Z_Clienti_Coinvolti_1__c).replaceFirst(accountCC.Name,'')).removeEnd('_');
                progettiToUpdate.add(progettoCC);
            }
        }
        if(progettiToUpdate.size()>0)
            update progettiToUpdate;
    }
*/
    /* MMARINELLI 20181126 - CLASSE PER CALCOLARE IL COORDINATORE DI AREA - INIZIO */
    public static List<AccountWrapper> getAccountWrappers(Set<Id> accountIds) {

        List<AccountWrapper> list_acc_wrapper = new List<AccountWrapper>();

        Map<Id, List<Account> > map_group_account = new Map<Id, List <Account> >();
        for (Account a : [ select id, name, OwnerId, Owner.UserRole.Name, Owner.Email, Z_Region__c, Z_Macrocategoria__c, Z_MacroArea__c,
                            (Select UserOrGroupId From Shares)
                          from Account where id in: accountIds ] ) {
                for (AccountShare ashare : a.Shares) {
                    List<Account> list_account = map_group_account.get(ashare.UserOrGroupId);
                    if ( list_account == null ) {
                        list_account = new List< Account >();
                        map_group_account.put( ashare.UserOrGroupId, list_account );
                    }
                    list_account.add(a);
                }
        }

        Map<Id, Id> map_group = new Map<Id, Id>();
        for (Group g : [ select Id, RelatedId from Group
                        where Id in :map_group_account.keySet() and Type = 'Territory' ] ) {
                map_group.put(g.RelatedId, g.Id);
        }
       	Map<Id, Set<Id>> UsersIdByTerritoryId = new Map<Id, Set<Id>>();

       	Set<Id> userIds = new Set<Id>();
        for(UserTerritory2Association usterr: [Select id, userId, territory2Id from UserTerritory2Association
                                   where isActive = true And territory2Id in: map_group.keySet()]){
            userIds.add(usterr.UserId);
            if(UsersIdByTerritoryId.keySet().contains(usterr.territory2Id))
                UsersIdByTerritoryId.get(usterr.territory2Id).add(usterr.userId);
            else
                UsersIdByTerritoryId.put(usterr.territory2Id, new Set<Id>{usterr.userId});
        }

        List<User> userInTerrioriesList = [ select id, name, email, userrole.name from user
                                           where isActive = true and id in: userIds and userrole.name LIKE 'COO-%'];
        Map<Id, List<User>> CoordinatoriByTerritoryId = new Map<Id, List<User>>();
        for(Id terrId: UsersIdByTerritoryId.keyset()){
            for(User us: userInTerrioriesList){
                if(UsersIdByTerritoryId.get(terrId).contains(us.Id)){
                    if(CoordinatoriByTerritoryId.keyset().contains(terrId))
                        CoordinatoriByTerritoryId.get(terrId).add(us);
                    else
                    	CoordinatoriByTerritoryId.put(terrId, new List<User>{us});
                }
            }
        }

        for (Territory2 t : [select Id, Name from Territory2
                            where id in :map_group.keySet() order by Name ] ) {
                for ( Account a : map_group_account.get( map_group.get( t.Id ) ) ) {
                    List<User> coordinatori = new List<User>();
                    if(CoordinatoriByTerritoryId.keySet().contains(t.Id))
                        coordinatori = CoordinatoriByTerritoryId.get(t.Id);
                    list_acc_wrapper.add( new AccountWrapper(a, t, coordinatori ));
                }
        }
/*Migrazione Territory CHECK*/
    return list_acc_wrapper;
  	}
    public class AccountWrapper {

        public Account acc { get; set; }
        public Territory2 territory { get; set; }/*Migrazione Territory CHECK*/
        public List<User> coordinatori { get; set; }

        public AccountWrapper(Account a, Territory2 t,/*Migrazione Territory CHECK*/ List<User> us)  {
            this.acc = a;
            this.territory = t;/*Migrazione Territory CHECK*/
            this.coordinatori = us;
        }
  	}
    /* MMARINELLI 20181126 - CLASSE PER CALCOLARE IL COORDINATORE DI AREA - FINE */

    public static void valorizzaIdProgetto(List<Z_Clienti_Coinvolti__c> listNew, Map<Id,Z_Clienti_Coinvolti__c> mapOld){

        Set<Id> listProgettoId  = new Set<Id>();

        list<Z_Progetto__c> listPrg = new list<Z_Progetto__c>();

        for(Z_Clienti_Coinvolti__c myCliCon: listNew){
            listProgettoId.add(myCliCon.Z_Progetto__c);

        }

        if(!listProgettoId.isEmpty()){
            listPrg = [SELECT Id,Z_ID_Opportunit__c FROM Z_Progetto__c WHERE Id IN: listProgettoId];
        }

        for(Z_Clienti_Coinvolti__c myCliCon: listNew){
            for(Z_Progetto__c myPrg: listPrg){
                if(mapOld == null && myCliCon.Z_Progetto__c == myPrg.Id){
                    myCliCon.IdProgetto__c=myPrg.Z_ID_Opportunit__c;
                }
            }
        }
    }


    //LaTrap Bicswt-794 controllo aggiudicatari e modifico la fase del progetto se non esistono più aggiudicatari
    public static void verificaAggiudicatari(List<Z_Clienti_Coinvolti__c> ccList,  Map<Id, Z_Clienti_Coinvolti__c> oldMap){
        Set<Id> projectIdSet = new Set<Id>();
        Set<Id> listCCId  = new Set<Id>();
        for(Z_Clienti_Coinvolti__c cc : ccList){
            Z_Clienti_Coinvolti__c oldCC = oldMap.get(cc.Id);
            if((cc.Z_Ruolo_Cliente__c=='Installatore di Automazione' || cc.Z_Ruolo_Cliente__c=='Installatore') && oldCC.Fase_Ruolo__c=='Aggiudicatario' && cc.Fase_Ruolo__c!=oldCC.Fase_Ruolo__c){
                projectIdSet.add(cc.Z_Progetto__c);
                listCCId.add(cc.Id);
            }
        }
        if(projectIdSet.size()>0){
            List<Z_Progetto__c> progettiCCList = [SELECT Id, (SELECT Id, Fase_Ruolo__c,Z_Ruolo_Cliente__c FROM Z_Clienti_Coinvolti__r WHERE Fase_Ruolo__c in ('Aggiudicatario','In gara') ) FROM Z_Progetto__c WHERE Id in:projectIdSet AND Z_Stato_dell_Opportunit__c = 'AGGIUDICATA'];
            if(progettiCCList.size()>0){
                for(Z_Progetto__c prog : progettiCCList){
                    if(prog.Z_Clienti_Coinvolti__r.size()==0){
                        prog.Z_Stato_dell_Opportunit__c = 'PROGETTAZIONE ESECUTIVA';
                    } else {
                        Boolean atLeast1InGara = false;
                        for(Z_Clienti_Coinvolti__c clConv : prog.Z_Clienti_Coinvolti__r){
                            if(clConv.Fase_Ruolo__c=='IN GARA'){
                                atLeast1InGara = true;
                                break;
                            }
                        }
                        if(atLeast1InGara){
                            prog.Z_Stato_dell_Opportunit__c = 'IN GARA';
                        } else {
                            Boolean atLeast1Installatore = false;
                            for(Z_Clienti_Coinvolti__c clConv : prog.Z_Clienti_Coinvolti__r){
                                if(clConv.Z_Ruolo_Cliente__c=='Installatore di Automazione' || clConv.Z_Ruolo_Cliente__c=='Installatore'){
                                    atLeast1Installatore = true;
                                    break;
                                }
                            }
                            if(!atLeast1Installatore){
                                prog.Z_Stato_dell_Opportunit__c = 'PROGETTAZIONE ESECUTIVA';
                            }
                        }
                    }
                }

                update progettiCCList;
            }
        }
    }
}