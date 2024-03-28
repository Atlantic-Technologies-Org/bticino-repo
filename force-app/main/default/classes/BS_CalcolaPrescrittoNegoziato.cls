public without sharing class BS_CalcolaPrescrittoNegoziato{

    @AuraEnabled
    public static Z_Progetto__c getProj(String recId){
        Z_Progetto__c myProj = [SELECT Id,Attivita_prescrizione_terminata__c FROM Z_Progetto__c WHERE Id =: recId];
        return myProj;
    }
    @AuraEnabled
    public static List<Opportunity> getOpty(String optyType, String recordId){ //metodo invocato sia dal componente CalcolaNegoziato che da CalcolaPrescritto
        System.debug('BS_CalcolaPrescrittoNegoziato: getOpty - optyType = ' +optyType+', recordId ' + recordId);
        List<Opportunity> opportunityListReturn = new List<Opportunity>();
        try {
            String stageNameCS = Utility__c.getinstance().StageName4NegoziatoPrescritto__c;
            System.debug('BS_CalcolaPrescrittoNegoziato: getOpty - stageNameCS = ' +stageNameCS);

            List<String> stageNameList = new List<String>();
            if(String.isNotBlank(stageNameCS)){
                if(stageNameCS.contains(',')){
                    stageNameList = stageNameCS.split(',');
                } else {
                    stageNameList.add(stageNameCS);
                }
            }

            String optyQueryString = 'SELECT Id, Name, Amount, TotaleIQ__c, StageName, SincronizzataIcon__c, AccountNameFormula__c, Probability, Sincronizzato__c, (SELECT Id FROM OpportunityLineItems) FROM Opportunity WHERE RecordTypeDevName__c LIKE \'%'+optyType+'%\' AND Z_IdProg__c =\''+recordId+'\' ';

            //GNapoli::27/05/2021::BICSWT-1171 Calcolo Negoziato
            if(optyType == 'Lavoro'){
                optyQueryString += 'AND Stato__c = \'Vendita\' ';
            }
            //

            if(stageNameList.size()>0){
               optyQueryString+= 'AND StageName in :stageNameList ';
            }

            System.debug('BS_CalcolaPrescrittoNegoziato: getOpty - optyQueryString = ' +optyQueryString );
            List<Opportunity> opportunityList =  Database.query(optyQueryString);

            if(opportunityList.size()>0){
                for(Opportunity opty : opportunityList){
                    if(opty.OpportunityLineItems.size()>0){
                        opportunityListReturn.add(opty);
                    }
                }
            }
        } catch (Exception e) {
            throw new AuraHandledException('Something went wrong: '  + e.getMessage());
        }
        return opportunityListReturn;
    }

    @AuraEnabled
    public static List<Potenziale__c> calcolaPrescrittoNegoziato(String recordId, String optyType, List<Opportunity> selectedOptyList, List<Opportunity> optyList){ //metodo invocato sia dal componente CalcolaNegoziato che da CalcolaPrescritto
        System.debug('BS_CalcolaPrescrittoNegoziato: calcolaPrescrittoNegoziato - optyType = ' +optyType+', recordId ' + recordId + ' selectedOptyList ' + selectedOptyList);

        List<Potenziale__c> potenzialeListReturn = new List<Potenziale__c>();

        try {

            //recupero gli OLI delle opty ricevute
            Set<Id> optyTotIdSet = new Set<Id>();
            for(Opportunity optyTot : optyList){
                optyTotIdSet.add(optyTot.Id);
                Boolean notSelected = true;
                for(Opportunity optySel : selectedOptyList){
                    if(optySel.Id == optyTot.Id){
                        optyTot.Sincronizzato__c = true;
                        notSelected = false;
                        break;
                    }
                }
                if(notSelected){
                    optyTot.Sincronizzato__c = false;
                }
                if(optyTot.Aggiornata__c){
                    optyTot.Aggiornata__c = false;
                }
            }

            List<Potenziale__c> potenzialeListToUpdate = new List<Potenziale__c>();

            Map<String,Potenziale__c> mappaFamigliaPotenziale = new Map<String,Potenziale__c>();
            List<Potenziale__c> potenzialeList = [SELECT Id, Name, Famiglia__c, Mercato__c, BaseNegoziata__c, PrescrittoRR__c FROM Potenziale__c WHERE Progetto__c = :recordId AND Attivo__c = TRUE];
            if(potenzialeList.size()>0){
                for(Potenziale__c pot : potenzialeList){
                    mappaFamigliaPotenziale.put(pot.Famiglia__c,pot);
                }
            }

            System.debug('mappaFamigliaPotenziale ' + mappaFamigliaPotenziale);
            Set<Id> optySelIdSet = new Set<Id>();
            for(Opportunity optySel : selectedOptyList){
                optySelIdSet.add(optySel.Id);
            }


            List<OpportunityLineItem> oliList = [
                    SELECT Id, TotaleTrasformazione__c, Product2.Z_QMC__c, OpportunityId, Opportunity.Name, NettoIQ__c, Product2.Z_Squadra__c,
                           Product2.Z_Squadra__r.ProductCode, Product2.Z_Macrofamiglia__c, Product2.Z_Macrofamiglia__r.ProductCode, Product2.FamigliaProgetto__c,
                           Opportunity.Tipologia__c, Opportunity.Mercato__c, Product2.Z_Sottogruppo__r.FamigliaProgetto__c, Product2.RecordType.Name
                    FROM OpportunityLineItem
                    WHERE OpportunityId IN :optyTotIdSet AND Opportunity.RecordTypeDevName__c LIKE: '%'+optyType+'%'
            ];

            Set<String> setFamiglieProgetto = new Set<String>();
            String famigliaProgettoString = 'ALTRO';
            for(OpportunityLineItem oli : oliList){

                if(oli.Product2.RecordType.Name=='Articolo'){
                    System.debug('famiglia progetto sottogruppo ' + oli.Product2.Z_Sottogruppo__r.FamigliaProgetto__c);
                    setFamiglieProgetto.add(oli.Product2.Z_Sottogruppo__r.FamigliaProgetto__c!=null?oli.Product2.Z_Sottogruppo__r.FamigliaProgetto__c:famigliaProgettoString);
                } else {
                    System.debug('famiglia progetto  ' + oli.Product2.FamigliaProgetto__c);
                    setFamiglieProgetto.add(oli.Product2.FamigliaProgetto__c!=null?oli.Product2.FamigliaProgetto__c:famigliaProgettoString);
                }
            }

            System.debug(' olilisyt per type ' + oliList);
            System.debug(' setFamiglieProgetto per type ' + setFamiglieProgetto);

            for(String famigliaProgetto : setFamiglieProgetto){
                Potenziale__c newPotenziale = new Potenziale__c();
                newPotenziale.Attivo__c = true;
                newPotenziale.Progetto__c = recordId;
                newPotenziale.Famiglia__c = famigliaProgetto;

                Boolean found = false;
                Integer i = 1;
                for(OpportunityLineItem oli : oliList){
                    newPotenziale.Mercato__c = oli.Opportunity.Mercato__c;
                    System.debug('verifica se presente: recordtype ' + oli.Product2.RecordType.Name + ' - famiglie progetto potenziale ' + famigliaProgetto + ' famiglia progetto prodotto sottogruppo oli ' + oli.Product2.Z_Sottogruppo__r.FamigliaProgetto__c + ' famiglia progetto prodotto ' + oli.Product2.FamigliaProgetto__c);

                    Boolean sottogruppoIsAltro = oli.Product2.Z_Sottogruppo__r.FamigliaProgetto__c==null;
                    Boolean productIsAltro = oli.Product2.FamigliaProgetto__c==null;
                    System.debug('###MIRKO::oli.Product2.RecordType.Name::'+oli.Product2.RecordType.Name);
                    System.debug('###MIRKO::famigliaProgetto::'+famigliaProgetto);
                    System.debug('###MIRKO::oli.Product2.Z_Sottogruppo__r.FamigliaProgetto__c::'+oli.Product2.Z_Sottogruppo__r.FamigliaProgetto__c);

                    if((oli.Product2.RecordType.Name=='Articolo' && (famigliaProgetto==oli.Product2.Z_Sottogruppo__r.FamigliaProgetto__c || (famigliaProgetto=='ALTRO' && sottogruppoIsAltro))) || (famigliaProgetto==oli.Product2.FamigliaProgetto__c || ((famigliaProgetto=='ALTRO' && productIsAltro)))){
                        System.debug('###MIRKO::Potenziale found!');
                        found = true;
                        Double oliPrice = 0.00;
                           if(optySelIdSet.contains(oli.OpportunityId)){
                               // MMARINELLI 20230706 BICSWT-1289 - Correzione Ricalcolo dati economici del progetto - INIZIO
                               // togliere il Totale trasformazione
                               oliPrice = oli.NettoIQ__c;
                               /*if(oli.Product2.Z_QMC__c){

                                   oliPrice = oli.NettoIQ__c+(oli.TotaleTrasformazione__c!=null?oli.TotaleTrasformazione__c:0);
                               } else {
                                   oliPrice = oli.NettoIQ__c;
                               }*/
                               // MMARINELLI 20230706 BICSWT-1289 - Correzione Ricalcolo dati economici del progetto - FINE
                            }
                        System.debug('###MIRKO::oliPrice::'+oliPrice);
                        if(optyType.contains('Lavoro')){
                            if(i==1){
                                newPotenziale.BaseNegoziata__c = 0;
                            }
                            newPotenziale.BaseNegoziata__c += oliPrice;
                        } else if(optyType.contains('Prescrizione')){
                            if(i==1){
                                newPotenziale.PrescrittoRR__c = 0;
                            }
                            newPotenziale.PrescrittoRR__c  += oliPrice;
                        }
                        i++;
                    }
                    System.debug('###MIRKO::newPotenziale.PrescrittoRR__c::'+newPotenziale.PrescrittoRR__c);
                }

                if(found){
                    Potenziale__c potenzialePresente = mappaFamigliaPotenziale.get(famigliaProgetto);
                    if(potenzialePresente!=null){
                        newPotenziale.Id = potenzialePresente.Id;
                        if(optyType.contains('Lavoro')){
                            newPotenziale.PrescrittoRR__c = potenzialePresente.PrescrittoRR__c;
                        } else if(optyType.contains('Prescrizione')){
                            newPotenziale.BaseNegoziata__c  =potenzialePresente.BaseNegoziata__c;
                        }
                    }




                    potenzialeListToUpdate.add(newPotenziale);
                }

            }


            /************************************************/

            System.debug('BS_CalcolaPrescrittoNegoziato potenzialeListToUpdate: '+potenzialeListToUpdate);

            if(potenzialeListToUpdate.size()>0){
                update optyList;
                upsert potenzialeListToUpdate;
            }

            String potenzialiQueryString = 'SELECT Id, Name, Famiglia__c, Mercato__c, BaseNegoziata__c, PrescrittoRR__c, PotenzialeFTC__c, Venduto__c, Venduto_Manuale__c FROM Potenziale__c WHERE Progetto__c =\''+recordId+'\' AND Attivo__c = true ';

            if(optyType.contains('Lavoro')){
                potenzialiQueryString+= 'AND BaseNegoziata__c!= null';
            } else if(optyType.contains('Prescrizione')){
                potenzialiQueryString+= 'AND PrescrittoRR__c!= null';
            }



            List<Potenziale__c> potenzialiToDelete = new List<Potenziale__c>();
            List<Potenziale__c> potenzialiQueryStringAll = [SELECT Id, Name, Famiglia__c, Mercato__c, BaseNegoziata__c, PrescrittoRR__c, PotenzialeFTC__c, Venduto__c, Venduto_Manuale__c FROM Potenziale__c WHERE Progetto__c = :recordId AND Attivo__c = TRUE ];


            for(Potenziale__c potToDelete : potenzialiQueryStringAll){
                if((potToDelete.PrescrittoRR__c==0 || potToDelete.PrescrittoRR__c==null) && (potToDelete.BaseNegoziata__c==0 || potToDelete.BaseNegoziata__c==null) && (potToDelete.PotenzialeFTC__c==0 || potToDelete.PotenzialeFTC__c==null) && (potToDelete.Venduto__c==0 || potToDelete.Venduto__c==null) && (potToDelete.Venduto_Manuale__c==0 || potToDelete.Venduto_Manuale__c==null)){
                    potenzialiToDelete.add(potToDelete);
                }

            }

            if(potenzialiToDelete.size()>0){
                delete potenzialiToDelete;
            }

            potenzialeListReturn = Database.query(potenzialiQueryString);
        } catch (Exception e) {

            System.debug('exception catched ' + e + ' ' + e.getLineNumber());
            String errorMessage = e.getMessage();
            if(errorMessage.containsIgnoreCase('INSUFFICIENT_ACCESS_OR_READONLY')){
                errorMessage = 'non si dispone delle autorizzazioni necessarie per effettuare le modifiche, contatatta un amministratore di sistema' ;
            }
            throw new AuraHandledException('Si è verificato un errore: '  +errorMessage);
        }
        return potenzialeListReturn;
    }

    public static Boolean checkPermissionOnProject(Id projectId) {
        Boolean check = true;
        Z_Progetto__c progetto = [SELECT OwnerId FROM Z_Progetto__c WHERE Id = :projectId];
        if(UserInfo.getProfileId() != [SELECT Id FROM Profile WHERE Id = :Cost.PROFILE_ADMIN].Id) { //bypass per system admin
            if(progetto.OwnerId != UserInfo.getUserId()) {
                check = false;
                return false;
            }
        }
        return true;
    }
}