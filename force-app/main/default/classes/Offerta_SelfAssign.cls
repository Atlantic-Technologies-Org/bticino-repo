/**
*	Autore:			Francesco Galimberti
*	Data creazione:	05/07/2012
*	Descrizione:	Gestione presa in carico delle offerte
*
**/
public class Offerta_SelfAssign {
	
	public Z_Offerta__c offerta {get;set;}
	Z_Offerta__c off;
	String /*obj,*/idOff;
	
	public Offerta_SelfAssign(){
		
		try{
			
			idOff = Apexpages.currentPage().getParameters().get('idOff');
			//16/01/2013:ABorsani: commentata perché non più utilizzata
			//obj = Apexpages.currentPage().getParameters().get('obj');
			
			if(idOff!=null){
				
				//Recupero le info della coda
				off = [select id,Z_Code_Preventivazione__c, OwnerId, Z_Preventivista__c
					   from Z_Offerta__c
					   where id = :idOff
					  ];
				
				/*	
				//Verifico che l'utente sia membro della coda				
				if(off.Z_Code_Preventivazione__c!=null){
					
					//Z_Preventivista__c coda = [select id, OwnerId 
					//						   from Z_Preventivista__c 
					//						   where id= :off.Z_Code_Preventivazione__c];
					
					String userType = Schema.SObjectType.User.getKeyPrefix();
	        		String groupType = Schema.SObjectType.Group.getKeyPrefix();
					
					//Recupero i membri associati alla coda
					List<GroupMember> listGrpMmbr = [select id,userOrGroupId
													 from GroupMember
													 where Group.Id = :off.Id
													 ];	
					
					String userGrpId;
					
					Set<String> setUsers = new Set<String>();
					Set<String> setGroups = new Set<String>();
					
					for(GroupMember gm: listGrpMmbr){
						
						userGrpId = gm.userOrGroupId;
	
						if(userGrpId.startsWith(userType))	//Il membro è un utente
							setUsers.add(userGrpId);
						else
							//Il membro è un gruppo che a sua volta
							// può essere un gruppo/ruolo/... 
							if(userGrpId.startsWith(groupType)) 
								setGroups.add(userGrpId);
					} //for(GroupMember gm: listGrpMmbr)
					
					//Controllo se l'utente attuale sia incluso fra gli utenti
					if(setUsers.contains(UserInfo.getUserId())){
					
					
					}else{
						
						
						//Devo controllare se l'utente è incluso nei gruppi/ruoli
						List<Group> listGrp = [select id,type from Group where id in :setGroups];
						
						
					}
					
					//	00GM0000000SDqoMAG
					
				}
				*/
				
				//List<RecordType> rts = [Select id from RecordType where DeveloperName ='In lavorazione' and SobjectType = 'Z_Offerta__c'];
				
				offerta 			= new Z_Offerta__c(id=idOff);
				offerta.OwnerId 	= UserInfo.getUserId();
				offerta.Z_Stato__c	= Cost.OFFERTA_STAGE_InLavorazione;
				
				//if(obj=='Preventivista'){
				//	offerta.Z_Preventivista__c = UserInfo.getUserId();
				//  offerta.Z_Stato__c='In lavorazione';
				//}
				
			} //if(idOff!=null)
			
		}catch(Exception e){
			SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
		}

	}
	
	public PageReference editOfferta(){
		
		PageReference pagina;
		
		if(off!=null){
			try{
				
				//15/09/2015:ABorsani:blocco presa in carico se un caricamento massivo è in corso
				off = [select id,Z_Code_Preventivazione__c, OwnerId, Z_Preventivista__c, Z_MassLoading__c
					   from Z_Offerta__c
					   where id = :idOff
					   for update];
				
				if(!off.Z_MassLoading__c){
					
					//09/10/2012:ABorsani: il campo Z_Preventivista__c viene aggiornato con l'utente connesso 
					//			  		   se e solo se è vuoto
					if(off.Z_Preventivista__c==null)
						offerta.Z_Preventivista__c = UserInfo.getUserId();
					
					//13/09/2013:ABorsani:l'aggiornamento dell'offerta avviene solo se
					// l'utente ha i permessi per modificare il record: in questo modo 
					//impedisco che l'offerta possa essere ripresa da chiunque
					//non abbia più la visibilità del record
					//upsert(offerta);
					WithSharing_Utilities.upsertOfferta(offerta);
					
					pagina = new Pagereference('/'+offerta.id);
				}else
					SystemMessage.MessageError('Non è possibile effettuare la presa in carico perché in corso un caricamento dati su questa offerta. Riprovare più tardi');
					
			}catch(Exception e){
				
				SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));		
			}
			
		}
		
		return pagina;
	}
}