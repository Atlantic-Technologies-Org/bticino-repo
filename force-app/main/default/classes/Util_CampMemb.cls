/**
*	Autore:           Andrea Borsani
*	Data creazione:   14/06/2018
*	Descrizione:      Contiene variabili e metodi di utilità per i membri campagna
*
*/
public class Util_CampMemb {
    
    public static Map<Id, CampaignMember> extractCampMemb(Set<Id> setCMId){
    	
    	return new Map<Id, CampaignMember>([select id, CampaignId, ContactId, Contact.AccountId
											from CampaignMember
											where id in :setCMId and
													Contact.AccountId!=null]);
    }
    
    public static void groupCampMembByAcc(List<CampaignMember> listCM, Map<Id, Map<Id, List<CampaignMember>>> mapCampSetAccId, Set<Id> setAccId){
    	
    	Id campId, accId;
    	
    	//Raggruppamento campagne coi rispettivi clienti
		for(CampaignMember cm: listCM){
			
			campId 	= cm.CampaignId;
			accId	= cm.Contact.AccountId;
			
			Util_Maps.groupObjectBy2Keys(mapCampSetAccId, cm, campId, accId);
			
			setAccId.add(accId);
		}
    }
    
    public static void regToSecondaryCM(List<CampaignMember> listCM){
    	
    	for(CampaignMember cm: listCM){
	    			
			cm.Z_AcquistoSecondario__c 	= true;
			cm.Z_RegistrTransfOrd__c	= true;
		}
    }
    
    public static void regToPrimaryCM(List<CampaignMember> listCM){
    	
    	for(CampaignMember cm: listCM)
    		cm.Z_RegistrTransfOrd__c = true;
    	
    }
    
}