/**
 * Created by MRicotta on 18/12/2020.
 */

public with sharing class CondizioniCommerciali {

    @AuraEnabled
    public static Boolean verifyOpportunity(Id recordId) {
        List<Opportunity> listOpty = [SELECT id,RecordTypeName__c,RecordTypeDevName__c FROM Opportunity where Id = :recordId];
        Boolean showCmp = false;
        if (listOpty != null && listOpty.size() > 0 && listOpty[0].RecordTypeDevName__c.contains(VariabiliStatiche.OPP_RecordType_Lavoro)) {
            showCmp = true;
        }
        return showCmp;
    }

    @AuraEnabled
    public static String getInfoOpty(Id recordId){ 
        Opportunity optyLavoro = [SELECT id,AccountId,Account.Name FROM Opportunity where Id = :recordId];
        Map<String,WrOptyTratt> mapWr = new Map<String,WrOptyTratt>();

        List<Trattativa__c> listTratt = [SELECT id, GG_Punto_Vendita__c, GG_Punto_Vendita__r.Name, Opportunita__r.Name, Opportunita__c, Opportunita__r.Periodo_di_competenza_dal__c, Opportunita__r.Periodo_di_competenza_al__c FROM Trattativa__c WHERE Opportunita__r.AccountId =: optyLavoro.AccountId AND Opportunita__r.RecordTypeDevName__c =: VariabiliStatiche.OPP_RecordType_Cliente AND Opportunita__r.Periodo_di_competenza_al__c >= TODAY order by Opportunita__r.Periodo_di_competenza_al__c];
        List<OpportunityLineItem> listOli = [SELECT id, ScontoBase__c,ScontoFinale__c,ScontoExtra__c, Product2Id ,Product2.Name,Product2.ProductCode, Product2.Z_Macrofamiglia__c,Product2.Z_Macrofamiglia__r.ProductCode, OpportunityId, Opportunity.Name, Opportunity.Periodo_di_competenza_dal__c, Opportunity.Periodo_di_competenza_al__c FROM OpportunityLineItem WHERE  Opportunity.AccountId =: optyLavoro.AccountId AND Opportunity.RecordTypeDevName__c =: VariabiliStatiche.OPP_RecordType_Cliente AND Opportunity.Periodo_di_competenza_al__c >= TODAY order by Opportunity.Periodo_di_competenza_al__c];
        for(OpportunityLineItem oli : listOli){
            if(mapWr.get(oli.OpportunityId)!=null){
                WrOptyTratt wrt = mapWr.get(oli.OpportunityId);
                wrt.infoProdotti.add(new WrProdotto(oli));
                mapWr.put(wrt.idOpty,wrt);
            }else{
                WrOptyTratt wr = new WrOptyTratt();
                wr.nameOpty = oli.Opportunity.Name;
                wr.idOpty = oli.OpportunityId;
                wr.periodoCompetenzaOpty = oli.Opportunity.Periodo_di_competenza_dal__c.format() + ' - ' + oli.Opportunity.Periodo_di_competenza_al__c.format();
                wr.nameGG ='';
                wr.infoProdotti = new List<WrProdotto>();
                wr.infoProdotti.add(new WrProdotto(oli));
                mapWr.put(wr.idOpty,wr);
            }
        }

        for(Trattativa__c oli : listTratt){
            if(mapWr.get(oli.Opportunita__c)!=null){
                WrOptyTratt wrt = mapWr.get(oli.Opportunita__c);
                if(!wrt.nameGG.contains(oli.GG_Punto_Vendita__c))
                    wrt.nameGG += '<a href="'+oli.GG_Punto_Vendita__c+'" target="_blank">'+oli.GG_Punto_Vendita__r.Name+'</a>; ';

                mapWr.put(wrt.idOpty,wrt);
            }else{
                WrOptyTratt wr = new WrOptyTratt();
                wr.nameOpty = oli.Opportunita__r.Name;
                wr.idOpty = oli.Opportunita__c;
                wr.nameGG = '<a href="/'+oli.GG_Punto_Vendita__c+'" target="_blank" >'+oli.GG_Punto_Vendita__r.Name+'</a>; ';
                wr.periodoCompetenzaOpty = oli.Opportunita__r.Periodo_di_competenza_dal__c.format() + ' - ' + oli.Opportunita__r.Periodo_di_competenza_al__c.format();

                wr.infoProdotti = new List<WrProdotto>();
                mapWr.put(wr.idOpty,wr);
            }
        }

        System.debug('mappa ' + mapWr.values());
        return JSON.serialize(mapWr.values());
    }

    public class WrOptyTratt{
        public String nameGG {get;set;}
        public String idOpty {get;set;}
        public String nameOpty {get;set;}
        public String periodoCompetenzaOpty {get;set;}
        public List<WrProdotto> infoProdotti{get;set;}
        public String numProduct{get;set;}
    }

    public class WrProdotto{
        public String nameProdotto {get;set;}
        public String codeProdotto {get;set;}
        public String idProdotto {get;set;}
        public Double scontoBase {get;set;}
        public Double scontoFinale {get;set;}
        public Double scontoExtra {get;set;}

        public WrProdotto(OpportunityLineItem oli){
            if(oli.Product2.Z_Macrofamiglia__c != null){
                nameProdotto = '(' + oli.Product2.Z_Macrofamiglia__r.ProductCode + ') ' + oli.Product2.Name;
                codeProdotto = oli.Product2.Z_Macrofamiglia__r.ProductCode ;
            }else{
                nameProdotto = +'(' + oli.Product2.ProductCode + ') ' + oli.Product2.Name;
                codeProdotto = oli.Product2.ProductCode ;
            }

            idProdotto = '/'+oli.Product2Id;
            scontoBase = oli.ScontoBase__c/100;
            scontoFinale = oli.ScontoFinale__c/100;
            scontoExtra = oli.ScontoExtra__c/100;
        }
    }
}