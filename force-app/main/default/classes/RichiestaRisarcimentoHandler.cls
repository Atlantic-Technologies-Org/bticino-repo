/**
 * Created by ftrapani on 28/01/2020.
 */

public with sharing class RichiestaRisarcimentoHandler {

    public static void updateContenzionsoOnChangeStatus(List<Z_RichiestaRisarcimento__c> listRR,  Map<Id,Z_RichiestaRisarcimento__c> mapOld){
        List<Z_RichiestaRisarcimento__c> segnalazioniToUpdate = new List<Z_RichiestaRisarcimento__c>();
        for(Z_RichiestaRisarcimento__c richiestaRisarcimento : listRR) {
            Z_RichiestaRisarcimento__c oldRR = mapOld.get(richiestaRisarcimento.Id);
            System.debug('Segnalazione ' + richiestaRisarcimento.Z_Segn__c + ' Stato corrente ' + richiestaRisarcimento.Z_Stato__c + ' Stato Old' + oldRR.Z_Stato__c);
            if(richiestaRisarcimento.Z_Segn__c!=null && richiestaRisarcimento.Z_Stato__c=='Gestita' && oldRR.Z_Stato__c!='Gestita'){
                segnalazioniToUpdate.add(richiestaRisarcimento);
            }
        }

        updateContenzionso(segnalazioniToUpdate, true);
    }

    public static void updateContenzionso(List<Z_RichiestaRisarcimento__c> listRR, Boolean valueToSet) {

        Set<Id> segnalazioneIdSet = new Set<Id>();
        for(Z_RichiestaRisarcimento__c richiestaRisarcimento : listRR){
            if(richiestaRisarcimento.Z_Segn__c!=null && richiestaRisarcimento.Z_Stato__c=='Gestita'){
                segnalazioneIdSet.add(richiestaRisarcimento.Z_Segn__c);
            }
        }

        if(segnalazioneIdSet.size()>0){
            List<Z_ImpCritico__c> impiantiCritici = [SELECT Id, Z_Contenzioso__c FROM Z_ImpCritico__c WHERE Z_NSegn__c in:segnalazioneIdSet];
            for(Z_ImpCritico__c impiantoC : impiantiCritici){
                impiantoC.Z_Contenzioso__c = valueToSet;
            }
            update impiantiCritici;
        }
    }
}