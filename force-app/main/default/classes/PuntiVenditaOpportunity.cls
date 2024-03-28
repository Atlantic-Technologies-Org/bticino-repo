/**
 * Created by MRicotta on 16/12/2020.
 * BICSWITCHON POC3
 */

public with sharing class PuntiVenditaOpportunity {
    @AuraEnabled
    public static Boolean verifyOpportunity(Id recordId){
        List<Opportunity> listOpty = [SELECT id,RecordTypeName__c,RecordTypeDevName__c FROM Opportunity where Id=:recordId];
        Boolean showCmp = false;
        if(listOpty != null && listOpty.size()>0 && listOpty[0].RecordTypeDevName__c.contains(VariabiliStatiche.OPP_RecordType_Cliente) ){
            showCmp = true;
        }
        return showCmp;
    }

    @AuraEnabled
    public static String getGG(Id recordId){
        List<WrGGandTratt> listWr = new List<WrGGandTratt>();
        Map<String,WrGGandTratt> mapWr = new Map<String,WrGGandTratt>();
        Map<String,String> mapTipiTrattative = new Map<String, String>();

        for(PicklistEntry pe: Trattativa__c.Tipo_Trattativa__c.getDescribe().getPicklistValues()){
            mapTipiTrattative.put(pe.getValue(),pe.getLabel());
        }

        List<Trattativa__c> listTratt = [SELECT id, GG_Punto_Vendita__c, GG_Punto_Vendita__r.Name, Tipo_Trattativa__c FROM Trattativa__c where Opportunita__c =:recordId];
        for(Trattativa__c trat : listTratt){
            if(mapWr.get(trat.GG_Punto_Vendita__c)!=null){
                WrGGandTratt wrt = mapWr.get(trat.GG_Punto_Vendita__c);
                if(wrt.mapNumTratt.get(trat.Tipo_Trattativa__c) != null){
                    String InfoTratt = wrt.mapNumTratt.get(trat.Tipo_Trattativa__c);
                    InfoTratt = InfoTratt.replace('(','&&');
                    InfoTratt = InfoTratt.replace(')','');
                    List<String> listaSupporto = InfoTratt.split('&&');
                    Integer numTrattative= Integer.valueOf(listaSupporto[1]);
                    numTrattative+=1;

                    wrt.mapNumTratt.put(trat.Tipo_Trattativa__c,mapTipiTrattative.get(trat.Tipo_Trattativa__c)+'('+numTrattative+')');
                }else{
                    wrt.mapNumTratt.put(trat.Tipo_Trattativa__c,mapTipiTrattative.get(trat.Tipo_Trattativa__c)+'(1)');
                }
                wrt.infoTrattative = new List<String>();
                wrt.infoTrattative.addAll(wrt.mapNumTratt.values());
                mapWr.put(wrt.idGG,wrt);
            }else{
                WrGGandTratt wr = new WrGGandTratt();
                wr.idGG = trat.GG_Punto_Vendita__c;
                wr.nameGG = trat.GG_Punto_Vendita__r.Name;
                wr.mapNumTratt = new Map<String, String>();
                wr.mapNumTratt.put(trat.Tipo_Trattativa__c,mapTipiTrattative.get(trat.Tipo_Trattativa__c)+'(1)');
                wr.infoTrattative = new List<String>();
                wr.infoTrattative.addAll(wr.mapNumTratt.values());
                mapWr.put(wr.idGG,wr);
            }
        }


        return JSON.serialize(mapWr.values());
    }

    public class WrGGandTratt{
        public String nameGG {get;set;}
        public String idGG {get;set;}
        public List<String> infoTrattative{get;set;}
        public Map<String,String> mapNumTratt {get;set;}

    }
}