/**
*   Autore:         Andrea Borsani
*   Data creazione: 19/10/2012
*   Descrizione:    Contiene i metodi invocati dal trigger per l'entità Progetto
*   Classe di Test: Test_Progetto
*   Edit Escudo 14/11/2016: aggiunti metodi per gestione Chatter (unfollow, notifica per inattività)
**/
public class Progetto {

    static final String CLASS_NAME = Progetto.class.getName();
    //MMARINELLI Bicswt-1126
    public static void updateClienteCoinvolto(List<Z_Progetto__c> progettiList,  Map<Id, Z_Progetto__c> oldProjectMap){
        for(Z_Progetto__c progetto : progettiList){
            if((progetto.Z_Account__c != oldProjectMap.get(progetto.Id).Z_Account__c && String.isNotBlank(progetto.Z_Account__c)) ||
                    (progetto.StudioTecnico__c != oldProjectMap.get(progetto.Id).StudioTecnico__c && String.isNotBlank(progetto.StudioTecnico__c))){
                Map<String,Id> newInput = new Map<String,Id>();

                newInput.put('RecordId', progetto.Id);
                Flow.Interview.Clienti_Coinvolti flow1 = new Flow.Interview.Clienti_Coinvolti(newInput);
                flow1.start();
            }
        }
    }
    //LaTrap Bicswt-701
    public static void UpdateOpty(List<Z_Progetto__c> progettiList,  Map<Id, Z_Progetto__c> oldProjectMap){
        Map<Id,Opportunity> idProjOptyMap = new Map<Id,Opportunity>();
        for(Z_Progetto__c progetto : progettiList){
            System.debug('Progetto > UpdateOpty > progetto ' + progetto);
            Boolean isNew = oldProjectMap == null;
            Z_Progetto__c oldProject = new Z_Progetto__c();
            if(!isNew){
                oldProject = oldProjectMap.get(progetto.Id);
            }

            //BicsSwitchOn ID 163 aggiunto controllo old new
            if(isNew || (!isNew && (  progetto.Z_Mercato__c != oldProject.Z_Mercato__c ||
                                      progetto.Z_Settore_di_Mercato__c != oldProject.Z_Settore_di_Mercato__c ||
                                      progetto.Z_Categoria_Lavoro__c != oldProject.Z_Categoria_Lavoro__c ||
                                      progetto.Tipologia_Struttura__c != oldProject.Tipologia_Struttura__c ||
                                      progetto.Z_Tipo_Lavoro__c != oldProject.Z_Tipo_Lavoro__c ||
                                      progetto.Z_Nazione__c != oldProject.Z_Nazione__c ||
                                      progetto.Z_Provincia__c != oldProject.Z_Provincia__c ||
                                      progetto.Z_citta__c != oldProject.Z_citta__c ||
                                      progetto.Z_CAP__c != oldProject.Z_CAP__c ||
                                      progetto.Z_Indirizzo__c != oldProject.Z_Indirizzo__c ||
                                      progetto.Z_NumCivico__c != oldProject.Z_NumCivico__c ||
                                      progetto.Z_Numero_Unit__c != oldProject.Z_Numero_Unit__c

             )) ){
              Opportunity opty = new Opportunity();
              opty.Mercato__c = progetto.Z_Mercato__c;
              opty.Z_Settmerc__c = progetto.Z_Settore_di_Mercato__c;
              opty.Categoria_Progetto__c = progetto.Z_Categoria_Lavoro__c;
              opty.Tipologia_di_struttura__c = progetto.Tipologia_Struttura__c;
              opty.Tipologia_di_progetto__c = progetto.Z_Tipo_Lavoro__c;
              opty.Cantiere_Nazione__c = progetto.Z_Nazione__c;
              opty.Cantiere_provincia__c = progetto.Z_Provincia__c;
              opty.Cantiere_citta__c = progetto.Z_citta__c;
              opty.Cantiere_CAP__c = progetto.Z_CAP__c;
              opty.Cantiere_via__c = progetto.Z_Indirizzo__c;
              opty.Cantiere_civico__c = progetto.Z_NumCivico__c;
              opty.NumeroUnitaImmobiliari__c = progetto.Z_Numero_Unit__c;//BICSWITCHON POC4 unità immobiliari
              idProjOptyMap.put(progetto.Id,opty);
            }
        }

        System.debug('Progetto > UpdateOpty > idProjOptyMap ' + idProjOptyMap);

        if(idProjOptyMap!=null){
            List<Opportunity> optyListNew = [SELECT Id, Mercato__c, Z_Settmerc__c, Tipologia_di_struttura__c, Tipologia_di_progetto__c, Cantiere_Nazione__c, Cantiere_provincia__c, Cantiere_citta__c, Cantiere_CAP__c, Cantiere_via__c, Cantiere_civico__c, Z_IdProg__c, Categoria_Progetto__c,NumeroUnitaImmobiliari__c FROM Opportunity WHERE Z_IdProg__c IN :idProjOptyMap.keySet()];

            for(Opportunity opty : optyListNew) {
                Opportunity optyFromProgetto = idProjOptyMap.get(opty.Z_IdProg__c);
                if(opty.Mercato__c != optyFromProgetto.Mercato__c)
                    opty.Mercato__c = optyFromProgetto.Mercato__c;
                if(opty.Z_Settmerc__c != optyFromProgetto.Z_Settmerc__c)
                    opty.Z_Settmerc__c = optyFromProgetto.Z_Settmerc__c;
                if(opty.Tipologia_di_struttura__c != optyFromProgetto.Tipologia_di_struttura__c)
                    opty.Tipologia_di_struttura__c = optyFromProgetto.Tipologia_di_struttura__c;
                if(opty.Tipologia_di_progetto__c != optyFromProgetto.Tipologia_di_progetto__c)
                    opty.Tipologia_di_progetto__c = optyFromProgetto.Tipologia_di_progetto__c;
                if(opty.Categoria_Progetto__c != optyFromProgetto.Categoria_Progetto__c)
                    opty.Categoria_Progetto__c = optyFromProgetto.Categoria_Progetto__c;
                if(opty.Cantiere_Nazione__c != optyFromProgetto.Cantiere_Nazione__c)
                    opty.Cantiere_Nazione__c = optyFromProgetto.Cantiere_Nazione__c;
                if(opty.Cantiere_provincia__c != optyFromProgetto.Cantiere_provincia__c)
                    opty.Cantiere_provincia__c = optyFromProgetto.Cantiere_provincia__c;
                if(opty.Cantiere_citta__c != optyFromProgetto.Cantiere_citta__c)
                    opty.Cantiere_citta__c = optyFromProgetto.Cantiere_citta__c;
                if(opty.Cantiere_CAP__c != optyFromProgetto.Cantiere_CAP__c)
                    opty.Cantiere_CAP__c = optyFromProgetto.Cantiere_CAP__c;
                if(opty.Cantiere_via__c != optyFromProgetto.Cantiere_via__c)
                    opty.Cantiere_via__c = optyFromProgetto.Cantiere_via__c;
                if(opty.Cantiere_civico__c != optyFromProgetto.Cantiere_civico__c)
                    opty.Cantiere_civico__c = optyFromProgetto.Cantiere_civico__c;
                if(opty.NumeroUnitaImmobiliari__c != optyFromProgetto.NumeroUnitaImmobiliari__c && opty.Mercato__c=='RESIDENZIALE' && optyFromProgetto.NumeroUnitaImmobiliari__c!=null)//BICSWITCHON POC4 unità immobiliari
                    opty.NumeroUnitaImmobiliari__c = optyFromProgetto.NumeroUnitaImmobiliari__c;
            }

            System.debug('Progetto > UpdateOpty > optyListNew after edit ' + optyListNew);

            update optyListNew;
        }
     }

    //Escudo: Deletes all followers fom project when it closes
    public static void Unfollow(list<Z_Progetto__c> NewProject, Map<Id, Z_Progetto__c> OldProjectMap){

        list<Id> IdsProjClosed = new list<Id>();
        list<EntitySubscription> Followers = new list<EntitySubscription>();
        for(Z_Progetto__c Project : NewProject){
            if(Project.Z_Stato_dell_Opportunit__c == 'CHIUSA' && OldProjectMap.get(Project.Id).Z_Stato_dell_Opportunit__c != 'CHIUSA'){IdsProjClosed.add(Project.Id);}
        }
        if (IdsProjClosed.size() != 0) Followers = [SELECT Id, subscriberid, parentId FROM EntitySubscription WHERE parentId IN: IdsProjClosed];
        if (Followers.size() != 0) delete Followers;
    }

     public static void updateOwner(List<Z_Progetto__c> projectList, List<Account> accountList, Map<String,String> mercatoUserMap, Map<String,String> usernameUserMap, Boolean isCommittente){
         List<Z_Progetto__c> projectsToUpdateList = new List<Z_Progetto__c>();

         list<id> ruoliFTCMKT = new list<id>();
         for(Userrole usrrl : [SELECT id FROM userrole WHERE name LIKE 'ftc-mkt%']){
             ruoliFTCMKT.add(usrrl.id);
         }

         for(Z_Progetto__c proj : projectList){
             Z_Progetto__c projToUpdate = new Z_Progetto__c();
             projToUpdate.Id = proj.Id;
             system.debug('updateOwner accountList ' + accountList);

             //Slantini::5/8/2022::BICSWT-1381 PROGETTI VERTICAL - Assegnazione a Casa e Forconi, sostituiscono Gardini
             // ricalcolare l'are di competenza con il codice nel metodo omonimo
             String areaCompetenza = '';
             Boolean check1 = false;
             Boolean check2 = false;
             Boolean check3 = false;
             Boolean check4 = false;

             if(gestioneParcoUtenti.isRunParcoClienti()) return;
                check1 = true;
             //03/05/2016:ABorsani:effettuo il bypass del trigger per le integrazioni
             if (!TriggerUtilities.isDisableForUser() || TriggerUtilities.isBypassTrigger) {
                
                check2 = true;
                check3 = true;
                Z_Progetto__c prg = proj;
                // Se non ci sono IQ Aggiudicatari riportiamo la Region dell'indirizzo di Lavoro se questa è valorizzata
                // altrimenti la Region del Cliente di Riferimento
                Integer cont = 0;
                String prv;
                String naz;
                String region;
                String regComp;
                Set<string> sRegion = new Set<String>();
                List<String> listRegion = new List<String>();
                
                List<Z_Clienti_Coinvolti__c> clientiCoinvoltiList = getCliCoinvAggiud(prg);
                 
                system.debug('ALB - '+ clientiCoinvoltiList);
                 
                     try {
                         
                         if(clientiCoinvoltiList.isEmpty()) {
                             check4 = true;
                             
                             Z_Progetto__c prj = getProject4Terr(prg);
                             prv = prj.Z_Provincia__c;
                             naz = prj.Z_Nazione__c;
                             
                             if(prv != null && prv != '' && naz == 'IT') {
                                 
                                 List<Territory2> terrList = getValidTerrByName(prv);
                                 
                                 if(!terrList.isEmpty()){
                                     region = terrList[0].Z_MacroArea__c;
                                     system.debug('calcolaAreaCompetenza region ' + region);
                                     areaCompetenza = region;
                                 }/*Migrazione Territory CHECK*/

                             } else if (naz == 'VA' || naz == 'SM') { //Roberto 24/02/2012 per gestione BICSWT-905
                                 areaCompetenza = 'M3';
                             } else {
                                 areaCompetenza = 'EST';
                             }
                         }
                     } catch (Exception e) { prg.addError( SystemMessage.getErrorString( 'Region competenza ',e ) );}
             }

             System.debug('SLantini areaCompetenza '+areaCompetenza+ ' ' +check1+ ' ' +check2+ ' ' +check3+ ' ' +check4);
             //

             for(Account acc : accountList){
                 String accountFieldValue = isCommittente?proj.Z_Account__c:proj.StudioTecnico__c;
                 system.debug('updateOwner accountFieldValue ' + accountFieldValue);
                 if(accountFieldValue==acc.Id){
                     system.debug('updateOwner AREA ' + acc.Owner.Z_Area__c);
                     if(acc.Owner.Z_Area__c.equalsIgnoreCase('RE') || acc.Owner.Z_Area__c.equalsIgnoreCase('PR') || acc.Owner.Z_Area__c.equalsIgnoreCase('IN')){
                         system.debug('updateOwner acc owner ruolo ' + acc.Owner.UserRole.Name);
                         if(acc.Owner.UserRole.Name.startsWith('FTC') || acc.Owner.UserRole.Name.startsWith('COO') || acc.Owner.UserRole.Name.startsWith('KAM') || acc.Owner.UserRole.Name.startsWith('KAU')){
                             projToUpdate.OwnerId = acc.OwnerId;
                             projectsToUpdateList.add(projToUpdate);
                         }
                         else {
                             system.debug('updateOwner AREA ' + acc.Z_Macrocategoria__c);

                             if(acc.Z_Macrocategoria__c.equalsIgnoreCase('ST') || acc.Z_Macrocategoria__c.equalsIgnoreCase('IMM') || acc.Z_Macrocategoria__c.equalsIgnoreCase('OEM') || acc.Z_Macrocategoria__c.equalsIgnoreCase('AR') || acc.Z_Macrocategoria__c.equalsIgnoreCase('EU')){


                                String usernameOwnerAccount = mercatoUserMap.get(acc.Z_Macrocategoria__c);
                                if(String.isNotBlank(usernameOwnerAccount) && usernameUserMap.get(usernameOwnerAccount)!=null){
                                     projToUpdate.OwnerId = usernameUserMap.get(usernameOwnerAccount);projectsToUpdateList.add(projToUpdate);
                                 }

                             }
                         }
                     } else {
                         system.debug('updateOwner AREA ' + acc.Z_Macrocategoria__c);

                         if(acc.Z_Macrocategoria__c.equalsIgnoreCase('ST') || acc.Z_Macrocategoria__c.equalsIgnoreCase('IMM') || acc.Z_Macrocategoria__c.equalsIgnoreCase('OEM') || acc.Z_Macrocategoria__c.equalsIgnoreCase('AR') || acc.Z_Macrocategoria__c.equalsIgnoreCase('EU')){
                             String usernameOwnerLast = mercatoUserMap.get(acc.Z_Macrocategoria__c);
                             system.debug('updateOwner usernameOwnerLast ' + usernameOwnerLast + ' ' + usernameUserMap.get(usernameOwnerLast) );
                             if(String.isNotBlank(usernameOwnerLast) && usernameUserMap.get(usernameOwnerLast)!=null){
                                     projToUpdate.OwnerId = usernameUserMap.get(usernameOwnerLast);
                                     projectsToUpdateList.add(projToUpdate);
                             }
                             //Slantini::5/8/2022::BICSWT-1381 PROGETTI VERTICAL - Assegnazione a Casa e Forconi, sostituiscono Gardini
                             if(ruoliFTCMKT.contains(UserInfo.getUserRoleId()) && usernameOwnerLast == 'eric.gardini@bticino.com' && (areaCompetenza == 'M1' || areaCompetenza == 'M2')){

                                 projToUpdate.OwnerId = usernameUserMap.get(mercatoUserMap.get('M1 e M2'));projectsToUpdateList.add(projToUpdate);

                             }else if(ruoliFTCMKT.contains(UserInfo.getUserRoleId()) && usernameOwnerLast == 'eric.gardini@bticino.com' && (areaCompetenza == 'M3' || areaCompetenza == 'M4')){

                                 projToUpdate.OwnerId = usernameUserMap.get(mercatoUserMap.get('M3 e M4'));projectsToUpdateList.add(projToUpdate);

                             }
                         } else {
                             
                             String usernameOwnerST = mercatoUserMap.get('ST');
                             system.debug('updateOwner usernameOwnerST ' + usernameOwnerST + ' ' + usernameUserMap.get(usernameOwnerST) );
                             //20/01/2023:ABorsani:commented for BICSWT-1381 to avoid default forcing for ST
                             //if(String.isNotBlank(usernameOwnerST) && usernameUserMap.get(usernameOwnerST)!=null){
                             // projToUpdate.OwnerId = usernameUserMap.get(usernameOwnerST);projectsToUpdateList.add(projToUpdate);
                             //}
                             
                             //Slantini::5/8/2022::BICSWT-1381 PROGETTI VERTICAL - Assegnazione a Casa e Forconi, sostituiscono Gardini
                             System.debug('Slantini ruoliFTCMKT '+ruoliFTCMKT.contains(UserInfo.getUserRoleId()));
                             System.debug('Slantini projToUpdate.Z_AreaCompetenza__c '+proj.Z_AreaCompetenza__c);
                             if(ruoliFTCMKT.contains(UserInfo.getUserRoleId()) && usernameOwnerST == 'eric.gardini@bticino.com' && (areaCompetenza == 'M1' || areaCompetenza == 'M2')){
                                 System.debug('Slantini M12'); 
                                 projToUpdate.OwnerId = usernameUserMap.get(mercatoUserMap.get('M1 e M2'));projectsToUpdateList.add(projToUpdate);
                                 System.debug('Slantini M12 '+usernameUserMap.get(mercatoUserMap.get('M1 e M2')));
                             }else if(ruoliFTCMKT.contains(UserInfo.getUserRoleId()) && usernameOwnerST == 'eric.gardini@bticino.com' && (areaCompetenza == 'M3' || areaCompetenza == 'M4')){
                                 System.debug('Slantini M34');
                                 projToUpdate.OwnerId = usernameUserMap.get(mercatoUserMap.get('M3 e M4'));projectsToUpdateList.add(projToUpdate);
                                 System.debug('Slantini M34 '+ usernameUserMap.get(mercatoUserMap.get('M3 e M4')));
                             }
                             //}
                         }
                     }

                 }
             }
         }
         if(projectsToUpdateList.size()>0)
            update projectsToUpdateList;
     }
    
    static List<Territory2> getValidTerrByName(String prv) {
    
        prv = '%-' + prv;
        
        //20/01/2023:ABorsani:added to exclude DIY territory from results
        String DIYFilter = Cost.DIY_REGION_STARTS_WITH+'_%';
        //
        
        //20/01/2023:ABorsani:updated to exclude DIY territory from results
        return [SELECT  Name, Z_MacroArea__c
                FROM    Territory2
                WHERE   Name LIKE :prv and (NOT DeveloperName like :DIYFilter)
                LIMIT 1];
    }
    
    static Z_Progetto__c getProject4Terr(Z_Progetto__c prg) {
        
        return [SELECT  Z_Provincia__c, Z_Region_Cliente__c, Z_Nazione__c
                FROM    Z_Progetto__c
                WHERE   Id = :prg.Id
        ];
    }
    
    static List<Z_Clienti_Coinvolti__c> getCliCoinvAggiud(Z_Progetto__c prg) {
        
        //ftrapani modificata query, aggiunto Fase_Ruolo__c = 'Aggiudicatario'
        return [SELECT  Z_Region__c, Fase_Ruolo__c
                FROM    Z_Clienti_Coinvolti__c
                WHERE   Fase_Ruolo__c = 'Aggiudicatario' AND
                        Z_Ruolo_Cliente__c IN (:Cost.RUOLO_CLIENTE_Installatore, :Cost.RUOLO_CLIENTE_Costruttore) AND
                        Z_Progetto__c = :prg.Id
                ORDER BY Z_Region__c ASC];
    }
    
    public static void projectLeader4Vertical(List<Z_Progetto__c> newProjectList) {
         List<Prg_AssegnazionePL__mdt> titolarePrg =  [SELECT Mercato__c, Username__c FROM Prg_AssegnazionePL__mdt];
         Map<String,String> mercatoUserMap = new Map<String,String>();
         for (Prg_AssegnazionePL__mdt prgTit :titolarePrg ) {
             mercatoUserMap.put(prgTit.mercato__c,prgTit.username__c);
         }

         Map<String,String> userAreaMap = new  Map<String,String>();
         Map<String,String> usernameUserMap = new  Map<String,String>();

         for(User u : [SELECT Id, UserRoleId, UserRole.Name, Z_Area__c,  Username FROM User WHERE IsActive=TRUE AND Z_Dimissionario__c=FALSE]){
             userAreaMap.put(u.Id,u.Z_Area__c); //mappa user/area
             usernameUserMap.put(u.Username,u.Id);
         }

        //Step 1 recupero current user e verifico area apartenenza
        String userId = UserInfo.getUserId();
        String userArea = userAreaMap.get(userId);

        List<Z_Progetto__c> projectsToUpdateList = new List<Z_Progetto__c>();
        List<Z_Progetto__c> projectCommPopolatoList = new List<Z_Progetto__c>();
        List<Z_Progetto__c> projectNoCommittenteList = new List<Z_Progetto__c>();
        Set<Id> committentiIdSet = new Set<Id>();
        Set<Id> studiTecniciIdSet = new Set<Id>();

        System.debug('projectLeader4Vertical userArea ' + userArea);
        //1.2 controllo utente non vertical
        if(String.isNotBlank(userArea) && !userArea.equalsIgnoreCase('RE') && !userArea.equalsIgnoreCase('PR') && !userArea.equalsIgnoreCase('IN')){
            for(Z_Progetto__c progetto : newProjectList) {
                //2.1 - committente popolato, mi creo lista
                if(progetto.Z_Account__c!=null){
                    projectCommPopolatoList.add(progetto);
                    committentiIdSet.add(progetto.Z_Account__c);
                }
                else if(progetto.StudioTecnico__c!=null){
                    projectNoCommittenteList.add(progetto);
                    studiTecniciIdSet.add(progetto.StudioTecnico__c);
                }
            }

            if(projectCommPopolatoList.size()>0){
                List<Account> committentiList = [SELECT Name, Id, OwnerId, Owner.UserRole.Name, Owner.Z_Area__c, Z_Macrocategoria__c FROM Account WHERE id IN :committentiIdSet];
                updateOwner(projectCommPopolatoList,committentiList,mercatoUserMap,usernameUserMap,true);
            }
            if(projectNoCommittenteList.size()>0){
                List<Account> studiTecniciList = [SELECT Name, Id, OwnerId, Owner.UserRole.Name, Owner.Z_Area__c, Z_Macrocategoria__c FROM Account WHERE id IN :studiTecniciIdSet];
                updateOwner(projectNoCommittenteList,studiTecniciList,mercatoUserMap,usernameUserMap,false);
            }

        }
     }



    // MMARINELLI 20181120 metodo che sostituisce il calcolo della suddivisione dei potenziali INIZIO
    // dato il nuovo oggetto Potenziale__c
    public static void creaRecordPotenziale(List<Z_Progetto__c> listNew, Map<Id,Z_Progetto__c> mapOld){
        set<String> setMercato      = new set<String>();
        set<String> setCategoria    = new set<String>();
        set<Id> setProgettoId       = new set<Id>();
        map<String,Decimal> mapNumPoten    = new map<String,Decimal>();
        list<Incidenza__mdt> listIncidenze = new list<Incidenza__mdt>();
        String queryIncidenze = '';
        list<Potenziale__c> listPotenziale2Create = new list<Potenziale__c>();
        list<Potenziale__c> listPotenziale2Update = new list<Potenziale__c>();
        list<Potenziale__c> listPotenziale2Delete = new list<Potenziale__c>();
        boolean bDelete = false;
        boolean bUpdate = false;
        boolean bUpdate2= false;

        Map<Id,String> idProjectOptionMap = new Map<Id,String>();
        Boolean isOk4Creation = false;
        List<Z_Progetto__c> prjToProcessList = new  List<Z_Progetto__c>();
        for(Z_Progetto__c myProgetto: listNew){

            if(mapOld == null && string.isNotBlank(myProgetto.Z_Mercato__c) && string.isNotBlank(myProgetto.Z_Categoria_Lavoro__c) && myProgetto.Z_Potenziale_IE__c != null){
                idProjectOptionMap.put(myProgetto.Id,'New');
                isOk4Creation = true;
            } else  if(mapOld != null && string.isNotBlank(myProgetto.Z_Mercato__c) && string.isNotBlank(myProgetto.Z_Categoria_Lavoro__c) && myProgetto.Z_Potenziale_IE__c != null
                    && myProgetto.Z_Categoria_Lavoro__c != mapOld.get(myProgetto.Id).Z_Categoria_Lavoro__c){
                idProjectOptionMap.put(myProgetto.Id,'OldChangeCatLavoro');
                isOk4Creation = true;
            } else if(mapOld != null && string.isNotBlank(myProgetto.Z_Mercato__c) && string.isNotBlank(myProgetto.Z_Categoria_Lavoro__c)
                    && myProgetto.Z_Potenziale_IE__c != null
                    && myProgetto.Z_Categoria_Lavoro__c == mapOld.get(myProgetto.Id).Z_Categoria_Lavoro__c
                    && myProgetto.Z_Potenziale_IE__c != mapOld.get(myProgetto.Id).Z_Potenziale_IE__c){
                idProjectOptionMap.put(myProgetto.Id,'OldSameCatLavoro');
                isOk4Creation = true;
            }

            if(isOk4Creation){
                setProgettoId.add(myProgetto.Id);

                setCategoria.add(myProgetto.Z_Categoria_Lavoro__c);

                prjToProcessList.add(myProgetto);

            }

        }

        if(prjToProcessList.size()>0){

            AggregateResult[] numPotenziali = [SELECT Progetto__c prg, COUNT(Id) numPot FROM Potenziale__c WHERE Progetto__c IN: setProgettoId GROUP BY Progetto__c];
            for(AggregateResult myAggr : numPotenziali){
                mapNumPoten.put((String)myAggr.get('prg'),(Decimal)myAggr.get('numPot'));
            }

            queryIncidenze = 'SELECT Id,Mercato__c,Categoria__c,Famiglia__c,Incidenza__c FROM Incidenza__mdt WHERE Incidenza__c <> 0';

            if(!setCategoria.isEmpty()){
                queryIncidenze = queryIncidenze + ' AND Categoria__c IN: setCategoria';
            }
            queryIncidenze = queryIncidenze + ' LIMIT 999';

            listIncidenze = Database.query(queryIncidenze);
            if(listIncidenze.isEmpty()){return;}

            for(Z_Progetto__c myProgetto: prjToProcessList){
                bDelete = true;
                bUpdate = true;

                list<Potenziale__c> listOldPotenziale = new list<Potenziale__c>();
                list<Potenziale__c> listOldPotenziale2Upd = new list<Potenziale__c>();
                for(Incidenza__mdt myIncidenza : listIncidenze){
                    Potenziale__c newPotenziale = new Potenziale__c();
                    if(idProjectOptionMap.get(myProgetto.Id) == 'New'){
                    //if(mapOld == null && string.isNotBlank(myProgetto.Z_Mercato__c) && string.isNotBlank(myProgetto.Z_Categoria_Lavoro__c) && myProgetto.Z_Potenziale_IE__c != null){
                        if(myProgetto.Z_Categoria_Lavoro__c == myIncidenza.Categoria__c && myProgetto.Z_Mercato__c == myIncidenza.Mercato__c){
                            newPotenziale = inserisciRecordPotenziale(myProgetto.Id,myProgetto.Z_Potenziale_IE__c,myIncidenza);
                            if(newPotenziale != null){
                                listPotenziale2Create.add(newPotenziale);
                            }
                        }
                    }
                    //else if(mapOld != null && string.isNotBlank(myProgetto.Z_Mercato__c) && string.isNotBlank(myProgetto.Z_Categoria_Lavoro__c) && myProgetto.Z_Potenziale_IE__c != null && myProgetto.Z_Categoria_Lavoro__c != mapOld.get(myProgetto.Id).Z_Categoria_Lavoro__c){
                    else if(idProjectOptionMap.get(myProgetto.Id) == 'OldChangeCatLavoro'){
                        if(bDelete){
                            listOldPotenziale = cancellaRecordPotenziale(myProgetto.Id);
                            //MMARINELLI 20220518 - BICSWT-1337 Evitare cancellazione in fase di chiusura forzata
                            if(!listOldPotenziale.isEmpty() && myProgetto.Z_Stato_dell_Opportunit__c != 'CHIUSURA FORZATA'){listPotenziale2Delete.addAll(listOldPotenziale);}
                            bDelete = false;
                        }
                        if(myProgetto.Z_Categoria_Lavoro__c == myIncidenza.Categoria__c && myProgetto.Z_Mercato__c == myIncidenza.Mercato__c){
                            newPotenziale = inserisciRecordPotenziale(myProgetto.Id,myProgetto.Z_Potenziale_IE__c, myIncidenza);
                            if(newPotenziale != null){listPotenziale2Create.add(newPotenziale);}
                        }


                    }
                    //else if(mapOld != null && string.isNotBlank(myProgetto.Z_Mercato__c) && string.isNotBlank(myProgetto.Z_Categoria_Lavoro__c) && myProgetto.Z_Potenziale_IE__c != null && myProgetto.Z_Categoria_Lavoro__c == mapOld.get(myProgetto.Id).Z_Categoria_Lavoro__c && myProgetto.Z_Potenziale_IE__c != mapOld.get(myProgetto.Id).Z_Potenziale_IE__c ){
                    else if(idProjectOptionMap.get(myProgetto.Id) == 'OldSameCatLavoro'){
                        if(!mapNumPoten.containsKey(myProgetto.Id)){newPotenziale = inserisciRecordPotenziale(myProgetto.Id,myProgetto.Z_Potenziale_IE__c,myIncidenza);if(newPotenziale != null){listPotenziale2Create.add(newPotenziale);}}
                        else{
                            if(bUpdate){
                                listOldPotenziale2Upd = aggiornaRecordPotenziale(myProgetto.Id,myProgetto.Z_Potenziale_IE__c,mapOld.get(myProgetto.Id).Z_Potenziale_IE__c,listIncidenze);

                                if(!listOldPotenziale2Upd.isEmpty()){
                                    listPotenziale2Update.addAll(listOldPotenziale2Upd);
                                }
                                bUpdate = false;
                                VariabiliStatiche.runSuddividiPotenziale = true;
                            }
                        }
                    }
                }
            }
            if(!listPotenziale2Delete.isEmpty()){delete listPotenziale2Delete;}

            system.debug(' creaRecordPotenziale ' + listPotenziale2Create);

            if(!listPotenziale2Create.isEmpty()){
                insert listPotenziale2Create;
            }
            if(!listPotenziale2Update.isEmpty()){
                update listPotenziale2Update;
            }
        }
    }
    public static Potenziale__c inserisciRecordPotenziale(Id progId, Decimal potenzialeIE, Incidenza__mdt inc){
        Potenziale__c ret = new Potenziale__c();
        ret.Progetto__c = progId;
        //ret.Mercato__c = inc.Mercato__c;
        ret.Famiglia__c = inc.Famiglia__c;
        ret.PotenzialeFTC__c = potenzialeIE * inc.Incidenza__c;
        ret.Potenziale__c = potenzialeIE * inc.Incidenza__c;
        return ret;
    }
    public static list<Potenziale__c> cancellaRecordPotenziale(Id progId){
        list<Potenziale__c> ret = new list<Potenziale__c>();
        ret = [SELECT Id FROM Potenziale__c WHERE Progetto__c =: progId];
        return ret;
    }
    public static list<Potenziale__c> aggiornaRecordPotenziale(Id progId,Decimal potenzialeIE,Decimal potenzialeIEold, List<Incidenza__mdt> listInc){
        list<Potenziale__c> ret = new list<Potenziale__c>();
        ret = [SELECT Id,PotenzialeFTC__c,Potenziale__c,Famiglia__c, Progetto__r.Z_Categoria_Lavoro__c, Progetto__r.Z_Mercato__c
                FROM Potenziale__c WHERE Progetto__c =: progId];
        integer i = 0;
        for(Potenziale__c myPot : ret){
            i=i+1;
            if(myPot.PotenzialeFTC__c==null)
                myPot.PotenzialeFTC__c = 0;
            if(myPot.Potenziale__c==null)
                myPot.Potenziale__c = 0;
            if(potenzialeIE==null) potenzialeIE = 0;
            if(potenzialeIEold==null || potenzialeIEold==0) potenzialeIEold = 1;

            //myPot.PotenzialeFTC__c = potenzialeIE * inc.Incidenza__c;
            //myPot.Potenziale__c = potenzialeIE * inc.Incidenza__c;
            if(myPot.PotenzialeFTC__c != 0){
                myPot.PotenzialeFTC__c = myPot.PotenzialeFTC__c * (potenzialeIE / potenzialeIEold);
            }
            else{
                for(Incidenza__mdt myInc: listInc){
                    if(myPot.Progetto__r.Z_Categoria_Lavoro__c == myInc.Categoria__c
                        && myPot.Famiglia__c == myInc.Famiglia__c
                        && myPot.Progetto__r.Z_Mercato__c == myInc.Mercato__c
                    ){
                        myPot.PotenzialeFTC__c = potenzialeIE * myInc.Incidenza__c;
                        break;
                    }
                }
            }

            if(myPot.Potenziale__c != 0){
                myPot.Potenziale__c = myPot.Potenziale__c * (potenzialeIE / potenzialeIEold);
            }
            else{
                for(Incidenza__mdt myInc: listInc){
                    if(myPot.Progetto__r.Z_Categoria_Lavoro__c == myInc.Categoria__c
                        && myPot.Famiglia__c == myInc.Famiglia__c
                        && myPot.Progetto__r.Z_Mercato__c == myInc.Mercato__c
                    ){
                        myPot.Potenziale__c = potenzialeIE * myInc.Incidenza__c;
                        break;
                    }
                }
            }
        }
        return ret;
    }
    // MMARINELLI 20181120 metodo che sostituisce il calcolo della suddivisione dei potenziali FINE


    //ftrapani 20181127: metodo che sostituisce Progetto_BD_Abilita_Canc_in_Aggiudicata_e_Esecuzione, già modificato da Roberto.
    public static void abilitaCancAggiudicataEsecuzione(List<Z_Progetto__c> triggerOld){

        // 14.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
        if(gestioneParcoUtenti.isRunParcoClienti()) return;

        for(Z_Progetto__c prg : triggerOld ){
            if(prg.Z_Stato_dell_Opportunit__c == 'AGGIUDICATA' || prg.Z_Stato_dell_Opportunit__c == 'ESECUZIONE') {
                PRG_RIS__c pris = PRG_RIS__c.getInstance();
                if(UserInfo.GetFirstName() != pris.PRG_RIS_UTENTE_DSI__c) {prg.addError('ATTENZIONE: non avete i privilegi per cancellare il Progetto essendo lo stato AGGIUDICATA o ESECUZIONE! Contattare il responsabile Progetti o l\'Amministrazione');}
            }
        }

    }

    public static void calcolaAreaCompetenza (List<Z_Progetto__c> triggerNew) {
        
        String debugPrefix = '### '+CLASS_NAME+'.calcolaAreaCompetenza ';
        
        System.debug(debugPrefix);
        // 14.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
        if(gestioneParcoUtenti.isRunParcoClienti()) return;

        //03/05/2016:ABorsani:effettuo il bypass del trigger per le integrazioni
        if (!TriggerUtilities.isDisableForUser() || TriggerUtilities.isBypassTrigger) {

            if(VariabiliStatiche.runAggiornaRegionDiCompetenzaProgetti == false) {

                Z_Progetto__c prg = triggerNew[0];
                // Se non ci sono IQ Aggiudicatari riportiamo la Region dell'indirizzo di Lavoro se questa è valorizzata
                // altrimenti la Region del Cliente di Riferimento
                Integer cont = 0;
                String prv;
                String naz;
                String region;
                String regComp;
                Set<string> sRegion = new Set<String>();
                List<String> listRegion = new List<String>();
                
                List<Z_Clienti_Coinvolti__c> clientiCoinvoltiList = getCliCoinvAggiud(prg);
                system.debug('ALB - '+ clientiCoinvoltiList);

                try {
                    if(clientiCoinvoltiList.isEmpty()) {
                        
                        Z_Progetto__c prj = getProject4Terr(prg);
                        prv = prj.Z_Provincia__c;
                        naz = prj.Z_Nazione__c;
                        
                        if(prv != null && prv != '' && naz == 'IT') {
                            
                            List<Territory2> terrList = getValidTerrByName(prv);
                            
                            if(!terrList.isEmpty()){
                                
                                system.debug(debugPrefix+'terrList '+terrList);
                                
                                region = terrList[0].Z_MacroArea__c;
                                system.debug(debugPrefix+'region ' + region);
                                VariabiliStatiche.runAggiornaRegionDiCompetenzaProgetti = true;
                                update new Z_Progetto__c(Id = prg.Id, Z_AreaCompetenza__c = region);
                            }/*Migrazione Territory CHECK*/
 
                        } else if (naz == 'VA' || naz == 'SM') { //Roberto 24/02/2012 per gestione BICSWT-905
                          VariabiliStatiche.runAggiornaRegionDiCompetenzaProgetti = true;
                          update new Z_Progetto__c(Id = prg.Id, Z_AreaCompetenza__c = 'M3');
                        } else {
                          VariabiliStatiche.runAggiornaRegionDiCompetenzaProgetti = true;
                          update new Z_Progetto__c(Id = prg.Id, Z_AreaCompetenza__c = 'EST');
                        }
                      }
                } catch (Exception e) { prg.addError( SystemMessage.getErrorString( 'Region competenza ',e ) );}
            }
        }
    }

    public static void gestisciCC(List<Z_Progetto__c> newProjectList, Map<Id, Z_Progetto__c> oldProjectMap){


        Set<Id> idProjectSet = new Set<Id>();
        for(Z_Progetto__c progNew : newProjectList){
            //BicsSwitchOn ID 163 aggiunto controllo old new
            Z_Progetto__c oldProject = oldProjectMap.get(progNew.Id);
            if(oldProject.Z_ClientiCoinvolti__c!=progNew.Z_ClientiCoinvolti__c){
                idProjectSet.add(progNew.Id);
            }

        }

        if(idProjectSet.size()>0){
            List<Z_Clienti_Coinvolti__c> ccList = [SELECT Id,Z_Account__c, Z_Progetto__c FROM Z_Clienti_Coinvolti__c WHERE Z_Progetto__c IN :idProjectSet];
            Set<Id> setAccount = new Set<Id>();
            if(ccList.size()>0){
                for(Z_Clienti_Coinvolti__c cc : ccList){
                    setAccount.add(cc.Z_Account__c);
                }
            }



            Map<Id,Account> mapAccount = new Map<Id,Account>();
            List<Account> accountList = [SELECT Id, Name FROM Account WHERE Id IN :setAccount];
            for(Account acc: accountList){
                mapAccount.put(acc.id,acc);
            }


            for(Z_Progetto__c progNew : newProjectList){
                Z_Progetto__c oldProject = oldProjectMap.get(progNew.Id);
                if(oldProject.Z_ClientiCoinvolti__c!=progNew.Z_ClientiCoinvolti__c){
                    if(ccList.size()>0){
                        String stringCC1 = '';
                        String stringCC2 = '';
                        for(Z_Clienti_Coinvolti__c cc : ccList){
                            if(cc.Z_Progetto__c == progNew.Id){
                                Account accountCC = mapAccount.get(cc.Z_Account__c);

                                if(String.isBlank(stringCC1) || ((accountCC.Name).length()+stringCC1.length()+1)<=255){
                                    stringCC1 += accountCC.Name+'_';
                                }
                                else if (String.isBlank(stringCC2) || ((accountCC.Name).length()+stringCC2.length()+1)<=255){stringCC2 += accountCC.Name+'_';}


                            }
                        }
                        if(String.isNotBlank(stringCC1))
                            progNew.Z_Clienti_Coinvolti_1__c = stringCC1.removeEnd('_');
                        if(String.isNotBlank(stringCC2)){progNew.Z_Clienti_Coinvolti_2__c = stringCC2.removeEnd('_');}

                    }
                }
            }
        }
    }

    public static void valorizzaNomeNormalizzato(List<Z_Progetto__c> ListNew, Map<Id,Z_Progetto__c> mapOld){
        for(Z_Progetto__c newProgetto : ListNew){
            if(mapOld == null){
                newProgetto.Z_Nome_Opportunit_Norm__c = newProgetto.Z_Provincia__c + ' ' + newProgetto.Z_citta__c + ' ' + newProgetto.Z_Mercato__c + ' ' + newProgetto.Z_Settore_di_Mercato__c + ' ' + newProgetto.Z_Categoria_Lavoro__c + ' ' + newProgetto.Z_Tipo_Lavoro__c + ' ' + newProgetto.Name;
                newProgetto.NomeDeduplica__c = newProgetto.Name;
            }
            else{
                if(
                    newProgetto.Z_citta__c != mapOld.get(newProgetto.Id).Z_citta__c
                    || newProgetto.Z_Provincia__c != mapOld.get(newProgetto.Id).Z_Provincia__c
                    || newProgetto.Z_Mercato__c != mapOld.get(newProgetto.Id).Z_Mercato__c
                    || newProgetto.Z_Settore_di_Mercato__c != mapOld.get(newProgetto.Id).Z_Settore_di_Mercato__c
                    || newProgetto.Z_Categoria_Lavoro__c != mapOld.get(newProgetto.Id).Z_Categoria_Lavoro__c
                    || newProgetto.Z_Tipo_Lavoro__c != mapOld.get(newProgetto.Id).Z_Tipo_Lavoro__c
                    || newProgetto.Tipologia_Struttura__c != mapOld.get(newProgetto.Id).Tipologia_Struttura__c
                    || newProgetto.Name != mapOld.get(newProgetto.Id).Name
                ){
                    newProgetto.Z_Nome_Opportunit_Norm__c = newProgetto.Z_Provincia__c + ' ' + newProgetto.Z_citta__c + ' ' + newProgetto.Z_Mercato__c + ' ' + newProgetto.Z_Settore_di_Mercato__c + ' ' + newProgetto.Z_Categoria_Lavoro__c + ' ' + newProgetto.Z_Tipo_Lavoro__c + ' ' + newProgetto.Name;
                    newProgetto.NomeDeduplica__c = newProgetto.Name;
                }
            }
        }
    }

    //LaTrap Bicswt-794 controllo aggiudicatari al cambio fase del progetto
    public static void verificaAggiudicatari(List<Z_Progetto__c> progettiList,  Map<Id, Z_Progetto__c> oldProjectMap){

        Set<Id> projectIdSet = new Set<Id>();
        for(Z_Progetto__c prog : progettiList){
            Z_Progetto__c oldProject = new Z_Progetto__c();
            if(oldProjectMap!=null){
                oldProject = oldProjectMap.get(prog.Id);
            }
            if((oldProjectMap==null && prog.Z_Stato_dell_Opportunit__c=='AGGIUDICATA') || (oldProjectMap!=null && prog.Z_Stato_dell_Opportunit__c=='AGGIUDICATA' && prog.Z_Stato_dell_Opportunit__c!=oldProject.Z_Stato_dell_Opportunit__c)){
                projectIdSet.add(prog.Id);
            }

        }

        if(projectIdSet.size()>0){
            List<Z_Progetto__c> progettiCCList = [SELECT Id, (SELECT Id, Fase_Ruolo__c FROM Z_Clienti_Coinvolti__r WHERE Fase_Ruolo__c = 'Aggiudicatario' AND Z_Ruolo_Cliente__c IN ('Installatore','Installatore di Automazione')) FROM Z_Progetto__c WHERE Id IN:projectIdSet];

            if(progettiCCList.size()>0){
                for(Z_Progetto__c prog : progettiList) {
                    for (Z_Progetto__c proj : progettiCCList) {
                        if (proj.Z_Clienti_Coinvolti__r.size() == 0 && prog.id== proj.Id) {
                            prog.Z_Stato_dell_Opportunit__c = oldProjectMap.get(prog.Id).Z_Stato_dell_Opportunit__c;
                            prog.addError('Impossibile impostare la fase "Aggiudicata" senza almeno un installatore aggiudicatario.');
                        }
                    }
                }
            }
        }

    }

    //SLantini::BICSWT-1471 Progetto - Nuovi campi per misura prescrizione
    public static void handlerAttivitaPrescrizioneTerminata(list<Z_Progetto__c> NewProject, Map<Id, Z_Progetto__c> OldProjectMap){
        System.debug('SLantini 1471 start');
        Date oggi = Date.today();
        String anno = String.valueOf(oggi.year());
        for(Z_Progetto__c Prog : NewProject){
            if(prog.Attivita_prescrizione_terminata__c != oldProjectMap.get(prog.Id).Attivita_prescrizione_terminata__c && prog.Attivita_prescrizione_terminata__c == true){
                Prog.Z_ACD_KAP__c = Userinfo.getUserId();
                prog.Data_fine_prescrizione__c = oggi;
                Prog.Z_Anno_di_competenza__c = anno;
            }else if(prog.Attivita_prescrizione_terminata__c != oldProjectMap.get(prog.Id).Attivita_prescrizione_terminata__c && prog.Attivita_prescrizione_terminata__c == false){
                Prog.Z_ACD_KAP__c = null;
                prog.Data_fine_prescrizione__c = null;
                prog.Z_Anno_di_competenza__c = null;
            }
        }

    }
}