/**
 * Created by ftrapani on 02/03/2021.
 */

public without sharing class UnisciPreventiviUtils {
    public static Map<Id,Trattativa__c> getTrattativa(List<Z_Offerta__c> preventiviList, Id opportunityId) {
        List<Trattativa__c> returnList = new List<Trattativa__c>();
        //Id opportunityId = preventiviList[0].Opportunity__c;
        Map<Id,Trattativa__c> prevTrattMap = new  Map<Id,Trattativa__c>();
        system.debug('getTrattativa opportunityId ' + opportunityId);
        if(opportunityId != null){
            List<Trattativa__c> allTrattativeList = [SELECT Id, Descrizione__c , (SELECT Id, PesoFatturatoTarget__c FROM Righe_MDN__r) FROM Trattativa__c WHERE Opportunita__c = :opportunityId AND Fase__c IN ('03','02','05')];
            List<OpportunityLineItem> allOli = [SELECT Id, OliByPrev__c FROM OpportunityLineItem WHERE OpportunityId = :opportunityId];
            for(Z_Offerta__c preventivo : preventiviList){

                system.debug('getTrattativa allTrattativeList ' + allTrattativeList);
                system.debug('getTrattativa allOli ' + allOli);
                if(allOli.size()>0){
                    Set<Id> oliIdSet = new Set<Id>();
                    for(OpportunityLineItem oli : allOli){
                        if(oli.OliByPrev__c!=null && oli.OliByPrev__c.contains(preventivo.Id+'-')){
                            oliIdSet.add(oli.Id);
                        }
                    }
                    system.debug('getTrattativa oliIdSet ' + oliIdSet);
                    if(oliIdSet.size()>0){
                        Map<Id,Trattativa__c> oliTratMap = new Map<Id,Trattativa__c>();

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
                                                system.debug('getTrattativa idOli ' + idOli + ' trat ' + trat);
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
                                        prevTrattMap.put(preventivo.Id,trat);
                                        break;

                                    }
                                }
                            }
                        }

                    }
                }
            }
        }

        return prevTrattMap;
    }

    public static void annullaTrattative(Set<Id> idOptySet,Set<Id> oli4AnnullaTrattativa){
        List<Trattativa__c> trattativeList = [SELECT Id, (SELECT Id, PesoFatturatoTarget__c FROM Righe_MDN__r ) FROM Trattativa__c WHERE Opportunita__c in :idOptySet AND Fase__c IN ('03','02')];

        if(trattativeList.size()>0){
            List<Trattativa__c> trattativeToUpdate = new List<Trattativa__c>();

            for(Trattativa__c tratt : trattativeList){
                List<Z_Righe_MDN__c> righeList = tratt.Righe_MDN__r;
                for(Z_Righe_MDN__c mdn : righeList){
                    String pesoFatturato = mdn.PesoFatturatoTarget__c;
                    if(String.isNotBlank(pesoFatturato)){
                        List<String> singleFatturatoList = pesoFatturato.split(';');
                        for(String singleFatturato : singleFatturatoList){
                            String idOli = singleFatturato.SubStringBefore('|');
                            if(oli4AnnullaTrattativa.contains(idOli) && !trattativeToUpdate.contains(tratt)){
                                tratt.Fase__c = '08';
                                trattativeToUpdate.add(tratt);
                            }
                        }
                    }
                }
            }
            if(trattativeToUpdate.size()>0){
                update trattativeToUpdate;
            }
        }




    }
}