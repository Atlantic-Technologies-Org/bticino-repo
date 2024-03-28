/**
 * Created by ftrapani on 06/03/2020.
 */

public without sharing class RicalcolaDatiEconomiciController {

    @AuraEnabled
    public static Map<String,String> valorizzaDatiEconomici(Id projectId){

        Map<String,String> returnValue = new Map<String,String>();
        List<AggregateResult> listProg = [SELECT Opportunita__r.Z_IdProg__c progId, count(Id) numero FROM Trattativa__c WHERE Opportunita__r.Z_IdProg__c = :projectId AND (Fase__c='05' OR Fase__c='06')  GROUP BY Opportunita__r.Z_IdProg__c];
        List<AggregateResult> listOpp = [SELECT Opportunita__c oppId, count(Id) numero FROM Trattativa__c WHERE Opportunita__r.Z_IdProg__c = :projectId AND (Fase__c='05' OR Fase__c='06') GROUP BY Opportunita__c];

        system.debug('SLantini::listProg '+listProg);
        system.debug('SLantini::listOpp '+listOpp);
        List<Potenziale__c> list2Upsert = new List<Potenziale__c>();
        List<Opportunity> listOpp2Upd = new List<Opportunity>();


        if((listProg.isEmpty() || (String)listProg[0].get('progId')==null) && (listOpp.isEmpty() || (String)listOpp[0].get('oppId')==null)) {
            returnValue.put('returnCode','warning');
            returnValue.put('returnTitle','Attenzione');
            returnValue.put('returnMessage','Non è possibile ricalcolare i dati economici per questo progetto');
            return returnValue;
        }

        try {

            if(!listOpp.isEmpty() && (String)listOpp[0].get('oppId')!=null){
                Set<String> whereCondOpp = new Set<String>();
                for(AggregateResult myAggregate :listOpp){
                    whereCondOpp.add((String)myAggregate.get('oppId'));
                }
                List<AggregateResult> vOpportunita = [SELECT SUM(Fatturato_Target__c) sommaFatturato,Opportunita__c opportunitaId FROM Trattativa__c WHERE Opportunita__c IN: whereCondOpp AND Fase__c IN ('05','07') GROUP BY Opportunita__c];

                if(!vOpportunita.isEmpty()) {
                    for (AggregateResult myAggregate : vOpportunita) {
                        if ((Decimal) myAggregate.get('sommaFatturato') == null) {
                            continue;
                        } else {
                            Opportunity myOpp = new Opportunity();
                            myOpp.Id = (String) myAggregate.get('opportunitaId');
                            myOpp.Venduto__c = (Decimal) myAggregate.get('sommaFatturato');
                            listOpp2Upd.add(myOpp);
                        }
                    }
                } else {
                    List<AggregateResult> allOppTrattative = [SELECT Opportunita__c oppId FROM Trattativa__c WHERE Opportunita__c IN: whereCondOpp GROUP BY Opportunita__c];
                    for(AggregateResult myAggregate : allOppTrattative){
                        Opportunity myOpp = new Opportunity();
                        myOpp.Id = (String) myAggregate.get('oppId');
                        myOpp.Venduto__c = 0;
                        listOpp2Upd.add(myOpp);
                    }
                }
                if(!listOpp2Upd.isEmpty()){update listOpp2Upd;}
            }

            if(!listProg.isEmpty() && (String)listProg[0].get('progId')!=null){
                Set<String> whereCond = new Set<String>();
                for(AggregateResult myAggregate :listProg){whereCond.add((String)myAggregate.get('progId'));}
                List<AggregateResult> vDatiEconomici = [SELECT SUM(Fatturato_Target__c) sommaFatturato, Trattativa__r.Opportunita__r.Z_IdProg__c progettoId, Z_Prodotto__r.FamigliaProgetto__c famiglia FROM Z_Righe_MDN__c WHERE Trattativa__r.Opportunita__r.Z_IdProg__c IN: whereCond AND Trattativa__r.Fase__c IN ('05','07') AND Z_Prodotto__c != null AND Z_Prodotto__r.FamigliaProgetto__c != null GROUP BY Trattativa__r.Opportunita__r.Z_IdProg__c, Z_Prodotto__r.FamigliaProgetto__c];
                if(!vDatiEconomici.isEmpty()){
                    for(AggregateResult myAggregate : vDatiEconomici){
                        if((Decimal)myAggregate.get('sommaFatturato') != null){
                            Potenziale__c myPot = new Potenziale__c();
                            myPot.ExternalId__c = (String)myAggregate.get('progettoId')+'-'+(String)myAggregate.get('famiglia');
                            myPot.Progetto__c = (String)myAggregate.get('progettoId');
                            myPot.IdProgetto__c = (String)myAggregate.get('progettoId');
                            myPot.Famiglia__c = (String)myAggregate.get('famiglia');
                            myPot.Venduto__c = (Decimal)myAggregate.get('sommaFatturato');
                            list2Upsert.add(myPot);
                        }
                    }
                } else {
                    List<AggregateResult> vAllDatiEconomici = [SELECT SUM(Fatturato_Target__c) sommaFatturato, Trattativa__r.Opportunita__r.Z_IdProg__c progettoId, Z_Prodotto__r.FamigliaProgetto__c famiglia FROM Z_Righe_MDN__c WHERE Trattativa__r.Opportunita__r.Z_IdProg__c IN: whereCond AND Z_Prodotto__c != null AND Z_Prodotto__r.FamigliaProgetto__c != null GROUP BY Trattativa__r.Opportunita__r.Z_IdProg__c, Z_Prodotto__r.FamigliaProgetto__c];
                    for(AggregateResult myAggregate : vAllDatiEconomici){
                        Potenziale__c myPot = new Potenziale__c();
                        myPot.ExternalId__c = (String)myAggregate.get('progettoId')+'-'+(String)myAggregate.get('famiglia');
                        myPot.Progetto__c = (String)myAggregate.get('progettoId');
                        myPot.IdProgetto__c = (String)myAggregate.get('progettoId');
                        myPot.Famiglia__c = (String)myAggregate.get('famiglia');
                        myPot.Venduto__c = 0;
                        list2Upsert.add(myPot);
                    }
                }
                if(!list2Upsert.isEmpty()){
                    //upsert list2Upsert ExternalId__c;
                    Schema.DescribeFieldResult F = Potenziale__c.ExternalId__c.getDescribe();
                    Schema.sObjectField T = F.getSObjectField();
                    list<Database.upsertresult> res = Database.upsert(list2Upsert, T);
                    for(Database.upsertresult r:res){
                        system.debug('Slantini::Res'+r);
                    }
                }
            }
            returnValue.put('returnCode','confirm');
            returnValue.put('returnTitle','Operazione terminata');
            returnValue.put('returnMessage','Dati economici ricalcolati correttamente');

        } catch (Exception e ) {
            String errorMessage = e.getMessage();


            returnValue.put('returnCode','error');
            returnValue.put('returnTitle','Attenzione, si è verificato un errore');
            returnValue.put('returnMessage',errorMessage);
            //return returnValue;
            throw new AuraHandledException('Si è verificato un errore: '  +errorMessage);
        }
        return returnValue;
    }
}