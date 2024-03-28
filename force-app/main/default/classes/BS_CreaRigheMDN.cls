public class BS_CreaRigheMDN{

    @AuraEnabled
    public static Boolean verificaIsFamiglia(Id recordId) {
        Trattativa__c trattativa = [SELECT Id, Famiglia_Articolo__c FROM Trattativa__c WHERE Id = :recordId LIMIT 1];

        return trattativa.Famiglia_Articolo__c=='Famiglia'?true:false;
    }


    @AuraEnabled
    public static String verifyProducts(Id recordId,List<Product2> productList) {
        String returnString = '';

        for(Z_Righe_MDN__c rigaMDN : [SELECT Id, Name, Z_Codice_prodotto__c FROM Z_Righe_MDN__c WHERE Trattativa__c = :recordId AND Z_Prodotto__c in :productList]){
            returnString+= rigaMDN.Name+', ';
        }

        system.debug('returnString ' + returnString);
        return returnString!=''?returnString.removeEnd(', '):'';
    }



    @AuraEnabled
    public static String creaRigheMDN(Id recordId,List<Product2> productList) {
        System.debug('BS_CreaRigheMDN - creaRigheMDN : recordId ' + recordId + ', productList' + productList);
        return saveRigheMDN(recordId,productList);
    }

    public static String saveRigheMDN(Id recordId,List<Product2> productList) {
        String returnString = '';
        Trattativa__c trattativa = [SELECT Id, Cliente__c, CampaignId__c, Cliente__r.Z_IDCliente__c, Famiglia_Articolo__c, Name FROM Trattativa__c WHERE Id = :recordId LIMIT 1];
        Set<id> productIdSet = new Set<id>();
        for(Product2 prodotto : productList){
            productIdSet.add(prodotto.Id);
        }

        List<Z_Righe_MDN__c> righeMDNList = new List<Z_Righe_MDN__c>();

        List<PricebookEntry> pricebookEntryList = [SELECT Id, Product2Id, Pricebook2.Name, UnitPrice, IsActive FROM PricebookEntry WHERE Product2Id in:productIdSet And IsActive = true And Pricebook2.IsActive = true];
        Map<Id,List<PricebookEntry>> idProdbbeListMap = new Map<Id,List<PricebookEntry>>();
        for(Product2 prodotto : productList){
            List<PricebookEntry> pbel4product = new List<PricebookEntry>();
            for(PricebookEntry pbe : pricebookEntryList){
                if(pbe.Product2Id==prodotto.id){
                    pbel4product.add(pbe);
                }
            }
            if(pbel4product.size()>0){
                idProdbbeListMap.put(prodotto.Id,pbel4product);
            }

        }

        List<Custom_Log__c> clogToSave = new List<Custom_Log__c>();

        for(Product2 prodotto : productList){
            System.debug('BS_CreaRigheMDN - saveRigheMDN : prodotto ' + prodotto);
            System.debug('BS_CreaRigheMDN - saveRigheMDN : prodotto.PricebookEntries ' + idProdbbeListMap.get(prodotto.id));

            Z_Righe_MDN__c rigaMDN = new Z_Righe_MDN__c();
            rigaMDN.Trattativa__c = recordId;
            rigaMDN.Name = prodotto.Name;
            rigaMDN.Z_Prodotto__c = prodotto.id;
            rigaMDN.Z_Codice_prodotto__c = prodotto.ProductCode;
            rigaMDN.Z_Costo__c = prodotto.Z_Costo_produzione__c;
            rigaMDN.Z_Quantit_Target__c = prodotto.Z_Quantit_confezione__c;
            rigaMDN.Z_Qconfezione__c = prodotto.Z_QtaMinAcq__c;
            rigaMDN.Promozione__c = trattativa.CampaignId__c;
            rigaMDN.Z_Scost_Listini__c  = prodotto.Z_Sconto_listino_GG__c;
            rigaMDN.Z_Sconto_GG__c = 0.00;
            //if(!Test.isRunningTest())
            String product4Ws = prodotto.ProductCode;
            if(trattativa.Famiglia_Articolo__c==Cost.ARTICOLO) {
                product4Ws = prodotto.Z_Sottogruppo__r.ProductCode;
            }

            WsWrapper wsWrapp = calcolaScontoGG(trattativa.Cliente__r.Z_IDCliente__c,product4Ws, trattativa.Name, rigaMDN.Name);
            Custom_Log__c clog = wsWrapp.responseLog;
            clogToSave.add(clog);


            List<Decimal> scontoGG =  wsWrapp.responseDecimal;

            rigaMDN.Z_Sconto_GG__c = scontoGG.size()>0?scontoGG[0]:0.00;
            rigaMDN.Z_Prezzo_RR__c = 0.00;
            rigaMDN.Z_Prezzo_GG_st__c = 0.00;

            for(PricebookEntry listino: idProdbbeListMap.get(prodotto.id)){
                if(listino.Pricebook2.Name.startsWith(Cost.LISTINO_RR) && listino.IsActive)
                    rigaMDN.Z_Prezzo_RR__c = listino.UnitPrice;
                else if(listino.Pricebook2.Name.startsWith(Cost.LISTINO_GG) && listino.IsActive)
                    rigaMDN.Z_Prezzo_GG_st__c = listino.UnitPrice;
            }

            righeMDNList.add(rigaMDN);
        }

        if(righeMDNList.size()>0){
            try{
                CustomLog.traceGeneratedLogs(clogToSave);
                insert righeMDNList;
                returnString = 'Salvataggio effettuato correttamente';

            } catch(Exception e){

                system.debug('Eccezione: '+ e.getMessage());
                returnString = 'Si è vericiato un errore ' + e.getMessage();
            }


        }
        return returnString;
    }


    public static WsWrapper calcolaScontoGG(String ggIdCliente, String productCode, String trattativaName, String rigaMDNName){

        List<Decimal> responseDecimal = new List<Decimal>();
        List<WS_Sconti_New.outputScontiGGBic> wsResponseList = new List<WS_Sconti_New.outputScontiGGBic>();
        WS_Sconti_New.inputScontiGGBic[] listScontiWS = new WS_Sconti_New.inputScontiGGBic[1];
        Boolean success = true;
        String errorMsg = '';
        String sourceElement = trattativaName + ' ('+rigaMDNName+')';
        try{
            //system.debug('calcolaScontoGG : ggIdCliente ' + ggIdCliente + ' productCode ' + productCode);



            WS_Sconti_New.ClientiPort call_WSScontiNew = new WS_Sconti_New.ClientiPort ();
            Integer codiceCliente = 0;
            Integer codiceSede = 0;

            if(String.isNotBlank(ggIdCliente)){
                String[] arrayClienteSede = ggIdCliente.split('-');
                codiceCliente = Integer.valueOf(arrayClienteSede[0]);
                codiceSede = Integer.valueOf(arrayClienteSede[1]);
            }


            WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();
            sconto.codiceCliente = codiceCliente;
            sconto.codiceSede = codiceSede;
            sconto.codiceStruttura = productCode;

            //System.debug('calcolaScontoGG sconto ' + sconto);
            listScontiWS.add(sconto);

            if(!Test.isRunningTest())
                wsResponseList = call_WSScontiNew.getScontiGGBic(listScontiWS);
            else
                    wsResponseList = null;
            //System.debug('calcolaScontoGG response ' + wsResponseList);




            if(wsResponseList!=null){
                for(WS_Sconti_New.outputScontiGGBic scontoFromWS : wsResponseList){
                    responseDecimal.add(scontoFromWS.sconto!=null?scontoFromWS.sconto:0);
                    responseDecimal.add(scontoFromWS.sc1!=null?scontoFromWS.sc1:0);
                    responseDecimal.add(scontoFromWS.sc2!=null?scontoFromWS.sc2:0);
                    responseDecimal.add(scontoFromWS.sc3!=null?scontoFromWS.sc3:0);
                }
            } else {
                responseDecimal.add(0);
                responseDecimal.add(0);
                responseDecimal.add(0);
                responseDecimal.add(0);
            }

            //String respoString = 'INPUT: ' + ggIdCliente + ', ' + productCode + '.  OUTPUT: ' +JSON.serialize(wsResponseList);
        } catch (Exception e) {
            success = false;
            errorMsg = e.getMessage() + '\nStack Trace: ' + e.getStackTraceString();

        }

        Custom_Log__c clog = CustomLog.logDBGenerate(success, 'BS_CreaRigheMDN.calcolaScontoGG', 'WS_Sconti_New', errorMsg, JSON.serialize(listScontiWS), JSON.serialize(wsResponseList), sourceElement);

        WsWrapper wsWr = new wsWrapper(responseDecimal, clog);
        return wsWr;
    }


    public class WsWrapper {
        public List<Decimal> responseDecimal {get;set;}
        public Custom_Log__c responseLog {get;set;}

        public WsWrapper(List<Decimal> responseDecimal, Custom_Log__c responseLog) {
            this.responseDecimal = responseDecimal;
            this.responseLog = responseLog;
        }
    }


}