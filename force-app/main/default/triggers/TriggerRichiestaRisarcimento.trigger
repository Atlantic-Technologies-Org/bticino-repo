/*
*   Autore:         Federica Trapani
*   Data creazione: 24/08/2018
*/
trigger TriggerRichiestaRisarcimento on Z_RichiestaRisarcimento__c (before insert, before update,after insert, after delete) {

    System.debug('##############START TriggerRichiestaRisarcimento ##############');

    if(Trigger.isBefore){
        if(Trigger.isInsert){
            List<Z_RichiestaRisarcimento__c> richRisNewList = Trigger.new;
            Set<Id> setIdRicRis = new Set<Id>();
            for(Z_RichiestaRisarcimento__c rr:richRisNewList ){
                setIdRicRis.add(rr.Id);
            }
            //START verifico la presenza di altre richieste risarcimento per quella segnalazione
            List<Z_RichiestaRisarcimento__c> ricRisFromSegnalazioniList = new List<Z_RichiestaRisarcimento__c>();
            Set<Id> setIdSegnalazioni = new Set<Id>();
            for(Z_RichiestaRisarcimento__c rr:richRisNewList ){
                if(rr.Z_Segn__c!=null){
                    ricRisFromSegnalazioniList.add(rr); //recupero le richieste provenienti da segnalazione
                    setIdSegnalazioni.add(rr.Z_Segn__c); //popolo la lista delle segnalazioni
                }
            }

            Map<Id,Integer> mapRichiesteSegnalazioni = new Map<Id,Integer>();
            AggregateResult[] countRichieste4Segnalazioni = [SELECT Z_Segn__c, COUNT(Id) countRichieste FROM Z_RichiestaRisarcimento__c WHERE Z_Segn__c IN :setIdSegnalazioni GROUP BY Z_Segn__c];

            for(AggregateResult ar : countRichieste4Segnalazioni){
                mapRichiesteSegnalazioni.put((Id)ar.get('Z_Segn__c'), (Integer)ar.get('countRichieste'));
            }

            //se esiste già una richiesta risarcimento per quella segnalazione restituisco errore
            for(Z_RichiestaRisarcimento__c rr: ricRisFromSegnalazioniList){
                Integer countRichieste = mapRichiesteSegnalazioni.get(rr.Z_Segn__c)!=null?mapRichiesteSegnalazioni.get(rr.Z_Segn__c):0;
                if(countRichieste>0)
                    rr.addError(Label.RichiestaRisarcimentoPresente);
            }
            //END verifico la presenza di altre richieste risarcimento per quella segnalazione
        }

        if(Trigger.isUpdate){
            RichiestaRisarcimentoHandler.updateContenzionsoOnChangeStatus(Trigger.new, Trigger.oldMap);
        }


    }
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            //latrap 20/01/2020 - BICSWT-713 (Univocità Richiesta Risarcimento / Impianto Critico)
            RichiestaRisarcimentoHandler.updateContenzionso(Trigger.new, true);
        }
        if(Trigger.isDelete){
            //latrap 20/01/2020 - BICSWT-713 (Univocità Richiesta Risarcimento / Impianto Critico)
            RichiestaRisarcimentoHandler.updateContenzionso(Trigger.old, false);
        }
    }




    System.debug('##############END TriggerRichiestaRisarcimento ##############');
}