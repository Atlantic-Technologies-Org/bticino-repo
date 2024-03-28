/**
*	Autore:			Andrea Borsani
*	Data creazione: 17/07/2014
*	Descrizione:	Contiene metodi di utilità che riguardano le opportunità	
*
*	Classe di test: Test_Opportunity_New
**/
public class Util_Opportunity {

	//Restituisce la mappa relativa al codice MDN e al nome della MDN
	//Utilizzato per la generazione delle trattative
	public static void getMdnMap(Map<String, String> mdnMap, Set<String> setCodMdnValid){
		
		String tipoRecMDN = Cost.RECORD_TYPE_MDN;
		
		for(Z_MDN__c mdn: Database.query('Select Z_Codice__c, Name '+
										'From Z_MDN__c '+
										'Where RecordTypeId=:tipoRecMDN '+
										(!setCodMdnValid.isEmpty()?'and Z_Codice__c in :setCodMdnValid':'')))
            mdnMap.put(mdn.Z_Codice__c, mdn.Name);
        
	}
	
	//30/07/2018:ABorsani:aggiunto per CRM-1086: consentire l'erogazione delle trattative vertical anche ai coordinatori di macroarea
	public static void checkUserByTerritory(List<OpportunityTeamMember> salesTeam, Map<String,List<Opportunity>>  mapGGListOppTerr){
		
		//Estrazione territori della provincia
		Map<Id,Territory2> mapTerr = retrieveTerritoryByProv(mapGGListOppTerr);
		
		//Estrazione coordinatori nei territory
		Map<Id, UserTerritory2Association> mapCooGroups = new Map<Id, UserTerritory2Association>([select Id, userId, Territory2Id
																		from UserTerritory2Association
																		where Territory2Id in :mapTerr.keySet() and
																				isActive=true]);/*Migrazione Territory CHECK*/
		
		Map<String,Set<Id>> mapProvUserId 	= new Map<String, Set<Id>>();
		Set<Id> 			setUsId 		= new Set<Id>();

		groupUserByTerritory( mapCooGroups,  mapTerr, mapProvUserId, setUsId);/*Migrazione Territory CHECK*/

		if(!setUsId.isEmpty())
			generateCoordOTM(salesTeam, mapGGListOppTerr, mapProvUserId, setUsId);

	}
	
	//Estrazionen e raggruppamento territori della provincia
	static Map<Id,Territory2> retrieveTerritoryByProv(Map<String,List<Opportunity>>  mapGGListOppTerr){
		
		String terrPrefix = '%-';
		List<String> listTerrPrefix = new List<String>(mapGGListOppTerr.keySet());
		integer	size 	= listTerrPrefix.size();
		
		for(integer i=0;i<size; i++)
			listTerrPrefix[i] = terrPrefix+listTerrPrefix[i];
		
		system.debug('### retrieveTerritoryByProv listTerrPrefix '+listTerrPrefix);
		
		return new Map<Id,Territory2>([select id, Name
										from Territory2
										where name like :listTerrPrefix]);
	}/*Migrazione Territory CHECK*/

	static void groupUserByTerritory(Map<Id, UserTerritory2Association> mapCooGroups, Map<Id,Territory2> mapTerr,
									Map<String,Set<Id>> mapProvUserId, Set<Id> setUsId){
		
		String prov, terrName;
		
		for(UserTerritory2Association ut: mapCooGroups.values()){
			
			terrName 	= mapTerr.get(ut.Territory2Id).Name;
			prov 		= terrName.subString(terrName.lastIndexOf('-')+1);
			
			system.debug('### terrName '+terrName+' - prov '+prov+' - ut.userId '+ut.userId);
			
			if(!mapProvUserId.containsKey(prov))
				mapProvUserId.put(prov, new Set<Id>{ut.userId});
			else
				mapProvUserId.get(prov).add(ut.userId);
			
			setUsId.add(ut.userId);
		}
	}/*Migrazione Territory CHECK*/
	
	//Genera gli eventuali coordinatori nel sales team della trattativa
	static void generateCoordOTM(List<OpportunityTeamMember> salesTeam,
								Map<String,List<Opportunity>>  mapGGListOppTerr,
									Map<String,Set<Id>> mapProvUserId,
									Set<Id> setUsId){
		
		String cooRolePrefix= Util_Role.COO_STARTS_WITH+'%';
			
		Map<Id,User> mapCoo = new Map<Id,User>([select id
												from User
												where id in :setUsId and
														isActive=true and
														UserRole.Name like :cooRolePrefix]);
		
		if(!mapCoo.isEmpty()){
			
			Set<Id> setUserProv, setCooId;
					
			//Scorrimento trattative per provincia
			for(String tmpProv: mapGGListOppTerr.keySet())
				if(mapProvUserId.containsKey(tmpProv)){
				
					setUserProv = mapProvUserId.get(tmpProv);
					setCooId	= mapCoo.keySet();
					
					system.debug('### Util_Opp:generateCoordOTM:setUserProv '+setUserProv+
								' - setCooId '+setCooId);
					
					setUserProv.retainAll(setCooId);
					
					system.debug('### Util_Opp:generateCoordOTM:setUserProv after '+setUserProv);
					
					for(Opportunity opp: mapGGListOppTerr.get(tmpProv))
						for(Id cooId: setUserProv)
							salesTeam.add(Util_OppTeamMember.createOTM(cooId,opp.Id,
																		Util_OppTeamMember.COO_PROV_SEDE_GG,
																		Util.Permission.EDIT.Name()));
				}
		}
	}
	
	//
}