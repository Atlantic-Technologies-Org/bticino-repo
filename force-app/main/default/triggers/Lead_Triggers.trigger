/**
*	Autore:			Andrea Borsani
*	Data creazione: 29/11/2013
*	Descrizione:	Trigger generico per la gestione di tutti gli eventi su Lead
*
***/
trigger Lead_Triggers on Lead (after delete, after insert, after undelete, 
								after update, before delete, before insert, before update) {

	if(Trigger.isBefore){
		
		if(Trigger.isInsert){
			
			Lead_Class.NormalizzaCampi(Trigger.new, Trigger.oldMap);
			Lead_Class.ValorizzaCampi(Trigger.new, Trigger.oldMap);
			
		}else
			if(Trigger.isUpdate){
				
				Lead_Class.NormalizzaCampi(Trigger.new, Trigger.oldMap);
				Lead_Class.ValorizzaCampi(Trigger.new, Trigger.oldMap);
			}
		else
			if(Trigger.isDelete){
				
				Lead_Class.checkPortalUser(Trigger.oldMap);
			}
			
	}else
		if(Trigger.isAfter){
			
			if(Trigger.isInsert){
				
				//10/10/2017:ABorsani:aggiunto per CRM-853:Inviare la lettera della privacy anche in fase di creazione di un lead
				Lead_Class.PrivacyHandler(Trigger.new, Trigger.oldMap);
				//
			}
			
		
			if(Trigger.isUpdate){
		
				Lead_Class.checkLeadConversion(Trigger.new, Trigger.oldMap);
				
				//27/11/2018:ABorsani:aggiunto per GDPR Parte I
				Lead_Class.PrivacyHandler(Trigger.new, Trigger.oldMap);
				//
			}
		}
}