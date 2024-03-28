/*
*   Autore:         Federica Trapani
*   Data creazione: 02/08/2018
*   Descrizione:    v1.0 creare solo un impianto critico per segnalazione
*
*/
trigger TriggerImpiantoCritico on Z_ImpCritico__c (before insert, after insert, before update, after update) {
    System.debug('##############START TriggerImpiantoCritico##############');
    List<Z_ImpCritico__c > impiantiCriticiNewList = Trigger.new;
    Set<Id> setIdImpiantiCritici = new Set<Id>();
    for(Z_ImpCritico__c ic: impiantiCriticiNewList ){
      setIdImpiantiCritici.add(ic.Id);
    }

    if(Trigger.isBefore){
      if(Trigger.isInsert){
        //recupero le segnalazioni parent degli impianti processati
        Set<Id> setIdSegnalazioni = new Set<Id>();
        for(Z_ImpCritico__c ic:impiantiCriticiNewList){
          if(ic.Z_NSegn__c!=null)
            setIdSegnalazioni.add(ic.Z_NSegn__c);
        }

        //recupero il recordtype dell'impianto critico per org
        String ICRT = '0128E0000000vfHQAQ';
        List<Mapping_RecordTypeId__mdt> impiantoCriticoRT = [SELECT Quality_Recordtype_ID__c, Production_Recordtype_ID__c, Production_org_ID__c, Quality_org_ID__c FROM Mapping_RecordTypeId__mdt WHERE DeveloperName = 'Impianto_Critico' AND SobjectType__c='Z_ImpCritico__c' LIMIT 1];
        if(impiantoCriticoRT.size()==1){
          if(UserInfo.getOrganizationId()==impiantoCriticoRT[0].Quality_org_ID__c){
            ICRT = impiantoCriticoRT[0].Quality_Recordtype_ID__c;
          } else if(UserInfo.getOrganizationId()==impiantoCriticoRT[0].Production_org_ID__c){
            ICRT = impiantoCriticoRT[0].Production_Recordtype_ID__c;
          }
        }

        System.debug('TriggerImpiantoCritico############## setIdSegnalazioni ' + setIdSegnalazioni + ' ICRT ' + ICRT);

        //verifico la presenza di altri impianti critici per quella segnalazione
        Map<Id,Integer> mapImpiantiSegnalazioni = new Map<Id,Integer>();
        AggregateResult[] countImpianti4Segnalazioni = [SELECT Z_NSegn__c, COUNT(Id) countImpianti FROM Z_ImpCritico__c WHERE Z_NSegn__c IN :setIdSegnalazioni AND RecordTypeId = :ICRT GROUP BY Z_NSegn__c];
        System.debug('TriggerImpiantoCritico############## countImpianti4Segnalazioni ' + countImpianti4Segnalazioni);

        for(AggregateResult ar : countImpianti4Segnalazioni){
          mapImpiantiSegnalazioni.put((Id)ar.get('Z_NSegn__c'), (Integer)ar.get('countImpianti'));
        }

        //se esiste già un impianto critico per quella segnalazione restituisco errore
        for(Z_ImpCritico__c ic: impiantiCriticiNewList){
          Integer countImpianto = mapImpiantiSegnalazioni.get(ic.Z_NSegn__c)!=null?mapImpiantiSegnalazioni.get(ic.Z_NSegn__c):0;
          System.debug('TriggerImpiantoCritico############## countImpianto ' + countImpianto);
          if(countImpianto>0 && ic.RecordTypeId==ICRT)
            ic.addError(Label.ImpiantoCriticoPresente);
        }
      }
    }

    System.debug('##############END TriggerImpiantoCritico##############');

}