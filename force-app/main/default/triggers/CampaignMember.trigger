/**
*	Autore:           Andrea Borsani
*	Data creazione:   11/06/2018
*	Descrizione:      Contiene le logiche relative all'oggetto CampaignMember
*
*/
trigger CampaignMember on CampaignMember (after delete, after insert, after undelete, after update,
											before delete, before insert, before update) {
    
    if(Trigger.isAfter){
    	
    	if(trigger.isInsert){
    		
    		CampaignMemberHandler.registrazioneTrattTO(Trigger.new, Trigger.oldMap);
    		
    	}else
    		if(trigger.isUpdate){
    			
    			CampaignMemberHandler.registrazioneTrattTO(Trigger.new, Trigger.oldMap);
    		}
    		
    }
                                                
    if(Trigger.isBefore){
    	
        if(Trigger.isInsert){
            CampaignMemberHandler.setEmailEventi(Trigger.new);
        }
    }                                                
}