/**
*	Autore:			Andrea Borsani
*	Data creazione: 29/11/2013
*	Descrizione:	Classe che contiene i metodi invocati dal trigger sui lead
*	Classi di test:	Test_Lead
*
**/
public class Lead_Class {

	//29/11/2013:ABorsani: metodo per la normalizzazione dei campi sul lead
	public static void NormalizzaCampi(List<Lead> listLead, Map<Id,Lead> mapOld){
		if(mapOld!=null){	//Aggiornamento record
			Lead tmpOld;
			
			for(Lead lea: listLead){
				
				tmpOld = mapOld.get(lea.Id);
				
				//Confronto i campi da normalizzare: forzo la normalizzazione 
				//se il campo normalizzato risulta vuoto
				
				if(lea.FirstName!=tmpOld.FirstName || lea.Z_Nome_Normalizzato__c==null)
					lea.Z_Nome_Normalizzato__c = Normalization.NormalizeName(lea.FirstName);
				
				if(lea.LastName!=tmpOld.LastName || lea.Z_Cognome_Normalizzato__c==null)
					lea.Z_Cognome_Normalizzato__c = Normalization.NormalizeName(lea.LastName);
					
				if(lea.Company!= tmpOld.Company || lea.Z_Company_Norm__c==null)
					lea.Z_Company_Norm__c = lea.Z_Nome_Normalizzato__c+lea.Z_Cognome_Normalizzato__c;
				
				if(lea.Phone!= tmpOld.Phone || lea.Z_Phone_Norm__c==null)
					lea.Z_Phone_Norm__c = Normalization.BasicNormalize(lea.phone);
                
                if(lea.MobilePhone!= tmpOld.MobilePhone || lea.Z_MobilePhone_Norm__c==null)
					lea.Z_MobilePhone_Norm__c = Normalization.BasicNormalize(lea.MobilePhone);
                
               	if(lea.Z_Telefono_Contatto__c!= tmpOld.Z_Telefono_Contatto__c || lea.Z_Telefono_CC_Norm__c==null)
					lea.Z_Telefono_CC_Norm__c = Normalization.BasicNormalize(lea.Z_Telefono_Contatto__c); 
                
				if(lea.Z_Cellulare_Contatto__c!= tmpOld.Z_Cellulare_Contatto__c || lea.Z_Cellulare_CC_Norm__c==null)
					lea.Z_Cellulare_CC_Norm__c = Normalization.BasicNormalize(lea.Z_Cellulare_Contatto__c);                
				
				if(lea.Street != tmpOld.Street || lea.Z_Street_Norm__c==null)
					lea.Z_Street_Norm__c = Normalization.NormalizeAddress(lea.street);
					
				if(lea.City != tmpOld.City || lea.Z_City_Norm__c==null)
					lea.Z_City_Norm__c = Normalization.BasicNormalize(lea.City);
			}
			
			
		}else{	//Inserimento record
			for(Lead lea: listLead){
				
				lea.Z_Nome_Normalizzato__c		= Normalization.NormalizeName(lea.FirstName);
				lea.Z_Cognome_Normalizzato__c 	= Normalization.NormalizeName(lea.LastName);
				
				lea.Z_Company_Norm__c		= lea.Z_Nome_Normalizzato__c+lea.Z_Cognome_Normalizzato__c;
				lea.Z_Phone_Norm__c			= Normalization.BasicNormalize(lea.Phone);
                lea.Z_MobilePhone_Norm__c	= Normalization.BasicNormalize(lea.MobilePhone);
                lea.Z_Telefono_CC_Norm__c	= Normalization.BasicNormalize(lea.Z_Telefono_Contatto__c);
                lea.Z_Cellulare_CC_Norm__c	= Normalization.BasicNormalize(lea.Z_Cellulare_Contatto__c);
				lea.Z_Street_Norm__c		= Normalization.NormalizeAddress(lea.Street);
				lea.Z_City_Norm__c 			= Normalization.BasicNormalize(lea.City);
			}
		}
		
	}
	
	//13/01/2014:ABorsani: aggiunto metodo per prevenire la cancellazione dei lead
	//						associati a utenti del portale 
	public static void checkPortalUser(Map<Id,Lead> mapOld){
		
		for(Z_PortalUser__c pu: [select id,Z_Lead__c 
								from Z_PortalUser__c 
								where Z_Lead__c in :mapOld.keySet() and
										Z_isEnabled__c = true])
			mapOld.get(pu.Z_Lead__c).addError('Lead associato ad un\'utenza portale');	
	}
	
	//20/02/2014:ABorsani: dopo la conversione del lead, verifica la presenza di portal user
	public static void checkLeadConversion(List<Lead> listLead, Map<Id,Lead> mapOld){
		
		Map<Id,Lead> mapLeadConv = new Map<Id,Lead>();
		
		for(Lead lea: listLead)		
			if(lea.IsConverted)
				mapLeadConv.put(lea.id,lea);
        
		//Trovati lead convertiti
		if(!mapLeadConv.isEmpty()){
			
			List<Z_PortalUser__c> listPU = new List<Z_PortalUser__c>();
			
			//Ricerco eventuali portal user affinché si aggiornano i campi
			for(Z_PortalUser__c pu: [select id, Z_Lead__c, Z_Contatto__c
									from Z_PortalUser__c
									where Z_Lead__c=:mapLeadConv.keySet()]){
				system.debug('$$$ mapLeadConv.get(pu.Z_Lead__c).ConvertedContactId '+mapLeadConv.get(pu.Z_Lead__c).ConvertedContactId+ ' pu.Z_Lead__c - '+pu.Z_Lead__c);
				listPU.add(new Z_PortalUser__c(	Id= pu.Id, 
												Z_Lead__c=null,
												Z_Contatto__c=mapLeadConv.get(pu.Z_Lead__c).ConvertedContactId));
				
			}
			
			if(!listPU.isEmpty())
				update listPU;
		}
		
	}
	
	//22/09/2014:Roberto:aggiunto metodo
	public static void ValorizzaCampi(List<Lead> listLead, Map<Id,Lead> mapOld){
		
		for(Lead ld:  listLead){
			
			// Forzo la Provincia in Maiuscolo
			ld.State = String.isNotBlank(ld.State)? ld.State.toUpperCase(): null;
		}
	}
	
	//10/10/2017:ABorsani:creato metodo per CRM-853 inviare la lettera della privacy anche in fase di creazione di un lead
	public static void PrivacyHandler(List<Lead> listLead, Map<Id, Lead> mapOld){
		
		List<CampaignMember> listCM = new List<CampaignMember>();
		
		Id mailCamp, cartCamp;
	    String msg=null;
	    
	    Campaign__c campCS 		= Campaign__c.getInstance();
	    Util_Campagna.PrivacyData pd = Util_Campagna.retrievePrivacyData(campCS);
		msg = pd.msg;
		mailCamp = pd.mailCamp;
		cartCamp = pd.cartCamp;
	
		system.debug('$$$ mailCamp '+mailCamp+' - cartCamp '+cartCamp);
	
	    if(msg!=null){
	    	
	        msg +='\n\nDi conseguenza, i seguenti '+sObjectType.Lead.getLabelPlural() +' non risultano associati sulle campagne:\n';
	        
	        for(Lead lea: listLead)
	            msg += '['+lea.Id+']\n\n';
	        
	        Util_Campagna.sendEmailErrorPrivacy(campCS, msg);
	       	
	        
	    }else{   //Entrambe le campagne esistono
	        
	        //Estrazione mansioni da escludere dalla campagna privacy
	        Set<String> setNomeMansContEscluse = new Set<String>();
	        if(String.isNotBlank(campCS.MansConExcluded__c)){
	        	
	            for(String mans: campCS.MansConExcluded__c.split(','))
	                setNomeMansContEscluse.add(mans.trim().toLowerCase());                       
	                
	        } //if(campCS.MansConExcluded__c!=null && campCS.MansConExcluded__c!='')
	        
	        Date dtToday = Date.today();
	        
	        List<Lead> listLeaUpd = new List<Lead>();
	        Id tmpCampId;
	        
	        Set<Id> setLeadCampEmail = new Set<Id>();
	        String tmpRuolo, tmpEmail;
	        boolean isPaperCampEmailCC, isPaperCampEmailFTC;
	        
	        //27/11/2018:ABorsani: aggiunto per GDPR - Parte I
        	boolean isInsert = (mapOld==null);
        	
        	Set<String> setNazGdpr = new Set<String>(Util_Nazione.listCountryGdpr);
        	//
	        
	        String country;
	        
	        //Scorro i contatti per determinare il loro account a cui sono associati
	        for(Lead lea: listLead){
	        	
	        	tmpRuolo	= (String.isNotBlank(lea.Z_Ruolo__c)? lea.Z_Ruolo__c.toLowerCase():'');
	        	country		= Util_Nazione.formatNazione(lea.country);
	        	
				//Esclusione lead con mansioni specifiche
				//11/12/2018:ABorsani: esclusione macrocategorie per GDPR - Parte I
	            if(!setNomeMansContEscluse.contains(tmpRuolo) && setNazGdpr.contains(country) &&
	            	lea.Z_Macrocategoria__c!=Cost.Macrocat_AGE && lea.Z_Macrocategoria__c!=Cost.MACROCAT_CAT
	            	){
	            	
	            	//27/11/2018:ABorsani:aggiunta per GDPR Parte I
	            	if((isInsert || (lea.Email!=mapOld.get(lea.Id).Email))){
	            	//
	            	
		            	//Si controlla nell'ordine l'email del call center quindi quella del FTC
		            	//27/11/2018:ABorsani: email CC non più necessaria - GDPR Parte I
		            	//isPaperCampEmailCC 	= Util_Campagna.isEmailPaperCamp(lea.Z_Email__c);
		            	isPaperCampEmailFTC = Util_Campagna.isEmailPaperCamp(lea.Email);
		            	
		            	//27/11/2018:ABorsani:sostituita per GDPR Parte I
		            	//tmpCampId = (isPaperCampEmailCC && isPaperCampEmailFTC)?
		            	tmpCampId = (isPaperCampEmailFTC)?
		            	//
		            					cartCamp:
		            					mailCamp;
		            	
	            		//Il lead sarà associato alla campagna cartacea o email
	            		CampaignMember cm = Util_Lead.addMemberToCampaign(listCM, tmpCampId, lea.Id, listLeaUpd, dtToday);
	            		
	            		//Valorizzazione email call center sul membro campagna se presente email CC sul lead
	            		//27/11/2018:ABorsani:commentata per GDPR Parte I
	            		//cm.Z_Email__c = (!isPaperCampEmailCC && isPaperCampEmailFTC?lea.Z_Email__c: null);
	            		//
	            		
	            		if(tmpCampId==mailCamp){
	            			
		            		setLeadCampEmail.add(lea.Id);
			        		cm.Z_InvioPrivacyBatch__c= true;
	            		}
	            	}
	            }
	        } //for(Lead lea: listLead)
	        
	        update listLeaUpd;
	        
	        Map<Id, Lead> mapLead = new Map<Id, Lead>(listLead);
	        
	        //27/11/2018:ABorsani:sostituita per GDPR Parte I
	        //insert listCM;
	        Util_Lead.createCmAndGetExistingCm(mapLead, listCM);
	        //
	        
	        Util_Lead.sendEmailBatch(setLeadCampEmail, listCM);
	        
	    } //else di if(msg!=null)
	    
	}
	
}