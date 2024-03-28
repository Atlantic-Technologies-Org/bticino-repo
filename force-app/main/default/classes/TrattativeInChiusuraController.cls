/**
 * Created by MRicotta on 10/05/2021.
 */

public with sharing class TrattativeInChiusuraController {

    @AuraEnabled
    public static List<WrTratt> getTrattative(String idOpty) {
        List<WrTratt> listWrTratt = new List<WrTratt>();
        Opportunity opp = [SELECT Id, CloseDate FROM Opportunity WHERE Id = :idopty];
        Date futureDate = opp.CloseDate.addDays(-7);
        List<Trattativa__c> listTrattative = [SELECT Id, Name, Fase__c FROM Trattativa__c WHERE Opportunita__c = :idopty AND CreatedDate >= :futureDate AND Fase__c IN ('02', '03', '04')];
        Map<String,String> mapValueLabel = new Map<String,String>();
        List<Schema.PicklistEntry> values = Trattativa__c.Fase__c.getDescribe().getPicklistValues();
        for( Schema.PicklistEntry v : values) {
            mapValueLabel.put(v.getValue(),v.getLabel());
        }
        for(Trattativa__c tratt : listTrattative){
            listWrTratt.add(new WrTratt(tratt,mapValueLabel));
        }
        System.debug(listWrTratt);
        return listWrTratt;
    }

    public class WrTratt {
        @AuraEnabled public String nameTratt { get; set; }
        @AuraEnabled public String idTratt { get; set; }
        @AuraEnabled public String fase { get; set; }

        public WrTratt(Trattativa__c tratt, Map<String,String> mapValueLabel) {
            nameTratt = tratt.Name;
            idTratt = '/' + tratt.Id;
            fase = mapValueLabel.get(tratt.Fase__c);
        }
    }
}