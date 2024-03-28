/**
*   Autore:
*   Data creazione:
*   Descrizione:        contiene logiche richiamate dal trigger relativo all'oggetto Trattativa__c
*   Classi di test:     TEST_TrattativaHandler
*
**/
public without sharing class TrattativaHandler {

    public static boolean AU1Run = true;

    public static void sharingTrattativa(List<Trattativa__c> listNew, Map<Id, Trattativa__c> mapOld) {
        Set<Id> setTrattId = new Set<Id>();
        Set<Id> idAccounts = new Set<Id>();//BICSWITCHON
        Set<Id> setTrattId2Del = new Set<Id>();
        List<Trattativa__c> listTratt = new List<Trattativa__c>();
        Set<Id> user2Share = new Set<Id>();
        Map<Id, Set<Id>> mapTrattUser2Share = new Map<Id, Set<Id>>();
        List<Trattativa__Share> share2Insert = new List<Trattativa__Share>();
        List<Trattativa__Share> share2Delete = new List<Trattativa__Share>();

        for (Trattativa__c myTratt : listNew) {
            setTrattId.add(myTratt.Id);
            //if(mapOld!=null){
            if (mapOld != null && (mapOld.get(myTratt.Id).Sede_Invio_MO_NC__c != myTratt.Sede_Invio_MO_NC__c || mapOld.get(myTratt.Id).GG_Punto_Vendita__c != myTratt.GG_Punto_Vendita__c)) {
                setTrattId2Del.add(myTratt.Id);
            }
        }
        if (!setTrattId.isEmpty()) {
            listTratt = [SELECT Id,OwnerId,Sede_Invio_MO_NC__c,Sede_Invio_MO_NC__r.OwnerId,GG_Punto_Vendita__c,GG_Punto_Vendita__r.OwnerId FROM Trattativa__c WHERE Id IN:setTrattId];
        }
        for (Trattativa__c myTratt : listTratt) {
            user2Share = new Set<Id>();
            if (string.isNotBlank(myTratt.Sede_Invio_MO_NC__c)) {
                idAccounts.add(myTratt.Sede_Invio_MO_NC__c);//BICSWITCHON
                user2Share.add(myTratt.Sede_Invio_MO_NC__r.OwnerId);
            }
            if (string.isNotBlank(myTratt.GG_Punto_Vendita__c)) {
                idAccounts.add(myTratt.Sede_Invio_MO_NC__c);//BICSWITCHON
                user2Share.add(myTratt.GG_Punto_Vendita__r.OwnerId);
            }
            if (!user2Share.isEmpty()) {
                mapTrattUser2Share.put(myTratt.Id, user2Share);
            }
        }

        //BICSWITCHON
        Utility__c utility = Utility__c.getInstance();
        if(!idAccounts.isEmpty()) { //MRicotta Problemi query 06/05/2021
            List<AccountTeamMember> teamAccount = [SELECT Id, UserId, TeamMemberRole, AccountId FROM AccountTeamMember WHERE AccountId IN :idAccounts AND TeamMemberRole=:utility.Ruolo_Supervisore__c ];
            if (teamAccount!=null && teamAccount.size()>0){
                for (Trattativa__c myTratt : listTratt){
                    user2Share = mapTrattUser2Share.get(myTratt.Id)==null? new Set<Id>() : mapTrattUser2Share.get(myTratt.Id);
                    for(AccountTeamMember atm : teamAccount){
                        if(atm.AccountId == myTratt.Sede_Invio_MO_NC__c || atm.AccountId == myTratt.GG_Punto_Vendita__c){
                            user2Share.add(atm.UserId);
                        }
                    }
                    mapTrattUser2Share.put(myTratt.Id, user2Share);
                }
            }
        }

        if (!setTrattId2Del.isEmpty()) {
            share2Delete = [SELECT Id FROM Trattativa__Share WHERE AccessLevel != 'All' AND RowCause!='Rule' AND ParentId = :setTrattId2Del];
        }

        if (share2Delete.size()>0) {
            delete share2Delete;
        }

        for (Trattativa__c myTratt : listTratt) {
            if (mapOld == null || (mapOld != null && (mapOld.get(myTratt.Id).Sede_Invio_MO_NC__c != myTratt.Sede_Invio_MO_NC__c || mapOld.get(myTratt.Id).GG_Punto_Vendita__c != myTratt.GG_Punto_Vendita__c))) {
                if (mapTrattUser2Share.get(myTratt.Id) != null) {
                    for (Id userId : mapTrattUser2Share.get(myTratt.Id)) {
                        if (userId != myTratt.OwnerId) {
                            Trattativa__Share myShare = new Trattativa__Share();
                            myShare.ParentId = myTratt.Id;
                            myShare.UserOrGroupId = userId;
                            myShare.AccessLevel = 'Edit';
                            share2Insert.add(myShare);
                        }
                    }
                }
            }
        }
        /*if(mapOld==null || (mapOld!=null && ( || ))  ){
            for(Id myId : mapTrattUser2Share.keySet()){
                for(Id userId: mapTrattUser2Share.get(myId)){
                    Trattativa__Share myShare = new Trattativa__Share();
                    myShare.ParentId = myId;
                    myShare.UserOrGroupId = userId;
                    myShare.AccessLevel = 'Edit';
                    share2Insert.add(myShare);

                }
            }
        }*/


        if (!share2Insert.isEmpty()) {
            insert share2Insert;
        }

    }
    public static void CheckRevocaFlag(List<Trattativa__c> listNew, Map<Id, Trattativa__c> mapOld) {
        Map<Id, Trattativa__c> mapOpptyMO = new Map<Id, Trattativa__c>();
        Map<Id, Trattativa__c> mapOpptyNC = new Map<Id, Trattativa__c>();
        Map<Id, Trattativa__c> mapOpptyEX = new Map<Id, Trattativa__c>();
        for (Trattativa__c opp : listNew) {
            //Verifico se la trattativa sia appena stata revocata
            if (opp.Revoca__c && !mapOld.get(opp.Id).Revoca__c) {
                //Modalità di recupero diversa da "Fattura Passiva"
                if (opp.Modalita_recupero__c <> 'MR03') {
                    if (opp.Modalita_recupero__c == 'MR01') {
                        mapOpptyMO.put(opp.Id, opp);
                    } else if (opp.Modalita_recupero__c == 'MR02') {
                        mapOpptyNC.put(opp.Id, opp);
                    } else if (opp.Modalita_recupero__c == 'MR04') {
                        mapOpptyEX.put(opp.Id, opp);
                    }
                }
            }

            if (!mapOpptyMO.isEmpty()) {
                //Recupero le opportunità con eventualmente la prima erogazione MO proveniente da eSic
                Map<Id, Trattativa__c> mapOpptyErogMO = new Map<Id, Trattativa__c>(
                [
                        SELECT id, (SELECT id FROM CodiciMaterialeOmaggioTrattative__r WHERE Z_Importo_Ordine_Cliente__c > 0 limit 1)
                        FROM Trattativa__c
                        WHERE id in :mapOpptyMO.keySet()
                ]);
                //Verifico se le opportunità debbano avere lo stato Revocata€
                for (Id idOpp : mapOpptyMO.keyset()) {
                    if (!mapOpptyErogMO.get(idOpp).CodiciMaterialeOmaggioTrattative__r.isEmpty()) {
                        mapOpptyMO.get(idOpp).Erogazione_Terminata__c = true;
                    } else (mapOpptyMO.get(idOpp).Fase__c = '06');
                }
            } //if(!mapOpptyMO.isEmpty())
            if (!mapOpptyNC.isEmpty()) {
                //Recupero le opportunità con eventualmente la prima erogazione NC proveniente da eSic
                Map<Id, Trattativa__c> mapOpptyErogNC = new Map<Id, Trattativa__c>(
                [
                        SELECT id, (SELECT id FROM Erogazioni_recupero_Note_di_Credito__r LIMIT 1)
                        FROM Trattativa__c
                        WHERE id IN :mapOpptyNC.keySet()
                ]);

                //Verifico se le opportunità debbano avere lo stato Revocata€
                for (Id idOpp : mapOpptyNC.keyset()) {
                    if (!mapOpptyErogNC.get(idOpp).Erogazioni_recupero_Note_di_Credito__r.isEmpty()) {
                        mapOpptyNC.get(idOpp).Erogazione_Terminata__c = true;
                    } else {
                        (mapOpptyNC.get(idOpp).Fase__c = '06');
                    }
                }
            } //if(!mapOpptyNC.isEmpty())

            if (!mapOpptyEX.isEmpty()) {
                //Recupero le opportunità con eventualmente la prima erogazione EX proveniente da eSic
                Map<Id, Trattativa__c> mapOpptyErogEX = new Map<Id, Trattativa__c>([SELECT id, (SELECT id FROM Erogazioni_recupero_Extra_sconto__r LIMIT 1) FROM Trattativa__c WHERE id IN :mapOpptyEX.keySet()]);

                //Verifico se le opportunità debbano avere lo stato Revocata€
                for (Id idOpp : mapOpptyEX.keyset()) {
                    if (!mapOpptyErogEX.get(idOpp).Erogazioni_recupero_Extra_sconto__r.isEmpty()) {
                        mapOpptyEX.get(idOpp).Erogazione_Terminata__c = true;
                    } else {
                        (mapOpptyEX.get(idOpp).Fase__c = '06');
                    }
                } //if(!mapOpptyEX.isEmpty())
            }
        }
    }

    public static void accountChange(List<Trattativa__c> listNew, Map<Id, Trattativa__c> mapOld) {

        if (!VariabiliStatiche.runAfterDelOpty && !VariabiliStatiche.stopCalloutWsSconti && !VariabiliStatiche.runRecScontistica) {
            List<Trattativa__c> trattative = listNew;

            Trattativa__c trattativa = trattative.get(0);

            //if(trattative.size()==1 && trattativa.Canale__c!=null  && ((trattativa.Canale__c=='Sell in' && mapOld.get(trattativa.Id).Cliente__c!=trattativa.Cliente__c) || (trattativa.Canale__c=='Sell out' && mapOld.get(trattativa.Id).GG_Punto_Vendita__c!=trattativa.GG_Punto_Vendita__c))){
            if (
                    trattative.size() == 1 && trattativa.Canale__c != null &&
                            (
                                    (trattativa.Canale__c == 'Sell in' && mapOld.get(trattativa.Id).Cliente__c != trattativa.Cliente__c) ||
                                            (trattativa.Canale__c == 'Sell out' && mapOld.get(trattativa.Id).GG_Punto_Vendita__c != trattativa.GG_Punto_Vendita__c) ||
                                            (trattativa.Ricalcola__c && mapOld.get(trattativa.Id).Ricalcola__c != trattativa.Ricalcola__c)
                            )
                    ) {

                List<Z_Righe_MDN__c> righe = [SELECT Id, Trattativa__c, Z_Prodotto__c, Z_Sconto_GG__c, Z_Sottogruppo__c FROM Z_Righe_MDN__c WHERE Trattativa__c = :trattativa.Id];
                Set<Id> setRighe = new Set<Id>();
                for (Z_Righe_MDN__c riga : righe) {
                    setRighe.add(riga.Id);
                    VariabiliStatiche.runRecScontistica = true;
                    VariabiliStatiche.runCopiaGGRif = true;
                }
                if (!setRighe.isEmpty()) {
                    CalloutTrigger_RigheMDNSconto.WS_Sconto(trattativa.Id, setRighe, true);
                }
            }
        }
    }

    public static void CheckModalitaRecupero(List<Trattativa__c> listNew, Map<Id, Trattativa__c> mapOld) {

        Map<String, Map<String, Z_BloccoMDN__c>> mapCodTrattMR = new Map<String, Map<String, Z_BloccoMDN__c>>();
        Map<String, Z_BloccoMDN__c> mapMR;
        System.debug(' variabili ' + VariabiliStatiche.runTestForOpptyCheckModRec + ' ' + VariabiliStatiche.runErogaExtraTratt);
        if (!VariabiliStatiche.runTestForOpptyCheckModRec && !VariabiliStatiche.runErogaExtraTratt) {
            System.debug(' listNew.size() ' + listNew.size() );
            if (listNew.size() == 1) {
                Trattativa__c opp = listNew.get(0);
                System.debug(' opp test ' + opp.Soglia_Scost1_Superata__c + ' ' + opp.Fase__c);

                if (opp.Soglia_Scost1_Superata__c == false && opp.Fase__c == '03') {

                    String IdUtente = UserInfo.getUserId();

                    User utente = ControlloAbilitazioneProfili.checkUser(IdUtente);
                    String regionUtente = ControlloAbilitazioneProfili.checkRegion(utente);
                    //Map<String, String> mdrMap = ControlloAbilitazioneProfili.mdrMap;

                    String profName = utente.Profile.Name;
                    System.debug(' profile name ' + utente.Profile.Name);
                    System.debug(' opp.Fase__c ' + opp.Fase__c);
                    if (profName != 'Amministratore del sistema' && profName != 'Z_DCI' && profName != 'system administrator' && profName != 'Z_SUPER USER' && opp.Fase__c != '05') {

                        System.debug('CheckModalitaRecupero debug 4 listaAb: utente.Profile.Name ' + utente.Profile.Name + ' regionUtente ' + regionUtente + ' tipo trattativa ' + opp.Tipo_Trattativa__c + ' opp.Modalita_recupero__c ' + opp.Modalita_recupero__c);

                        // 18/06/2018:ABorsani:commentata temporaneamente per sostituzione campo Z_Region__c CRM-1073: nuova org vendita
                        List<Z_Abilitazioni_MDN__c> listaAb = [
                                SELECT Z_Region__c, Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c, Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, Z_BloccoCreazioneA__c,Z_Attiva__c, Name, Id, (
                                        SELECT Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c, Abilitazioni_MDN__c
                                        FROM Abilitazioni_Profili_MDN__r
                                        WHERE Z_Nome_profilo__c = :utente.Profile.Name AND Z_Operazione__c = 'Creazione'
                                )
                                FROM Z_Abilitazioni_MDN__c
                                WHERE Z_Region__c = :regionUtente AND Z_MDN__c = :opp.Tipo_Trattativa__c AND Z_Attiva__c = true AND Z_ModalitaRecupero__c = :opp.Modalita_recupero__c
                        ];

                        List<Z_Abilitazione_Profili_MDN__c> listaProfili = [
                                SELECT Z_Operazione__c, Z_Nome_profilo__c, Z_MDN__c, Z_Id_profilo__c, Abilitazioni_MDN__r.Z_Attiva__c, Abilitazioni_MDN__r.Z_ModalitaRecupero__c, Abilitazioni_MDN__r.Z_Region__c, Abilitazioni_MDN__r.Z_MDN__c, Abilitazioni_MDN__c
                                FROM Z_Abilitazione_Profili_MDN__c
                                WHERE Z_Nome_profilo__c = :utente.Profile.Name
                                AND Abilitazioni_MDN__r.Z_MDN__c = :opp.Tipo_Trattativa__c
                                AND Z_Operazione__c = 'Creazione'
                                AND Abilitazioni_MDN__r.Z_Region__c = :regionUtente
                                AND Abilitazioni_MDN__r.Z_Attiva__c = true
                                AND Abilitazioni_MDN__r.Z_ModalitaRecupero__c = :opp.Modalita_recupero__c
                        ];
                        //AND Abilitazioni_MDN__r.Z_ModalitaRecupero__c=:mdrMap.get(opp.Modalita_recupero__c)];
                        if (!listaProfili.isEmpty()) {

                            Z_Abilitazioni_MDN__c abil = listaAb.get(0);

                            if (abil.Z_BloccoCreazioneDa__c != null || abil.Z_BloccoCreazioneA__c != null) {
                                if (abil.Z_BloccoCreazioneDa__c <= date.today() && abil.Z_BloccoCreazioneA__c >= date.today()) {
                                    String message;
                                    integer nextYear = Date.today().year() + 1 ;
                                    if (!abil.Z_PermettiAnnoSuccessivo__c) {
                                        message = 'Fino al ' + abil.Z_BloccoCreazioneA__c.format() + ' non sarà possibile creare trattative di tipo ' + abil.Z_MDN__c + ' con modalità di recupero ' + abil.Z_ModalitaRecupero__c + '!';
                                        opp.addError(message);
                                    } else {
                                        if (opp.Periodo_Dal__c != null /*&& opp.Periodo_Dal__c!=opp.Periodo_Al__c*/ && opp.Periodo_Dal__c.year() == Date.today().year()) {
                                            message = 'E\' possibile creare trattative di tipo ' + abil.Z_MDN__c + ' con modalità di recupero ' + abil.Z_ModalitaRecupero__c + ' con inizio validità dall\'anno ' + nextYear;
                                            opp.addError(message);
                                        }
                                    }
                                }
                            }
                        } else {
                            opp.addError('Non sei abilitato a creare trattative!');
                        }
                    }
                }
            }
        }
    }

    //BICSWITCHON
   /* public static void updateFlagScontoMerce(List<Trattativa__c> listOpp, Map<Id, Trattativa__c> mapOld) {
        Map<String, List<Trattativa__c>> mapAccListOpp = new Map<String, List<Trattativa__c>>();
        List<Trattativa__c> listOppUpd = new List<Trattativa__c>();
        String idCliente, codCli;
        Set<Id> setAccId = new Set<Id>();
        List<Account> listAcc = new List<Account>();
        Map<Id, String> mapAccountCodice = new Map<Id, String>();
        Map<Id, Boolean> mapAccountSede = new Map<Id, Boolean>();
        Map<Id, Boolean> mapAccountSconto = new Map<Id, Boolean>();
        for (Trattativa__c myTtratt : listOpp) {
            if (string.isNotBlank(myTtratt.Cliente__c)) {
                setAccId.add(myTtratt.Cliente__c);
            }
            if (string.isNotBlank(myTtratt.GG_Punto_Vendita__c)) {
                setAccId.add(myTtratt.GG_Punto_Vendita__c);
            }
        }
        if (!setAccId.isEmpty()) {
            listAcc = [SELECT Id,Z_IDCliente__c,Z_Sede_Principale__c,Z_Sconto_Merce__c FROM Account WHERE Id IN:setAccId];
        }
        for (Account myAcc : listAcc) {
            mapAccountCodice.put(myAcc.Id, myAcc.Z_IDCliente__c);
            mapAccountSede.put(myAcc.Id, myAcc.Z_Sede_Principale__c);
            mapAccountSconto.put(myAcc.Id, myAcc.Z_Sconto_Merce__c);
        }

        for (Trattativa__c opp : listOpp) {
            if (mapOld == null && String.isNotBlank(opp.ExtId4GeneraTrattative__c)) {
            } else {
                if (mapOld == null && opp.Modalita_recupero__c == 'MR01' && !opp.Sconto_Merce__c) {
                    if (opp.Canale__c == Cost.CANALE_SELLIN && string.isNotBlank(opp.Cliente__c)) {
                        idCliente = mapAccountCodice.get(opp.Cliente__c);
                        if (idCliente != null) {
                            codCli = idCliente.split('-')[0] + '-%';
                            if (!mapAccListOpp.containsKey(codCli)) {
                                mapAccListOpp.put(codCli, new List<Trattativa__c>{
                                        opp
                                });
                            } else {
                                mapAccListOpp.get(codCli).add(opp);
                            }
                        }
                    }
                } else if (mapOld == null && opp.Canale__c == Cost.CANALE_SELLOUT && string.isNotBlank(opp.GG_Punto_Vendita__c)) {
                    idCliente = mapAccountCodice.get(opp.GG_Punto_Vendita__c);
                    if (idCliente != null) {
                        codCli = idCliente.split('-')[0] + '-%';
                        if (!mapAccListOpp.containsKey(codCli)) {
                            mapAccListOpp.put(codCli, new List<Trattativa__c>{
                                    opp
                            });
                        } else {
                            mapAccListOpp.get(codCli).add(opp);
                        }
                    }
                } else if (mapOld != null && opp.Modalita_recupero__c == 'MR01' && mapOld.get(opp.Id).Modalita_recupero__c != opp.Modalita_recupero__c) {
                    if (opp.Canale__c == Cost.CANALE_SELLIN && string.isNotBlank(opp.Cliente__c) && mapOld.get(opp.Id).Cliente__c != opp.Cliente__c) {
                        if (mapAccountSede.get(opp.Cliente__c) == true) {
                            listOppUpd.add(new Trattativa__c(Id = opp.Id, Sconto_Merce__c = mapAccountSconto.get(opp.Cliente__c)));
                        } else {
                            idCliente = mapAccountCodice.get(opp.Cliente__c);
                            if (idCliente != null) {
                                codCli = idCliente.split('-')[0] + '-%';
                                if (!mapAccListOpp.containsKey(codCli)) {
                                    mapAccListOpp.put(codCli, new List<Trattativa__c>{
                                            opp
                                    });
                                } else {
                                    mapAccListOpp.get(codCli).add(opp);
                                }
                            }
                        }

                    } else if (opp.Canale__c == Cost.CANALE_SELLOUT && string.isNotBlank(opp.GG_Punto_Vendita__c) && mapOld.get(opp.Id).GG_Punto_Vendita__c != opp.GG_Punto_Vendita__c) {
                        if (mapAccountSede.get(opp.GG_Punto_Vendita__c) == true) {
                            listOppUpd.add(new Trattativa__c(Id = opp.Id, Sconto_Merce__c = mapAccountSconto.get(opp.GG_Punto_Vendita__c)));
                        } else {
                            idCliente = mapAccountCodice.get(opp.GG_Punto_Vendita__c);
                            if (idCliente != null) {
                                codCli = idCliente.split('-')[0] + '-%';
                                if (!mapAccListOpp.containsKey(codCli)) {
                                    mapAccListOpp.put(codCli, new List<Trattativa__c>{
                                            opp
                                    });
                                } else {
                                    mapAccListOpp.get(codCli).add(opp);
                                }
                            }
                        }
                    }
                }
            }
        }
        if (!mapAccListOpp.isEmpty()) {
            for (Account acc : [SELECT Id,Z_Sconto_Merce__c,Z_IDCliente__c FROM Account WHERE Z_IdCliente__c LIKE:mapAccListOpp.keySet() AND Z_Sede_Principale__c = true]) {
                if (acc.Z_IdCliente__c != null) {
                    idCliente = acc.Z_IdCliente__c.split('-')[0] + '-%';
                    for (Trattativa__c opp : mapAccListOpp.get(idCliente)) {
                        listOppUpd.add(new Trattativa__c(Id = opp.Id, Sconto_Merce__c = acc.Z_Sconto_Merce__c));
                    }
                }
            }
        }
        if (!listOppUpd.isEmpty()) {
            update listOppUpd;
        }

    }*/

    public static void bloccoErogazione(List<Trattativa__c> listNew, Map<Id, Trattativa__c> mapOld) {

        boolean isNew = (mapOld == null);
        Map<Id, Trattativa__c> mapTratt = new Map<Id, Trattativa__c>();

        //23/04/2018:ABorsani: aggiunto per controllo sulle date trattative NC
        //                      CRM-615:Controllo sulle trattative NC che non permette di erogare trattative dell'anno precedente
        integer yearToday = Date.today().year();
        String msgErogNC = 'Erogazione ' + Cost.MR02 + ' NON ammessa, in quanto superato l\'anno di riferimento della trattativa';
        //

        for (Trattativa__c opp : listNew) {

            //Verifico che la one shot sia una nota di credito
            if (opp.Fase__c == '05' && opp.Modalita_recupero__c == 'MR02') {//Approvata / nota di credito
                //BICSWITCHON: modificato controllo per le trattative oneshot, adesso si verifica il tipo trattativa Tipo_Trattativa_c==Cost.NEGOZIAZIONE_01
                // if (opp.TrattativaOneShot__c) {
                if (opp.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_01) {
                    if (opp.Periodo_Al__c.year() < yearToday && (Date.today().month() != 1 || (yearToday - opp.Periodo_Al__c.year())>1 )) {//14/01/2021 mricotta aggiunto il controllo sul mese di gennaio e >1
                        opp.addError(msgErogNC);
                    } else {
                        mapTratt.put(opp.Id, opp);
                    }
                } else
                        if (!isNew && mapOld.get(opp.Id).Recupero_effettivo__c != opp.Recupero_effettivo__c && opp.Periodo_Al__c.year() < yearToday && (Date.today().month() != 1 || (yearToday - opp.Periodo_Al__c.year())>1 )) {//14/01/2021 mricotta aggiunto il controllo sul mese di gennaio e >1
                            opp.addError(msgErogNC);
                        }
            }
        }

        if (!mapTratt.isEmpty()) {
            ControlloAbilitazioneProfili.checkErogazione(mapTratt);
        } //if(!mapTratt.isEmpty())
    }
    //

    public static void setDettaglioRighe(List<Trattativa__c> ListNew, Map<Id, Trattativa__c> mapOld) {
        // Creo e popolo mappa come trigger.NewMap, ma filtrata per opportunità che vanno in approvazione
        Set<Id> OppIds = new Set<Id>();
        List<Z_Righe_MDN__c> ListaRighe = new List<Z_Righe_MDN__c>();
        Map<Id, Trattativa__c> NuovaMappa = new Map<Id, Trattativa__c>();
        for (Trattativa__c OpNew : ListNew) {
            if (OpNew.Fase__c == '02' && mapOld.get(OpNew.Id).Fase__c != OpNew.Fase__c) {
                NuovaMappa.put(OpNew.Id, OpNew);
                OppIds.add(OpNew.Id);
            }
        }
        if (!OppIds.isEmpty()) {
            ListaRighe = [Select Id, name, Z_MF_new__c, Z_Fatt_Target__c, Z_Rec_Stim_in__c, Z_Rec_Stim_out__c,Z_RecuperoCF__c, Trattativa__c, Z_ExtraSconto_Approv__c,Z_Squadra__c, Z_Squadra__r.Name, Z_Fatt_Sconto_Finale__c, Z_Fatt_target_articolo__c, Z_Fatt_Sconto__c, Z_Sconto__c, Z_Sconto_Base__c, Promozione__c, Promozione__r.Name,Recupero_Stimato__c/*BICSWITCHON*/,ValoriSemaforo__c From Z_Righe_MDN__c Where Trattativa__c in:OppIds Order by Trattativa__c, Z_Squadra__c];
        }

        if (NuovaMappa.Keyset().size() != 0) {

            // per oppt famiglia
            list<Z_Righe_MDN__c> listaRigheMF = new list<Z_Righe_MDN__c>();
            Map<Id, list<Z_Righe_MDN__c>> OppsMap = new Map<Id, list<Z_Righe_MDN__c>>();
            //per oppt articolo (raggruppo per squadra)
            Set<String> SetSquadra = new set<string>();
            list<Z_Righe_MDN__c> listaRigheSquadra = new list<Z_Righe_MDN__c>();
            Map<Id, Map<string, list<Z_Righe_MDN__c>>> OpptMapSquadra = new Map<Id, Map<string, list<Z_Righe_MDN__c>>>();

            // Popolo mappa di liste righe opportunità - per opportunità famiglia
            for (Z_Righe_MDN__c riga : ListaRighe) {
                if (!OppsMap.keyset().contains(riga.Trattativa__c))
                    listaRigheMF = new list<Z_Righe_MDN__c>();
                listaRigheMF.add(riga);
                OppsMap.put(riga.Trattativa__c, listaRigheMF);
            }

            // Popolo mappa di mappe Squadra -> lista righe opportunità (per opportunità articolo)
            for (Z_Righe_MDN__c riga : ListaRighe) {
                if (!OpptMapSquadra.containskey(riga.Trattativa__c))
                    OpptMapSquadra.put(riga.Trattativa__c, new Map<string, list<Z_Righe_MDN__c>>());
                if (!SetSquadra.contains(riga.Z_Squadra__r.Name)) {
                    SetSquadra.add(riga.Z_Squadra__r.Name);
                    listaRigheSquadra = new list<Z_Righe_MDN__c>();
                }
                listaRigheSquadra.add(riga);
                OpptMapSquadra.get(riga.Trattativa__c).put(riga.Z_Squadra__r.Name, listaRigheSquadra);
            }
            // Popolo il campo Dettaglio righe:
            for (Id OppId : OppsMap.keyset()) {
                Trattativa__c TempOpp = NuovaMappa.get(OppId);
                TempOpp.DettaglioRighe__c = '';
                if (TempOpp.Famiglia_Articolo__c == cost.ARTICOLO) {
                    //    TempOpp.DettaglioRighe__c = 'Consultare il dettaglio della trattativa per visualizzare l\'elenco degli articoli';
                    //07/06/17 EScudo: New logic to populate DettaglioRighe__c grouping Righe_MDN by Squadra
                    for (string Squadra : OpptMapSquadra.get(OppId).keyset()) {
                        Decimal SumRec = 0;
                        Decimal SumScontoBase = 0;
                        Decimal SumScontoFinale = 0;
                        Decimal SumFattTarget = 0;
                        String semaforo = 'Verde';
                        list<Z_Righe_MDN__c> ListaRighePerSquadra = OpptMapSquadra.get(OppId).get(Squadra);
                        for (Z_Righe_MDN__c row : ListaRighePerSquadra) {
                            if (TempOpp.Tipo_Trattativa__c == cost.NEGOZIAZIONE_08) {
                                SumRec += row.Z_RecuperoCF__c;
                            } else {
                                SumScontoBase += row.Z_Fatt_Sconto__c;
                                SumFattTarget += row.Z_Fatt_target_articolo__c;
                                if (TempOpp.Canale__c == cost.CANALE_SELLOUT)
                                    SumScontoFinale += row.Z_Fatt_Sconto_Finale__c;
                            }

                            if(row.ValoriSemaforo__c == 'Rosso'){
                                semaforo = 'Rosso';
                            }
                        }

                        if (TempOpp.Tipo_Trattativa__c == cost.NEGOZIAZIONE_08) {
                            TempOpp.DettaglioRighe__c += Squadra + '\r\n Recupero Stimato: ' + SumRec;

                            String totalList = '';
                            if (ListaRighePerSquadra.size() > 1) {
                                for (Z_Righe_MDN__c riga : ListaRighePerSquadra) {
                                    if (riga.Promozione__c != null) {
                                        totalList += riga.Promozione__r.Name + ', ';
                                    }
                                }
                            }
                            if (String.isNotBlank(totalList)) {
                                TempOpp.DettaglioRighe__c += '\r\n Promozioni: ' + totalList.substring(0, totalList.length() - 2);
                            }
                            TempOpp.DettaglioRighe__c += '\r\n Semaforo: ' + semaforo;//BICSWITCHON POC4 Semaforo
                            TempOpp.DettaglioRighe__c += '\r\n \r\n';

                        } else if (TempOpp.Tipo_Trattativa__c == cost.NEGOZIAZIONE_01) {//BICSWITCHON 22/10/2020
                            for (Z_Righe_MDN__c row : ListaRighePerSquadra) {//BICSWITCHON 22/10/2020
                                TempOpp.DettaglioRighe__c += row.name + '\r\n Recupero sti.: ' + row.Recupero_Stimato__c + '\r\n \r\n';//BICSWITCHON 22/10/2020
                                TempOpp.DettaglioRighe__c += '\r\n Semaforo: ' + row.ValoriSemaforo__c;//BICSWITCHON POC4 Semaforo
                            }
                        } else if (TempOpp.Canale__c == cost.CANALE_SELLOUT) {
                            if (ListaRighePerSquadra.size() == 1) { //se per una squadra ho solo un articolo non calcolo lo sconto ma uso i campi sconto sul record
                                TempOpp.DettaglioRighe__c += Squadra + '\r\n Sconto base: ' + ListaRighePerSquadra[0].Z_Sconto_Base__c
                                        + '% - Sconto fin.: ' + ListaRighePerSquadra[0].Z_Sconto__c + '% ';

                                if (ListaRighePerSquadra[0].Promozione__c != null) {
                                    TempOpp.DettaglioRighe__c += '\r\n Promozione: ' + ListaRighePerSquadra[0].Promozione__r.Name;
                                }
                                TempOpp.DettaglioRighe__c += '\r\n \r\n';
                            } else {
                                if (SumFattTarget != 0) {
                                    Decimal ScontoBaseCumulativo = ((1 - (SumScontoBase.divide(SumFattTarget, 4))) * 100).setScale(2);
                                    Decimal ScontoFinaleCumulativo = ((1 - (SumScontoFinale.divide(SumFattTarget, 4))) * 100).setScale(2);
                                    TempOpp.DettaglioRighe__c += Squadra + '\r\n Sconto base: ' + ScontoBaseCumulativo + '% - Sconto fin.: ' + ScontoFinaleCumulativo + '% ';
                                } else {
                                    TempOpp.DettaglioRighe__c += Squadra + '\r\n Sconto base: N/A - Sconto fin.: N/A ';
                                }
                            }

                            String totalList = '';
                            if (ListaRighePerSquadra.size() > 1) {
                                for (Z_Righe_MDN__c riga : ListaRighePerSquadra) {
                                    if (riga.Promozione__c != null) {
                                        totalList += riga.Promozione__r.Name + ', ';
                                    }
                                }
                            }
                            if (String.isNotBlank(totalList)) {
                                TempOpp.DettaglioRighe__c += '\r\n Promozioni: ' + totalList.substring(0, totalList.length() - 2);
                            }
                            TempOpp.DettaglioRighe__c += '\r\n Semaforo: ' + semaforo;//BICSWITCHON POC4 Semaforo
                            TempOpp.DettaglioRighe__c += '\r\n \r\n';

                        } else {
                            if (ListaRighePerSquadra.size() == 1) {
                                TempOpp.DettaglioRighe__c += Squadra + '\r\n Sconto base: ' + ListaRighePerSquadra[0].Z_Sconto_Base__c + '%';

                                if (ListaRighePerSquadra[0].Promozione__c != null) {
                                    TempOpp.DettaglioRighe__c += '\r\n Promozione: ' + ListaRighePerSquadra[0].Promozione__r.Name;
                                }
                                TempOpp.DettaglioRighe__c += '\r\n Semaforo: ' + ListaRighePerSquadra[0].ValoriSemaforo__c;//BICSWITCHON POC4 Semaforo
                                TempOpp.DettaglioRighe__c += '\r\n \r\n';
                            } else {
                                if (SumFattTarget != 0) {
                                    Decimal ScontoBaseCumulativo = ((1 - (SumScontoBase.divide(SumFattTarget, 4))) * 100).setScale(2);TempOpp.DettaglioRighe__c += Squadra + '\r\n Sconto: ' + ScontoBaseCumulativo + '% ';
                                } else {
                                    TempOpp.DettaglioRighe__c += Squadra + '\r\n Sconto: N/A ';
                                }

                                String totalList = '';
                                if (ListaRighePerSquadra.size() > 1) {
                                    for (Z_Righe_MDN__c riga : ListaRighePerSquadra) {
                                        if (riga.Promozione__c != null) {
                                            totalList += riga.Promozione__r.Name + ', ';
                                        }
                                    }
                                }
                                if (String.isNotBlank(totalList)) {
                                    TempOpp.DettaglioRighe__c += '\r\n Promozioni: ' + totalList.substring(0, totalList.length() - 2);
                                }
                                TempOpp.DettaglioRighe__c += '\r\n Semaforo: ' + semaforo;//BICSWITCHON POC4 Semaforo
                                TempOpp.DettaglioRighe__c += '\r\n \r\n';
                            }
                        }
                    }
                } else {
                    if (TempOpp.Tipo_Trattativa__c == cost.NEGOZIAZIONE_08) {
                        for (Z_Righe_MDN__c row : OppsMap.get(OppId)) {
                            TempOpp.DettaglioRighe__c += row.name + '\r\n Recupero sti.: ' + row.Z_RecuperoCF__c;
                            if (row.Promozione__c != null) {
                                TempOpp.DettaglioRighe__c += '\r\n Promozione: ' + row.Promozione__r.Name;
                            }
                            TempOpp.DettaglioRighe__c += '\r\n Semaforo: ' + row.ValoriSemaforo__c;//BICSWITCHON POC4 Semaforo
                            TempOpp.DettaglioRighe__c += '\r\n \r\n';
                        }
                    } else if (TempOpp.Tipo_Trattativa__c == cost.NEGOZIAZIONE_01) {//BICSWITCHON 22/10/2020
                        for (Z_Righe_MDN__c row : OppsMap.get(OppId)) {//BICSWITCHON 22/10/2020
                            TempOpp.DettaglioRighe__c += row.name + '\r\n Recupero sti.: ' + row.Recupero_Stimato__c + '\r\n \r\n';//BICSWITCHON 22/10/2020
                            TempOpp.DettaglioRighe__c += '\r\n Semaforo: ' + row.ValoriSemaforo__c;//BICSWITCHON POC4 Semaforo
                        }
                    }else if (TempOpp.Canale__c == cost.CANALE_SELLOUT) {
                        for (Z_Righe_MDN__c row : OppsMap.get(OppId)) {
                            TempOpp.DettaglioRighe__c += row.name + '\r\n Sconto base: ' + row.Z_Sconto_Base__c + '% - Sconto fin.: ' + row.Z_Sconto__c + '%';
                            if (row.Promozione__c != null) {
                                TempOpp.DettaglioRighe__c += '\r\n Promozione: ' + row.Promozione__r.Name;
                            }
                            TempOpp.DettaglioRighe__c += '\r\n Semaforo: ' + row.ValoriSemaforo__c;//BICSWITCHON POC4 Semaforo
                            TempOpp.DettaglioRighe__c += '\r\n \r\n';
                        }
                    } else {
                        for (Z_Righe_MDN__c row : OppsMap.get(OppId)) {
                            TempOpp.DettaglioRighe__c += row.name + '\r\n Sconto: ' + row.Z_Sconto_Base__c + '%';
                            if (row.Promozione__c != null) {
                                TempOpp.DettaglioRighe__c += '\r\n Promozione: ' + row.Promozione__r.Name;
                            }
                            TempOpp.DettaglioRighe__c += '\r\n Semaforo: ' + row.ValoriSemaforo__c;//BICSWITCHON POC4 Semaforo
                            TempOpp.DettaglioRighe__c += '\r\n \r\n';
                        }
                    }

                }

            }
        }
    }
    public static void notificaChiusuraDaFlusso(List<Trattativa__c> listNew, Map<Id, Trattativa__c> mapOld) {
        Map<Id, List<Trattativa__c>> mapChiusErog = new Map<Id, List<Trattativa__c>>();
        Map<Id, List<Trattativa__c>> mapChiusFatt = new Map<Id, List<Trattativa__c>>();
        List<Messaging.SingleEmailMessage> listEmail = new List<Messaging.SingleEmailMessage>();
        Email__c csEmail = Email__c.getInstance();

        String emailChiusErog, emailChiusFatt;
        Set<Id> setOwnerId = new Set<Id>();
        List<User> listUser = new List<User>();
        Map<Id, Id> mapOwnerCoord = new Map<Id, Id>();


        if (!VariabiliStatiche.runChiusuraDaFlusso) {
            //MRicotta Problemi query 06/05/2021
            List<EmailTemplate> listET = [SELECT Id, DeveloperName FROM EmailTemplate WHERE DeveloperName in (:csEmail.MailChiusErogFlusso__c, :csEmail.MailChiusFattFlusso__c)];
            for (Trattativa__c myTratt : listNew) {
                if (myTratt.IntegrationFlow__c && myTratt.IntegrationFlow__c != mapOld.get(myTratt.Id).IntegrationFlow__c) {
                    if (myTratt.Erogazione_Terminata__c && myTratt.Erogazione_Terminata__c != mapOld.get(myTratt.Id).Erogazione_Terminata__c && myTratt.Tipo_Trattativa__c == Cost.NEGOZIAZIONE_06) {
                        if (!mapChiusErog.containsKey(myTratt.OwnerId)) {
                            mapChiusErog.put(myTratt.OwnerId, new List<Trattativa__c>{
                                    myTratt
                            });
                        } else {
                            mapChiusErog.get(myTratt.OwnerId).add(myTratt);
                        }
                    } else if (myTratt.Fatturato_Completato__c && myTratt.Fatturato_Completato__c != mapOld.get(myTratt.Id).Fatturato_Completato__c) {
                        if (!mapChiusFatt.containsKey(myTratt.OwnerId)) {
                            mapChiusFatt.put(myTratt.OwnerId, new List<Trattativa__c>{
                                    myTratt
                            });
                        } else {
                            mapChiusFatt.get(myTratt.OwnerId).add(myTratt);
                        }
                    }
                }
            }
            setOwnerId.addAll(mapChiusErog.keySet());
            setOwnerId.addAll(mapChiusFatt.keySet());
            if (!setOwnerId.isEmpty()) {
                listUser = [SELECT Id,Z_Coordinatore__c FROM User WHERE Id IN:setOwnerId];
            }
            for (User myUser : listUser) {
                if (string.isNotBlank(myUser.Z_Coordinatore__c)) {
                    mapOwnerCoord.put(myUser.Id, myUser.Z_Coordinatore__c);
                }
            }

            for (EmailTemplate et : listET) {
                if (et.DeveloperName == csEmail.MailChiusErogFlusso__c) {
                    emailChiusErog = et.Id;
                } else if (et.DeveloperName == csEmail.MailChiusFattFlusso__c) {
                    emailChiusFatt = et.Id;
                }
            }

            if (listET.isEmpty() || emailChiusErog == null || emailChiusFatt == null) {
                if (emailChiusErog == null) {
                    for (List<Trattativa__c> listTratt : mapChiusErog.values()) {
                        for (Trattativa__c myTratt : listTratt) {
                            myTratt.addError('Non è stato specificato correttamente il modello di posta "Chiusura Erogazione Trattativa". Contattare immediatamente l\'amministratore del sistema');
                        }
                    }
                }
                if (emailChiusFatt == null) {
                    for (List<Trattativa__c> listTratt : mapChiusFatt.values()) {
                        for (Trattativa__c myTratt : listTratt) {
                            myTratt.addError('Non è stato specificato correttamente il modello di posta "Chiusura Automatica Inserimento Fatturato". Contattare immediatamente l\'amministratore del sistema');
                        }
                    }
                }
                if (emailChiusErog == null && emailChiusFatt == null)
                    return;
            }

            if (!mapChiusErog.isEmpty() && emailChiusErog != null) {
                createMail(emailChiusErog, mapChiusErog, mapOwnerCoord, listEmail);
            }
            if (!mapChiusFatt.isEmpty() && emailChiusFatt != null) {
                createMail(emailChiusFatt, mapChiusFatt, mapOwnerCoord, listEmail);
            }
            if (!listEmail.isEmpty()) {
                VariabiliStatiche.runChiusuraDaFlusso = true;Messaging.sendEmail(listEmail);
            }
        }
    }
    public static void chiusuraTrattativa(List<Trattativa__c> listNew, Map<Id, Trattativa__c> mapOld) {
        if (!VariabiliStatiche.runChiusuraTrattativa) {
            List<Trattativa__c> list2Upd = new List<Trattativa__c>();
            for (Trattativa__c myTratt : listNew) {
                if (!myTratt.Erogazione_Terminata__c) {
                    Trattativa__c trat = new Trattativa__c();
                    trat.id = myTratt.Id;
                    String mdn = '';
                    String mr = '';
                    mdn = Cost.NEGOZIAZIONE_01 + '-' + Cost.NEGOZIAZIONE_02 + '-' + Cost.NEGOZIAZIONE_04 + '-' + Cost.NEGOZIAZIONE_05 + '-' + Cost.NEGOZIAZIONE_06;
                    mr = 'MR01-MR05';

                    if (myTratt.Fatturato_Completato__c && myTratt.Imp_MO_disp__c < 1 && mdn.contains(myTratt.Tipo_Trattativa__c) && mr.contains(myTratt.Modalita_Recupero__c)) {
                        trat.Erogazione_Terminata__c = true;
                        list2Upd.add(trat);
                        continue;
                    }
                    mdn = Cost.NEGOZIAZIONE_01 + '-' + Cost.NEGOZIAZIONE_02;
                    mr = 'MR02-MR03';
                    if (myTratt.Fatturato_Completato__c && ((mdn.contains(myTratt.Tipo_Trattativa__c) && mr.contains(myTratt.Modalita_Recupero__c)) || (myTratt.Tipo_Trattativa__c == Cost.NEGOZIAZIONE_05 && myTratt.Modalita_Recupero__c == 'MR02'))) {
                        trat.Erogazione_Terminata__c = true;
                        list2Upd.add(trat);
                        continue;
                    }
                    if (myTratt.Tipo_Trattativa__c == Cost.NEGOZIAZIONE_08 && myTratt.Modalita_Recupero__c == 'MR03') {
                        trat.Erogazione_Terminata__c = true;
                        list2Upd.add(trat);
                        continue;
                    }
                }
            }
            if (list2Upd.size() > 0)
                update list2Upd;
        }
    }
    public static void soglia1Scost(List<Trattativa__c> listNew, Map<Id, Trattativa__c> mapOld) {
        if (!VariabiliStatiche.runRilevaApprovSoglia1 && !VariabiliStatiche.isFattPotSave) {
            Map<Id, Trattativa__c> trattToNegoz = new Map<Id, Trattativa__c>();
            Map<Id, String> mapTrattError = new Map<Id, String>();
            List<Approval.ProcessSubmitRequest> listReq = new List<Approval.ProcessSubmitRequest>();
            MDN__c mdn = MDN__c.getInstance();

            for (Trattativa__c myTratt : listNew) {
                if (!myTratt.MDN_CG_Propagata__c && myTratt.Fase__c == mapOld.get(myTratt.id).Fase__c && myTratt.Fase__c == '05' && myTratt.Scostamento__c > mdn.Sogliascostamento1__c && myTratt.Scostamento__c < mdn.Sogliascostamento2__c && !myTratt.Z_Approv_scost1__c && myTratt.FatturatoPotenziale__c != null && myTratt.FatturatoPotenziale__c > 0) {
                    trattToNegoz.put(myTratt.Id, myTratt);
                }
            }
            if (!trattToNegoz.isEmpty()) {
                GestioneScost1Tratt.Soglia1Superata(trattToNegoz, mapTrattError);
                if (!trattToNegoz.isEmpty()) {
                    VariabiliStatiche.runRilevaApprovSoglia1 = true;
                    update trattToNegoz.values();

                    for (Trattativa__c myTratt : trattToNegoz.values()) {
                        Approval.ProcessSubmitRequest tmpReq = new Approval.ProcessSubmitRequest();
                        tmpReq.setObjectId(myTratt.Id);
                        listReq.add(tmpReq);
                    }
                    if (!listReq.isEmpty()) {
                        Approval.process(listReq);
                    }
                }
                if (!mapTrattError.isEmpty()) {
                    for (Id myId : mapTrattError.keySet()) {
                        throw new MyException(mapTrattError.get(myId));
                    }
                }
            }
        }
    }
    public static void approvaSoglia(List<Trattativa__c> listNew, Map<Id, Trattativa__c> mapOld) {
        Map<Id, Trattativa__c> mapOppScostAppr = new Map<Id, Trattativa__c>();
        List<AggregateResult> listAggreg = new List<AggregateResult>();
        for (Trattativa__c myTratt : listNew) {
            if (myTratt.Soglia_Scost1_Superata__c && !myTratt.Z_Approv_scost1__c && myTratt.Fase__c == '05' && mapOld.get(myTratt.Id).Fase__c == '02') {
                myTratt.Z_Approv_scost1__c = true;
                if (myTratt.UltimoPeriodoScostamento__c == null || myTratt.UltimoPeriodoScostamento__c == 0) {
                    mapOppScostAppr.put(myTratt.Id, myTratt);
                }
            }
        }

        if (!mapOppScostAppr.isEmpty()) {
            listAggreg = [SELECT Max(Z_Dal__c) dataInizio, Z_Righe_MDN__r.Trattativa__c FROM Z_Fatturato_Periodo__c WHERE Z_Righe_MDN__r.Trattativa__c in :mapOppScostAppr.keySet() AND Z_fatt_pot__c > 0 GROUP BY Z_Righe_MDN__r.Trattativa__c];
        }

        for (Trattativa__c myTratt : listNew) {
            for (AggregateResult myAggregate : listAggreg) {
                if (myTratt.Id == mapOppScostAppr.get(myTratt.Id).Id) {
                    Date dataInizio = (Date) myAggregate.get('dataInizio');
                    Date inizioTratt = myTratt.Periodo_Dal__c;
                    Integer diff = inizioTratt.monthsBetween(dataInizio);
                    myTratt.UltimoPeriodoScostamento__c = diff + 1;
                }

            }
        }
    }
    public static void valorizzaDatiEconomici(List<Trattativa__c> listNew, Map<Id, Trattativa__c> mapOld) {
        Set<Id> setIdTratt = new Set<Id>();
        List<Potenziale__c> list2Upsert = new List<Potenziale__c>();
        for (Trattativa__c myTratt : listNew) {
            if ((myTratt.Fase__c != mapOld.get(myTratt.Id).Fase__c && (myTratt.Fase__c == '05' || myTratt.Fase__c == '06')) ||
                    (myTratt.Fase__c == '05' && myTratt.Approvazione_scostamento__c!=mapOld.get(myTratt.Id).Approvazione_scostamento__c && myTratt.Approvazione_scostamento__c=='Approvata')) {
                setIdTratt.add(myTratt.Id);
            }
        }

        if(setIdTratt.size()>0) { //BICSIWCTHON check prima delle query
            List<AggregateResult> listProg = [SELECT Opportunita__r.Z_IdProg__c progId, count(Id) numero FROM Trattativa__c WHERE Id IN:setIdTratt GROUP BY Opportunita__r.Z_IdProg__c];
            List<AggregateResult> listOpp = [SELECT Opportunita__c oppId, count(Id) numero FROM Trattativa__c WHERE Id IN:setIdTratt GROUP BY Opportunita__c];
            List<Opportunity> listOpp2Upd = new List<Opportunity>();

            if (!listOpp.isEmpty() && (String) listOpp[0].get('oppId') != null) {
                Set<String> whereCondOpp = new Set<String>();
                for (AggregateResult myAggregate : listOpp) {
                    whereCondOpp.add((String) myAggregate.get('oppId'));
                }
                //MRicotta Problemi query 06/05/2021
                List<AggregateResult> vOpportunita = new List<AggregateResult>();
                if(!whereCondOpp.isEmpty()){
                    vOpportunita = [SELECT SUM(Fatturato_Target__c) sommaFatturato,Opportunita__c opportunitaId FROM Trattativa__c WHERE Opportunita__c IN:whereCondOpp AND Fase__c IN ('05', '07') GROUP BY Opportunita__c];
                }

                if (!vOpportunita.isEmpty()) {
                    for (AggregateResult myAggregate : vOpportunita) {
                        if ((Decimal) myAggregate.get('sommaFatturato') == null) {
                            continue;
                        } else {
                            Opportunity myOpp = new Opportunity();
                            myOpp.Id = (String) myAggregate.get('opportunitaId');
                            myOpp.Venduto__c = (Decimal) myAggregate.get('sommaFatturato');
                            listOpp2Upd.add(myOpp);
                        }
                    }
                } else {
                    //MRicotta Problemi query 06/05/2021
                    if(!whereCondOpp.isEmpty()){
                        List<AggregateResult> allOppTrattative = [SELECT Opportunita__c oppId FROM Trattativa__c WHERE Opportunita__c IN:whereCondOpp GROUP BY Opportunita__c];
                        for (AggregateResult myAggregate : allOppTrattative) {
                            Opportunity myOpp = new Opportunity();
                            myOpp.Id = (String) myAggregate.get('oppId');
                            myOpp.Venduto__c = 0;
                            listOpp2Upd.add(myOpp);
                        }
                    }
                }
                if (!listOpp2Upd.isEmpty()) {
                    System.debug(' listOpp2Upd Update 1 ');
                    update listOpp2Upd;
                }
            }

            if (!listProg.isEmpty() && (String) listProg[0].get('progId') != null) {
                Set<String> whereCond = new Set<String>();
                for (AggregateResult myAggregate : listProg) {
                    whereCond.add((String) myAggregate.get('progId'));
                }
                //MRicotta Problemi query 06/05/2021
                List<AggregateResult> vDatiEconomici = new List<AggregateResult>();
                if(!whereCond.isEmpty()) {
                    vDatiEconomici = [SELECT SUM(Fatturato_Target__c) sommaFatturato, Trattativa__r.Opportunita__r.Z_IdProg__c progettoId, Z_Prodotto__r.FamigliaProgetto__c famiglia FROM Z_Righe_MDN__c WHERE Trattativa__r.Opportunita__r.Z_IdProg__c IN:whereCond AND Trattativa__r.Fase__c IN ('05', '07') AND Z_Prodotto__c != null AND Z_Prodotto__r.FamigliaProgetto__c != null GROUP BY Trattativa__r.Opportunita__r.Z_IdProg__c, Z_Prodotto__r.FamigliaProgetto__c];
                }
                if (!vDatiEconomici.isEmpty()) {
                    for (AggregateResult myAggregate : vDatiEconomici) {
                        if ((Decimal) myAggregate.get('sommaFatturato') != null) {
                            Potenziale__c myPot = new Potenziale__c();
                            myPot.ExternalId__c = (String) myAggregate.get('progettoId') + '-' + (String) myAggregate.get('famiglia');
                            myPot.Progetto__c = (String) myAggregate.get('progettoId');
                            myPot.IdProgetto__c = (String) myAggregate.get('progettoId');
                            myPot.Famiglia__c = (String) myAggregate.get('famiglia');
                            myPot.Venduto__c = (Decimal) myAggregate.get('sommaFatturato');
                            list2Upsert.add(myPot);
                        }
                    }
                } else {
                    //MRicotta Problemi query 06/05/2021
                    if(!whereCond.isEmpty()) {
                        List<AggregateResult> vAllDatiEconomici = [SELECT SUM(Fatturato_Target__c) sommaFatturato, Trattativa__r.Opportunita__r.Z_IdProg__c progettoId, Z_Prodotto__r.FamigliaProgetto__c famiglia FROM Z_Righe_MDN__c WHERE Trattativa__r.Opportunita__r.Z_IdProg__c IN:whereCond AND Z_Prodotto__c != null AND Z_Prodotto__r.FamigliaProgetto__c != null GROUP BY Trattativa__r.Opportunita__r.Z_IdProg__c, Z_Prodotto__r.FamigliaProgetto__c];
                        for (AggregateResult myAggregate : vAllDatiEconomici) {
                            Potenziale__c myPot = new Potenziale__c();
                            myPot.ExternalId__c = (String) myAggregate.get('progettoId') + '-' + (String) myAggregate.get('famiglia');
                            myPot.Progetto__c = (String) myAggregate.get('progettoId');
                            myPot.IdProgetto__c = (String) myAggregate.get('progettoId');
                            myPot.Famiglia__c = (String) myAggregate.get('famiglia');
                            myPot.Venduto__c = 0;
                            list2Upsert.add(myPot);
                        }
                    }
                }
                if (!list2Upsert.isEmpty()) {
                    upsert list2Upsert ExternalId__c;
                }
            }
        }
    }

    public static void createMail(String templateId, Map<Id, List<Trattativa__c>> mapChius, Map<Id, Id> mapOwnCoo, List<Messaging.SingleEmailMessage> listEmail) {
        Set<Id> setIdUserBlockNotify = new Set<Id>();
        for (User us : [SELECT Id FROM User WHERE Z_DisattivaAlertChiusure__c = true]) {
            setIdUserBlockNotify.add(us.Id);
        }


        boolean coordExists;
        Messaging.Singleemailmessage mail;
        Id cooId;

        for (Id ownerTratt : mapChius.keySet()) {
            coordExists = mapOwnCoo.containsKey(ownerTratt);

            for (Trattativa__c myTratt : mapChius.get(ownerTratt)) {

                if (!setIdUserBlockNotify.contains(ownerTratt)) {
                    mail = new Messaging.SingleEmailMessage();
                    mail.setTargetObjectId(ownerTratt);
                    mail.setWhatId(myTratt.Id);
                    mail.setTemplateId(templateId);
                    mail.setSaveAsActivity(false);
                    listEmail.add(mail);

                    if (coordExists) {
                        cooId = mapOwnCoo.get(ownerTratt);
                        if (!setIdUserBlockNotify.contains(ownerTratt)) {
                            mail = new Messaging.SingleEmailMessage();
                            mail.setTargetObjectId(cooId);mail.setWhatId(myTratt.Id);
                            mail.setTemplateId(templateId);mail.setSaveAsActivity(false);
                            listEmail.add(mail);
                        }
                    }
                }
            }
        }
    }
    //18/07/2019 - eclemente: ELIMINAZIONE DELLA TRATTATIVA SOLO SE LA FASE E' IN NEGOZIAZIONE
    public static void deleteTratt(List<Trattativa__c> listOld) {
        //BICSWT-955 MRicotta
        String profileName = [SELECT id,Name FROM Profile where Id =:UserInfo.getProfileId()].Name;
        for (Trattativa__c tratt : listOld) {
            //BICSWT-955 Aggiunto controllo sulla TO e utente
            if (tratt.Fase__c != '03' && (tratt.Tipo_Trattativa__c != '11' || ( tratt.Tipo_Trattativa__c == '11' && !profileName.contains('System Administrator') && !profileName.contains('Amministratore del sistema') && UserInfo.getUserId() != tratt.OwnerId) )) {
                tratt.addError('ATTENZIONE: puoi cancellare la Trattativa solo se è in Fase di Negoziazione!');
            }
        }
    }

    public static void checkValidCampaign(List<Trattativa__c> listTrattative, Map<Id, Trattativa__c> mapOldTrattative) {

        Set<Id> idTrattative = new Set<Id>();
        for (Trattativa__c t : listTrattative) {
            if (t.Fase__c == '05' && mapOldTrattative.get(t.Id).Fase__c == '02'){
                idTrattative.add(t.Id);
            }
        }

        if(idTrattative.size()>0){
            Set<Id> idTrattativeWithRows = new Set<Id>();
            //BICSWT-856 MRicotta cambiata la lista in mappa
            Map<Id,Trattativa__c> trattativeByIds = new Map<Id,Trattativa__c>([SELECT Id, CampaignId__c,CampaignId__r.EndDate,Fase__c, Data_Richiesta_Approvazione__c, (SELECT id FROM Righe_MDN__r) FROM Trattativa__c WHERE Id IN :idTrattative AND CampaignId__c != null AND (CampaignId__r.EndDate < TODAY OR CampaignId__r.IsActive = FALSE OR CampaignId__r.Status != 'Aperta')]);

            String profileName = [SELECT id,Name FROM Profile where Id =:UserInfo.getProfileId()].Name;//BICSWIT-856
            for (Trattativa__c t : listTrattative) {
                //BICSWIT-856 aggiunti controlli sul profile e sulla data si richiesta approvazione
                if (t.Fase__c == '05' && mapOldTrattative.get(t.Id).Fase__c == '02' && trattativeByIds.get(t.Id)!=null && trattativeByIds.get(t.Id).Data_Richiesta_Approvazione__c != null && trattativeByIds.get(t.Id).Data_Richiesta_Approvazione__c > trattativeByIds.get(t.Id).CampaignId__r.EndDate && !profileName.contains('System Administrator') && !profileName.contains('Amministratore del sistema') ) {
                    t.addError(Label.Impossibile_Approvare);
                }
                if(t.Righe_MDN__r.size()>0){
                    idTrattativeWithRows.add(t.id);
                }
            }

            if(idTrattativeWithRows.size()>0){
                List<Z_Righe_MDN__c> righemdn = [SELECT Id,Name, Trattativa__c,Trattativa__r.CampaignId__c, Promozione__c, Promozione__r.EndDate FROM Z_Righe_MDN__c WHERE Trattativa__c = :idTrattativeWithRows AND Promozione__c != null AND (Promozione__r.EndDate < TODAY OR Promozione__r.IsActive = FALSE OR Promozione__r.Status != 'Aperta')];
                Map<Id, Trattativa__c> mapTrattative = new Map<Id, Trattativa__c>(listTrattative);
                Map<String,String> mapRowError = new Map<String, String>();
                if (righemdn.size() > 0 && !profileName.contains('System Administrator') && !profileName.contains('Amministratore del sistema')) {
                    for (Z_Righe_MDN__c row : righemdn) {
                        if (mapTrattative.get(row.Trattativa__c).Fase__c == '05' && mapOldTrattative.get(row.Trattativa__c).Fase__c == '02' && trattativeByIds.get(row.Trattativa__c).Data_Richiesta_Approvazione__c > trattativeByIds.get(row.Trattativa__c).CampaignId__r.EndDate ) {
                            String text = mapRowError.get(row.Trattativa__c) != null ? mapRowError.get(row.Trattativa__c) : '';
                            if(text != ''){
                                text+=', ';
                            }
                            text+=row.Name;
                            mapRowError.put(row.Trattativa__c,text);
                            //mapTrattative.get(row.Trattativa__c).addError(Label.Impossibile_Approvare);
                        }
                    }
                    for(String s : mapRowError.keySet()){
                        mapTrattative.get(s).addError(Label.Impossibile_Approvare_Righe+' '+ mapRowError.get(s));
                    }
                }
            }
        }
    }

    //SLantini::30/11/2021::BICSWT-1242 Passaggio da Revocata a Approvata - Errore
    public static Boolean checkFatturatoBeforeCreation(List<Z_Fatturato_Periodo__c> fatturatiList){
        list<String> fattExternalIDS = new List<String>();
        for(Z_Fatturato_Periodo__c fatt : fatturatiList){
            fattExternalIDS.add(fatt.Z_Id_esterno__c);
        }

        list<Z_Fatturato_Periodo__c> existingFatturati = [select id,Z_Id_esterno__c from Z_Fatturato_Periodo__c where Z_Id_esterno__c in: fattExternalIDS];

        if(existingFatturati.size() > 0){
            return false;
        }else{
            return true;
        }
    }

    //BICSWITCHON
    public static void creaFatturatoOneShotNC(List<Trattativa__c> listTrattative, Map<Id, Trattativa__c> mapOldTrattative) {

       Set<Id> trattativeIdSet = new Set<Id>();
        for(Trattativa__c trattativa : listTrattative){
            Trattativa__c oldTrattativa = mapOldTrattative.get(trattativa.Id);
            if(trattativa.Tipo_Trattativa__c == '01' && !trattativa.Da_cumulare__c && trattativa.Modalita_Recupero__c == 'MR02' && trattativa.Fase__c=='05' && oldTrattativa.Fase__c!='05'){
                trattativeIdSet.add(trattativa.Id);
            }
        }

        if(trattativeIdSet.size()>0){
            List<Z_Righe_MDN__c> righemdn = [SELECT Id, Name, Z_Contributo__c, Trattativa__r.Tipo_Trattativa__c, Trattativa__r.Periodo_Dal__c, Trattativa__r.Periodo_Al__c FROM Z_Righe_MDN__c WHERE Trattativa__c in :trattativeIdSet];
            if(righemdn.size()>0){
                List<Z_Fatturato_Periodo__c> fatturatiList = new List<Z_Fatturato_Periodo__c>();
                for(Z_Righe_MDN__c rigaMdn : righemdn){
                    Z_Fatturato_Periodo__c newFatturato = new Z_Fatturato_Periodo__c();
                    newFatturato.Z_Righe_MDN__c = rigaMdn.Id;
                    newFatturato.Z_Fatturato_Effettivo__c = 0;

                    newFatturato.Z_Confermato__c = true;
                    newFatturato.Z_Dal__c = rigaMdn.Trattativa__r.Periodo_Dal__c;
                    newFatturato.Z_Al__c = rigaMdn.Trattativa__r.Periodo_Al__c;

                    if(newFatturato.Z_Dal__c!=null && newFatturato.Z_Al__c!=null){
                        Date dal = Date.valueOf(newFatturato.Z_Dal__c);
                        Datetime dal1 = Datetime.newInstance(dal.year(), dal.month(), dal.day());
                        Date al = Date.valueOf(newFatturato.Z_Al__c);
                        Datetime al1 = Datetime.newInstance(al.year(), al.month(), al.day());

                        newFatturato.Z_Id_esterno__c = dal1.format('yyyyMMdd') + al1.format('yyyyMMdd') + '_' + newFatturato.Z_Righe_MDN__c;
                    }

                    fatturatiList.add(newFatturato);

                }
                if(checkFatturatoBeforeCreation(fatturatiList)){
                    insert fatturatiList;
                }

            }

        }
    }

    //BICSWITCHON
    public static void creaFatturatoContinuative(List<Trattativa__c> listTrattative, Map<Id, Trattativa__c> mapOldTrattative) {

        Set<Id> trattativeIdSet = new Set<Id>();
        for(Trattativa__c trattativa : listTrattative){
            Trattativa__c oldTrattativa = mapOldTrattative.get(trattativa.Id);
            if((trattativa.Tipo_Trattativa__c == '05' || trattativa.Tipo_Trattativa__c == '02') && trattativa.Fase__c=='05' && oldTrattativa.Fase__c!='05'){
                trattativeIdSet.add(trattativa.Id);
            }
        } 

        if(trattativeIdSet.size()>0){
            List<Z_Righe_MDN__c> righemdn = [SELECT Id, Name, Z_Contributo__c, Trattativa__r.Tipo_Trattativa__c, Trattativa__r.Periodo_Dal__c,Fatturato_Target__c, Trattativa__r.Periodo_Al__c, Trattativa__r.Fatturato_Target__c, Trattativa__r.Numero_Mesi__c FROM Z_Righe_MDN__c WHERE Trattativa__c in :trattativeIdSet];
            if(righemdn.size()>0){
                List<Z_Fatturato_Periodo__c> fatturatiList = new List<Z_Fatturato_Periodo__c>();
                for(Z_Righe_MDN__c rigaMdn : righemdn){
                    for(Integer count = 0; count<rigaMdn.Trattativa__r.Numero_Mesi__c;count++){


                        Z_Fatturato_Periodo__c newFatturato = new Z_Fatturato_Periodo__c();
                        newFatturato.Z_Righe_MDN__c = rigaMdn.Id;
                        newFatturato.Z_Fatt_Pot__c = (rigaMdn.Fatturato_Target__c/rigaMdn.Trattativa__r.Numero_Mesi__c).setScale(2);
                        newFatturato.Z_Fatturato_Effettivo__c = 0;

                        newFatturato.Z_Confermato__c = false;
                        if(count==0){
                            newFatturato.Z_Dal__c = rigaMdn.Trattativa__r.Periodo_Dal__c;
                            newFatturato.Z_Al__c = rigaMdn.Trattativa__r.Periodo_Dal__c.addMonths(1).toStartOfMonth().addDays(-1);
                        }else if(count==rigaMdn.Trattativa__r.Numero_Mesi__c-1){
                            newFatturato.Z_Dal__c = rigaMdn.Trattativa__r.Periodo_Al__c.toStartOfMonth();
                            newFatturato.Z_Al__c = rigaMdn.Trattativa__r.Periodo_Al__c;
                        }else{
                            newFatturato.Z_Dal__c = rigaMdn.Trattativa__r.Periodo_Dal__c.addMonths(count).toStartOfMonth();
                            newFatturato.Z_Al__c = rigaMdn.Trattativa__r.Periodo_Dal__c.addMonths(count+1).toStartOfMonth().addDays(-1);
                        }


                        if(newFatturato.Z_Dal__c!=null && newFatturato.Z_Al__c!=null){
                            Date dal = Date.valueOf(newFatturato.Z_Dal__c);
                            Datetime dal1 = Datetime.newInstance(dal.year(), dal.month(), dal.day());
                            Date al = Date.valueOf(newFatturato.Z_Al__c);
                            Datetime al1 = Datetime.newInstance(al.year(), al.month(), al.day());

                            newFatturato.Z_Id_esterno__c = dal1.format('yyyyMMdd') + al1.format('yyyyMMdd') + '_' + newFatturato.Z_Righe_MDN__c;
                        }

                        fatturatiList.add(newFatturato);
                    }
                }

                if(checkFatturatoBeforeCreation(fatturatiList)){
                    insert fatturatiList;
                }
            }

        }
    }

    //BICSWITCHON
    public static void creaFatturatoContinuativeAgg(List<Trattativa__c> listTrattative, Map<Id, Trattativa__c> mapOldTrattative) {

        Set<Id> trattativeIdSet = new Set<Id>();
        for(Trattativa__c trattativa : listTrattative){
            Trattativa__c oldTrattativa = mapOldTrattative.get(trattativa.Id);
            if((trattativa.Tipo_Trattativa__c == '05' || trattativa.Tipo_Trattativa__c == '02' )  && trattativa.Fase__c=='05' && oldTrattativa.Fase__c=='05' && trattativa.Periodo_Al__c!= oldTrattativa.Periodo_Al__c){
                trattativeIdSet.add(trattativa.Id);
            }
        }

        if(trattativeIdSet.size()>0){
            List<Z_Righe_MDN__c> righemdn = [SELECT Id, Name, Z_Contributo__c, Trattativa__c, Trattativa__r.Tipo_Trattativa__c, Trattativa__r.Periodo_Dal__c, Trattativa__r.Periodo_Al__c, Trattativa__r.Fatturato_Target__c, Trattativa__r.Numero_Mesi__c,
                                             (SELECT id,Z_Righe_MDN__c,Z_Fatt_Pot__c,Z_Fatturato_Effettivo__c,Z_Confermato__c,Z_Dal__c,Z_Al__c,Z_Id_esterno__c from Righe_fatturato__r ORDER BY Z_Al__c DESC )
                                             FROM Z_Righe_MDN__c WHERE Trattativa__c in :trattativeIdSet];
            if(righemdn.size()>0){
                List<Z_Fatturato_Periodo__c> fatturatiList = new List<Z_Fatturato_Periodo__c>();
                for(Z_Righe_MDN__c rigaMdn : righemdn){
                    Integer numberOfMonths = Integer.valueOf(rigaMdn.Trattativa__r.Numero_Mesi__c - mapOldTrattative.get(rigaMdn.Trattativa__c).Numero_Mesi__c);
                    System.debug('numberOfMonths ' + rigaMdn.Righe_fatturato__r);

                    Z_Fatturato_Periodo__c fatt = rigaMdn.Righe_fatturato__r[0];
                    fatt.Z_Al__c = fatt.Z_Al__c.addMonths(1).toStartOfMonth().addDays(-1);
                    fatturatiList.add(fatt);

                    for(Integer count = 0; count<numberOfMonths; count++){

                        Z_Fatturato_Periodo__c newFatturato = new Z_Fatturato_Periodo__c();
                        newFatturato.Z_Righe_MDN__c = rigaMdn.Id;
                        newFatturato.Z_Fatt_Pot__c = 0;
                        newFatturato.Z_Fatturato_Effettivo__c = 0;

                        newFatturato.Z_Confermato__c = false;
                        newFatturato.Z_Dal__c=fatt.Z_Al__c.addMonths(count+1).toStartOfMonth();
                        if(count+1==numberOfMonths){
                            newFatturato.Z_Al__c = rigaMdn.Trattativa__r.Periodo_Al__c;
                        }else{
                            newFatturato.Z_Al__c = newFatturato.Z_Dal__c.addMonths(1).toStartOfMonth().addDays(-1);
                        }


                        if(newFatturato.Z_Dal__c!=null && newFatturato.Z_Al__c!=null){
                            Date dal = Date.valueOf(newFatturato.Z_Dal__c);
                            Datetime dal1 = Datetime.newInstance(dal.year(), dal.month(), dal.day());
                            Date al = Date.valueOf(newFatturato.Z_Al__c);
                            Datetime al1 = Datetime.newInstance(al.year(), al.month(), al.day());

                            newFatturato.Z_Id_esterno__c = dal1.format('yyyyMMdd') + al1.format('yyyyMMdd') + '_' + newFatturato.Z_Righe_MDN__c;
                        }

                        fatturatiList.add(newFatturato);
                    }
                }

                upsert fatturatiList;
            }

        }
    }

    //BICSWITCHON
    public static void AggiornamentoFatturatoTargetFamiglia(List<Trattativa__c> listTrattative,Map<Id, Trattativa__c> mapOldTrattative) {
        System.debug('AggiornamentoFatturatoTargetFamiglia');
        Set<Id> trattativeIdSet = new Set<Id>();
        for (Trattativa__c trattativa : listTrattative) {
            if ((trattativa.Tipo_Trattativa__c == '05' || trattativa.Tipo_Trattativa__c == '02') && trattativa.Fase__c == '05' && trattativa.Approvazione_scostamento__c == 'Approvata' && mapOldTrattative.get(trattativa.Id).Approvazione_scostamento__c != 'Approvata') {
                System.debug('AggiornamentoFatturatoTargetFamiglia trattativa.Id ' + trattativa.Id);
                trattativeIdSet.add(trattativa.Id);
            }
        }

        if (trattativeIdSet.size() > 0) {
            List<Z_Righe_MDN__c> righemdn = [
                    SELECT Id, Z_Fatt_Target_Famiglia__c, z_rollFattPot__c,Z_Fatt_eff__c
                    FROM Z_Righe_MDN__c
                    WHERE Trattativa__c in :trattativeIdSet
            ];
            if (righemdn.size() > 0) {
                for (Z_Righe_MDN__c rigaMdn : righemdn) {
                    rigaMdn.Z_Fatt_Target_Famiglia__c = rigaMdn.Z_Fatt_eff__c  + rigaMdn.z_rollFattPot__c;
                }
            }
            System.debug('AggiornamentoFatturatoTargetFamiglia righemdn ' + righemdn);
            update righemdn;
        }
    }

    /*//BICSWITCHON
    public static void AddUltimoValoreFatturato(List<Trattativa__c> listTrattative, Map<Id, Trattativa__c> mapOldTrattative) {
        for (Trattativa__c trattativa : listTrattative) {
            Trattativa__c oldTrattativa = mapOldTrattative.get(trattativa.Id);
            if(trattativa.Tipo_Trattativa__c == '05' && trattativa.Fase__c=='05' && oldTrattativa.Fase__c!='05'){
                trattativa.Ultimo_Valore_Fatturato__c = trattativa.Fatturato_Target__c;
            }
        }
    }*/

    //BICSWITCHON POC 2
    public static void setScontoMerce (List<Trattativa__c> listTrattative, Map<Id,Trattativa__c> mapOld){
        Set<Id> idSediInvio = new Set<Id>();
        Boolean isInsert = mapOld==null;
        for(Trattativa__c trat : listTrattative ){
            if(isInsert || mapOld.get(trat.Id).Sede_Invio_MO_NC__c != trat.Sede_Invio_MO_NC__c ){
                idSediInvio.add(trat.Sede_Invio_MO_NC__c);
            }

        }
        if(idSediInvio.size()>0){
            Map<Id,Account> mapSediInvio = new Map<Id, Account>([SELECT Id, Z_Sconto_Merce__c FROM Account WHERE Id IN :idSediInvio]);

            for(Trattativa__c trat : listTrattative ){
                if(trat.Modalita_Recupero__c == 'MR01' &&
                        (trat.GG_Punto_Vendita__c== null || (trat.Tipo_Trattativa__c != '08' && trat.GG_Punto_Vendita__c!= null) )
                        && mapSediInvio != null && mapSediInvio.get(trat.Sede_Invio_MO_NC__c) != null ){

                    if(trat.Tipo_Trattativa__c == '01' && trat.GG_Punto_Vendita__c== null){//BICSWT-1161 MRicotta
                        trat.Sconto_Merce__c = false;
                    }else{
                        trat.Sconto_Merce__c = mapSediInvio.get(trat.Sede_Invio_MO_NC__c).Z_Sconto_Merce__c;
                    }
                }
            }
        }


    }

    //BICSWITCHON POC4 calcolo venduto: popolo sulle opportunitylineitem che hanno generato le righe mdn il valore del venduto
    public static void valorizzaVendutoOli(List<Trattativa__c> listNew, Map<Id,Trattativa__c> mapOld){


        Set<Id> idOptySet = new Set<Id>();
        for(Trattativa__c trattativa : listNew){
            //BICSWITCHON modificato controllo sul flag revocata e non sulla fase
            if((trattativa.Fase__c == '05' && trattativa.Fase__c != mapOld.get(trattativa.Id).Fase__c) || (trattativa.Revoca__c && trattativa.Revoca__c != mapOld.get(trattativa.Id).Revoca__c)){
                //if((trattativa.Fase__c == '05' || trattativa.Fase__c == '06') && trattativa.Fase__c != mapOld.get(trattativa.Id).Fase__c){
                if(trattativa.Opportunita__c!=null){
                    idOptySet.add(trattativa.Opportunita__c);
                }

            }
        }

        if(idOptySet!=null && idOptySet.size()>0){
            Map<Id,List<List<Decimal>>> oliPesoMdnMap = new Map<Id,List<List<Decimal>>>();

            List<Z_Righe_MDN__c> righeMdnList = [SELECT Id, Z_Articolo__c , Trattativa__r.Fase__c, Z_Fatt_target_articolo__c, Z_Fatt_Target_Famiglia__c, Z_Fatt_Target__c, PesoFatturatoTarget__c, Trattativa__r.Revoca__c FROM Z_Righe_MDN__c WHERE Trattativa__r.Opportunita__c in :idOptySet AND Trattativa__r.Fase__c in ('05','06')];
            for(Z_Righe_MDN__c riga : righeMdnList){

                Decimal fatturatoTarget = riga.Z_Articolo__c ? riga.Z_Fatt_target_articolo__c : riga.Z_Fatt_Target_Famiglia__c;
                System.debug('test '+riga.PesoFatturatoTarget__c);
                if(String.isNotBlank(riga.PesoFatturatoTarget__c)){
                    
                    List<String> pesoOliMapList = riga.PesoFatturatoTarget__c.split(';');
                    for(String pesoOliMap : pesoOliMapList){
                        Id idOli = pesoOliMap.SubStringBefore('|');
                        String pesoOli = pesoOliMap.SubStringAfter('|');
                        List<Decimal> fatturatoPesoList = new List<Decimal>();
                        List<List<Decimal>> listaFatturatoPeso = new List<List<Decimal>>();
                        if(!riga.Trattativa__r.Revoca__c){
                            fatturatoPesoList.add(fatturatoTarget); // [0]
                            fatturatoPesoList.add(Decimal.valueOf(pesoOli)); // [1]

                            if( oliPesoMdnMap.get(idOli)!=null){
                                listaFatturatoPeso = oliPesoMdnMap.get(idOli);
                            }
                        } else {
                            fatturatoPesoList.add(0); // [0]
                            fatturatoPesoList.add(0); // [1]
                        }


                        listaFatturatoPeso.add(fatturatoPesoList);
                        oliPesoMdnMap.put(idOli,listaFatturatoPeso);
                    }
                }


            }

            if(oliPesoMdnMap.size()>0){
                List<OpportunityLineItem> oliList = [SELECT Id, ValoreVenduto__c FROM OpportunityLineItem WHERE Id in :oliPesoMdnMap.keySet()];
                if(oliList.size()>0){
                    for(OpportunityLineItem oli : oliList){
                        if(oliPesoMdnMap.get(oli.Id)!=null){
                            List<List<Decimal>> listaFatturatoPeso = oliPesoMdnMap.get(oli.Id);
                            Decimal valoreVenduto = 0;
                            for(List<Decimal> fatturatoPesoList : listaFatturatoPeso){
                                system.debug('fatturatoPesoList ' + fatturatoPesoList);
                                Decimal fattTarget = fatturatoPesoList[0];
                                Decimal peso = fatturatoPesoList[1];
                                valoreVenduto+=(fattTarget*peso);
                            }

                            oli.ValoreVenduto__c = valoreVenduto.setScale(4);
                        }
                    }

                    update oliList;
                }
            }
        }

        /*
        Map<Id,List<Decimal>> oliPesoMdnMap = new Map<Id,List<Decimal>>();
        for(Z_Righe_MDN__c riga : listNew){
            Z_Righe_MDN__c oldRow = isInsert ? new Z_Righe_MDN__c() : mapOld.get(riga.Id) ;
            if(riga.PesoFatturatoTarget__c!=null && (isInsert || (riga.PesoFatturatoTarget__c!=oldRow.PesoFatturatoTarget__c) || (riga.Z_Fatt_Target__c!=oldRow.Z_Fatt_Target__c))){
                Decimal fatturatoTarget = riga.Z_Fatt_Target__c;
                List<String> pesoOliMapList = riga.PesoFatturatoTarget__c.split(';');
                for(String pesoOliMap : pesoOliMapList){
                    Id idOli = pesoOliMap.SubStringBefore('|');
                    String pesoOli = pesoOliMap.SubStringAfter('|');
                    List<Decimal> fatturatoPesoList = new List<Decimal>();
                    fatturatoPesoList.add(fatturatoTarget); // [0]
                    fatturatoPesoList.add(Decimal.valueOf(pesoOli)); // [1]
                    oliPesoMdnMap.put(idOli,fatturatoPesoList);
                }
            }
        }

        if(oliPesoMdnMap.size()>0){
            List<OpportunityLineItem> oliList = [SELECT Id, ValoreVenduto__c FROM OpportunityLineItem WHERE Id in :oliPesoMdnMap.keySet()];
            if(oliList.size()>0){
                for(OpportunityLineItem oli : oliList){
                    if(oliPesoMdnMap.get(oli.Id)!=null){
                        List<Decimal> fatturatoPesoList = oliPesoMdnMap.get(oli.Id);
                        Decimal fatturatoTarget = fatturatoPesoList[0];
                        Decimal peso = fatturatoPesoList[1];
                        oli.ValoreVenduto__c = (fatturatoTarget*peso).setScale(2);
                    }
                }

                update oliList;
            }
        }

         */


    }

    //BICSWITCHON POC 3
    public static void setProgetto (List<Trattativa__c> listTrattative){
        List<String> idsOpty = new List<String>();
        for(Trattativa__c trat : listTrattative){
            if(trat.Opportunita__c != null){//MRicotta Problemi query 06/05/2021
                idsOpty.add(trat.Opportunita__c);
            }
        }
        if(!idsOpty.isEmpty()) {//MRicotta Problemi query 06/05/2021
            Map<Id, Opportunity> mapOpty = new Map<Id, Opportunity>([SELECT Id, Z_IdProg__c FROM Opportunity WHERE Id IN :idsOpty]);

            for (Trattativa__c trat : listTrattative) {
                if (mapOpty.get(trat.Opportunita__c) != null && mapOpty.get(trat.Opportunita__c).Z_IdProg__c != null) {
                    trat.Progetto__c = mapOpty.get(trat.Opportunita__c).Z_IdProg__c;
                }
            }
        }
    }

    //BICSWITCHON POC 3
    public static void setRecordTypeOpty (List<Trattativa__c> listTrattative, Map<Id,Trattativa__c> mapOld){
        List<String> idsOpty = new List<String>();
        for(Trattativa__c trat : listTrattative){
            //MRicotta Problemi query 06/05/2021
            Trattativa__c oldTrat = mapOld != null ? mapOld.get(trat.id) : null;
            if(trat.Opportunita__c != null && ( oldTrat == null || oldTrat.Opportunita__c != trat.Opportunita__c )){
                idsOpty.add(trat.Opportunita__c);
            }
        }

        if(!idsOpty.isEmpty()){//MRicotta Problemi query 06/05/2021

            Map<Id, Opportunity> mapOpty = new Map<Id, Opportunity>([SELECT Id, RecordTypeName__c,RecordTypeDevName__c FROM Opportunity WHERE Id IN :idsOpty]);

            for(Trattativa__c trat : listTrattative){
                if(mapOpty.get(trat.Opportunita__c) != null ){
                    trat.RecordTypeOpportunita__c = mapOpty.get(trat.Opportunita__c).RecordTypeName__c;
                    trat.RecordTypeDevOpportunita__c = mapOpty.get(trat.Opportunita__c).RecordTypeDevName__c;
                }
            }
        }
    }
    public static void checkErogataTrattativa (List<Trattativa__c> listTrattative, Map<Id,Trattativa__c> mapOld){
        Set<Id> trattativeIdSet = new Set<Id>();
        Set<Id> optyIdSet = new Set<Id>();
        for(Trattativa__c t : listTrattative){
            if(t.Fase__c=='08' && mapOld.get(t.id).Fase__c!=t.Fase__c && t.Opportunita__c!=null){
                trattativeIdSet.add(t.Id);
                optyIdSet.add(t.Opportunita__c);

            }
        }

        if(trattativeIdSet.size()>0){
            List<Z_Righe_MDN__c> righeList = [SELECT Id, Trattativa__c, PesoFatturatoTarget__c from Z_Righe_MDN__c WHERE Trattativa__r.Opportunita__c in :optyIdSet];

            if(righeList.size()>0){
                Set<Id> oliIdList = new Set<Id>();
                Set<Id> oliOtherIdList = new Set<Id>();
                for(Z_Righe_MDN__c riga : righeList){
                    if(riga.PesoFatturatoTarget__c!=''){
                        List<String> pesoOliMapList = riga.PesoFatturatoTarget__c.split(';');
                        for(String pesoOliMap : pesoOliMapList) {
                            Id idOli = pesoOliMap.SubStringBefore('|');
                            if(trattativeIdSet.contains(riga.Trattativa__c)) {
                                oliIdList.add(idOli);
                            } else {
                                oliOtherIdList.add(idOli);
                            }
                        }
                    }

                }

                if(oliIdList.size()>0) {
                    if (oliOtherIdList.size() > 0) {
                        Set<Id> oliToUpdate = new Set<Id>();
                        for(Id  oliAnnullata: oliIdList){
                            if(!oliOtherIdList.contains(oliAnnullata)){
                                oliToUpdate.add(oliAnnullata);
                            }
                        }

                        if(oliToUpdate.size()>0){
                            List<OpportunityLineItem> optyLineList = [SELECT Erogata_Trattativa__c FROM OpportunityLineItem WHERE Id in :oliToUpdate];
                            for(OpportunityLineItem oli : optyLineList){
                                oli.Erogata_Trattativa__c = false;
                            }
                            update optyLineList;
                        }

                    } else {
                        List<OpportunityLineItem> optyLineList = [SELECT Erogata_Trattativa__c FROM OpportunityLineItem WHERE Id in :oliIdList];
                        for(OpportunityLineItem oli : optyLineList){
                            oli.Erogata_Trattativa__c = false;
                        }
                        update optyLineList;
                    }
                }
            }
        }
    }

//BICSWT-1020 MRicotta

    public static void setAreaCompentenza(List<Trattativa__c> listTrattative, Map<Id,Trattativa__c> mapOld){
        Utility__c util = Utility__c.getInstance();
        List<String> userIds = new List<String>();
        for(Trattativa__c trattativa : listTrattative){
            if(mapOld == null || trattativa.OwnerId != mapOld.get(trattativa.Id).OwnerId ){
                userIds.add(trattativa.OwnerId);
                System.debug('trattativa.OwnerId '+trattativa.OwnerId);
            }
        }
        if(userIds != null && userIds.size() > 0){
            Map<Id, User> userById = new Map<Id, User>([SELECT Id, Z_Area__c FROM User WHERE Id IN :userIds]);
            System.debug('userById '+userById);
            System.debug('util.AreeCompetenzaOwnerTrattativa__c '+util.AreeCompetenzaOwnerTrattativa__c);
            for(Trattativa__c trattativa : listTrattative){
                System.debug('userById.get(trattativa.OwnerId) '+userById.get(trattativa.OwnerId));
                if((mapOld == null || trattativa.OwnerId != mapOld.get(trattativa.Id).OwnerId) &&
                        userById.get(trattativa.OwnerId).Z_Area__c != null &&
                        util.AreeCompetenzaOwnerTrattativa__c.contains(userById.get(trattativa.OwnerId).Z_Area__c) ){
                    trattativa.Area_Competenza__c = userById.get(trattativa.OwnerId).Z_Area__c;
                }
            }
        }
    }

    //SLantini::21/07/2021::BICSWT-1148 Cambio data validità trattative continuative
    public static void controlloCambioValiditaTrattativeContinuative(List<Trattativa__c> listTrattative, Map<Id,Trattativa__c> mapOld){
        if(listTrattative.size() == 1 && listTrattative[0].ApprovalProcessAccess__c == true){
            Trattativa__c tratt = listTrattative[0];
            Date newPeriodoAL = tratt.New_periodo_Al__c;
            list<Z_Fatturato_Periodo__c> listFatturati = [select id,Z_Dal__c,Z_Confermato__c  from Z_Fatturato_Periodo__c where z_Dal__c >:newPeriodoAL and Z_Righe_MDN__c in (select id from Z_Righe_MDN__c where Trattativa__c =: tratt.id)];
            //COMMENTATO PER BICSWT-1368
            //list<Z_Fatturato_Periodo__c> listFatturatiDelete = new list<Z_Fatturato_Periodo__c>();

            //BICSWT-1368
            Boolean bNonCancellare = false;
            for(Z_Fatturato_Periodo__c fatt : listFatturati){
                if(fatt.Z_Confermato__c){
                    bNonCancellare = true;
                    break;
                }
            }
            if(bNonCancellare){
                tratt.addError('Non è possibile accorciare la validità di questa trattativa, in quanto uno o più mesi successivi al nuovo periodo di competenza sono stati già confermati');
            }
            else{
                if(!listFatturati.isEmpty()){delete listFatturati;}
            }

//COMMENTATO PER BICSWT-1368
/*
            for(Z_Fatturato_Periodo__c fatt : listFatturati){
                if(fatt.Z_Dal__c > newPeriodoAL && fatt.Z_Confermato__c == false){
                    listFatturatiDelete.add(fatt);
                }
            }

            if(listFatturati.size() == listFatturatiDelete.size()){
                delete listFatturatiDelete;
                //tratt.ApprovalProcessAccess__c = false;
            }else{
                tratt.addError('Non è possibile accorciare la validità di questa trattativa, in quanto uno o più mesi successivi al nuovo periodo di competenza sono stati già confermati');
            }
*/
        }
    }

    public static void setApprovatoreVertical(List<Trattativa__c> listTrattative, Map<Id,Trattativa__c> mapOld){
        Set<Id> setOwnerId = new Set<Id>();
        List<Trattativa__c> listTrattativeUsed = new List<Trattativa__c>();
        List<User> listUser = new List<User>();
        for(Trattativa__c trattativa : listTrattative){
            if(mapOld == null || (mapOld != null && trattativa.OwnerId != mapOld.get(trattativa.Id).OwnerId)){
                setOwnerId.add(trattativa.OwnerId);
                listTrattativeUsed.add(trattativa);
            }
        }
        if(!setOwnerId.isEmpty()){listUser = [SELECT Id,ApprovatoreVertical__c FROM User WHERE Id IN: setOwnerId];}

        for(Trattativa__c myTratt : listTrattativeUsed){
            for(User myUser : listUser){
                if(myUser.Id==myTratt.OwnerId){myTratt.ApprovatoreVertical__c = myUser.ApprovatoreVertical__c;}
            }
        }


    }


    /*public static void fake() {
        integer i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
    }*/
}