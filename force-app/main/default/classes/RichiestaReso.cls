public class RichiestaReso {

    public void beforeInsertActions(List<Z_RichiestaReso__c> richiesteResoList){
        setRegionalManager(richiesteResoList, null);
    }

    public void beforeUpdateActions(List<Z_RichiestaReso__c> richiesteResoList, Map<Id, Z_RichiestaReso__c> richiesteResoOldMap){
        verifyAttachments(richiesteResoList);
        setRegionalManager(richiesteResoList, richiesteResoOldMap);
    }

    //BICSWT-870
    public void beforeDeleteActions(List<Z_RichiestaReso__c> richiesteResoList){
        preventDelete(richiesteResoList);
    }

    public void setRegionalManager(List<Z_RichiestaReso__c> richiesteResoNewList, Map<Id, Z_RichiestaReso__c> richiesteResoOld){
      system.debug('RichiestaReso setRegionalManager' );
        Map<String, Id> regionalManagerMap = getRegionalManagersByRegion();

        system.debug('RichiestaReso regionalManagerMap' + regionalManagerMap);

        system.debug('RichiestaReso richiesteResoNewList' + richiesteResoNewList);

        for(Z_RichiestaReso__c richReso: richiesteResoNewList){

            system.debug('DebugRichiestaReso richReso ' + richReso);
            system.debug('DebugRichiestaReso richiesteResoOld ' + richiesteResoOld);
            Boolean recalculateManager = true;
            if(richiesteResoOld != null && richiesteResoOld.get(richReso.Id).OwnerId == richReso.OwnerId){
                system.debug('DebugRichiestaReso richiesteResoOld ' + richiesteResoOld.get(richReso.Id).OwnerId);
                recalculateManager = false;
            }


            system.debug('RichiestaReso recalculateManager' + recalculateManager);
            if(recalculateManager){
              if(String.isNotBlank(getRegionalManagerByRole(richReso.OwnerId))){
                richReso.Z_RegionalManager__c = getRegionalManagerByRole(richReso.OwnerId);
              } else {
                for(String region: regionalManagerMap.keySet()){
                    system.debug('RichiestaReso region' + region + ' richReso.Z_RegionTitolare__c ' + richReso.Z_RegionTitolare__c);
                      if(region == richReso.Z_RegionTitolare__c)
                          richReso.Z_RegionalManager__c = regionalManagerMap.get(region);
                  }
              }

            }
        }
    }


    public String getRegionalManagerByRole(Id ownerId){

      String userParentId = '';

      User ownerUser = [Select UserRoleId,Email FROM User where ID = :ownerId LIMIT 1];
      Set<Id> userIdSet = new Set<Id>();
      userIdSet.add(ownerUser.UserRoleId);
      Set<ID> finalUserIdSet = Util.getParentRoleId(userIdSet);

      List<UserRole> urList = [Select Id, Name from UserRole where Id IN: finalUserIdSet];
      for(UserRole ur: urList) {
        User ParentUser = [Select Id FROM User where UserRoleId = :ur.Id LIMIT 1];
        userParentId=ParentUser.Id;
      }

      return userParentId;

    }

    public Map<String, Id> getRegionalManagersByRegion(){
        Map<String, Id> managerMap = new Map<String, Id>();

        List<User> regionalManagers = [Select Id, Name, Z_Area__c from User Where ProfileId =: cost.PROFILE_RM and isActive = true];

        system.debug('RichiestaReso regionalManagers ' + regionalManagers + ' managerMap.keySet() ' + managerMap.keySet());

        for(User manager: regionalManagers){
          System.debug('getRegionalManagersByRegion manager '+ manager);
          System.debug('getRegionalManagersByRegion managerMap.keySet() '+ managerMap.keySet());
          if(!managerMap.keySet().contains(manager.Z_Area__c)){
              managerMap.put(manager.Z_Area__c, manager.Id);
          }

        }

        return managerMap;
    }

      public void verifyAttachments(List<Z_RichiestaReso__c> richiesteResoNewList){
        Set<Id> setIdrr = new Set<Id>();
        for(Z_RichiestaReso__c rr:richiesteResoNewList ){
          setIdrr.add(rr.id);
        }
        Map<Id,Integer> countDocs = new Map<Id,Integer>();
        /*
        AggregateResult[] curDocsCount = [SELECT LinkedEntityId, COUNT(ContentDocumentId) docs FROM ContentDocumentLink WHERE LinkedEntityId IN :setIdrr GROUP BY LinkedEntityId];

        for(AggregateResult ar : curDocsCount){
          countDocs.put((Id)ar.get('LinkedEntityId'), (Integer)ar.get('docs'));
        }
        */

        AggregateResult[] curDocsCount = [SELECT LinkedEntityId, COUNT(Id) docs FROM ContentDocumentLink WHERE LinkedEntityId IN :setIdrr GROUP BY LinkedEntityId];
        for(AggregateResult ar : curDocsCount){
            countDocs.put((Id)ar.get('LinkedEntityId'), (Integer)ar.get('docs'));
        }

        for(Z_RichiestaReso__c richReso: richiesteResoNewList){
           if(richReso.Z_TipoReso__c=='Commerciale Italia' && richReso.Z_Stato__c=='Inviata' && richReso.Z_Causale__c != '018'){
                Integer countDoc = countDocs.get(richReso.Id)!=null?countDocs.get(richReso.Id):0;
                if(countDoc<3)
                  richReso.addError(System.Label.ErroreDocumentiCommercialeItalia);
              }
            }
        }
    /*
    public void valorizzaCodiciDestinazione(List<Z_RichiestaReso__c> richiesteResoNewList, Map<Id, Z_RichiestaReso__c> richiesteResoOld){

            List<Z_RichiestaReso__c> resiList = new List<Z_RichiestaReso__c>();
            List<Id> clientIds = new List<Id>();

            for (Z_RichiestaReso__c reso: richiesteResoNewList) {
                if (
                    (
                        (Trigger.isInsert && !String.isBlank(reso.Z_Cliente__c)) ||
                        (Trigger.isUpdate && !String.isBlank(reso.Z_Cliente__c) && reso.Z_Cliente__c != richiesteResoOld.get(reso.Id).Z_Cliente__c))
                    ){

                    resiList.add(reso);
                    clientIds.add(reso.Z_Cliente__c);
                }
            }
            System.debug('-ES: resiList= ' + resiList);
            System.debug('-ES: clientIds= ' + clientIDs);
            if (!resiList.isEmpty()) {

                String serializedResiList = JSON.serialize(resiList);
                String serializedClientIds = JSON.serialize(clientIds);

                //if(!Util_ODS.stopWsCodFatt)
                    CodiciDestinazioneDaEsic(serializedResiList, serializedClientIds);
            }
        }

    @future(callout=true)
    public static void CodiciDestinazioneDaEsic(String serializedResiList, string serializedClientIds) {

        List<Z_RichiestaReso__c> resiList = (List<Z_RichiestaReso__c>)JSON.deserialize(serializedResiList, List<Z_RichiestaReso__c>.class);
        List<Id> clientIds = (List<Id>)JSON.deserialize(serializedClientIds, List<Id>.class);

        List<Z_RichiestaReso__c> resiListToUpd = new List<Z_RichiestaReso__c>();
        List<Account> clientList = [SELECT Z_IDCliente__c, Z_Stato_Fatt__c
                                    FROM Account
                                    WHERE Id IN :clientIds];

        Map<Id, Account> clientMap = new Map<Id, Account>(clientList);

        WS_CondizioniCliente.CondizioniClientePort ws = new WS_CondizioniCliente.CondizioniClientePort();
        WS_CondizioniCliente.outputCondizioniCliente[] destinations;

        for (Z_RichiestaReso__c reso: resiList) {

            if(!Test.isRunningTest())
                destinations = ws.getCondAnagCliente(
                    Integer.valueOf(clientMap.get(reso.Z_Cliente__c).Z_IDCliente__c.substringBefore('-')),
                    Integer.valueOf(clientMap.get(reso.Z_Cliente__c).Z_IDCliente__c.substringAfter('-')),
                    null
                );
            else{ //for Testing

                WS_CondizioniCliente.outputCondizioniCliente occ = new WS_CondizioniCliente.outputCondizioniCliente();
                occ.codiceCliente   = 1234;
                occ.codiceSede      = 1;

                destinations = new List<WS_CondizioniCliente.outputCondizioniCliente>{occ};
            }

            String nomeCd = '';
            String codDestCombinati = '';
            Set<String> codiciUnivoci = new Set<String>();
            System.debug('°°-ES: destinations= ' + destinations);

            for (WS_CondizioniCliente.outputCondizioniCliente dest: destinations) {

                if (dest.codiceCliente != 0) {
                    nomeCd=dest.codiceCliente + '-' + dest.codiceSede;
                    if (!codiciUnivoci.contains(nomeCd)) {
                        codiciUnivoci.add(nomeCd);
                        codDestCombinati += nomeCd + '@@';
                    }
                }
            }

            if(codDestCombinati.right(2) == '@@')
                codDestCombinati = codDestCombinati.left(codDestCombinati.length()-2);
            reso.Z_CodiciEsicSistema__c = codDestCombinati;
            resiListToUpd.add(reso);

        }
        // aggiornamento reso
        update resiListToUpd;
    }
    */

    //BICSWT-870
    public void preventDelete(List<Z_RichiestaReso__c> richiesteResoOldList){
        for(Z_RichiestaReso__c richiestaReso : richiesteResoOldList){
            if(richiestaReso.Z_Stato__c.contains('Chiusa') || richiestaReso.Z_Stato__c.contains('Inviata')){
                richiestaReso.addError(Label.ImpossibileEliminareRichiesteReso);
            }
        }

    }
}