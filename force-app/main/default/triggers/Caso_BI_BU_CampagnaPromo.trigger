/**
*   Autore:             Andrea Borsani
*   Data creazione:     13/09/2011
*   Modifica: -
*   Descrizione:        Il trigger agisce solo al cambio dell'account sul caso e
*                       imposta il flag Z_PromoCampaign__c a true se almeno uno dei contatti dell’account 
*                       è associato ad una campagna con
*                       1)  Type= “Promozione”
*                       2)  IsActive = true
*
*   Batch size:         200 record
*
**/
trigger Caso_BI_BU_CampagnaPromo on Case (before insert, before update) {

	//14/02/2012:Aborsani: aggiunta variabile runFatturazioneCC
    if(!VariabiliStatiche.runFatturazioneCC && !TriggerUtilities.isDisableForUser()){
        
        Map<Id,Case> mapOld = Trigger.oldMap;
        Map<Id,Case> mapAccCase = new Map<Id,Case>();
        
        if(Trigger.isUpdate){
            
            for(Case c: Trigger.new)
                if(c.AccountId != mapOld.get(c.Id).AccountId){
                    if(c.AccountId ==null ){
                        c.contactId = null;
                        c.Z_Account_Email__c = null;
                    }
                    mapAccCase.put(c.AccountId, c);
                }
        }
        else
            for(Case c: Trigger.new)
                if(c.AccountId!=null)
                    mapAccCase.put(c.AccountId, c);

        if(!mapAccCase.IsEmpty()){ //Recupero l'elenco degli account i cui contatti sono associati alle campagne
            Campaign__c csCamp = Campaign__c.getInstance();
            
            Set<Id> setPrivacyCamp = new Set<Id>();
            for(Campaign c: [select id from Campaign 
                                               where name like :(csCamp.NomeEmail__c+'%') 
                                                    or name like :(csCamp.NomeCartaceo__c+'%')])
                setPrivacyCamp.add(c.Id);
            
            List<AggregateResult> listAR = [select Contact.AccountId accId
                                            from CampaignMember 
                                            where Campaign.Type= :Cost.CampType_PROMO and Campaign.IsActive=true
                                                  and Contact.AccountId in : mapAccCase.keySet()
                                                  and CampaignId NOT IN :setPrivacyCamp
                                            group by Contact.AccountId];
            
            Set<Id> setAccCamp = new Set<Id>();                             
            for(AggregateResult ar: listAR)
                setAccCamp.add((Id)ar.get('accId'));
                //mapAccCase.get((Id)ar.get('accId')).Z_PromoCampaign__c = true; 
    
            Case c;
            for(Id idAcc: mapAccCase.keySet())
                if(setAccCamp.contains(idAcc)){ //Almeno un contatto risulta associato alla campagna
                    c = mapAccCase.get(idAcc);
                    if(!c.Z_PromoCampaign__c)  c.Z_PromoCampaign__c = true; //imposto il flag
                }
                else{  //Nessun contatto risulta associato alla campagna
                    c = mapAccCase.get(idAcc);
                    if(c.Z_PromoCampaign__c)   c.Z_PromoCampaign__c = false; //rimuovo il flag
                }
        } //if(!mapAccCase.IsEmpty()){
    } //if(!TriggerUtilities.isDisableForUser()){
    
}