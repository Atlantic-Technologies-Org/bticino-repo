/*Classe di Test: TEST_BS_StampaPDF*/
public class BS_StampaPDF{
    @AuraEnabled
    public static List<ElencoWrapper> getElenchiCorrelatiMap(){
        List<ElencoWrapper> elenchiCorrelatiList = new List<ElencoWrapper>();
        List<ElencoCorrelatoPerStampa__mdt> elenchiCorrelatiCMD = [SELECT Label, ParameterName__c FROM ElencoCorrelatoPerStampa__mdt WHERE ListaAbilitata__c = true];
        for(ElencoCorrelatoPerStampa__mdt elCorr :elenchiCorrelatiCMD){
            ElencoWrapper elWrap = new ElencoWrapper(elCorr.Label,elCorr.ParameterName__c);
            elenchiCorrelatiList.add(elWrap);
        }

        return elenchiCorrelatiList;

    }


    public class ElencoWrapper {
        @AuraEnabled public String label {get;set;}
        @AuraEnabled public String value {get;set;}
        public elencoWrapper(String label,String value){
            this.label=label;
            this.value=value;
        }
    }
}