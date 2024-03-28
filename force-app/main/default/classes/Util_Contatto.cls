/**
*	Autore:			Andrea Borsani
*	Data creazione: 27/11/2018
*	Descrizione:	Contiene i metodi richiamati dall'omonimo trigger 
*   Classe di Test: Test_Contact
**/
public class Util_Contatto {
    
    //27/11/2018:ABorsani:rimossa email CC perché non più necessaria - GDRP Parte I
    public static void gestioneCampagneGdpr(//boolean isPaperCampEmailCC,
    										boolean isPaperCampEmailFTC,
    										Map<Contact,Id> mapContAcc, Contact con, Id cartCamp,
    										List<Contact> listContUpd, List<CampaignMember> listCM,
    										Set<Id> setContCampEmail, Id mailCamp){
    	
    	Contact contTmp;
    	
    	//27/11/2018:ABorsani:rimossa email CC perché non più necessaria - GDRP Parte IFase__c
        //if((isPaperCampEmailCC && isPaperCampEmailFTC)){
        if(isPaperCampEmailFTC){
        //	
            if(VariabiliStatiche.runPrivacyWizard)
                //Il contatto è stato creato dal wizard di ricerca del cliente
                mapContAcc.put(con, con.AccountId);
            else{
            	
                //Il contatto sarà associato alla campagna cartacea
                addMemberToCampaign(listCM, cartCamp, con.Id, null);
				//30/10/2017:ABorsani:aggiunto
				/*
				CRM-1215 04/12/2019 latrap: eliminata logica di popolamento con email fittizia
				START OLDCODE
					contTmp = new Contact(Id= con.Id,
											Z_CampagnaPrincipale__c = cartCamp,
											Z_Data_Campagna__c 		= Date.today(),
											Email 					= Cost.EMAIL_DEFAULT);
				END OLDCODE
				*/
				contTmp = new Contact(Id= con.Id,
                						Z_CampagnaPrincipale__c = cartCamp,
                						Z_Data_Campagna__c 		= Date.today());
                						
                listContUpd.add(contTmp);
                //
                
            }
        } else { 
        	   
            //Il contatto sarà associato alla campagna email
            //27/11/2018:ABorsani:rimossa email CC perché non più necessaria - GDRP Parte I
            //CampaignMember cm = addMemberToCampaign(listCM, mailCamp, con.Id, (!isPaperCampEmailCC && isPaperCampEmailFTC? con.Z_Email__c: null));
            CampaignMember cm = addMemberToCampaign(listCM, mailCamp, con.Id, null);
            //
            
            //30/10/2017:ABorsani:aggiunto
			contTmp = new Contact(Id						= con.Id,
									Z_CampagnaPrincipale__c = mailCamp,
                					Z_Data_Campagna__c 		= Date.today());
            
			listContUpd.add(contTmp);
            
            //13/11/2017:ABorsani:CRM-898: Doppio invio mail in caso di conversione lead-nominativo
            avoidEmailPrivacySend(con, cm, setContCampEmail);
            //
        }
    	
    }
    
    public static void processContactsWithEmail(Map<Contact,Id> mapContAcc, Map<Id,Account> mapAccEmail,
    											Id cartCamp, Id mailCamp, Set<Id> setContCampEmail,
    											List<Contact> listContUpd, List<CampaignMember> listCM){
    	
    	Account tmpAcc;
    	Contact contTmp;
    	
    	for(Contact con: mapContAcc.keySet()){
	                    	
	        //Recupero l'account del contatto
	        tmpAcc = mapAccEmail.get(mapContAcc.get(con));
	        
	        if(String.isBlank(tmpAcc.Z_Posta_Elettronica__c) || 
	           tmpAcc.Z_Posta_Elettronica__c == Cost.EMAIL_DEFAULT){ 
	         	
				//Il contatto sarà associato alla campagna cartacea
	            Util_Contatto.addMemberToCampaign(listCM, cartCamp, con.Id, null);
	            
	            // Imposto riferimento alla Campagna sul dettaglio del nominativo
	            //30/10/2017:ABorsani:aggiunto
				/*
				CRM-1215 04/12/2019 latrap: eliminata logica di popolamento con email fittizia
				START OLDCODE
					 contTmp = new Contact(	Id						= con.Id,
										Z_CampagnaPrincipale__c = cartCamp,
	                					Z_Data_Campagna__c 		= Date.today(),
	                					Email 					= Cost.EMAIL_DEFAULT);
				END OLDCODE
				*/



	            contTmp = new Contact(	Id						= con.Id,
										Z_CampagnaPrincipale__c = cartCamp,
	                					Z_Data_Campagna__c 		= Date.today());
	        
				listContUpd.add(contTmp);
	            //
	            
	        }else{
	        	
	        	//Il contatto sarà associato alla campagna email
	         	
	         	//27/11/2018:ABorsani:rimossa email CC perché non più necessaria - GDRP Parte I
	            //CampaignMember cm = Util_Contatto.addMemberToCampaign(listCM, mailCamp, con.Id,
	            //										(!isPaperCampEmailCC && isPaperCampEmailFTC? con.Z_Email__c: null));
	            CampaignMember cm = Util_Contatto.addMemberToCampaign(listCM, mailCamp, con.Id, null);
	            //
	            
	            // Imposto riferimento alla Campagna sul dettaglio del nominativo                                
	            //30/10/2017:ABorsani:aggiunto
	            contTmp = new Contact(	Id						= con.Id,
										Z_CampagnaPrincipale__c = mailCamp,
	                					Z_Data_Campagna__c 		= Date.today(),
	                					Email 					= tmpAcc.Z_Posta_Elettronica__c);
	                					
				listContUpd.add(contTmp);
	            
	            //13/11/2017:ABorsani:CRM-898: Doppio invio mail in caso di conversione lead-nominativo
	            Util_Contatto.avoidEmailPrivacySend(con, cm, setContCampEmail);
	            //
	        }
	        
	    } //for(Id accId: mapAccount.keySet())
    }
    
    public static void processContactsWithoutEmailWizard(Map<Contact,Id> mapContAcc,
		    											Id cartCamp, Set<Id> setContCampEmail,
		    											List<Contact> listContUpd, List<CampaignMember> listCM){
    	
    	Contact contTmp;
    	
    	//Tutti i contatti dovranno essere associati alla campagna cartacea
        for(Contact con: mapContAcc.keySet()) {
        	
            Util_Contatto.addMemberToCampaign(listCM, cartCamp, con.Id, null);
            
            // Imposto riferimento alla Campagna sul dettaglio del nominativo
            
            //30/10/2017:ABorsani:aggiunto
            contTmp = new Contact(	Id						= con.Id,
									Z_CampagnaPrincipale__c = cartCamp,
                					Z_Data_Campagna__c 		= Date.today());
        
			listContUpd.add(contTmp);
            //
        }
    }
    
    public static void createCmAndGetExistingCm(Map<Id, Contact> mapContact, List<CampaignMember> listCM){
    	
    	integer i = 0;
        
        Map<Id, Set<Id>> mapContCmCheck = new Map<Id, Set<Id>>();
        CampaignMember duplCM;
        Id campId, contId;
        
        Set<Id> setCampIdDupl = new Set<Id>(),
        		setContIdDupl = new Set<Id>();
        		
       	//Inserimento membri campagna
        //insert listCM;
        for(Database.SaveResult sr: database.insert(listCM, false)){
        	
        	if(!sr.isSuccess()){
        	
        		duplCM	=	listCM[i];
        		contId	=	duplCM.contactId;
        		
        		List<Database.Error> listErr = sr.getErrors();
        		if(listErr[0].getStatusCode()==StatusCode.DUPLICATE_VALUE){
        			
        			campId	=	duplCM.campaignId;
        			
        			setCampIdDupl.add(campId);
        			setContIdDupl.add(contId);
        			
        			//Retrieve existing campaign member
        			if(!mapContCmCheck.containsKey(campId))
        				mapContCmCheck.put(campId, new Set<Id>{contId});
        			else
        				mapContCmCheck.get(campId).add(contId);
        			
        		}else
        			//Annullo operazione sul contatto perché il membro campagna non è duplicato
        			mapContact.get(contId).addError(listErr[0].getMessage());
        	}
        	
        	i++;
        } //for
        
        if(!setCampIdDupl.isEmpty()){
        	
            //Recupero membri campagna esistenti a cui inviare la mail
            List<CampaignMember> listCMExist = [select id, CampaignId, ContactId
            									from CampaignMember
            									where campaignId in :setCampIdDupl and
            											contactId in :setContIdDupl];
            for(CampaignMember cm: listCMExist){
            	
            	campId 	= 	cm.campaignId;
            	contId	=	cm.contactId;
            	
            	if(mapContCmCheck.containsKey(campId) && mapContCmCheck.get(campId).contains(contId))
            		listCM.add(cm);
            }
            //
        }
    }
    
    public static void sendEmailBatch(Set<Id> setContCampEmail, List<CampaignMember> listCM){
    	
    	//30/10/2017:ABorsani:aggiunto
    	system.debug('$$$ setContCampEmail '+setContCampEmail);
    	
        //Invio email per contatti sulla campagna privacy email
        if(!setContCampEmail.isEmpty()){
        	
	        Batch_InvioPrivacy bp 	= new Batch_InvioPrivacy();
	        bp.listCampMemId 		= new List<Id>();
        	
			List<Id> listCampMemEmail = new List<Id>();
        		
        	for(CampaignMember cm: listCM){
        		
        		system.debug('$$$ cm.ContactId '+cm.ContactId+' - setContCampEmail '+setContCampEmail);
        		
        		if(setContCampEmail.contains(cm.ContactId))
        			bp.listCampMemId.add(cm.Id);
        		
        	}
        	
        	if(!bp.listCampMemId.isEmpty())
        		system.schedule('Privacy Contact'+System.currentTimeMillis(), Util_Scheduler.GetSchedExpression(dateTime.now().addSeconds(20)), 
					new Sched_BatchInvioPrivacy(bp));
        }
    	//
    }
    
    //13/11/2017:ABorsani:CRM-898: Doppio invio mail in caso di conversione lead-nominativo
	public static void avoidEmailPrivacySend(Contact con, CampaignMember cm, Set<Id> setContCampEmail){ 
	
		if(!con.Z_StopSendPrivacy__c){
	                    	
	    	setContCampEmail.add(con.Id);
	        cm.Z_InvioPrivacyBatch__c= true;
		}else
			//Identifica i membri campagna ai quali è già avvenuto in precedenza un invio della privacy email
			cm.Z_StopSendPrivacy__c = true;
		
	}
	
	//06/11/2017:ABorsani:aggiunto parametro emailCC per invio email anche per email del call center
	public static CampaignMember addMemberToCampaign(List<CampaignMember> listCM, Id campId, Id contId, String emailCC){
        
        CampaignMember cm = new CampaignMember(Campaignid 	= campId,
        										contactid 	= contId,
        										Z_Email__c 	= emailCC);
        listCM.add(cm);
        
        return cm;
    }
    
}