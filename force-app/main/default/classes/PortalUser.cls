/**
*	Autore:			Andrea Borsani
*	Data creazione: 13/01/2014
*	Descrizione:	Classe che contiene i metodi inovcati dal trigger omonimo
*
**/
public class PortalUser {

	public static void BloccaCancellazione(Map<Id,Z_PortalUser__c> mapOld){
		
		for(Z_PortalUser__c pu: [select id, Z_isEnabled__c
							from Z_PortalUser__c
							where id in :mapOld.keySet()])
			if(pu.Z_isEnabled__c)
				mapOld.get(pu.id).addError('Bloccata la rimozione di un portal user attivo');
	}
}