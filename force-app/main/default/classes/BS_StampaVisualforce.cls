public class BS_StampaVisualforce {
  public Opportunity opp{get;set;}
    public Offerta__c offCS{get;set;}

    public  String whoString {get;set;}
    public String oppId{get;set;}
    public String parString{get;set;}
    public String sNegoziazione{get;set;}
    public String sRiepilogo{get;set;}
    public String accountId{get;set;}
    public String oggettoOfferta{get;set;}
    public String sWho{get;set;}
    public String pageName{get;set;}
    public String myEmailText{get;set;}
    public String myEmailObj{get;set;}
    public List<SelectOption> listDa{get;set;}
    public String daFirstOption{get;set;}
    public String listA{get;set;}

    public String listCC{get;set;}
    public String listCCN{get;set;}
    public String idLastContentDocumentId{get;set;}

    public Boolean isFtc{get;set;}
    public Boolean bNegoziazione{get;set;}
    public Boolean bFileSaved{get;set;}
    public Boolean bDisableDettagliStampa{get;set;}
    public Boolean disabledDettSTampa{get;set;}

    public Boolean bDisableNegoz{get;set;}
    public Boolean bRiepilogo{get;set;}
    //public Boolean bDisableRiep{get;set;}

    public Integer pageNumber{get;set;}

    public List<PreventiviWr> listPrevWr{get;set;}
    public List<PreventiviWr> listPrevWrSelected{get;set;}
    public List<PreventiviWr> listPrevWrIni{get;set;}
    public List<PreventiviWr> listPrevWrNeg{get;set;}


    public List<FileWr> listFileWr{get;set;}

    public List<SelectOption> whoList{get;set;}
    public List<SelectOption> tipoAggregazioneList{get;set;}
    public String guidaLink {get;set;}
    public String stampaArticoliSeparati{get;set;}
    public String stampaArticoliSeparatiList{get;set;}

    public Boolean openOk {get;set;}
    public Integer numberOfRows {get;set;}

    public Boolean notActiveProducts{get;set;}
    public Boolean scontiInProgress {get;set;} // BICSWT-1099 18-03-2021
    public Boolean oliCreationInProgress {get;set;} // BICSWT-1099 18-03-2021
    public Boolean bDisableAll {get;set;} // BICSWT-1099 18-03-2021

    public BS_StampaVisualforce(ApexPages.StandardController stdCtrl){//
        whoString = 'I';
        notActiveProducts = false;
        scontiInProgress = false; // BICSWT-1099 18-03-2021
        oliCreationInProgress = false; // BICSWT-1099 18-03-2021
        openOk = false;
        stampaArticoliSeparati = '';
        stampaArticoliSeparatiList = 'balto';
        isFtc=false;
        bFileSaved=false;
        bNegoziazione=false;
        bDisableNegoz = true;
        bRiepilogo=false;
        bDisableDettagliStampa=false;
        bDisableAll = false; // BICSWT-1099 18-03-2021

        pageNumber = 0;
        pageName = '';
        myEmailText = '';
        myEmailObj = '';
        listDa = new List<SelectOption>();
        daFirstOption = '';
        listA = '';
        listCC = '';
        listCCN='';
        parString = '';
        idLastContentDocumentId = '';
        sWho='Cliente di riferimento';
        sNegoziazione = 'N';
        sRiepilogo = 'N';
        oppId = stdCtrl.getId();
        whoList = new List<SelectOption>();
        whoList.add(new SelectOption('Cliente di riferimento','Cliente di riferimento'));
        whoList.add(new SelectOption('Grossista','Grossista'));
        tipoAggregazioneList = new List<SelectOption>();
        tipoAggregazioneList.add(new SelectOption('Dettagliato','Dettagliato'));
        tipoAggregazioneList.add(new SelectOption('Aggregato','Aggregato'));
        offCS = Offerta__c.getInstance();
        getOpportunity();
        oggettoOfferta = '';
        myEmailObj = opp.Name;
        getPreventiviWr();
        accountId = opp.AccountId;
        defaultEmailField();
        listPrevWrIni = listPrevWr.clone();
        listPrevWrSelected = listPrevWr.clone();
        parString = JSON.serialize(listPrevWr);
        listFileWr = new List<FileWr>();
        Utility__c utCS = Utility__c.getInstance();

        guidaLink=utCS.guidaPdf__c;

        Boolean isNotOk = false;
        for(PreventiviWr pwr : listPrevWrSelected){
            if(!pwr.bDettaglioArticoli && !pwr.bSommarioQuadri){
                isNotOk = true;
                break;
            }
        }

        disabledDettSTampa = isNotOk;

        if(notActiveProducts){
            systemMessage.messageWarning('Sono presenti dei prodotti non attivi. Rieffettuare una nuova negoziazione');
            return;
        }

        // START BICSWT-1099 18-03-2021
        if(oliCreationInProgress){
            systemMessage.messageWarning(System.Label.NegoziazioneInCorso);
            bDisableAll = true;
            return;
        }

        if(scontiInProgress){
            systemMessage.messageWarning(System.Label.ScontiInCorso);
            bDisableAll = true;
            return;
        }
        // END BICSWT-1099 18-03-2021

    }


    public void defaultEmailField(){
        String currUserEmail = UserInfo.getUserEmail();
        String currUserFirstName = UserInfo.getFirstName();
        String currUserLastName = UserInfo.getLastName();
        Utility__c utCS = Utility__c.getInstance();
        Profile prof = [SELECT Id,Name FROM Profile WHERE Id =: UserInfo.getProfileId()];
//u.UserRole.Name.startsWith(Cost.RV_STARTS_WITH) == true
        if(string.isNotBlank(utCS.Z_OrgWideEmailAddress__c) && (prof.Name.startsWith('Z_STC') || prof.Name=='Z_DCI_MSE')){//&& prof.Name == 'Z_STC_BO'
            listDa.add(new SelectOption(utCS.Z_OrgWideEmailAddress__c,utCS.Z_OrgWideEmailAddress__c));
            daFirstOption = utCS.Z_OrgWideEmailAddress__c;
        }
        else{
          daFirstOption = currUserEmail;
        }
        listDa.add(new SelectOption(currUserEmail,currUserEmail));
		listA= opp.Contact__r.Email;
        listCCN = currUserEmail;
        myEmailText='Buongiorno';
        if(string.isNotBlank(opp.Contact__r.Title)){
			myEmailText = myEmailText+' '+opp.Contact__r.Title;
        }
        if(string.isNotBlank(opp.Contact__r.FirstName)){
            myEmailText = myEmailText+' ' +opp.Contact__r.FirstName;
        }
        if(string.isNotBlank(opp.Contact__r.LastName)){
            myEmailText = myEmailText+' ' +opp.Contact__r.LastName;
        }
        myEmailText = myEmailText+',<br/><br/>';
        myEmailText = myEmailText+'Cordiali saluti <br/>'+currUserFirstName+' '+currUserLastName;
		//List<OrgWideEmailAddress> listOWEA = [SELECT Id FROM OrgWideEmailAddress WHERE address=:utCS.Z_OrgWideEmailAddress__c];

    }
    public void getOpportunity(){
        // BICSWT-1099 18-03-2021 aggiunti campi OliCreationInProgress__c, OLIProcessesByBatchUpdSC__c
        opp = [
                SELECT Id,Name,Codice_Opportunita__c,AccountId,OwnerId,Owner.Name,Description,Cantiere_via__c,Cantiere_CAP__c,ParametriStampaPrev__c,
                    Cantiere_citta__c,Cantiere_provincia__c,Cantiere_Nazione__c,OggettoOfferta__c,VersioneStampaPreventivo__c,
                    TotaleCostoAcquistoGG__c,TotaleIQ__c,Z_GGRiferimento__c,Contact__r.Title, Contact__r.FirstName,Contact__r.LastName,Contact__r.Email,ProdottiNonAttivi__c, OliCreationInProgress__c, OLIProcessesByBatchUpdSC__c, (SELECT id FROM OpportunityLineitems)
                FROM Opportunity WHERE Id =: oppId
              ];
          if(opp.OpportunityLineitems.size()>0){
              bDisableNegoz = false;
          }
        if(opp.ProdottiNonAttivi__c>0){
            notActiveProducts = true;

        }

        // START BICSWT-1099 18-03-2021
        if(opp.OliCreationInProgress__c){
            oliCreationInProgress = true;
        }
        if(opp.OLIProcessesByBatchUpdSC__c>0){
            scontiInProgress = true;
        }
        // END BICSWT-1099 18-03-2021


    }

    public void setPrezzoElenco(){
        /*for(PreventiviWr prevWr : listPrevWr){
            if(!prevWr.bPrezzoFinale){
                prevWr.bVisualizzaPrezzoElenco = false;
            }
        }*/

        for(PreventiviWr prevWr : listPrevWr){
            if(prevWr.bVisualizzaArticoli==null || !prevWr.bVisualizzaArticoli){
                prevWr.bVisualizzaPrezzoElenco = false;
            }
        }

    }

    public void setPrezzoElencoCeb(){
        for(PreventiviWr prevWr : listPrevWr){
            if(!prevWr.bDettaglioArticoli){
                prevWr.bVisualizzaPrezzoElenco = false;
            }
        }
    }




    public void checkPrevs(){


        Integer countFalse = 0;
        for(PreventiviWr prevWr : listPrevWr){
            if(!prevWr.bPreventivoIncluso){
                countFalse+=1;
            }
        }

        if(countFalse==listPrevWr.size()){
            bRiepilogo = false;
        }

    }


    public void getPreventiviWr(){
        Profile prof = [SELECT Id,Name FROM Profile WHERE Id =: UserInfo.getProfileId()];
        String statiStampa = offCS.StatiPDF__c;
        List<String> statiOfferta = new List<String>();
        String sQueryOff='SELECT Id, Name,Z_Tipo__c,Z_NomeUnivoco__c,Z_Stato__c,Z_TotaleVendita__c,Z_TotNettoIQ__c,Z_TotalePrezzoFTC__c,Z_PrezzoTrasformazIQ__c,TotalePrezzoCommercialeQDR__c, (SELECT Prezzo_Netto__c, id from Righe_offerta__r) FROM Z_Offerta__c WHERE Opportunity__c =: oppId';

        if(string.isNotBlank(statiStampa)) statiOfferta = statiStampa.split(',');


        if(!statiOfferta.isEmpty()){
            sQueryOff = sQueryOff + ' AND Z_Stato__c IN: statiOfferta';
        }
        String profName = prof.Name;
        if(profName.contains('FTC')){
            isFtc = true;
        }
        List<Z_Offerta__c> listOff = new List<Z_Offerta__c>();
        List<OpportunityStampaPreventivo__mdt> listMdt = new List<OpportunityStampaPreventivo__mdt>();

        listMdt = [SELECT Id,MasterLabel,TipoAggregazione__c,ScontoFinale__c,QuantitaMinima__c,Quantita__c,
                   PrezzoFinale__c,NonFornibile__c,Listino__c,PrezzoTrasformazione__c,Posizione__c,GestioneLotti__c,DettaglioArticoli__c ,SommarioQuadri__c, Note__c, Prezzi__c, visualizzaArticoli__c
                   FROM OpportunityStampaPreventivo__mdt];
        listOff = Database.query(sQueryOff);


        List<Z_offerta__c> offertaList = [SELECT Id, (SELECT id FROM Righe_offerta__r) FROM Z_offerta__c WHERE Id in :listOff];
        Map<Id,Integer> idRigheMap = new Map<Id,Integer>();
        for(Z_offerta__c off : offertaList) {
            idRigheMap.put(off.id,off.Righe_offerta__r.size());
        }


        /*If(listOff.size() <= 1){
            bDisableRiep = true;
        }else{
            bDisableRiep = false;
        }
        */
        Set<Id> setIdPrev = new Set<Id>();
        List<Z_Gruppo_Offerta__c> groups = new List<Z_Gruppo_Offerta__c>();
        Map<Id,Boolean> mapDisableCheckLotti = new Map<Id,Boolean>();
        for(Z_Offerta__c myOff:listOff){setIdPrev.add(myOff.Id);mapDisableCheckLotti.put(myOff.Id,false);}
        if(!setIdPrev.isEmpty()){
            groups = [SELECT Z_Offerta__c, Z_GestioneLotti__c FROM Z_Gruppo_Offerta__c WHERE Z_Offerta__c IN: setIdPrev];
        }
        for(Z_Offerta__c myOff:listOff){
            for(Z_Gruppo_Offerta__c myGroup : groups){
                if(myOff.Id == myGroup.Z_Offerta__c && myGroup.Z_GestioneLotti__c){
                    mapDisableCheckLotti.put(myOff.Id,true);
                }
            }
        }
        /*listOff = [SELECT Id, Name,Z_Tipo__c,Z_NomeUnivoco__c
                   FROM Z_Offerta__c
                   WHERE Opportunity__c =: oppId ];*/
        if(listOff.isEmpty()) bDisableDettagliStampa = true;

        listPrevWr = new List<PreventiviWr>();
        listPrevWrNeg = new List<PreventiviWr>();
        for(Z_Offerta__c myPrev : listOff){
            for(OpportunityStampaPreventivo__mdt myMDT : listMdt){
                if(myMDT.MasterLabel == myPrev.Z_Tipo__c){
                    PreventiviWr recordRet = new PreventiviWr();
                    PreventiviWr recordRetNeg = new PreventiviWr();
                    recordRet.idPreventivo = myPrev.Id;
                    recordRet.nomePreventivoStato = myPrev.Name+' ['+myPrev.Z_Stato__c+']';
                    recordRet.countRighe = idRigheMap.get(myPrev.Id);

                    recordRet.nomePreventivo = myPrev.Name;
                    if(myPrev.Z_Stato__c == 'In Offerta' || myPrev.Z_Stato__c == 'Ordine Acquisito'){
                        recordRet.totalePrezzo = myPrev.TotalePrezzoCommercialeQDR__c;
                    }else{
                        recordRet.totalePrezzo = (myPrev.Z_TotalePrezzoFTC__c!=null?myPrev.Z_TotalePrezzoFTC__c:0)+(myPrev.Z_PrezzoTrasformazIQ__c!=null?myPrev.Z_PrezzoTrasformazIQ__c:0);
                    }

                    recordRet.totaleNettoIQ = myPrev.Z_TotNettoIQ__c;
                    recordRet.codicePreventivo = myPrev.Z_NomeUnivoco__c;
                    recordRet.statoPreventivo = myPrev.Z_Stato__c;
                    recordRet.tipoPreventivo = myPrev.Z_Tipo__c;
                    recordRet.tipoAggregazione = myMDT.TipoAggregazione__c;
                    recordRet.bScontoFinale = myMDT.ScontoFinale__c;
                    recordRet.bQuantitaMinima = myMDT.QuantitaMinima__c;
                    recordRet.bQuantita = myMDT.Quantita__c;
                    recordRet.bPrezzoFinale = myMDT.PrezzoFinale__c;


                    if(recordRet.countRighe>1000){
                        recordRet.bDettaglioArticoliLite = myMDT.DettaglioArticoli__c;
                        recordRet.bDettaglioArticoli = false;
                        recordRet.bVisualizzaArticoli = false;
                        recordRet.bVisualizzaPrezzoElenco = false;
                        recordRet.bNote =  false;
                        if(recordRet.countRighe<1830){
                            recordRet.bVisualizzaArticoliLite = true;
                        }

                    } else {
                        recordRet.bDettaglioArticoli = myMDT.DettaglioArticoli__c;
                        recordRet.bVisualizzaArticoli = myMDT.visualizzaArticoli__c;
                        recordRet.bVisualizzaPrezzoElenco = myMDT.Prezzi__c;
                        recordRet.bNote =  myMDT.Note__c;
                    }



                    recordRet.bNonFruibile = myMDT.NonFornibile__c;
                    recordRet.bListino = myMDT.Listino__c;

                    recordRet.bSommarioQuadri = myMDT.SommarioQuadri__c;
                    recordRet.bPosizione = myMDT.Posizione__c;




                    //recordRet.bWantGestioneLotti = myMDT.GestioneLotti__c;
                    recordRet.bWantGestioneLotti = mapDisableCheckLotti.get(myPrev.Id);
                    recordRet.bDisableCheckGestioneLotti = mapDisableCheckLotti.get(myPrev.Id);

                    recordRetNeg.idPreventivo = myPrev.Id;
                    recordRetNeg.nomePreventivoStato = myPrev.Name+' ['+myPrev.Z_Stato__c+']';
                    recordRetNeg.nomePreventivo = myPrev.Name;



                    recordRetNeg.totalePrezzo = (myPrev.Z_TotalePrezzoFTC__c!=null?myPrev.Z_TotalePrezzoFTC__c:0)+(myPrev.Z_PrezzoTrasformazIQ__c!=null?myPrev.Z_PrezzoTrasformazIQ__c:0);
                    recordRetNeg.totaleNettoIQ = myPrev.Z_TotNettoIQ__c;
                    recordRetNeg.codicePreventivo = myPrev.Z_NomeUnivoco__c;
                    recordRetNeg.statoPreventivo = myPrev.Z_Stato__c;
                    recordRetNeg.tipoPreventivo = myPrev.Z_Tipo__c;
                    recordRetNeg.tipoAggregazione = myMDT.TipoAggregazione__c;
                    recordRetNeg.bScontoFinale = myMDT.ScontoFinale__c;
                    recordRetNeg.bQuantitaMinima = myMDT.QuantitaMinima__c;
                    recordRetNeg.bQuantita = myMDT.Quantita__c;
                    recordRetNeg.bPrezzoFinale = myMDT.PrezzoFinale__c;
                    recordRetNeg.bNonFruibile = myMDT.NonFornibile__c;
                    recordRetNeg.bListino = myMDT.Listino__c;
                    recordRetNeg.bDettaglioArticoli = myMDT.DettaglioArticoli__c;
                    recordRetNeg.bSommarioQuadri = myMDT.SommarioQuadri__c;
                    recordRetNeg.bVisualizzaArticoli = myMDT.visualizzaArticoli__c;
                    recordRetNeg.bNote =  myMDT.Note__c;
                    recordRetNeg.bVisualizzaPrezzoElenco = myMDT.Prezzi__c;
                    recordRetNeg.bPosizione = myMDT.Posizione__c;
                    //recordRetNeg.bWantGestioneLotti = myMDT.GestioneLotti__c;
                    recordRetNeg.bWantGestioneLotti = mapDisableCheckLotti.get(myPrev.Id);
                    recordRetNeg.bDisableCheckGestioneLotti = mapDisableCheckLotti.get(myPrev.Id);

                    /*if(myMDT.MasterLabel == 'Catalogo Estero' && isFtc){
                        recordRet.bListino = false;
                        recordRet.bDettaglioArticoli = false;
                        recordRet.bSommarioQuadri = false;
                        recordRet.bScontoFinale = false;

                        recordRetNeg.bListino = false;
                        recordRetNeg.bDettaglioArticoli = false;
                        recordRetNeg.bSommarioQuadri = false;
                        recordRetNeg.bScontoFinale = false;
                    }*/
                    recordRet.bTrasformazione = myMDT.PrezzoTrasformazione__c;
                    recordRetNeg.bTrasformazione = myMDT.PrezzoTrasformazione__c;
                    recordRet.bPreventivoIncluso = true;

                    if(recordRetNeg.statoPreventivo=='In Offerta'){recordRetNeg.bPreventivoIncluso = true;}else{recordRetNeg.bPreventivoIncluso = false;}

                    recordRet.atLeast1PN = false;
                    recordRetNeg.atLeast1PN = false;
                    recordRet.bPrezzoNetto = false;
                    recordRetNeg.bPrezzoNetto = false;

                    if(myPrev.Righe_offerta__r.size()>0){
                        for(Z_RigaOfferta__c riga : myPrev.Righe_offerta__r){
                            if(riga.Prezzo_Netto__c){
                                recordRet.atLeast1PN = true;
                                recordRetNeg.atLeast1PN = true;
                                break;
                            }

                        }
                    }



                    listPrevWr.add(recordRet);
                    listPrevWrNeg.add(recordRetNeg);
                }
            }
        }
    }

    public class FileWr{
        public String idFile{get;set;}
        public String nomeParent{get;set;}
        public String estensione{get;set;}
        public String nomeFile{get;set;}
        public Boolean bSelected{get;set;}
        public Decimal dimensione{get;set;}
    }

    public class PreventiviWr{
        public String idPreventivo{get;set;}
        public String nomePreventivo{get;set;}
        public String nomePreventivoStato{get;set;}
        public Integer countRighe{get;set;}
        public Decimal totalePrezzo{get;set;}
        public Decimal totaleNettoIQ{get;set;}
        public String codicePreventivo{get;set;}
        public String statoPreventivo{get;set;}
        public String tipoPreventivo{get;set;}
        public String tipoAggregazione{get;set;}
        public Boolean bPreventivoIncluso{get;set;}
        public Boolean bScontoFinale{get;set;}
        public Boolean bQuantitaMinima{get;set;}
        public Boolean bQuantita{get;set;}
        public Boolean bPrezzoFinale{get;set;}
        public Boolean bNonFruibile{get;set;}
        public Boolean bListino{get;set;}
        public Boolean bTrasformazione{get;set;}
        public Boolean bPosizione{get;set;}
        public Boolean bWantGestioneLotti{get;set;}
        public Boolean bDisableCheckGestioneLotti{get;set;}
        public Boolean bDettaglioArticoli{get;set;}
        public Boolean bDettaglioArticoliLite{get;set;}
        public Boolean bSommarioQuadri{get;set;}
        public Boolean bNote{get;set;}
        public Boolean bPrezzoNetto{get;set;}
        public Boolean bVisualizzaPrezzoElenco{get;set;}
        public Boolean atLeast1PN{get;set;}
        public Boolean bVisualizzaArticoli{get;set;}
        public Boolean bVisualizzaArticoliLite{get;set;}



    }

    public void preventivi4negoziazione(){
        /*if(!bNegoziazione){
            pageNumber=0;
            }else{
                pageNumber=-1;
            }*/
    }
        public void preventivi4riepilogo(){
        /*if(!bRiepilogo){
            pageNumber=0;
            }else{
                pageNumber=-1;
            }*/
    }

    public void valorizzaAccount(){
        Opportunity currOpp = [SELECT Id, Z_GGRiferimento__c,AccountId FROM Opportunity WHERE Id=:opp.Id];
        if(sWho=='Grossista'){
            whoString ='G';
            accountId = currOpp.Z_GGRiferimento__c;
        }
        else {
            whoString ='I';
            accountId = currOpp.AccountId;
        }
    }

    public void valorizzaAccountId(){
        update opp;

        if(sWho=='Grossista'){
            whoString ='G';

        }
        else {
            whoString ='I';

        }

        Opportunity currOpp = [SELECT Id, Z_GGRiferimento__c FROM Opportunity WHERE Id=:opp.Id];
        accountId = currOpp.Z_GGRiferimento__c;
    }

    public void viewDetail(){
        Boolean bTrovato = false;
        for(PreventiviWr myPrev: listPrevWr){
            if(myPrev.bPreventivoIncluso){
                bTrovato = true;
                break;
            }
        }
        if(sWho=='Grossista' && string.isBlank(accountId)){
            systemMessage.messageWarning(Label.BS_GrossistaObbligatorio);
            return;
        }
        if(!bTrovato){
            systemMessage.messageWarning(Label.BS_PreventivoObbligatorio);
            return;
        }
        listPrevWrSelected = new List<PreventiviWr>();
        //if(!bNegoziazione){
            for(PreventiviWr myPrev: listPrevWr){
                if(myPrev.bPreventivoIncluso){
                    listPrevWrSelected.add(myPrev);
                }
            }
        /*}
        else{
            for(PreventiviWr myPrev: listPrevWrNeg){
                if(myPrev.bPreventivoIncluso){
                    listPrevWrSelected.add(myPrev);
                }
            }
        }*/
        pageNumber = 2;
    }

    public Integer verifyRows(List<PreventiviWr> listPreWr){
        Integer rows = 0;
        List<String> listIdPrev = new List<String>();
        List<String> listIdGruppo = new List<String>();
        List<Z_Gruppo_offerta__c> group2Show = new List<Z_Gruppo_offerta__c>();

        for(PreventiviWr myWr :  listPreWr){
            listIdPrev.add(myWr.idPreventivo);
        }
        if(!listIdPrev.isEmpty()){
            group2Show = [SELECT Id, Z_Offerta__c, GruppoVariato__c, Z_Offerta__r.Z_RichiestaPrevOrig__c, Z_Offerta__r.Z_Stato__c FROM Z_Gruppo_offerta__c WHERE ((Z_Offerta__c IN: listIdPrev AND GruppoVariato__c=false) OR (Z_Offerta__r.Z_RichiestaPrevOrig__c IN: listIdPrev AND Z_Offerta__r.Z_Stato__c='Elaborata'))];

            if(!group2Show.isEmpty()){
            for(Z_Gruppo_offerta__c myGruppo : group2Show){
                listIdGruppo.add(myGruppo.Id);
            }

                rows = Database.countQuery('select count() FROM Z_RigaOfferta__c WHERE Z_GruppOfferta__c IN :listIdGruppo');

            }
        }

        return rows;
    }


    public void printDetail(){
        pageNumber=3;
        //update opp;
        if(bNegoziazione){
            sNegoziazione='Y';
        }else{
            sNegoziazione='N';
        }

        if(bRiepilogo){
            sRiepilogo='Y';
        }else{
            sRiepilogo='N';
        }
        parString = JSON.serialize(listPrevWrSelected);
        opp.ParametriStampaPrev__c = parString;
        update opp;

        List<String> objList = new List<String>();
        List<PreventiviWr> listNoSeparati = new List<PreventiviWr>();
        for(PreventiviWr pwr : listPrevWrSelected){
            if(pwr.bDettaglioArticoliLite!=null && pwr.bDettaglioArticoliLite){
                stampaArticoliSeparati = '/apex/Bs_StampaArticoliSeparati?selectedAccountId='+accountId+'&oppId='+oppId+'&sNegoziazione='+sNegoziazione+'&sRiepilogo='+sRiepilogo+'&prevId='+pwr.idPreventivo+'&sWho='+whoString;
            objList.add(stampaArticoliSeparati);
            } else {
                listNoSeparati.add(pwr);
            }
        }
        if(objList.size()>0){
            stampaArticoliSeparatiList = JSON.serialize(objList);
            openOk = true;
        }

        numberOfRows = verifyRows(listNoSeparati);
        /*if(numberOfRows>2){
            systemMessage.messageWarning('Righe ' + numberOfRows);
            pageNumber=2;


        } else {
            pageName= '/apex/BS_OpportunityStampa?selectedAccountId='+accountId+'&oppId='+oppId+'&sNegoziazione='+sNegoziazione+'&sRiepilogo='+sRiepilogo;
        }*/

        if(sWho=='Grossista')
            whoString = 'G';

        pageName= '/apex/BS_OpportunityStampa?selectedAccountId='+accountId+'&oppId='+oppId+'&sNegoziazione='+sNegoziazione+'&sRiepilogo='+sRiepilogo+'&sWho='+whoString;



    }

    public void setDSQsection(){

        for(PreventiviWr pwr : listPrevWrSelected){
            if(!pwr.bDettaglioArticoli){
                pwr.bVisualizzaPrezzoElenco = false;
                pwr.bNote = false;
                pwr.bVisualizzaArticoli = false;

            }
        }
    }

    public void verifyStampa(){
        Boolean isNotOk = false;
        for(PreventiviWr pwr : listPrevWrSelected){
            if(pwr.bDettaglioArticoliLite!= null){
                if(!pwr.bDettaglioArticoli && !pwr.bSommarioQuadri && !pwr.bDettaglioArticoliLite){
                    isNotOk = true;
                }
            }else{
                if(!pwr.bDettaglioArticoli && !pwr.bSommarioQuadri){
                    isNotOk = true;
                }
            }

        }

        disabledDettSTampa = isNotOk;
        setDSQsection();

    }

    public void disableStampaLite(){
       String passedParam = Apexpages.currentPage().getParameters().get('mySelPrev');
        for(PreventiviWr pwr : listPrevWrSelected){
            if(pwr.idPreventivo == passedParam){
                pwr.bDettaglioArticoliLite = false;
                pwr.bVisualizzaArticoliLite = false;

            }
        }
        verifyStampa();

    }

    public void disableStampaFull(){
        String passedParam = Apexpages.currentPage().getParameters().get('mySelPrev');
        for(PreventiviWr pwr : listPrevWrSelected){
            if(pwr.idPreventivo == passedParam){
                pwr.bDettaglioArticoli = false;
                pwr.bVisualizzaArticoli = false;
                pwr.bVisualizzaPrezzoElenco = false;

            }
        }
        verifyStampa();

    }

    public void printDef(){
        Boolean bTrovato = false;
        for(PreventiviWr myPrev: listPrevWr){
            if(myPrev.bPreventivoIncluso){
                bTrovato = true;
                break;
            }
        }
        if(sWho=='Grossista' && string.isBlank(accountId)){
            systemMessage.messageWarning(Label.BS_GrossistaObbligatorio);
            return;
        }
        if(!bTrovato && !bNegoziazione){
            systemMessage.messageWarning(Label.BS_PrevNegoziazioneObbligatorio);
            return;
        }
        listPrevWrSelected = new List<PreventiviWr>();
        //if(!bNegoziazione){
            for(PreventiviWr myPrev: listPrevWr){
                if(myPrev.bPreventivoIncluso){
                    listPrevWrSelected.add(myPrev);
                }
            }
        /*}
        else{
            for(PreventiviWr myPrev: listPrevWrNeg){
                if(myPrev.bPreventivoIncluso){
                    listPrevWrSelected.add(myPrev);
                }
            }
        }*/

        pageNumber = 1;
        if(bNegoziazione){
            sNegoziazione='Y';
            }else{
                sNegoziazione='N';
                }
         if(bRiepilogo){
            sRiepilogo='Y';
            }else{
                sRiepilogo='N';
                }
        parString = JSON.serialize(listPrevWrSelected);
        opp.ParametriStampaPrev__c = parString;
        update opp;
        //pageName= '/apex/BS_OpportunityStampa?parString='+parString+'&selectedAccountId='+accountId+'&oppId='+oppId+'&sNegoziazione='+sNegoziazione;
        if(sWho=='Grossista')
            whoString = 'G';

        pageName= '/apex/BS_OpportunityStampa?selectedAccountId='+accountId+'&oppId='+oppId+'&sNegoziazione='+sNegoziazione+'&sRiepilogo='+sRiepilogo+'&sWho='+whoString;

    }

    public void save(){
        saveOppPDF();
    }

    public void saveAndSend(){
        selectFile();
        pageNumber=4;
    }

    public PageReference send(){
        Set<Id> setFileId = new Set<Id>();
        List<ContentVersion> listBody = new List<ContentVersion>();
        Map<Id,Blob> mapFileBody = new Map<Id,Blob>();
        Map<Id,String> mapFileName = new Map<Id,String>();
        Boolean hasAttach = false;

        List<String> toAllAddress = new List<String>();
        List<String> ccAllAddress = new List<String>();
        List<String> bccAllAddress = new List<String>();

        //Utility__c utCS = Utility__c.getInstance();
		List<OrgWideEmailAddress> listOWEA = [SELECT Id FROM OrgWideEmailAddress WHERE address=:daFirstOption];


        if(string.isNotBlank(listA)){
            listA = listA.trim();
            listA=listA.replaceAll('<','');
            listA=listA.replaceAll('>','');
            listA=listA.replaceAll(';',',');
            toAllAddress = listA.split(',');

        }
        if(string.isNotBlank(listCC)){
            listCC = listCC.trim();
            listCC=listCC.replaceAll('<','');
            listCC=listCC.replaceAll('>','');
            listCC=listCC.replaceAll(';',',');
            ccAllAddress = listCC.split(',');
        }
        if(string.isNotBlank(listCCN)){
            listCCN = listCCN.trim();
            listCCN=listCCN.replaceAll('<','');
            listCCN=listCCN.replaceAll('>','');
            listCCN=listCCN.replaceAll(';',',');
            bccAllAddress = listCCN.split(',');
        }
        for(FileWr myFile : listFileWr){
            if(myFile.bSelected){
                setFileId.add(myFile.idFile);
                mapFileName.put(myFile.idFile,myFile.nomeFile);
            }
        }

        if(!setFileId.isEmpty()){
            listBody = [SELECT VersionData,ContentDocumentId FROM ContentVersion WHERE ContentDocumentId IN: setFileId];
        }

        for(ContentVersion myBody : listBody){
            mapFileBody.put(myBody.ContentDocumentId,myBody.VersionData);
        }

        List<Messaging.Emailfileattachment> fileAttachments = new List<Messaging.Emailfileattachment>();
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();


        for(FileWr myFile : listFileWr){
            Messaging.Emailfileattachment efa = new Messaging.Emailfileattachment();
            if(mapFileName.get(myFile.idFile) != null && mapFileBody.get(myFile.idFile) != null){
                efa.setFileName(mapFileName.get(myFile.idFile));
                efa.setBody(mapFileBody.get(myFile.idFile));
                fileAttachments.add(efa);
                hasAttach = true;
            }
        }

        if(hasAttach){
            mail.setFileAttachments(fileAttachments);
        }
        mail.setToAddresses(toAllAddress);
        if(!ccAllAddress.isEmpty()){
            mail.setCcAddresses(ccAllAddress);
        }
        if(!listOWEA.isEmpty()){
            mail.setOrgWideEmailAddressId(listOWEA[0].Id);
        }
        mail.setSubject(myEmailObj);
        mail.setBccSender(true);
        mail.setUseSignature(false);
        mail.setWhatId(oppId);
        mail.setHtmlBody(myEmailText);
        try{
            Messaging.SendEmailResult [] r = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
        catch(Exception e){
            system.debug('##AIUTO:::'+e.getMessage());
        }
        opp.ParametriStampaPrev__c = '';
        update opp;
        return new PageReference('/'+oppId);
    }

    public PageReference annulla(){
        opp.ParametriStampaPrev__c = '';
        update opp;
        return new PageReference('/'+oppId);
    }

    public void indietro(){
        pageNumber=0;
        /*if(!bNegoziazione){
            pageNumber=0;
            }else{
                pageNumber=-1;
                }
        */
    }

    public void saveOppPDF(){
        Datetime ora = Datetime.now();
        String ore = ''+ora.hour();
        String minute = ''+ora.minute();
        String day = ''+ora.day();
        String month = ''+ora.month();
        if(ora.minute() < 10){
            minute = '0'+ora.minute();
        }
        if(ora.hour() < 10){
            ore = '0'+ora.hour();
        }
        if(ora.day() < 10){
            day = '0'+ora.day();
        }
        if(ora.month() < 10){
            month = '0'+ora.month();
        }

        //String pageName= '/apex/BS_OpportunityStampa?parString='+parString+'&selectedAccountId='+accountId+'&oppId='+oppId+'&sNegoziazione='+sNegoziazione;

        //PageReference pdfPage = new PageReference(pageName1);
        if(sWho=='Grossista')
            whoString = 'G';

        PageReference pdfPage = new PageReference('/apex/BS_OpportunityStampa');
        //pdfPage.getParameters().put('parString', parString);
        pdfPage.getParameters().put('selectedAccountId',accountId);
        pdfPage.getParameters().put('oppId',oppId);
        pdfPage.getParameters().put('sNegoziazione',sNegoziazione);
        pdfPage.getParameters().put('sRiepilogo',sRiepilogo);
        pdfPage.getParameters().put('sWho',whoString);

        System.debug('##MIRKO::PRIMA');
        Blob pdfBlob = !Test.isRunningTest()? pdfPage.getContent(): Blob.valueOf('test');
        System.debug('##MIRKO::DOPO');
        //Blob pdfBlob = !Test.isRunningTest()? pdfPage.getContent(): Blob.valueOf('test');
        List<Opportunity> listOpp = [SELECT Id,Name,Codice_Opportunita__c,VersioneStampaPreventivo__c FROM Opportunity WHERE Id=:oppId];
        String documentTitle = '';
        if(!listOpp.isEmpty()){
            documentTitle = listOpp[0].Codice_Opportunita__c + '_'+ora.year()+''+month+''+day+'T'+ore+''+minute;

            ContentVersion conVer = new ContentVersion();
            conVer.ContentLocation = 'S'; // S specify this document is in SF, use E for external files
            conVer.PathOnClient = documentTitle+'.pdf'; // The files name, extension is very important here which will help the file in preview.
            conVer.Title = documentTitle+'.pdf'; // Display name of the files
            //conVer.VersionData = pdfBlob;
            conVer.VersionData = pdfBlob;
            insert conVer;
            Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id].ContentDocumentId;
            ContentDocumentLink cDe = new ContentDocumentLink();
            cDe.ContentDocumentId = conDoc;
            cDe.LinkedEntityId = oppId; // you can use objectId,GroupId etc
            cDe.ShareType = 'I'; // Inferred permission, checkout description of ContentDocumentLink object for more details
            cDe.Visibility = 'AllUsers';
            insert cDe;
            idLastContentDocumentId = cDe.Id;
            if(listOpp[0].VersioneStampaPreventivo__c == null){listOpp[0].VersioneStampaPreventivo__c = 1;}
            else{listOpp[0].VersioneStampaPreventivo__c=(Integer)listOpp[0].VersioneStampaPreventivo__c + 1;}
            update listOpp;

            systemMessage.messageConfirm(Label.BS_FileSalvato);

            bFileSaved=true;
        }
    }

    public void selectFile(){
        List<ContentDocumentLink> listCont = new List<ContentDocumentLink>();
        List<ContentDocument> listFile = new List<ContentDocument>();
        Set<Id> setParentId = new Set<Id>();
        Map<Id,String> mapPrevIdName = new Map<Id,String>();
        Map<String,Id> mapPrevNameId = new Map<String,Id>();
        Map<Id,String> mapConDocIdName = new Map<Id,String>();
        Set<Id> setContentDocId = new Set<Id>();
        List<FileWr> ret = new List<FileWr>();
        for(PreventiviWr myPrev : listPrevWrSelected){
            setParentId.add(myPrev.idPreventivo);
            mapPrevIdName.put(myPrev.idPreventivo,myPrev.nomePreventivo);
        }
        mapPrevIdName.put(oppId,opp.Codice_Opportunita__c);
        mapPrevNameId.put(opp.Codice_Opportunita__c,oppId);
        if(!setParentId.isEmpty() && string.isNotBlank(idLastContentDocumentId)){
            listCont = [SELECT ContentDocumentId,LinkedEntityId FROM ContentDocumentLink WHERE IsDeleted = false AND (LinkedEntityId IN: setParentId OR Id =:idLastContentDocumentId)];
        }
        else if(setParentId.isEmpty() && string.isNotBlank(idLastContentDocumentId)){
            listCont = [SELECT ContentDocumentId,LinkedEntityId FROM ContentDocumentLink WHERE Id =:idLastContentDocumentId];
        }
        else if(!setParentId.isEmpty() && string.isBlank(idLastContentDocumentId)){
            listCont = [SELECT ContentDocumentId,LinkedEntityId FROM ContentDocumentLink WHERE IsDeleted = false AND LinkedEntityId IN: setParentId];
        }
        for(ContentDocumentLink myConDocLink : listCont){
            setContentDocId.add(myConDocLink.ContentDocumentId);
            mapConDocIdName.put(myConDocLink.ContentDocumentId,mapPrevIdName.get(myConDocLink.LinkedEntityId));
        }

        if(!listCont.isEmpty()){
            listFile = [SELECT ContentSize,FileExtension,Id,ParentId,Title FROM ContentDocument
                        WHERE Id IN: setContentDocId AND IsDeleted = false ORDER BY ContentModifiedDate DESC];
        }
        for(ContentDocument myFile : listFile){
            FileWr recordRet = new FileWr();
            recordRet.idFile=myFile.Id;
            recordRet.nomeParent=mapConDocIdName.get(myFile.Id);
            recordRet.estensione=myFile.FileExtension;
            recordRet.nomeFile=myFile.Title+'.'+myFile.FileExtension;
            recordRet.dimensione=myFile.ContentSize;
            recordRet.bSelected=false;
            String prevNameId = mapPrevNameId.get(recordRet.nomeParent);
            if(string.isNotBlank(prevNameId) && prevNameId.startsWith('006')){recordRet.bSelected=true;}
            listFileWr.add(recordRet);
        }
    }
}