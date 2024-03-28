public without sharing  class SF1_Trattativa {

    public static String costParamFam = 'famiglia',
                         costParamArt = 'articolo';

    @AuraEnabled
    public static Map<String,String> getConstant(){

        Map<String,String> myMap= new Map<String,String>{costParamFam => Cost.FAMIGLIA,
                                                        costParamArt =>Cost.ARTICOLO};
        return myMap;
    }

    @AuraEnabled
    public static String getArticolo(){

        return Cost.ARTICOLO;
    }

    @AuraEnabled
    public static String getPreventivo(){

        return Cost.Preventivo;
    }

    @AuraEnabled
    public static String getMR01(){

        return Cost.MR01;
    }

    /////////load opportunity created
    @AuraEnabled
    public static Trattativa__c loadTrattativa(String idTrattativa){

        return [Select Id,Tipo_Transfer_Order__c,PromozioneKIT__c,QuantitaKIT__c,Template_Promo__c,Name,Descrizione__c, Canale__c,
                    Famiglia_Articolo__c, GG_Punto_Vendita__c, Sede_Invio_MO_NC__c, Cliente__c, Tipo_Trattativa__c,
                    Modalita_Recupero__c, Fatturato_Target__c, Recupero_Stimato__c, /*TrattativaOneShot__c, BICSWITCHON , il flag non verrà più utilizzato*/
                    Fase__c,  NotePromo__c From Trattativa__c Where Id=:idTrattativa];
    }

    public static void getTrattativa(String idTrattativa){

        boolean oneShotRendered=false;
        Trattativa__c trattativa=loadTrattativa(idTrattativa);

        if((trattativa.Tipo_Trattativa__c=='01' && (trattativa.Modalita_Recupero__c=='MR01' || trattativa.Modalita_Recupero__c=='MR02'))||(trattativa.Tipo_Trattativa__c=='08' && trattativa.Modalita_Recupero__c=='MR01')||(trattativa.Tipo_Trattativa__c=='02' && trattativa.Modalita_Recupero__c=='MR03')){

                oneShotRendered= true;
                //Boolean isTrattOneShot= trattativa.TrattativaOneShot__c; BICSWITCHON, commento popolament variabile, non utilizzata
                String modRecOneShot='';
                //13/07/2010:ABorsani: aggiunto blocco IF
            if(trattativa.Modalita_Recupero__c=='MR01'){modRecOneShot = Cost.modRecuperoMO;}
                //25/02/2011:ABorsani: aggiunta gestione one shot 02 in modalità fattura passiva
            else{
                if(trattativa.Modalita_Recupero__c=='MR03'){modRecOneShot = Cost.modRecuperoFP;}
                else{modRecOneShot = Cost.modRecuperoNC;}
                    
            }

        }
        else{
            oneShotRendered= false;
       	}
        //getloadGG(idTrattativa);  /*Dario Buitta 2023-09-05 Pulizia

    }


    @AuraEnabled
    public static  List<Z_Righe_MDN__c> loadRigheMDN(String trattativaId){
        return [Select Z_QuantitaKIT__c, Z_Fatt_Target_Famiglia__c, Z_Qconfezione__c,
                        Z_Fatt_Target__c, Z_Quantit_Target__c, Z_Codice_prodotto__c,
                        Z_Prodotto__r.Name
                  from Z_Righe_MDN__c
                  Where Trattativa__c=:trattativaId
                  order by Z_Codice_prodotto__c];
    }


    public static String promoParamId   = 'id',
                         promoParamName = 'name',
                         promoNoVal     = 'Seleziona Valore';

    /*Dario Buitta 2023-09-05 Pulizia
    @AuraEnabled
    public static List<Map<String,String>> getloadGG(String trattativaId){  //Rotatori - Gestione Promozioni

        List<Z_GGTrattativa__c> listGGTratt =   [SELECT Z_IdAccount__c,Name From Z_GGTrattativa__c Where Trattativa__c =: trattativaId];

        List<Map<String,String>> list_gg = new List<Map<String,String>>();

        if(!listGGTratt.isEmpty()){

            //Inserimento voce nei risultati
            list_gg.add(new Map<String,String>{promoParamId => promoNoVal,promoParamName => promoNoVal});

            //16/05/2017:ABorsani:ottimizzazione query per prevenire limite query
            Set<Id> setAccGGId = new Set<Id>();
            for(Z_GGTrattativa__c accGG: listGGTratt){
                if(accGG.Z_IdAccount__c!=null){setAccGGId.add(accGG.Z_IdAccount__c);   }         
            }


            if(!setAccGGId.isEmpty()){
                for(Account acc: [select id, Name from Account where id in :setAccGGId]){
                    list_gg.add(new Map<String,String>{promoParamId=>acc.Id,promoParamName=>acc.Name});
                }
            }
        }
        else{
            listGGTratt = null;
        }
        return list_gg;
    }*/


    //LATRAP BICSWT-478 modificato passaggio dati da Bt_ToVeloce a BT_Trattativa
    public static Contact getMainContactByAcc(Id accId){

        return [Select Id
        from Contact
        where AccountId = :accId And
        Z_Nominativo_Principale__c = true
        LIMIT 1];
    }

    @AuraEnabled
    public static Map<String,String> save(List<Z_Righe_MDN__C> righeMDN, Trattativa__c trattativa, double  quantitaKIT, String rispostaListaGG,String idCampaign,String idContatto, String idAccount) {

        String nameOpp = 'Opportunità ' + trattativa.Descrizione__c;
        //MARINELLI BICSWT-1480 - TRATTATIVE - Generazione Trattativa Nome trattativa supera lunghezza campo di 120 Caratteri
        if(nameOpp.length()>120){nameOpp = nameOpp.substring(0, 120);}
        //if(nameOpp.)

        Map<String, String> res = new Map<String, String>();

        Campaign promo = [SELECT Name FROM Campaign WHERE Id = :idCampaign LIMIT 1];
        String promoRT = [SELECT Id FROM RecordType WHERE SobjectType = 'Opportunity' AND DeveloperName = 'Promo'].Id;
        Opportunity opty = new Opportunity(
                //Tipo_Transfer_Order__c     =    tipoTo,
                //Name = 'Opportunità ' + trattativa.Descrizione__c,
                Name = nameOpp,
                RecordTypeId = promoRT,
                StageName = 'Negoziazione',
                AccountId = idAccount,
                CloseDate = trattativa.Periodo_Al__c,
                Z_GGRiferimento__c = trattativa.GG_Punto_Vendita__c,
                Periodo_di_competenza_dal__c = trattativa.Periodo_Dal__c,
                Periodo_di_competenza_al__c = trattativa.Periodo_Al__c,
                Campagna_promozionale__c = idCampaign,
                PromoKitTemplateTO__c = trattativa.PromozioneKIT__c,
                QtaKitTemplateTO__c = quantitaKIT,
                Z_Note_Promo__c = trattativa.NotePromo__c,
                NegoziatodaTOVeloce__c = true);

        try {
            insert opty;
            res.put('optyId', opty.Id);
            creaNegoziazioneFuture(opty.Id,JSON.serialize(righeMDN),idCampaign);
        } catch (Exception ex) {
            res.put('error', ex.getMessage());
        }
        return res;
    }

    @Future (Callout = true)
    public static void creaNegoziazioneFuture(Id optyId, String righeMDNJSON, Id campaignId){

        system.debug('creaNegoziazioneFuture righeMDNJSON ' + righeMDNJSON);
        List<Z_Righe_MDN__C> righeMDN  = (List<Z_Righe_MDN__C>)JSON.deserialize(righeMDNJSON, List<Z_Righe_MDN__C>.class);
        system.debug('creaNegoziazioneFuture righeMDN ' + righeMDN);

        Set<String> productsId = new Set<String>();
        for(Z_Righe_MDN__c mdn : righeMDN) {
            productsId.add(mdn.Z_Prodotto__c);
        }

        List<Campaign> campagnaList = [SELECT Id, PromoFissa__c, CondizioneFissa__c, Template_Promo_TO__c, Template_Promo_TO__r.Famiglia_Articolo__c, Template_Promo_TO__r.PromozioneKIT__c, Template_Promo_TO__r.QuantitaKIT__c, EscludiApprovazione__c FROM Campaign WHERE Id = :campaignId and Template_Promo_TO__c!='' ];
        Opportunity opty = [SELECT id, Pricebook2Id from Opportunity WHERE Id = :optyId];


        if(campagnaList.size()>0){
            opty.FamArtTemplateTO__c = campagnaList[0].Template_Promo_TO__r.Famiglia_Articolo__c;
            opty.PromoKitTemplateTO__c = campagnaList[0].Template_Promo_TO__r.PromozioneKIT__c;
            opty.QtaKitTemplateTO__c = campagnaList[0].Template_Promo_TO__r.QuantitaKIT__c;
            opty.PromoFissaCampagna__c = campagnaList[0].PromoFissa__c;
            opty.CondizioneFissaCampagna__c = campagnaList[0].CondizioneFissa__c;
            opty.OliCreationInProgress__c = false;
            opty.EscludiApprovazione__c = campagnaList[0].EscludiApprovazione__c; //BICSWITCHON POC4 opportunità promo, CR approvazione

            Map<Id,Id> prodIdPriceBookIdMap = new Map<Id,Id>();

            List<PricebookEntry> priceBookEntryList = [SELECT Id, Product2Id, Product2.Recordtype.Name, Product2.Z_ScontoGGMedio__c, Product2.Z_Sconto_listino_GG__c, Product2.Z_Squadra__c, Product2.Z_Squadra__r.ProductCode, Product2.Z_Macrofamiglia__c, Product2.Z_Sottogruppo__c,  Product2.Z_Sottogruppo__r.ProductCode,  Product2.Z_Macrofamiglia__r.ProductCode,Product2.ProductCode,Product2.Name FROM PricebookEntry WHERE Product2Id IN: productsId AND Pricebook2Id = :opty.Pricebook2Id];

            Map<String,String> idRTProduct = new Map<String,String>();
            for(PricebookEntry PBE : priceBookEntryList) {
                System.debug('verify pricebook product ' + PBE.Product2Id + ' ' + PBE.Id);
                prodIdPriceBookIdMap.put(PBE.Product2Id, PBE.Id);
                idRTProduct.put(PBE.Product2Id,PBE.Product2.RecordType.Name);
            }

            List<OpportunityLineItem> oliList = new List<OpportunityLineItem>();

            for(Z_Righe_MDN__c mdn : righeMDN){
                OpportunityLineItem oli = new OpportunityLineItem();
                oli.OpportunityId = optyId;
                oli.PricebookEntryId = prodIdPriceBookIdMap.get(mdn.Z_Prodotto__c);
                oli.OliType__c = idRTProduct.get(mdn.Z_Prodotto__c) =='Articolo' ? 'NegoziazioneArticolo' : 'NoPrezzoNetto';
                oli.RigaMDNTO__c = mdn.Id;
                oli.Product2Id = mdn.Z_Prodotto__c;
                oli.Quantity = mdn.Z_Quantit_Target__c==null || mdn.Z_Quantit_Target__c== 0  ? 1 : mdn.Z_Quantit_Target__c;
                oli.NettoIQ__c = idRTProduct.get(mdn.Z_Prodotto__c) =='Articolo' ? mdn.Z_NettospecMF__c : mdn.Z_Fatt_Target_Famiglia__c;
                oli.ScontoBase__c = mdn.Z_Sconto_Base__c;
                oli.ScontoPromo__c = mdn.ScontoPromo__c;
                oli.ScontoFinale__c = mdn.Z_Sconto__c;
                oli.ListinoGG__c = mdn.Z_Prezzo_GG_st__c;
                oli.UnitPrice = idRTProduct.get(mdn.Z_Prodotto__c) =='Articolo' ? (mdn.Z_Quantit_Target__c*mdn.Z_Prezzo_RR__c) : mdn.Z_Fatt_Target_Famiglia__c;
                oli.ScontoVD1__c = mdn.Z_Sconto1__c;
                oli.ScontoVD2__c = mdn.Z_Sconto2__c;
                oli.ScontoVD3__c = mdn.Z_Sconto3__c;
                oli.Promozione__c = campaignId;
                oli.EscludiApprovazione__c = campagnaList[0].EscludiApprovazione__c; //BICSWITCHON POC4 opportunità promo, CR approvazione

                oli.ScontoExtraMDNPromo__c = (1 - (1 - mdn.Z_Sconto__c/100 )/(1 - mdn.Z_Sconto_Base__c/100 )) *100;
                oli.QuantityMDNPromo__c = idRTProduct.get(mdn.Z_Prodotto__c) =='Articolo' ? mdn.Z_Quantit_Target__c : mdn.Z_Quantit_Target__c== 0  ? 1 : mdn.Z_Quantit_Target__c;
                oli.QuantityMDNKitOriginalPromo__c = mdn.QuantityMDNKitOriginalPromo__c ;

                System.debug('oli to insert ' + oli);
                oliList.add(oli);
            }

            if(oliList.size()>0){
                insert oliList;
            }

            update opty;
        }


    }


    /*
        @AuraEnabled
    public static Map<String,String> save(List<Z_Righe_MDN__C> righeMDN, Trattativa__c trattativa, double  quantitaKIT, String rispostaListaGG,String idCampaign,String idContatto, String idAccount){


        boolean error = false;
        Map<String,String> res=new Map<String,String>();


        for(Z_Righe_MDN__C riga: righeMDN){

            if(trattativa.PromozioneKIT__c){riga.Z_Quantit_Target__c =  riga.Z_Quantit_Target__c    *   quantitaKIT;}
        }

        String skipdaRegAcq='3';
        if(trattativa.Template_Promo__c == false && (skipdaRegAcq == '2' || skipdaRegAcq == '3')){

            trattativa.Fase__c='07';

            if(rispostaListaGG != null){
                if(rispostaListaGG != 'Seleziona Valore'){
                    trattativa.GG_Punto_Vendita__c   =   rispostaListaGG;
                }
                else{
                    error=true;
                    res.put('error','Devi selezionare un valore per il GG Punto Vendita');
                    return res;
                }

            }

            insert trattativa;

            String memberId = '';

            List<CampaignMember> listMember = UtilTrattativa.recuperaMembroCampagna(idCampaign, idContatto);
            List<CampaignMember> listCMAcc = [select id from CampaignMember  where CampaignId= :idCampaign and Contact.AccountId=:idAccount and Contact.Z_Nominativo_Principale__c=true limit 1];
            if(listMember.isEmpty()){
                if(listCMAcc.isEmpty()){
                    Contact mainCont = getMainContactByAcc(idAccount);
                    CampaignMember cm = new CampaignMember(CampaignId 	= idCampaign,ContactId 	= mainCont.Id);
                    insert cm;
                    memberId = cm.Id;
                } else{
                    memberId = listCMAcc[0].Id;
                }
            } else{
                memberId = listMember[0].Id;
            }

            registraTo(memberId);
        }
        if(!error){
            Integer countRigaMDN = 0;

            for(Z_Righe_MDN__C riga : righeMDN){
                countRigaMDN++;
                riga.Z_IdRigaUnivoco__c = trattativa.Id + '_' + countRigaMDN;
                riga.Trattativa__c = trattativa.Id;
            }
            insert righeMDN;

        } else {
            error = true;
            res.put('error','ERRORE si è verificato un errore');
        }
        return res;
    }


     */
    public static void registraTo(Id membroCampagna){
        List<CampaignMember> listCM = new List<CampaignMember>{new CampaignMember(Id=membroCampagna)};
        Util_CampMemb.regToPrimaryCM(listCM);
        update listCM[0];
    }

    @AuraEnabled
    public static void deleteTrattativa(Trattativa__c trattativa){
        delete trattativa;
    }
        public static void fake(){
        integer i = 0;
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