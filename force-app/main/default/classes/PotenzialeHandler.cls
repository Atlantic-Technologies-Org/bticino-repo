/*	
	Test Class: Test_Progetto
*/
public class PotenzialeHandler {
    public static void popolaIdProgetto(List<Potenziale__c> listNew, Map<Id,Potenziale__c> mapOld){
        for(Potenziale__c myPotenziale : listNew){
            if(mapOld==null){
                myPotenziale.IdProgetto__c = myPotenziale.Progetto__c;
            } 
            if(mapOld==null ||(mapOld!=null && myPotenziale.Famiglia__c!=mapOld.get(myPotenziale.Id).Famiglia__c)){
                Id var18Id = myPotenziale.Progetto__c;
                String var18Str = ''+var18Id;
                String risultato = var18Str+'-'+myPotenziale.Famiglia__c;
                myPotenziale.ExternalId__c = risultato;
            }


           /*myPotenziale.IdProgetto__c = myPotenziale.Progetto__c;
            Id var18Id = myPotenziale.Progetto__c;
            system.debug('##MIRKOSIMONE::var18Id::'+var18Id);
            String var18Str = ''+var18Id;
            system.debug('##MIRKOSIMONE::var18Str1::'+var18Str);
            String risultato = var18Str+'-'+myPotenziale.Famiglia__c;
            system.debug('##MIRKOSIMONE::risultato::'+risultato);
            myPotenziale.ExternalId__c = risultato;
            system.debug('##MIRKOSIMONE::myPotenziale.ExternalId__c::'+myPotenziale.ExternalId__c);*/
        }
    }

    //BICSWT-969 MRicotta
    public static void preventDeletePotenziale(List<Potenziale__c> listOld){
        for(Potenziale__c myPotenziale : listOld){
            if(myPotenziale.Totale_Venduto__c != null && myPotenziale.Totale_Venduto__c > 0 && String.isBlank(myPotenziale.CheckAggiornamento__c)){
                myPotenziale.addError(Label.ImpossibileEliminareDatiEconomici);
            }
        }
    }

}