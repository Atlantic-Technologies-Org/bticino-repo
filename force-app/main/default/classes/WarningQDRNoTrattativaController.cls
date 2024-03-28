/**
 * Created by Mattia on 02/12/2021.
 */

public with sharing class WarningQDRNoTrattativaController {

    @AuraEnabled
    public static Boolean checkExistTrattativa(String recId){
        Z_Offerta__c prev = [SELECT Id, Opportunity__c, Z_Tipo__c FROM Z_Offerta__c WHERE Id = :recId];
        if(prev.Z_Tipo__c != 'Quadri') return false;
        List<OpportunityLineItem> oliList = [SELECT Id, OliByPrev__c FROM OpportunityLineItem WHERE OpportunityId = :prev.Opportunity__c];
        List<String> oliPrev = new List<String>();
        if(oliList.isEmpty()) return true;

        for(OpportunityLineItem oli : oliList){
            if(oli.OliByPrev__c.contains(recId)){
                oliPrev.add(oli.Id);
            }
        }

        if(oliPrev.isEmpty()) return true;
        System.debug('oliPrev ' + oliPrev);
        List<Z_Righe_MDN__c> righeMdn = [SELECT Id, PesoFatturatoTarget__c FROM Z_Righe_MDN__c WHERE Trattativa__r.Opportunita__c = :prev.Opportunity__c ];
        for(Z_Righe_MDN__c riga : righeMdn) {
            if (riga.PesoFatturatoTarget__c != '') {
                System.debug('riga.PesoFatturatoTarget__c ' + riga.PesoFatturatoTarget__c);
                List<String> pesoRighe = riga.PesoFatturatoTarget__c.split(';');

                System.debug('pesoRighe ' + pesoRighe);
                for (String singlePeso : pesoRighe) {
                    String idOli = singlePeso.split('\\|')[0];
                    System.debug('idOli ' + idOli);
                    if (oliPrev.contains(idOli)) {
                        return false;
                    }
                }
            }
        }

        return true;
    }
}