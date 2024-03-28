public class BS_PrevSistema_CambiaIncaricato {

    @AuraEnabled
    public static Z_Offerta__c getPs(string idPs) {
        Z_Offerta__c ps = new Z_Offerta__c();
        try {
            ps = [SELECT Id,Z_tipo__c, Opportunity__c,Opportunity__r.Area__c,Opportunity__r.OwnerId,Opportunity__r.Owner.Name,
                  Z_Preventivista__c, Z_Preventivista__r.Name,Z_Code_Preventivazione__c, Z_Code_Preventivazione__r.Name
                  FROM Z_Offerta__c WHERE id = :idps];
        } catch (Exception e ) {
            //throw new aurahandledException(e.getmessage());
            String Errore = e.getmessage();
            AuraHandledException ahe = new AuraHandledException(Errore);
            e.setMessage(Errore);
            system.debug(e);
            throw e;
        }
        return ps;
    }

    Enum InCarico {Richiedente, Preventivista}

    @AuraEnabled
    public static Map<String,String> getInc(Z_Offerta__c offerta) {

        Map<String,String> lprev = new Map<String,String>();
        List<Selectoption>  listPrev = new List<Selectoption>();
        Map<Id,Z_Preventivista__c>  mapPrev = new Map<Id,Z_Preventivista__c>();

        String codaRichedId = '';
        String codaPreventivistaId='';

        try{

            //Identifico i preventivisti a cui inoltrare l'offerta

            List<Z_Preventivista__c> listPrevCode = new List<Z_Preventivista__c>();
            Offerta__c offCS = Offerta__c.getInstance();
            system.debug('getInc::offCS: '+offCS);
            system.debug('getInc::offCS.Z_CodaRichiedente__c: '+offCS.Z_CodaRichiedente__c);
            codaRichedId = Offerta_Utils.getCodaRichiedenteId(offCS.Z_CodaRichiedente__c);
            system.debug('getInc::codaRichedId: '+codaRichedId);

            //Recupero il riferimento alla coda "Ente preventivatore" da associare al preventivista
            //25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org venditaa
            List<Z_Preventivista__c> listCodaPreventivista =[SELECT Id, Name,Z_Area__c,Z_Ente__c, Z_Funzione__c
                                                             FROM Z_Preventivista__c
                                                             WHERE Name= :offCS.Z_CodaPreventivista__c
                                                             AND Z_Ente__c=:offerta.Z_Tipo__c
                                                             ORDER BY Z_Area__c NULLS FIRST];
            system.debug('getInc::listCodaPreventivista: '+listCodaPreventivista);

            //25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
            String offRegion = offerta.Opportunity__r.Area__c;
            //25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
            for(Z_Preventivista__c coda : listCodaPreventivista)
                //if(coda.Name==offCS.Z_CodaPreventivista__c && (coda.Z_Region__c==null || coda.Z_Region__c==offRegion)){
                if(coda.Name==offCS.Z_CodaPreventivista__c && (coda.Z_Area__c==null || coda.Z_Area__c==offRegion)){
                    codaPreventivistaId = coda.Id;
                    break;
                }

            system.debug('mydeb codaRichedId=' + codaRichedId + ' codaPreventivistaId ' + codaPreventivistaId);
            if(codaRichedId==null || codaPreventivistaId==null){
                String Errore = 'Non esistono la coda del Richiedente/Preventivista: contattare l\'amministratore del sistema';
                AuraHandledException e = new AuraHandledException(Errore);
                e.setMessage(Errore);
                system.debug(e);
                throw e;
                //throw new aurahandledException('Non esistono la coda del Richiedente/Preventivista: contattare l\'amministratore del sistema');
            }

            system.debug('mydeb codaRichedId=' + codaRichedId + ' codaPreventivistaId ' + codaPreventivistaId);
            if(offerta.Z_Code_Preventivazione__c == codaRichedId){//Richiedente

                //25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
                listPrevCode = [SELECT Id, Z_Funzione__c,OwnerId FROM Z_Preventivista__c
                                WHERE Z_Preventivista__c = true AND (Z_Ente__c = :offerta.Z_tipo__c or Z_ente__c =null)
                                AND (Z_Area__c = :offerta.Opportunity__r.Area__c or Z_Area__c=null) order by Name];

                addPreventivista(listPrev, offerta );

            }else{

                //Verifico se "In carico a" comprende una coda sia un ente di preventivazione (ad es. "Ente Preventivatore")
                //25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
                List<Z_Preventivista__c>  listPrevPrev= [Select Id, Z_Funzione__c,OwnerId
                                                         From Z_Preventivista__c
                                                         where id =:offerta.Z_Code_Preventivazione__c and Z_Preventivista__c = true and
                                                         (Z_Ente__c = :offerta.Z_tipo__c or Z_ente__c =null) and
                                                         (Z_Area__c = :offerta.Opportunity__r.Area__c or Z_Area__c=null)
                                                        ];

                if(!listPrevPrev.isEmpty()){//"In carico a" è un ente di preventivazione

                    addRichiedente(listPrev, offerta);
                    getCodeWorkflow(offerta, listPrev, listPrevCode, offerta.Z_Code_Preventivazione__c);
                }else
                    //Devo recuperare il padre della coda selezionata
                    getCodeWorkflow(offerta, listPrev, listPrevCode, offerta.Z_Code_Preventivazione__c);
            }

            mapPrev.clear();
            for(Z_Preventivista__c prev: listPrevCode){
                listPrev.add(new Selectoption(prev.Id,prev.Z_Funzione__c));
                mapPrev.put(prev.Id, prev);
            }

            for(Selectoption lp: listPrev){
                lprev.put(lp.getValue(), lp.getLabel());
            }
        }catch(Exception e){
            throw new aurahandledException(e.getmessage());
        }
        return lprev;
    }

    static void addRichiedente( List<SelectOption> listPrev, Z_Offerta__c offerta ){

        listPrev.add(new Selectoption(InCarico.Richiedente.name(),Cost.RP_FUNZIONE_RICHIEDENTE+': '+offerta.Opportunity__r.Owner.Name));
    }

    static void addPreventivista(List<SelectOption> listPrev, Z_Offerta__c offerta ){

        if(offerta.Z_Preventivista__c!=null)
            listPrev.add(new Selectoption(InCarico.Preventivista.name(),Cost.RP_FUNZIONE_PREVENTIVISTA+': '+ offerta.Z_Preventivista__r.Name));
    }

    static void getCodeWorkflow(Z_Offerta__c offerta, List<SelectOption> listPrev, List<Z_Preventivista__c> listPrevCode, Id idCodaPrev){

        boolean showPrev = false;

        system.debug('$$$ idCodaPrev '+idCodaPrev);

        //25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
        for(Z_WorkflowCoda__c wc: [Select Id, Z_PreventivistaA__c, Z_PreventivistaA__r.Z_Funzione__c,Z_PreventivistaA__r.OwnerId, Z_MostraPreventivista__c
                                   From Z_WorkflowCoda__c where Z_PreventivistaDa__c=:idCodaPrev
                                   and (Z_PreventivistaA__r.Z_Ente__c = :offerta.Z_tipo__c or Z_PreventivistaA__r.Z_ente__c =null)
                                   and (Z_PreventivistaA__r.Z_Area__c = :offerta.Opportunity__r.Area__c or Z_PreventivistaA__r.Z_Area__c=null)]){

                                      if(wc.Z_MostraPreventivista__c)
                                          showPrev = true;

                                      listPrevCode.add(new Z_Preventivista__c(id=wc.Z_PreventivistaA__c,
                                                                              Z_Funzione__c=wc.Z_PreventivistaA__r.Z_Funzione__c,
                                                                              OwnerId = wc.Z_PreventivistaA__r.OwnerId
                                                                             ));
                                  }

        if(showPrev)
            addPreventivista(listPrev, offerta );
    }



    /* metodo di SAVE da rivalutare poi */
    @AuraEnabled
    public static String CambiaPreventivista(Z_Offerta__c off, Boolean isRemovePrev, String selPrev ){
System.debug('');
        List<Z_Preventivista__c> listPrevCode = new List<Z_Preventivista__c>();
        listPrevCode = [Select Id, Z_Funzione__c,OwnerId
                        From Z_Preventivista__c
                        where 
                        (Z_Ente__c = :off.Z_tipo__c or Z_ente__c =null)
                        and (Z_Area__c = :off.Opportunity__r.Area__c or Z_Area__c=null)
                        order by Name];

        String returnString = 'ok'; //TODO modificare response ok di salvataggio
        system.debug('BOBH2O - CambiaPreventivista - Metodo off=' + off + ' isRemovePrev= ' + isRemovePrev + ' - selPrev= ' + selPrev);

        List<Z_Preventivista__c>  listPrevPrev= [Select Id, Z_Funzione__c,OwnerId
                                                 From Z_Preventivista__c
                                                 where id =:off.Z_Code_Preventivazione__c and Z_Preventivista__c = true and
                                                 (Z_Ente__c = :off.Z_tipo__c or Z_ente__c =null) and
                                                 (Z_Area__c = :off.Opportunity__r.Area__c or Z_Area__c=null)
                                                ];
        Offerta__c offCS = Offerta__c.getInstance();
        String codaRichedId = Offerta_Utils.getCodaRichiedenteId(offCS.Z_CodaRichiedente__c);

        List<Z_Preventivista__c> listCodaPreventivista =[select id, Name, Z_Area__c, Z_Ente__c, Z_Funzione__c
                                                         from Z_Preventivista__c
                                                         where Name= :offCS.Z_CodaPreventivista__c and Z_Ente__c=:off.Z_Tipo__c
                                                         order by Z_Area__c NULLS FIRST
                                                        ];

        String codaPreventivistaId = '';
        try{
            //off.Z_Stato__c = Cost.OFFERTA_STAGE_DaAssegnare;
            if(isRemovePrev)
                off.Z_Preventivista__c=null;

            if(selPrev==InCarico.Richiedente.name()){
                off.ownerId = off.Opportunity__r.OwnerId;
                off.Z_Code_preventivazione__c= codaRichedId;
            } else if(selPrev==InCarico.Preventivista.name()){
                //25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
                String offRegion = off.Opportunity__r.Area__c;

                //25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
                for(Z_Preventivista__c coda : listCodaPreventivista)
                    //if(coda.Name==offCS.Z_CodaPreventivista__c && (coda.Z_Region__c==null || coda.Z_Region__c==offRegion)){
                    if(coda.Name==offCS.Z_CodaPreventivista__c && (coda.Z_Area__c==null || coda.Z_Area__c==offRegion)){
                        codaPreventivistaId = coda.Id;
                        break;
                    }

                off.ownerId = off.Z_Preventivista__c;
                //05/02/2014:ABorsani: commentato
                //off.Z_Code_Preventivazione__c = null;
                off.Z_Code_Preventivazione__c = codaPreventivistaId;

            } else{
                Map<Id,Z_Preventivista__c>  mapPrev = new Map<Id,Z_Preventivista__c>();
                mapPrev.clear();
                for(Z_Preventivista__c prev: listPrevCode){
                    mapPrev.put(prev.Id, prev);
                }

                system.debug('mapPrev ' + mapPrev + ' selPrev ' + selPrev);
                Z_Preventivista__c tmpPrev = mapPrev.get(selPrev);

                system.debug('tmpPrev ' + tmpPrev + ' off ' + off);
                off.ownerId = (tmpPrev.Id==codaRichedId? off.Opportunity__r.OwnerId: tmpPrev.OwnerId);

                off.Z_Code_Preventivazione__c = tmpPrev.Id;
            }


            WithSharing_Utilities.updateOfferta(off);
        } catch(Exception e){
            returnString = e.getMEssage(); //TODO modificare response errore di salvataggio
            //throw new aurahandledException(e.getmessage());
        }

        return returnString;

    }

}