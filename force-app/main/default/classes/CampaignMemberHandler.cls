/**
*	Autore:           Andrea Borsani
*	Data creazione:   11/06/2018
*	Descrizione:      Contiene i metodi richiamati dal trigger CampaignMember
*
*/
public class CampaignMemberHandler {
    
    public static void registrazioneTrattTO(List<CampaignMember> listNew, Map<Id, CampaignMember> mapOld){
    	
    	boolean isInsert = (mapOld == null);
    	
    	Set<Id> setCampId 		= new Set<Id>(),
    			setCMId			= new Set<Id>(),
    			setCampIdIns	= new Set<Id>(),
    			setCMIdIns		= new Set<Id>();
    	
    	Id campId, accId;
    	
    	//Identificazione registrazioni TO
    	for(CampaignMember cm: listNew)
    		if(!cm.Z_AcquistoSecondario__c && cm.LeadId == null){
    			
    			campId	= cm.CampaignId;
    				
    			if(cm.Z_RegistrTransfOrd__c && (isInsert || cm.Z_RegistrTransfOrd__c!=mapOld.get(cm.Id).Z_RegistrTransfOrd__c)){
	    			
	    			setCampId.add(campId);
	    			setCMId.add(cm.Id);
	    				
	    		}else
	    			if(!cm.Z_RegistrTransfOrd__c && isInsert){
	    			
	    				setCampIdIns.add(campId);
	    				setCMIdIns.add(cm.Id);
	    			}
    		}
    		
    	//Esegue logiche nel caso più contatti dello stesso clienti sono presenti nella campagna
    	registraTOAltriMembriCliente(setCampId, setCMId);
    	
    	//Esegue logiche nel caso un nuovo contatto viene aggiunto nella campagna, dove è già avvenuta 
    	//una registrazione per un membro dello stesso cliente
    	registraTONuoviMembri(setCampIdIns, setCMIdIns);
    	
    }
    
    //Esegue logiche nel caso più contatti dello stesso clienti sono presenti nella campagna
    static void registraTOAltriMembriCliente(Set<Id> setCampId, Set<Id> setCMId){
    	
    	Id campId, accId;
    	
    	if(!setCampId.isEmpty()){
    		
    		//Estrazione account dai membri campagna													
    		Map<Id, CampaignMember> mapCMConAcc =  Util_CampMemb.extractCampMemb(setCMId);
    		
    		Map<Id, Map<Id, List<CampaignMember>>> 	mapCampSetAccId = new Map<Id, Map<Id, List<CampaignMember>>>();
    		Set<Id> 								setAccId 		= new Set<Id>();
    		
    		Util_CampMemb.groupCampMembByAcc(mapCMConAcc.values(), mapCampSetAccId, setAccId);
    		
    		if(!setAccId.isEmpty()){
    			
    			system.debug('$$$ setAccId '+setAccId+' - setCampId '+setCampId+' - setCMId '+setCMId);
    			
    			//Estrazione membri campagna appartenenti agli stessi clienti, già presenti nelle campagne coinvolte
	    		Map<Id,CampaignMember> mapCM = new Map<Id,CampaignMember>([select id, CampaignId, contact.AccountId
	    																	from CampaignMember
	    																	where CampaignId in :setCampId and
	    																			contact.AccountId in :setAccId and
	    																			Id not in :setCMId and
	    																			Z_RegistrTransfOrd__c = false
	    																	for update]);
	    		
	    		List<CampaignMember> listCM = new List<CampaignMember>();
	    		
	    		//Identificazione membri campagna corretti, in caso di aggiornamento massivo
	    		for(CampaignMember cm: mapCM.values()){
	    			
	    			campId = cm.CampaignId;
	    			
	    			if(mapCampSetAccId.containsKey(campId) && mapCampSetAccId.get(campId).containsKey(cm.contact.AccountId))
	    				listCM.add(new CampaignMember(id= cm.Id));
	    		}
	    		
	    		Util_CampMemb.regToSecondaryCM(listCM);  		
	    		update listCM;
    		}
    	
    	} //if(!setCampId.isEmpty())
    }
    
    //Esegue logiche nel caso un nuovo contatto viene aggiunto nella campagna, dove è già avvenuta 
	//una registrazione per un membro dello stesso cliente
    static void registraTONuoviMembri(Set<Id> setCampId, Set<Id> setCMId){
    	
    	if(!setCampId.isEmpty()){
    		
    		Id campId, accId;
    		
    		//Estrazione account dai membri campagna													
    		Map<Id, CampaignMember> mapCMConAcc =  Util_CampMemb.extractCampMemb(setCMId);
    		
    		Map<Id, Map<Id, List<CampaignMember>>> 	mapCampSetAccId = new Map<Id, Map<Id, List<CampaignMember>>>();
    		Set<Id> 								setAccId 		= new Set<Id>();
    		
    		Util_CampMemb.groupCampMembByAcc(mapCMConAcc.values(), mapCampSetAccId, setAccId);
    		
    		if(!setAccId.isEmpty()){
    			
    			//Estrazione eventuale membri campagna appartenenti agli stessi clienti già registrati
	    		Map<Id,CampaignMember> mapCM = new Map<Id,CampaignMember>();
	    		
	    		List<CampaignMember> listCM = new List<CampaignMember>();
	    		
	    		//Identificazione membri campagna corretti, in caso di aggiornamento massivo
	    		for(AggregateResult ar : [select CampaignId campId, contact.AccountId accId
											from CampaignMember
											where CampaignId in :setCampId and
													contact.AccountId in :setAccId and
													Id not in :setCMId and
													Z_RegistrTransfOrd__c = true
											group by CampaignId, contact.AccountId]){
	    			
	    			campId 	= (Id) ar.get('campId');
	    			accId	= (Id) ar.get('accId');
	    			
	    			if(mapCampSetAccId.containsKey(campId) && mapCampSetAccId.get(campId).containsKey(accId)){
	    				
	    				for(CampaignMember cmSec: mapCampSetAccId.get(campId).get(accId))
	    					listCM.add(new CampaignMember(id= cmSec.Id));
	    			}
	    		}
	    		
	    		Util_CampMemb.regToSecondaryCM(listCM);  		
	    		update listCM;
    		}
    	}
    }

	public static void setEmailEventi(List<CampaignMember> triggerNew){

		System.debug('CampaignMemberHandler ### setEmailEventi ### Start');

		List<CampaignMember> cMToUdapte = new List<CampaignMember>();
		Set<Id> lookupIds = new Set<Id>();
		Map<Id, String> loginByContactMap = new Map<Id, String>();
		Map<Id, String> loginByLeadMap = new Map<Id, String>();

		for(CampaignMember cM : triggerNew){
			if(cM.ContactId != null){
				lookupIds.add(cM.ContactId);
			}
			else if (cM.LeadId != null){
				lookupIds.add(cM.LeadId);
			}
		}

		System.debug('CampaignMemberHandler ### setEmailEventi ### lookupIds: ' + lookupIds);

		List<Z_PortalUser__c> portalUsers = [SELECT Z_Contatto__c, Z_Lead__c, Z_Login__c FROM Z_PortalUser__c WHERE Z_Contatto__c IN: lookupIds OR Z_Login__c IN: lookupIds];
		Map<Id, Contact> contactByIdMap = new Map<Id, Contact>([SELECT Id, Email, Z_email__c FROM Contact WHERE Id IN: lookupIds]);
		Map<Id, Lead> leadByIdMap = new Map<Id, Lead>([SELECT Id, Email, Z_email__c FROM Lead WHERE Id IN: lookupIds]);

		System.debug('CampaignMemberHandler ### setEmailEventi ### portalUsers: ' + portalUsers);
		System.debug('CampaignMemberHandler ### setEmailEventi ### contactByIdMap: ' + contactByIdMap);
		System.debug('CampaignMemberHandler ### setEmailEventi ### leadByIdMap: ' + leadByIdMap);

		for(Z_PortalUser__c pU : portalUsers){
			for(CampaignMember cM : triggerNew){
				if(cM.ContactId != null && cM.ContactId == pU.Z_Contatto__c){
					loginByContactMap.put(pU.Z_Contatto__c, pU.Z_Login__c);
				}
				else if(cM.LeadId != null && cM.LeadId == pU.Z_Lead__c){
					loginByLeadMap.put(pU.Z_Lead__c, pU.Z_Login__c);
				}
			}
		}

		System.debug('CampaignMemberHandler ### setEmailEventi ### loginByContactMap: ' + loginByContactMap);
		System.debug('CampaignMemberHandler ### setEmailEventi ### loginByLeadMap: ' + loginByLeadMap);

		for(CampaignMember cM : triggerNew){
			if(cM.Z_EV_Origine__c == 'IAM' || (cM.Z_EV_Origine__c == 'IAM (Aggiornamenti)' && (cM.Z_EV_TienimiAgg__c == true || cM.Z_SW_TienimiAgg__c  == true))){

				if(cM.ContactId != null){
					cM.EmailEventi__c = loginByContactMap.get(cM.ContactId);
				}
				else if (cM.LeadId != null){
					cM.EmailEventi__c = loginByLeadMap.get(cM.LeadId);
				}
				cMToUdapte.add(cM);
			} 
			else if(cM.Z_EV_Origine__c == 'WEB'){
				
				if(cM.ContactId != null){
					if(loginByContactMap.get(cM.ContactId) != null){
						cM.EmailEventi__c = loginByContactMap.get(cM.ContactId);
					}
					else if (contactByIdMap.get(cM.ContactId).Email != null && contactByIdMap.get(cM.ContactId).Email!='no@email.it'){
						cM.EmailEventi__c = contactByIdMap.get(cM.ContactId).Email;
					} else {
						cM.EmailEventi__c = contactByIdMap.get(cM.ContactId).Z_email__c;
					}
				}
				else if (cM.LeadId != null){
					if(loginByLeadMap.get(cM.LeadId) != null){
						cM.EmailEventi__c = loginByLeadMap.get(cM.LeadId);
					}
					else if (leadByIdMap.get(cM.LeadId).Email != null && leadByIdMap.get(cM.LeadId).Email!='no@email.it'){
						cM.EmailEventi__c = leadByIdMap.get(cM.LeadId).Email;
					} else {
						cM.EmailEventi__c = leadByIdMap.get(cM.LeadId).Z_email__c;
					}
				}
				cMToUdapte.add(cM);
			}
		}

		System.debug('CampaignMemberHandler ### setEmailEventi ### cMToUpdate: ' + cMToUdapte);
	
		System.debug('CampaignMemberHandler ### setEmailEventi ### End');
	}
    
}