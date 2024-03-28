/**
 * Created by ftrapani on 19/02/2021.
 */
global class VerifyTrattativaFromFlow {

    @InvocableMethod(label='Get Offerte' description='Recupera preventivi impattati dalla riapertura di un preventivo con trattativa')
    public static List<List<Z_Offerta__c>> getOfferte(List<ID> ids) {
        List<List<Z_Offerta__c>>  returnList = new List<List<Z_Offerta__c>>();

        Id idPreventivo = ids[0];
        Z_Offerta__c preventivo = [SELECT Id, Opportunity__c FROM Z_Offerta__c WHERE Id = :idPreventivo];
        Map<Id,String> oliOtherOliMap = new Map<Id,String>();
        if(preventivo.Opportunity__c != null){
            List<OpportunityLineItem> allOli = [SELECT Id, OliByPrev__c FROM OpportunityLineItem WHERE OpportunityId = :preventivo.Opportunity__c];
            if(allOli.size()>0){
                Set<Id> oliIdSet = new Set<Id>();
                for(OpportunityLineItem oli : allOli){
                    if(oli.OliByPrev__c!=null && oli.OliByPrev__c.contains(idPreventivo+'-')){
                        oliIdSet.add(oli.Id);
                        oliOtherOliMap.put(oli.id,oli.OliByPrev__c);
                    }
                }
                System.debug('oliIdSet ' + oliIdSet);
                //oliIdSet lista di Oli che contengono il preventivo da riaprire
                if(oliIdSet.size()>0){
                    Set<Id> otherOliId = new  Set<Id>();
                    Map<Id,Trattativa__c> oliTratMap = new Map<Id,Trattativa__c>();
                    List<Trattativa__c> allTrattativeList = [SELECT Id, Descrizione__c , (SELECT Id, PesoFatturatoTarget__c FROM Righe_MDN__r) FROM Trattativa__c WHERE Opportunita__c = :preventivo.Opportunity__c AND Fase__c IN ('03','02','05')]; //recupero tutte le trattative dell'oppoortunità
                    Set<Id> oliIntrattativaSet = new Set<Id>();
                    if(allTrattativeList.size()>0){
                        for(Trattativa__c trat : allTrattativeList){
                            List<Z_Righe_MDN__c> mdnList = trat.Righe_MDN__r;
                            if(mdnList.size()>0){
                                for(Z_Righe_MDN__c mdn : mdnList){
                                    String pesoFatturato = mdn.PesoFatturatoTarget__c;
                                    if(String.isNotBlank(pesoFatturato)){
                                        List<String> singleFatturatoList = pesoFatturato.split(';');
                                        for(String singleFatturato : singleFatturatoList){
                                            String idOli = singleFatturato.SubStringBefore('|');
                                            oliIntrattativaSet.add(idOli);
                                            oliTratMap.put(idOli,trat);
                                        }
                                    }
                                }
                            }
                        }
                        if(oliIntrattativaSet.size()>0){
                            String allPrevs = '';
                            for(Id oliInPrevId : oliIdSet){
                                if(oliIntrattativaSet.contains(oliInPrevId)){
                                    allPrevs+=oliOtherOliMap.get(oliInPrevId);
                                }
                            }

                            if(String.isNotBlank(allPrevs)){
                                List<String> idPrevs = allPrevs.split('-');
                                List<Z_Offerta__c> offList = [SELECT Name from Z_Offerta__c where Id in: idPrevs];
                                returnList.add(offList);
                            }
                            SYSTEm.debug('returnList '+ returnList);
                        }
                    }

                }
            }
        }

        return returnList;
    }

    /*

    @InvocableMethod(label='Get Trattativa' description='Recupera trattativa generata dalla negoziaizone di un preventivo')
    public static List<Trattativa__c> getTrattativa(List<ID> ids) {
        List<Trattativa__c> returnList = new List<Trattativa__c>();

        Id idPreventivo = ids[0];
        Z_Offerta__c preventivo = [SELECT Id, Opportunity__c FROM Z_Offerta__c WHERE Id = :idPreventivo];
        if(preventivo.Opportunity__c != null){
            List<OpportunityLineItem> allOli = [SELECT Id, OliByPrev__c FROM OpportunityLineItem WHERE OpportunityId = :preventivo.Opportunity__c];
            if(allOli.size()>0){
                Set<Id> oliIdSet = new Set<Id>();
                for(OpportunityLineItem oli : allOli){
                    if(oli.OliByPrev__c!=null && oli.OliByPrev__c.contains(idPreventivo+'-')){
                        oliIdSet.add(oli.Id);
                    }
                }
                if(oliIdSet.size()>0){
                    Map<Id,Trattativa__c> oliTratMap = new Map<Id,Trattativa__c>();
                    List<Trattativa__c> allTrattativeList = [SELECT Id, Descrizione__c , (SELECT Id, PesoFatturatoTarget__c FROM Righe_MDN__r) FROM Trattativa__c WHERE Opportunita__c = :preventivo.Opportunity__c AND Fase__c IN ('03','02','05')];
                    Set<Id> oliIntrattativaSet = new Set<Id>();
                    if(allTrattativeList.size()>0){
                        for(Trattativa__c trat : allTrattativeList){
                            List<Z_Righe_MDN__c> mdnList = trat.Righe_MDN__r;
                            if(mdnList.size()>0){
                                for(Z_Righe_MDN__c mdn : mdnList){
                                    String pesoFatturato = mdn.PesoFatturatoTarget__c;
                                    if(String.isNotBlank(pesoFatturato)){
                                        List<String> singleFatturatoList = pesoFatturato.split(';');
                                        for(String singleFatturato : singleFatturatoList){
                                            String idOli = singleFatturato.SubStringBefore('|');
                                            oliIntrattativaSet.add(idOli);
                                            oliTratMap.put(idOli,trat);
                                        }
                                    }
                                }
                            }
                        }
                        if(oliIntrattativaSet.size()>0){
                            for(Id oliInPrevId : oliIdSet){
                                if(oliIntrattativaSet.contains(oliInPrevId)){
                                    Trattativa__c trat = oliTratMap.get(oliInPrevId);
                                    returnList.add(trat);
                                    break;
                                }
                            }
                        }
                    }

                }
            }
        }

        return returnList;
    }

     */
}