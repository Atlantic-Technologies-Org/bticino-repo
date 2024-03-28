/**
*	Autore:			Andrea Borsani
*	Data creazione: 27/11/2018
*	Descrizione:	Classe che contiene i metodi di utilità per i lead
*	Classi di test:	Test_Lead
**/
public class Util_Lead{
    
    //27/11/2018:ABorsani:aggiunto per - GDPR Parte I
    public static void createCmAndGetExistingCm(Map<Id, Lead> mapLead, List<CampaignMember> listCM){
    	
    	integer i = 0;
        
        Map<Id, Set<Id>> mapLeadCmCheck = new Map<Id, Set<Id>>();
        CampaignMember duplCM;
        Id campId, leaId;
        
        Set<Id> setCampIdDupl = new Set<Id>(),
        		setLeadIdDupl = new Set<Id>();
        		
       	//Inserimento membri campagna
        //insert listCM;
        for(Database.SaveResult sr: database.insert(listCM, false)){
        	
        	if(!sr.isSuccess()){
        	
        		duplCM	=	listCM[i];
        		leaId	=	duplCM.leadId;
        		
        		List<Database.Error> listErr = sr.getErrors();
        		if(listErr[0].getStatusCode()==StatusCode.DUPLICATE_VALUE){
        			
        			campId	=	duplCM.campaignId;
        			
        			setCampIdDupl.add(campId);
        			setLeadIdDupl.add(leaId);
        			
        			//Retrieve existing campaign member
        			if(!mapLeadCmCheck.containsKey(campId))
        				mapLeadCmCheck.put(campId, new Set<Id>{leaId});
        			else
        				mapLeadCmCheck.get(campId).add(leaId);
        			
        		}else
        			//Annullo operazione sul lead perché si è verificata un'eccezione
        			//che non riguarda il record duplicato in campagna
        			mapLead.get(leaId).addError(listErr[0].getMessage());
        	}
        	
        	i++;
        } //for
        
        if(!setCampIdDupl.isEmpty()){
        	
            //Recupero membri campagna esistenti a cui inviare la mail
            List<CampaignMember> listCMExist = [select id, CampaignId, LeadId
            									from CampaignMember
            									where campaignId in :setCampIdDupl and
            											leadId in :setLeadIdDupl];
            for(CampaignMember cm: listCMExist){
            	
            	campId 	= 	cm.campaignId;
            	leaId	=	cm.leadId;
            	
            	if(mapLeadCmCheck.containsKey(campId) && mapLeadCmCheck.get(campId).contains(leaId))
            		listCM.add(cm);
            }
            //
        }
    }
    //
    
    public static void sendEmailBatch(Set<Id> setLeadCampEmail, List<CampaignMember> listCM){
    	
    	system.debug('$$$ setLeadCampEmail '+setLeadCampEmail);
	        
        //Invio email per lead sulla campagna privacy email
        if(!setLeadCampEmail.isEmpty()){
        	 
	        Batch_InvioPrivacy bp 	= new Batch_InvioPrivacy();
	        bp.listCampMemId 		= new List<Id>();
        	
			List<Id> listCampMemEmail = new List<Id>();
        		
        	for(CampaignMember cm: listCM){
        		
        		system.debug('$$$ cm.LeadId '+cm.LeadId+' - setLeadCampEmail '+setLeadCampEmail);
        		
        		if(setLeadCampEmail.contains(cm.LeadId))
        			bp.listCampMemId.add(cm.Id);
        		
        	}
        	
        	if(!bp.listCampMemId.isEmpty())
        		system.schedule('Privacy Lead'+System.currentTimeMillis(), Util_Scheduler.GetSchedExpression(dateTime.now().addSeconds(20)), 
    					new Sched_BatchInvioPrivacy(bp));
        }
        
    }
    
    public static CampaignMember addMemberToCampaign(List<CampaignMember> listCM, Id campId,Id leaId, List<Lead> listLead, Date dt){
		
		system.debug('$$$ leaId '+leaId);
		
		//Generazione membro campagna
		
		CampaignMember cm = new CampaignMember(Campaignid = campId,
		        								leadId = leaId);
		
        listCM.add(cm);
        
        //Preparazione aggiornamento lead								
        listLead.add(new Lead(Id						= leaId,
        						Z_CampagnaPrincipale__c	= campId,
        						Z_Data_Campagna__c		= dt));
        						
        return cm;
    } 
    
}