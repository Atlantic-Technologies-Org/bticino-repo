public class GruppoOffertaHandler {
    public static void valorizzaFlagVariato(List<Z_Gruppo_offerta__c> listGrp, Map<Id,Z_Gruppo_offerta__c> mapOld){
        Set<Id> setGruppoOrigineId = new Set<Id>();
        List<Z_Gruppo_offerta__c> listOrigineGr = new List<Z_Gruppo_offerta__c>();
        for(Z_Gruppo_offerta__c myGruppo : listGrp){
            if(string.isNotBlank(myGruppo.Z_GrpOrigVar__c)){
                setGruppoOrigineId.add(myGruppo.Z_GrpOrigVar__c);
            }
        }
        if(!setGruppoOrigineId.isEmpty()){
            listOrigineGr = [SELECT Id,GruppoVariato__c FROM Z_Gruppo_offerta__c WHERE Id IN: setGruppoOrigineId AND GruppoVariato__c = false];
        }
        for(Z_Gruppo_offerta__c myGruppo : listOrigineGr){
            myGruppo.GruppoVariato__c = true;
        }
        if(!listOrigineGr.isEmpty()){
            update listOrigineGr;
        }
    }

    public static void valorizzaQMCsuRighe(List<Z_Gruppo_offerta__c> listGrp, Map<Id,Z_Gruppo_offerta__c> mapOld){
        System.debug('valorizzaQMCsuRighe entro');
        Boolean isNew = true;
        Set<Id> gruppoIdSet = new Set<Id>();
        Map<Id,Boolean> idQmcMap = new Map<Id,Boolean>();
        for(Z_Gruppo_offerta__c myGruppo : listGrp){
            Z_Gruppo_offerta__c oldGruppo = new Z_Gruppo_offerta__c();
            if(mapOld!=null){
                oldGruppo = mapOld.get(myGruppo.Id);
                isNew = false;
            }

            if(isNew || (!isNew && oldGruppo!=null && myGruppo.Z_QuadroMontatoCablato__c!=oldGruppo.Z_QuadroMontatoCablato__c)){
                gruppoIdSet.add(myGruppo.Id);
                idQmcMap.put(myGruppo.Id,myGruppo.Z_QuadroMontatoCablato__c);
            }
        }

        if(gruppoIdSet.size()>0){
            updateRighe4QMC(gruppoIdSet, idQmcMap);
        }


    }

    //@future

    static void updateRighe4QMC(Set<Id> gruppoIdSet, Map<Id,Boolean> idQmcMap){

        List<Z_RigaOfferta__c> righeList = [SELECT isQMC__c, Z_GruppOfferta__c FROM Z_RigaOfferta__c WHERE Z_GruppOfferta__c in:gruppoIdSet];
        System.debug('valorizzaQMCsuRighe righeList ' + righeList.size());

        for(Z_RigaOfferta__c riga : righeList){
            if(riga.isQMC__c!=idQmcMap.get(riga.Z_GruppOfferta__c)){
               riga.isQMC__c = idQmcMap.get(riga.Z_GruppOfferta__c);
            }
        }

        update righeList;

    }
    public static void valorizzaOrdineStampa(List<Z_Gruppo_offerta__c> listGrp, Map<Id,Z_Gruppo_offerta__c> mapOld){

        Boolean isNew = true;
        if(mapOld!=null){
            isNew = false;
        }

        List<Z_Gruppo_offerta__c> listNotOrderd = new List<Z_Gruppo_offerta__c>();
        Set<Id> processedGroupIdSet = new Set<Id>();
        Set<Id> preventiviIdSet = new Set<Id>();

        //recupero solo i gruppi con ordinamento nuovo
        for(Z_Gruppo_offerta__c myGruppo : listGrp){
            if(myGruppo.OrdineStampa__c==null){
                listNotOrderd.add(myGruppo);
                preventiviIdSet.add(myGruppo.Z_Offerta__c);
                if(!isNew){
                    processedGroupIdSet.add(myGruppo.Id);
                }
            }
        }

        if(listNotOrderd.size()>0){
//recupero tutti i gruppi del preventivo legato ai gruppi del triggere li ordine per ordine stampa desc
            List<Z_Offerta__c> preventiviList = [SELECT Id, (SELECT Id, OrdineStampa__c, Z_offerta__c FROM Gruppi_offerta__r  ORDER BY OrdineStampa__c DESC ) FROM Z_offerta__c WHERE Id in :preventiviIdSet];

            Map<Id,Integer> prevMaxNumberGroupMap = new Map<Id,Integer>();
            for(Z_Offerta__c prev : preventiviList){
                List<Z_Gruppo_offerta__c> gruppiList = prev.Gruppi_offerta__r;
                if(gruppiList!=null && gruppiList.size()>0){
                    for(Z_Gruppo_offerta__c singleGroup : gruppiList){
                        if(singleGroup.OrdineStampa__c!=null){ // se ho almeno un gruppo popolato il primo saraà il più grande perchè ho ordinato per OrdineStampa__c DESC
                            if(isNew || (!isNew && !processedGroupIdSet.contains(singleGroup.Id))) {
                                prevMaxNumberGroupMap.put(singleGroup.Z_Offerta__c, Integer.valueOf(singleGroup.OrdineStampa__c));
                            } else {
                                continue;
                            }
                        } else { // popolo come primo gruppo del preventivo
                            prevMaxNumberGroupMap.put(singleGroup.Z_Offerta__c,0);
                        }

                        break;
                    }
                } else {
                    prevMaxNumberGroupMap.put(prev.Id,0);
                }
            }

            Map<Id,List<Z_Gruppo_offerta__c>> prevListGroupMap = new Map<Id,List<Z_Gruppo_offerta__c>>();
            for(Z_Gruppo_offerta__c gruppoNotOrdered : listNotOrderd){
                gruppoNotOrdered.OrdineStampa__c = Decimal.valueOf(prevMaxNumberGroupMap.get(gruppoNotOrdered.Z_Offerta__c)+10);
                if(prevListGroupMap.containsKey(gruppoNotOrdered.Z_offerta__c)) {
                    List<Z_Gruppo_offerta__c> lstGroup = prevListGroupMap.get(gruppoNotOrdered.Z_offerta__c);
                    lstGroup.add(gruppoNotOrdered);
                } else {
                    List<Z_Gruppo_offerta__c> lstGroup = new List<Z_Gruppo_offerta__c>();
                    lstGroup.add(gruppoNotOrdered);
                    prevListGroupMap.put(gruppoNotOrdered.Z_offerta__c,lstGroup);
                }
            }

            if(prevListGroupMap.size()>0){
                for(List<Z_Gruppo_offerta__c> groupList : prevListGroupMap.values()) {
                    Decimal increaseOrder = groupList[0].OrdineStampa__c;
                    for(Z_Gruppo_offerta__c gruppo : groupList){
                        gruppo.OrdineStampa__c = increaseOrder;
                        increaseOrder+=10;
                    }
                }
            }
        }
    }
}