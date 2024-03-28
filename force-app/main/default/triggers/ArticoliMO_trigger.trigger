/**
*	Autore:			Andrea Borsani
*	Data creazione:	15/12/2015
*	Descrizione:	Gestisce tutti gli eventi relativi all'oggetto Z_Articoli_MO__c
*
*	Modifica:		
**/
trigger ArticoliMO_trigger on Z_Articoli_MO__c (after delete, after insert, after undelete, 
												after update, before delete, before insert, before update) {


	if(trigger.isInsert && trigger.isBefore){
		
		ArticoliMO_Classe.valorizzaCampi(Trigger.new, Trigger.oldMap);
	}else
		if(trigger.isUpdate && trigger.isBefore){
			
			ArticoliMO_Classe.valorizzaCampi(Trigger.new, Trigger.oldMap);
		}

}