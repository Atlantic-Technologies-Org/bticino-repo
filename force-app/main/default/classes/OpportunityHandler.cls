// Test Class: TEST_OpportunityHandler
public class OpportunityHandler {


    public static void updateFromProjectInfo(List<Opportunity> listNew, Map<Id, Opportunity> mapOld) {

        Boolean isNew = true;
        if (mapOld != null)
            isNew = false;

        Set<Id> projectIdSet = new Set<Id>();
        List<Opportunity> listOptyToUpdate = new List<Opportunity>();

        if (isNew) {
            for (Opportunity opty : listNew) {
                if (opty.Z_IdProg__c != null) {
                    projectIdSet.add(opty.Z_IdProg__c);
                    listOptyToUpdate.add(opty);
                }
            }
        } else {
            for (Opportunity opty : listNew) {
                Opportunity optyOld = mapOld.get(opty.Id);
                if (opty.Z_IdProg__c != null && opty.Z_IdProg__c != optyOld.Z_IdProg__c) {
                    projectIdSet.add(opty.Z_IdProg__c);
                    listOptyToUpdate.add(opty);
                }
            }
        }

        if (projectIdSet.size() > 0) {
            List<Z_Progetto__c> progettiList = [SELECT Z_Mercato__c, Z_Settore_di_Mercato__c, Z_Categoria_Lavoro__c, Tipologia_Struttura__c, Z_Tipo_Lavoro__c, Z_Nazione__c, Z_Provincia__c, Z_citta__c, Z_CAP__c, Z_Indirizzo__c, Z_NumCivico__c, Z_Numero_Unit__c FROM Z_Progetto__c WHERE id in :projectIdSet];

            for (Opportunity opty : listOptyToUpdate) {
                for (Z_Progetto__c progetto : progettiList) {
                    if (opty.Z_IdProg__c == progetto.Id) {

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
                        if(progetto.Z_Numero_Unit__c != null){
                            opty.NumeroUnitaImmobiliari__c = progetto.Z_Numero_Unit__c;
                        }

                    }
                }
            }
        }
    }

    public static void bloccaDelete(List<Opportunity> listOld) {
        Set<Id> optyIdSet = new Set<Id>();
        for (Opportunity opty : listOld) {
            optyIdSet.add(opty.Id);
        }

        List<Opportunity> optyList = [SELECT Id, (SELECT Id FROM PreventiviDiSistema__r), (SELECT Id FROM Trattative__r) FROM Opportunity WHERE Id in :optyIdSet];
        for (Opportunity optyT : listOld) {
            for (Opportunity opty : optyList) {
                if (optyT.Id == opty.Id && (opty.PreventiviDiSistema__r.size() > 0 || opty.Trattative__r.size() > 0)) {
                    optyT.adderror('Non è possibile cancellare un\'opportunità se ad essa sono associate trattative o preventivi');
                }
            }
        }
    }

    public static void inserisciOwner(List<Opportunity> listNew, Map<Id, Opportunity> mapOld) {
        List<Opportunity> listOpp2Work = new List<Opportunity>();
        List<Opportunity> listOpp2Wr = new List<Opportunity>();
        //Map<Id,Id> mapOppAccount = new Map<Id,Id>();
        Set<Id> setAccountId = new Set<Id>();
        Set<Id> accWrId = new Set<Id>();
        List<ClientiCoinvoltiHandler.AccountWrapper> accWr = new List<ClientiCoinvoltiHandler.AccountWrapper>();

        List<Account> listAccount = new List<Account>();
        Map<Id, Account> mapAcc = new Map<Id, Account>();
        //Map<Id,String> mapAccRole = new Map<Id,String>();
        //Map<Id,Id> mapAccOwner = new Map<Id,Id>();
        map<Id, String> mapCliMacroCat = new map<Id, String>();

        //Map<Id,Id> mapOppOwner = new Map<Id,Id>();
        //Set<Id> setOwnerId = new Set<Id>();

        map<String, String> mapMacroCatUser = new map<String, String>();
        map<String, Id> mapUsernameId = new map<String, Id>();
        list<String> listUsername = new list<String>();
        list<User> listUser = new list<User>();


        list<Prg_AssegnazionePL__mdt> listAssegnazione = [SELECT Mercato__c,Username__c FROM Prg_AssegnazionePL__mdt];
        for (Prg_AssegnazionePL__mdt myAssegnazione : listAssegnazione) {
            mapMacroCatUser.put(myAssegnazione.Mercato__c, myAssegnazione.Username__c);
            listUsername.add(myAssegnazione.Username__c);
        }
        if (!listUsername.isEmpty()) {
            listUser = [SELECT Id,Username FROM User WHERE Username IN:listUsername];
        }
        for (User myUser : listUser) {
            mapUsernameId.put(myUser.Username, myUser.Id);
        }

        for (Opportunity myOpp : listNew) {
            if (myOpp.DaAssegnare__c && (mapOld == null || (mapOld != null && myOpp.DaAssegnare__c != mapOld.get(myOpp.Id).DaAssegnare__c))) {
                setAccountId.add(myOpp.AccountId);
                //mapOppAccount.put(myOpp.Id,myOpp.AccountId);
                listOpp2Work.add(myOpp);
            }
        }
        if (!setAccountId.isEmpty()) {
            listAccount = [SELECT Id,Z_MacroCat__c,OwnerId,Owner.UserRole.Name,Owner.Z_Dimissionario__c,Owner.IsActive FROM Account WHERE Id IN:setAccountId];
        }
        for (Account myAccount : listAccount) {
            //mapAccRole.put(myAccount.Id,myAccount.Owner.UserRole.Name);
            //mapAccOwner.put(myAccount.Id,myAccount.OwnerId);
            mapAcc.put(myAccount.Id, myAccount);
            mapCliMacroCat.put(myAccount.Id, myAccount.Z_MacroCat__c);
        }
        for (Opportunity myOpp : listOpp2Work) {
            for (Account myAccount : listAccount) {
                if (myAccount.Id == myOpp.AccountId) {
                    if (!mapAcc.get(myAccount.Id).Owner.IsActive || mapAcc.get(myAccount.Id).Owner.Z_Dimissionario__c) {
                        accWrId.add(myAccount.Id);
                        listOpp2Wr.add(myOpp);
                    } else {
                        if (
                                !mapAcc.get(myAccount.Id).Owner.UserRole.Name.startsWith('FTC')
                                        && !mapAcc.get(myAccount.Id).Owner.UserRole.Name.startsWith('COO')
                                        && !mapAcc.get(myAccount.Id).Owner.UserRole.Name.startsWith('KAM')
                                        && !mapAcc.get(myAccount.Id).Owner.UserRole.Name.startsWith('KAU')
                                ) {
                            if (mapCliMacroCat.get(myAccount.Id) == 'OEM' || mapCliMacroCat.get(myAccount.Id) == 'ST' || mapCliMacroCat.get(myAccount.Id) == 'IMM' || mapCliMacroCat.get(myAccount.Id) == 'AR' || mapCliMacroCat.get(myAccount.Id) == 'EU') {
                                if (mapCliMacroCat.get(myAccount.Id) != null && mapMacroCatUser.get(mapCliMacroCat.get(myAccount.Id)) != null && mapUsernameId.get(mapMacroCatUser.get(mapCliMacroCat.get(myAccount.Id))) != null) {
                                    myOpp.OwnerId = mapUsernameId.get(mapMacroCatUser.get(mapCliMacroCat.get(myAccount.Id)));
                                }
                            } else {
                                accWrId.add(myAccount.Id);
                                listOpp2Wr.add(myOpp);
                            }
                        } else {
                            myOpp.OwnerId = myAccount.OwnerId;
                        }
                    }//else if(!mapAcc.get(myAccount.Id).Owner.IsActive || mapAcc.get(myAccount.Id).Owner.Z_Dimissionario__c)
                }//if(myAccount.Id==myOpp.AccountId)
            }//for(Account myAccount : listAccount)
        }//for(Opportunity myOpp : listOpp2Work)

        if (!accWrId.isEmpty()) {
            accWr = ClientiCoinvoltiHandler.getAccountWrappers(accWrId);
        }

        for (Opportunity myOpportunity : listOpp2Wr) {
            for (ClientiCoinvoltiHandler.AccountWrapper myAccWr : accWr) {
                if (mapAcc.get(myOpportunity.AccountId).Id == myAccWr.acc.Id && !myAccWr.coordinatori.isEmpty()) {
                    myOpportunity.OwnerId = myAccWr.coordinatori[0].Id;
                }
            }
        }


    }

    //BICSWITCHON POC3
    public static void bloccaOptyClientePeriodoCompetenza(List<Opportunity> listTriggerOpty) {
        Utility__c util = Utility__c.getInstance();
        Id idOptyCliente = util.RTOptyCliente__c;
        Id idOptyClienteChiuso = util.RTOptyClienteChiuso__c;
        Set<Id> accountIdSet = new Set<Id>();
        Set<Id> optyIdSet = new Set<Id>();
        List<Opportunity> listOptyCliente = new List<Opportunity>();
        for (Opportunity opty : listTriggerOpty) {
            if (opty.RecordTypeId == idOptyCliente || opty.RecordTypeId == idOptyClienteChiuso) {
                accountIdSet.add(opty.AccountId);
                optyIdSet.add(opty.Id);
                listOptyCliente.add(opty);
            }
        }

        If (accountIdSet.size() > 0) {


            Map<Id, Opportunity> optyMap = new Map<Id, Opportunity>([SELECT Id,Name,AccountId,Periodo_di_competenza_dal__c,Periodo_di_competenza_al__c FROM Opportunity WHERE RecordTypeId = :idOptyCliente AND AccountId IN :accountIdSet]);
            optyMap.keySet().removeAll(optyIdSet);
            Map<Id, List<Opportunity>> accountOptyMap = new Map<Id, List<Opportunity>>();
            for (Opportunity opty : optyMap.values()) {
                List<Opportunity> optyList = accountOptyMap.get(opty.AccountId) != null ? accountOptyMap.get(opty.AccountId) : new List<Opportunity>();
                optyList.add(opty);
                accountOptyMap.put(opty.AccountId, optyList);
            }
            for (Opportunity optyC : listOptyCliente) {
                List<Opportunity> correlatedOpty = accountOptyMap.get(optyC.AccountId);
                String optySovrapposte = '';
                if (correlatedOpty != null) {
                    for (Opportunity opty : correlatedOpty) {
                        if ((optyC.Periodo_di_competenza_dal__c >= opty.Periodo_di_competenza_dal__c && optyC.Periodo_di_competenza_dal__c <= opty.Periodo_di_competenza_al__c) ||
                                (optyC.Periodo_di_competenza_al__c >= opty.Periodo_di_competenza_dal__c && optyC.Periodo_di_competenza_al__c <= opty.Periodo_di_competenza_al__c) ||
                                (optyC.Periodo_di_competenza_dal__c <= opty.Periodo_di_competenza_dal__c && optyC.Periodo_di_competenza_al__c >= opty.Periodo_di_competenza_al__c)) {
                            optySovrapposte+= opty.Name + ', ';
                        }
                    }
                }
                if(optySovrapposte!='') {
                    optySovrapposte = optySovrapposte.removeEnd(', ') + ' ';
                    System.debug('Test di addError');
                    optyC.adderror('Non è possibile avere un\'altra opportunità per lo stesso cliente con periodo di competenza che si interseca. Elenco opportunità: ' + optySovrapposte );
                }
            }
        }
    }

    //BICSWITCHON POC3
    public static void setFieldsCloseOpty(List<Opportunity> listTriggerOpty, Map<Id, Opportunity> mapOld){
        Utility__c util = Utility__c.getInstance();
        for(Opportunity optyNew : listTriggerOpty){
            Opportunity optyOld = mapOld.get(optyNew.Id);

            System.debug('opty stage ' + optyOld.StageName + ' ' + optyNew.StageName + ' ' + optyNew.RecordTypeDevName__c );
            if( optyNew.StageName != optyOld.StageName && optyNew.StageName.contains('Chiusa') && ( optyNew.RecordTypeDevName__c.contains('Lavoro') || optyNew.RecordTypeDevName__c.contains('Cliente'))){
                if(optyNew.Fonte__c == 'Call Center'){
                    optyNew.StageName = 'Chiusa da ticket';
                    optyNew.DataUltimoOrdine__c = Date.today().addDays(30);
                } else if(optyNew.StageName == 'Chiusa Persa'){
                    optyNew.BloccoCreazioneTrattativa__c=true;
                }
                //25/03/2021 da chiusura manuale non faccio il calcolo per settare chiusa persa/vinte
                /*else if(optyNew.TotaleIQ__c == null || optyNew.TotaleIQ__c <= 0){
                    optyNew.StageName = 'Chiusa Vinta';
                }else{
                    Decimal vendutoNegoziato = optyNew.Venduto__c != null ? (optyNew.Venduto__c/optyNew.TotaleIQ__c)*100 : 0;
                    System.debug('vendutoNegoziato ' + vendutoNegoziato + ' ' + util.PercentualeVincitaOpty__c);
                    if(vendutoNegoziato > util.PercentualeVincitaOpty__c){
                        optyNew.StageName = 'Chiusa Vinta';
                    }else{
                        optyNew.StageName = 'Chiusa Persa';
                        optyNew.BloccoCreazioneTrattativa__c=true;//BICSWITCHON Blocco creazione trattativa
                    }
                }*/
            }
        }
    }

    //BICSWITCHON POC3
    public static void resetCheckAggiornamentoManuale(List<Opportunity> listTriggerOpty){
        List<Opportunity> optyToUpdate = new List<Opportunity>();
        if(!VariabiliStatiche.skipForCloseOpty) {
            for (Opportunity opty : listTriggerOpty) {
                if (opty.Check_Aggiornamento_Manuale__c) {
                    Opportunity optyNew = new Opportunity();
                    optyNew.Id = opty.Id;
                    optyNew.Check_Aggiornamento_Manuale__c = false;
                    optyToUpdate.add(optyNew);
                }
            }
            if (optyToUpdate.size() > 0) {
                VariabiliStatiche.skipForAggCheckOpty = true;
                update optyToUpdate;
                VariabiliStatiche.skipForAggCheckOpty = false;
            }
        }
    }

    //BICSWITCHON POC3
    public static void setPeriodoCompetenzaOptyCliente(List<Opportunity> listTriggerOpty){
        for(Opportunity opty : listTriggerOpty){
            if(opty.RecordTypeDevName__c.contains('Cliente')){

                if(opty.Periodo_di_competenza_dal__c != opty.Periodo_di_competenza_dal__c.toStartOfMonth() ){
                    opty.Periodo_di_competenza_dal__c= opty.Periodo_di_competenza_dal__c.toStartOfMonth();
                }

                if(opty.Periodo_di_competenza_al__c != opty.Periodo_di_competenza_al__c.addMonths(1).toStartOfMonth().addDays(-1) ){
                    opty.Periodo_di_competenza_al__c = opty.Periodo_di_competenza_al__c.addMonths(1).toStartOfMonth().addDays(-1);
                }
            }
        }
        System.debug(listTriggerOpty);

    }

    //BICSWITCHON POC4 genera negoziazione per opportunità Promo
    @Future (Callout = true)
    public static void creaNegoziazioneFuture(Set<Id> optyIdSet){
        List<Opportunity> optyList = [SELECT Id, Campagna_promozionale__c, Pricebook2Id, EscludiApprovazione__c FROM Opportunity WHERE Id in:optyIdSet];
        Set<Id> campaignIdSet = new Set<Id>();
        for(Opportunity opty : optyList){
            campaignIdSet.add(opty.Campagna_promozionale__c);
        }
        Map<Id,Campaign> promoMap = new Map<ID, Campaign> ();
        if(!campaignIdSet.isEmpty()) {
            promoMap = new Map<ID, Campaign> ([SELECT Id, PromoFissa__c, CondizioneFissa__c, Template_Promo_TO__c,EscludiApprovazione__c FROM Campaign WHERE Id in :campaignIdSet and Template_Promo_TO__c != '']);
        }
        if(promoMap.size()>0){

            Map<Id,Campaign> optyIdPromoMap = new Map<Id,Campaign>();
            Map<Id,Id> optyIdPB2IdMap = new Map<Id,Id>();

            for(Opportunity opty : optyList){

                optyIdPromoMap.put(opty.Id,promoMap.get(opty.Campagna_promozionale__c));
                optyIdPB2IdMap.put(opty.Id,opty.Pricebook2Id);

            }

            if(optyIdPromoMap.size()>0){


                Map<Id,Id> optyIdTrattIdMap = new Map<Id,Id>();
                Map<Id,Id> promoIdTrattIdMap = new Map<Id,Id>();

                //List<Campaign> campaignList = [SELECT Id, Template_Promo_TO__c FROM Campaign WHERE Id In:optyIdPromoIdMap.values()];
                for(Campaign promo : promoMap.values()){

                    promoIdTrattIdMap.put(promo.Id,promo.Template_Promo_TO__c);
                }

                System.debug('trigger creaNegoziazione optyIdTrattIdMap ' + optyIdTrattIdMap);

                for(Id optyId : optyIdPromoMap.keySet()){
                    optyIdTrattIdMap.put(optyId,promoIdTrattIdMap.get(optyIdPromoMap.get(optyId).Id));
                }
                System.debug('trigger creaNegoziazione optyIdTrattIdMap ' + optyIdTrattIdMap);


                Set<String> productsId = new Set<String>();
                List<Z_Righe_MDN__c> mdnQueryList = new List<Z_Righe_MDN__c>();
                if(!promoIdTrattIdMap.values().isEmpty()) {//MRicotta Problemi query 06/05/2021
                    mdnQueryList = [SELECT Id, Trattativa__c, Z_Prodotto__r.RecordType.Name, Z_Quantit_Target__c, QuantityMDNKitOriginalPromo__c, Z_Fatt_Target__c, Z_Sconto_Base__c, ScontoPromo__c, Z_Sconto__c, Z_Prezzo_GG_st__c, Z_Sconto1__c, Z_Sconto2__c, Z_Sconto3__c, Trattativa__r.Famiglia_Articolo__c, Trattativa__r.PromozioneKIT__c,Trattativa__r.QuantitaKIT__c, Z_Sconto_Extra__c, Z_NettospecMF__c FROM Z_Righe_MDN__c WHERE Trattativa__c in:promoIdTrattIdMap.values()];
                }
                Map<Id,List<Z_Righe_MDN__c>> optyIdMdnMap = new Map<Id,List<Z_Righe_MDN__c>>();
                Map<Id,Boolean> optyIdEscludiApprovMap = new Map<Id,Boolean>(); //BICSWITCHON POC4 opportunità promo, CR approvazione
                for(Opportunity opty : optyList){
                    List<Z_Righe_MDN__c> mdnList = new List<Z_Righe_MDN__c>();
                    for(Z_Righe_MDN__c mdn : mdnQueryList){
                        if(optyIdTrattIdMap.get(opty.Id)== mdn.Trattativa__c){
                            mdnList.add(mdn);
                            productsId.add(mdn.Z_Prodotto__c);
                            opty.FamArtTemplateTO__c = mdn.Trattativa__r.Famiglia_Articolo__c;
                            opty.PromoKitTemplateTO__c = mdn.Trattativa__r.PromozioneKIT__c;
                            opty.QtaKitTemplateTO__c = mdn.Trattativa__r.QuantitaKIT__c;


                        }
                    }

                    opty.PromoFissaCampagna__c = optyIdPromoMap.get(opty.Id).PromoFissa__c;
                    opty.CondizioneFissaCampagna__c =optyIdPromoMap.get(opty.Id).CondizioneFissa__c;
                    opty.EscludiApprovazione__c = optyIdPromoMap.get(opty.Id).EscludiApprovazione__c; //BICSWITCHON POC4 opportunità promo, CR approvazione
                    opty.OliCreationInProgress__c = false;
                    optyIdEscludiApprovMap.put(opty.Id,opty.EscludiApprovazione__c); //BICSWITCHON POC4 opportunità promo, CR approvazione
                    optyIdMdnMap.put(opty.Id,mdnList);
                }




                Map<Id,Id> prodIdPriceBookIdMap = new Map<Id,Id>();
                System.debug('trigger creaNegoziazione productsId ' + productsId + ' optyIdPB2IdMap.values() ' + optyIdPB2IdMap.values());
                if(!optyIdPB2IdMap.values().isEmpty() && !productsId.isEmpty()) {//MRicotta Problemi query 06/05/2021

                    List<PricebookEntry> priceBookEntryList = [SELECT Id, Product2Id, Product2.Recordtype.Name, Product2.Z_ScontoGGMedio__c, Product2.Z_Sconto_listino_GG__c, Product2.Z_Squadra__c, Product2.Z_Squadra__r.ProductCode, Product2.Z_Macrofamiglia__c, Product2.Z_Sottogruppo__c, Product2.Z_Sottogruppo__r.ProductCode, Product2.Z_Macrofamiglia__r.ProductCode,Product2.ProductCode,Product2.Name FROM PricebookEntry WHERE Product2Id IN:productsId AND Pricebook2Id = :optyIdPB2IdMap.values()];

                    Map<String, String> idNameProductMap = new Map<String, String>();
                    for (PricebookEntry PBE : priceBookEntryList) {
                        System.debug('verify pricebook product ' + PBE.Product2Id + ' ' + PBE.Id);
                        prodIdPriceBookIdMap.put(PBE.Product2Id, PBE.Id);
                    }
                }


                System.debug('trigger creaNegoziazione optyIdMdnMap ' + optyIdMdnMap);

                if(optyIdMdnMap.size()>0){
                    List<OpportunityLineItem> oliList = new List<OpportunityLineItem>();
                    for(Id optyId : optyIdMdnMap.keySet()){
                        List<Z_Righe_MDN__c> optyMdnList = optyIdMdnMap.get(optyId);
                        System.debug('trigger creaNegoziazione optyMdnList ' + optyMdnList);
                        if(optyMdnList.size()>0){
                            for(Z_Righe_MDN__c mdn : optyMdnList){
                                OpportunityLineItem oli = new OpportunityLineItem();
                                oli.OpportunityId = optyId;
                                oli.PricebookEntryId = prodIdPriceBookIdMap.get(mdn.Z_Prodotto__c);
                                oli.OliType__c = mdn.Z_Prodotto__r.RecordType.Name =='Articolo' ? 'NegoziazioneArticolo' : 'NoPrezzoNetto';
                                oli.RigaMDNTO__c = mdn.Id;
                                oli.Product2Id = mdn.Z_Prodotto__c;
                                oli.Quantity = mdn.Z_Quantit_Target__c==null || mdn.Z_Quantit_Target__c== 0  ? 1 : mdn.Z_Quantit_Target__c;
                                oli.NettoIQ__c = mdn.Z_Prodotto__r.RecordType.Name =='Articolo' ? mdn.Z_NettospecMF__c : mdn.Z_Fatt_Target__c;
                                oli.ScontoBase__c = mdn.Z_Sconto_Base__c;
                                oli.ScontoPromo__c = mdn.ScontoPromo__c;
                                oli.ScontoFinale__c = mdn.Z_Sconto__c;
                                oli.ListinoGG__c = mdn.Z_Prezzo_GG_st__c;
                                oli.UnitPrice = mdn.Z_Fatt_Target__c;
                                oli.ScontoVD1__c = mdn.Z_Sconto1__c;
                                oli.ScontoVD2__c = mdn.Z_Sconto2__c;
                                oli.ScontoVD3__c = mdn.Z_Sconto3__c;
                                oli.Promozione__c = optyIdPromoMap.get(optyId).Id;
                                oli.ScontoExtraMDNPromo__c = mdn.Z_Sconto_Extra__c;
                                oli.QuantityMDNPromo__c = mdn.Z_Prodotto__r.RecordType.Name =='Articolo' ? mdn.Z_Quantit_Target__c : mdn.Z_Quantit_Target__c== 0  ? 1 : mdn.Z_Quantit_Target__c;
                                oli.QuantityMDNKitOriginalPromo__c = mdn.QuantityMDNKitOriginalPromo__c ;
                                oli.EscludiApprovazione__c = optyIdEscludiApprovMap.get(optyId); //BICSWITCHON POC4 opportunità promo, CR approvazione

                                oliList.add(oli);
                            }
                        }
                        if(oliList.size()>0){
                            insert oliList;
                        }

                    }


                    update optyList;
                }
            }
        }
    }


    public static void creaNegoziazione(List<Opportunity> listNew){
        System.debug('START trigger creaNegoziazione');
        Set<Id> optyIdSet = new Set<Id>();
        List<Opportunity> optyToUpdate = new List<Opportunity>();
        for(Opportunity opty : listNew){
            if(opty.RecordTypeDevName__c=='Promo' && String.isNotBlank(opty.Campagna_promozionale__c) && !opty.NegoziatodaTOVeloce__c){
                optyIdSet.add(opty.Id);
                optyToUpdate.add(new Opportunity(Id=opty.Id,OliCreationInProgress__c = true));
            }
        }

        update optyToUpdate;
        creaNegoziazioneFuture(optyIdSet);
    }

    //BICSWT-978
    public static void setProgetto(List<Opportunity> listNew,Map<Id, Opportunity> mapOld){
        System.debug('test setProgetto');
        List<Trattativa__c> listTrattativeCorrelate = [SELECT Id,Progetto__c, Opportunita__r.Z_IdProg__c FROM Trattativa__c WHERE Opportunita__c IN :listNew];
        List<Trattativa__c> tratToUpdate = new List<Trattativa__c>();
        for(Trattativa__c trat : listTrattativeCorrelate){
            if(mapOld!= null){
                Opportunity oldOpty = mapOld.get(trat.Opportunita__c);

                if(trat.Opportunita__r.Z_IdProg__c != oldOpty.Z_IdProg__c){
                    trat.Progetto__c = trat.Opportunita__r.Z_IdProg__c;
                    tratToUpdate.add(trat);
                }
            }
        }
        if(tratToUpdate.size() > 0){
            VariabiliStatiche.runTriggerTrattative = false;
            update tratToUpdate;

        }

    }

    //BICSWITCHON POC4 region per calcolo del semaforo in negoziazione
    public static void setRegione(List<Opportunity> listTriggerOpty){

        Map<String,String> mapCap = new Map<String, String>();
        List<String> listProvincie = new List<String>();
        List<String> idsAccount = new List<String>();
        for(Opportunity optyNew : listTriggerOpty){
            idsAccount.add(optyNew.AccountId);
        }

        if (idsAccount.isEmpty()) {
            return;
        }

        Map<id,Account> mapAcc = new Map<id,Account>([SELECT Id,BillingState FROM Account WHERE Id IN :idsAccount]);
        for(Account acc : mapAcc.values()){
            listProvincie.add(acc.BillingState);
        }

        if (listProvincie.isEmpty()) {
            return;
        }

        List<Z_CAP__c> listCap = [SELECT id,Z_Provincia__c,RGeo_Soglie__c FROM Z_CAP__c where Z_Provincia__c IN :listProvincie];

        if (listCap.isEmpty()) {
            return;
        }

        for (Z_CAP__c cap : listCap) {
            mapCap.put(cap.Z_Provincia__c, cap.RGeo_Soglie__c);
        }

        for (Opportunity optyNew : listTriggerOpty) {
            Account tmpAcc = mapAcc.get(optyNew.AccountId);
            if (tmpAcc != null) {
                String billingState = tmpAcc.BillingState;
                optyNew.Regione__c = mapCap.get(billingState);
            }
            /*optyNew.Regione__c = mapCap.get(mapAcc.get(optyNew.AccountId).BillingState);*/
        }
    }

    //BICSWITCHON POC4 settare la close date alla chiusura della opty
    public static void setCloseDate (List<Opportunity> listOpty, Map<Id, Opportunity> mapOld){ 
        for(Opportunity opty : listOpty){
            Opportunity optyOld = mapOld.get(opty.Id);
            if(opty.StageName.contains('Chiusa') && opty.StageName != optyOld.StageName){
                opty.CloseDate = System.today();
            }
        }
    }

    //BICSWITCHON POC4 setta blocco creazione trattativa
    /*public static void setBloccoCreazioneTrattativa (List<Opportunity> listOpty){
        for(Opportunity opty : listOpty){
            if(opty.Stato__c == 'Gara'){
                opty.BloccoCreazioneTrattativa__c = true;
            }
        }
    }*/

}