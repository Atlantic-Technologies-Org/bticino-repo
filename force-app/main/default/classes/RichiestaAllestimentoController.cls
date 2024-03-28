public class RichiestaAllestimentoController {
    
    @AuraEnabled
    public static List<Z_PuntoVendita__c> getPuntiVendita(String recordId){
        List<Z_PuntoVendita__c> pvList;
        Z_RichiestaAllestimento__c ra;
        Id accountId;
        
        if(!recordId.startsWith('001'))
        	ra = [SELECT Z_Account__c FROM Z_RichiestaAllestimento__c WHERE Id = :recordId];
		accountId = (recordId.startsWith('001')) ? recordId : ra.Z_Account__c;
        
        pvList = [SELECT Id,Name FROM Z_PuntoVendita__c WHERE Z_ACCOUNTID__c = :accountId];
        
        if(pvList.isEmpty()){
            pvList.add(new Z_PuntoVendita__c(Z_ACCOUNTID__c=accountId));
            insert pvList;
            pvList = [SELECT Id,Name FROM Z_PuntoVendita__c WHERE Z_ACCOUNTID__c = :accountId];
        }
        return pvList;
    }
    
    @AuraEnabled
    public static Map<String,Z_TipologiaAllestimento__c> getTipologieConfig(){
        Map<String,Z_TipologiaAllestimento__c> tipologie = new Map<String,Z_TipologiaAllestimento__c>();
        List<Z_TipologiaAllestimento__c> tipologieList = new List<Z_TipologiaAllestimento__c>();
        tipologieList = [SELECT Id, Name, Z_CaratteristicaAllestimento__c, Z_DimensionePersonalizzata__c,
                         Z_ImmagineProdotto__c, Z_ValoriCaratteristicaAllestimento__c, Z_ValoriDimensione__c,
                         Z_ValoriInstallazione__c FROM Z_TipologiaAllestimento__c];
        for(Z_TipologiaAllestimento__c ta : tipologieList){
            tipologie.put(ta.Name, ta);
        }
        return tipologie;
    }
    
    @AuraEnabled
    public static Z_RichiestaAllestimento__c saveRichiestaAllestimento(Z_RichiestaAllestimento__c richiestaAllestimento){
        System.debug('[RichiestaAllestimentoController.apxc][saveRichiestaAllestimento] richiestaAllestimento: ' + JSON.serialize(richiestaAllestimento));
        upsert richiestaAllestimento;
        return richiestaAllestimento;
    }
    
    @AuraEnabled
    public static Z_AllestimentoPV__c upsertAllestimento(Z_AllestimentoPV__c allestimento, String richiestaId){
        System.debug('[RichiestaAllestimentoController.apxc][upsertAllestimento] allestimento: ' + JSON.serialize(allestimento));
        if(allestimento.Id == null)
        	allestimento.Z_RichiestaAllestimento__c = richiestaId;
        upsert allestimento;
        return allestimento;
    }
    
    @AuraEnabled
    public static Z_RichiestaAllestimento__c getRichiestaAllestimento(String richiestaAllestimentoId){
        return [SELECT Id, Z_PuntoVendita__c, Z_DataRichiesta__c,  Z_Stato__c,
                (SELECT Id, Z_TipologiaAllestimento__c, Z_CaratteristicaAllestimento__c, Z_Installazione__c, Z_Dimensione__c,Z_Prodotti__c,Z_Note__c FROM AllestimentiPuntoVendita__r)
                FROM Z_RichiestaAllestimento__c WHERE Id = :richiestaAllestimentoId];
    }
     
    @AuraEnabled
    public static List<Z_ProdottoAllestimento__c> getProdottiAllestimento(String allestimentoId){
        return [SELECT Id, Name, Z_AllestimentoPuntoVendita__c, Z_ImmagineProdotto__c, Z_ImmagineProdotto__r.Name, Z_ImmagineProdotto__r.Z_Codice__c, Z_ImmagineProdotto__r.Z_URLImmagine__c, Z_ImmagineProdotto__r.Z_TipologiaAllestimento__c
                FROM Z_ProdottoAllestimento__c WHERE Z_AllestimentoPuntoVendita__c = :allestimentoId];
    }
    
    @AuraEnabled
    public static boolean updateProdottiAllestimento(List<Z_ProdottoAllestimento__c> prodottiAllestimento, List<Z_ProdottoAllestimento__c> prodottiAllestimentoToDelete, String allestimentoId){
        List<Z_ProdottoAllestimento__c> prodottiAllestimentoToInsert = new List<Z_ProdottoAllestimento__c>();
        for(Z_ProdottoAllestimento__c pa : prodottiAllestimento)
            if(pa.Id == null){
				pa.Z_AllestimentoPuntoVendita__c = allestimentoId;
                prodottiAllestimentoToInsert.add(pa);
            }
        insert prodottiAllestimentoToInsert;
        if(prodottiAllestimentoToDelete != null && prodottiAllestimentoToDelete.size() > 0)
        	delete prodottiAllestimentoToDelete;
        return true;
    }
    
    @AuraEnabled
    public static List<Z_ImmagineProdotto__c> getAllestimentoProducts(String tipologiaAllestimento, String richiestaAllestimentoId, String allestimentoId){
        //System.debug('[RichiestaAllestimentoController][getAllestimentoProducts] tipologiaAllestimento');
        List<Id> imgPrdctEsistenti = new List<Id>();
        List<Z_ProdottoAllestimento__c> prodottiEsistenti = [SELECT Id, Z_ImmagineProdotto__r.Id, Z_ImmagineProdotto__r.Z_Codice__c, Z_ImmagineProdotto__r.Name, Z_AllestimentoPuntoVendita__r.Z_TipologiaAllestimento__c, 
                                                             	Z_AllestimentoPuntoVendita__r.Z_RichiestaAllestimento__r.Id
                                                            FROM Z_ProdottoAllestimento__c 
                                                            WHERE Z_AllestimentoPuntoVendita__r.Z_RichiestaAllestimento__r.Id = :richiestaAllestimentoId 
                                                             	AND Z_AllestimentoPuntoVendita__r.Z_TipologiaAllestimento__c = :tipologiaAllestimento 
                                                             	AND Z_AllestimentoPuntoVendita__r.Id != :allestimentoId];
        for(Z_ProdottoAllestimento__c prodotto : prodottiEsistenti){
            imgPrdctEsistenti.add(prodotto.Z_ImmagineProdotto__r.Id);
        }
        return [SELECT Id, Name, Z_TipologiaAllestimento__c, Z_URLImmagine__c, Z_Codice__c
                FROM Z_ImmagineProdotto__c WHERE Z_TipologiaAllestimento__c includes (:tipologiaAllestimento) AND Id NOT IN :imgPrdctEsistenti];
    }
}