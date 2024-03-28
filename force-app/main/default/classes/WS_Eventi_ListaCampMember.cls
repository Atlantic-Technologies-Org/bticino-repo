/**
*   Autore:             Ramona Tocchella  
*   Data creazione:     03/04/2018
*   Descrizione:        WS creato per il recupero delle informazioni dei membri campagna durante gli eventi Bticino.
*                   	Oltre ai dati del membro campagna vengono restituite delle informazioni anche su Account e Contact
*   Valori in input:    IdMembroCampagna
*						Tipo: questo campo indica se si vuole ottenere come output l'elenco di tutti i nominativi oppure solo i dati di un
*						membro campagna. I valori che può assumere sono:
*						1 = lista membri campagna (ID dato in input deve essere un ID CAMPAGNA)
*						2 = dati di un singolo membro campagna (ID dato in input deve essere un ID CAMPAIGN MEMBER)
*	
*   Classe di Test:     Test_WS_Eventi_ListaCampMember
**/

global class WS_Eventi_ListaCampMember {
	
	webservice static List<MembriCampagna> SearchCM (List<String> RecId, String Tipo){
	 
	    List<MembriCampagna> listCM = new List<MembriCampagna>();
	    List<CampaignMember> campMember = new List<CampaignMember>();
	
	    System.debug ('*********RAMONA: RecID' + RecId);
	    System.debug ('*********RAMONA: Tipo' + Tipo);
		
		try{
		    	
			//Controllo che il dato passato in input non sia vuoto
			if(RecId==null || RecId.isEmpty() ){
				//Messaggio di errore perché non ha passato alcun parametro     
				MembriCampagna ag = new MembriCampagna();
				setError(ag,'-1','Nessun dato di input');
				listCM.add(ag);
			}else{
		      	//recupero le informazioni che mi servono
		       
		       Set<String> setCMId = new Set<String>();  
		       sObject sObj;
		          
		       for(String rec: RecId){
		       	System.debug ('*********RAMONA: for(String rec: RecId){');
		          Id tmpId;
		          try{
		            tmpId = (Id) rec;
		          }catch(Exception e){
		            MembriCampagna ag = new MembriCampagna();
		            setError(ag,'9','ID SF non valido');
		            listCM.add(ag);
		          }  
		          
		         sObj = tmpId.getSObjectType().newSObject(); 
		         
		         if(Tipo == '1'){
		         	System.debug ('*********RAMONA: if(Tipo == 1){');
		    			//verifico che sia un ID Campagin perché devo restituire l'elenco nominativi
		    			if(sObj instanceof Campaign) {
				              setCMId.add(tmpId);
				         	} 
				         else
				         {
				         	System.debug ('*********RAMONA: if(Tipo == 1)else');
				           //Tipo di dato non previsto
				           MembriCampagna ag = new MembriCampagna();
				           setError(ag,'9','ID SF non valido');
				           listCM.add(ag);    
				          }//else
				    }//if(Tipo == '1'){
				    else{
				    	//verifico che sia un ID CampaginMember perché devo restituire solo i dati di quel campaign member 
				    	System.debug ('*********RAMONA: if(Tipo == 2){');
						 if(sObj instanceof CampaignMember) {
		              		setCMId.add(tmpId);
				         } 
				         else
				         {
				           //Tipo di dato non previsto
				           System.debug ('*********RAMONA: if(Tipo == 2)else{');
				           MembriCampagna ag = new MembriCampagna();
				           setError(ag,'9','ID SF non valido');
				           listCM.add(ag);    
				          }
		
				    }//else di if(Tipo == '1')
		          
				}//for 
		                
				//recupero l'elenco dei membri campagna
				//25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_MacroArea__c per CRM-1073: nuova org vendita
		        //08/04/2019:Roberto per dati lead.
		        //List<CampaignMember> lCM = [select id, Z_EV_DataUltimoInvito__c, Z_EV_Origine__c,Status, Z_EV_NPart__c, Z_NumeroInviti__c, 
			    //      								Z_EV_InvitatoDa__c, ContactId,
			    //      								CampaignId, Contact.Z_ID_CONTATTO__C,Contact.Z_CONTATTABILITA__C, Contact.FIRSTNAME,Contact.LASTNAME,
			    //      								Contact.Z_RUOLO__C,Contact.EMAIL, Contact.Account.Id,
			    //      								Contact.Account.Z_MacroArea__c,//Contact.account.Z_REGION__C,
			    //      								Contact.account.Z_IDCLIENTE__C,Contact.account.Z_COLORE__C,Contact.account.NAME,
			    //      								Contact.account.BILLINGCITY,Contact.account.BILLINGSTATE,Contact.account.Z_MACROCAT__C,
			    //      								Contact.Account.OwnerID, Contact.Account.Owner.NAME, Contact.MobilePhone,
			    //      								Z_EV_InvitatoDa__r.Name
		        //                          	from CampaignMember
		        //      						where (Id in :setCMId) or (CampaignId in :setCMId)
		        //   						];
		           						
		         List<CampaignMember> lCM = [select id, Z_EV_DataUltimoInvito__c, Z_EV_Origine__c,Status, Z_EV_NPart__c, Z_NumeroInviti__c, 
			          								Z_EV_InvitatoDa__c, ContactId,
			          								CampaignId, Contact.Z_ID_CONTATTO__C,Contact.Z_CONTATTABILITA__C, Contact.FIRSTNAME,Contact.LASTNAME,
			          								Contact.Z_RUOLO__C,Contact.EMAIL, Contact.Account.Id,
			          								Contact.Account.Z_MacroArea__c,
			          								Contact.account.Z_IDCLIENTE__C,Contact.account.Z_COLORE__C,Contact.account.NAME,
			          								Contact.account.BILLINGCITY,Contact.account.BILLINGSTATE,Contact.account.Z_MACROCAT__C,
			          								Contact.Account.OwnerID, Contact.Account.Owner.NAME, Contact.MobilePhone,
			          								Z_EV_InvitatoDa__r.Name,
			          								Lead.Company,Lead.OwnerId,Lead.Name,Lead.id,Lead.FirstName,Lead.LastName,Lead.Z_Area__c,
			          								Lead.City, Lead.Address, Lead.State, Lead.Z_Colore__c, Lead.Z_Macrocategoria__c, Lead.Z_Ruolo__c,
			          								Lead.Email, Lead.MobilePhone
		                                  	from CampaignMember
		              						where (Id in :setCMId) or (CampaignId in :setCMId)
		           						];  						
		           								           						
		         System.debug ('*********RAMONA: lCM' + lCM);                                                       
		        populateCM( lCM, listCM );            
		  }//else if(listRecId==null ||
		
		} //try
		catch(Exception e){
		  
		  listCM.clear();
		  MembriCampagna ag = new MembriCampagna();
		  setError(ag,'-1','Errore '+e.getMessage());
		  listCM.add(ag);
		}
		 
		return listCM;

	}
  
   	static void populateCM( List<CampaignMember> lCM, List<MembriCampagna> listCM ){
  		for(CampaignMember ac: lCM)  { 
    
	        MembriCampagna ag = new MembriCampagna();
			
			//Contact con = ac.Contact;
			//Account cli = con.Account;
			//Lead    lea = ac.Lead;
			
			if (ac.ContactId == null) {
				Lead    lea = ac.Lead;
				// Il membro campagna è un Lead
				ag.ID_ACC			= lea.Id;
		    	//ag.TITOLARE_CLI		= lea.Owner.NAME;
		    	
		    	//25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_MacroArea__c per CRM-1073: nuova org vendita
			    ag.REGION			= lea.Z_Area__c;
			    ag.ASS_ATTIVITA		= '';
			    ag.COLORE			= lea.Z_Colore__c;
			    ag.RAG_SOC_ACC		= lea.NAME;
			    ag.LOCALITA_ACC		= lea.City;
			    ag.PROV_ACC			= lea.State;
			    ag.MACROCAT			= lea.Z_Macrocategoria__c;
			    
			    //DATI CONTATTO
			    ag.ID_CONT			= ac.LeadId;
			    ag.COD_CONT			= '';
			    ag.CONTATTABILITA	= '';
			    ag.NOME				= lea.FIRSTNAME;
			    ag.COGNOME			= lea.LASTNAME;
			    ag.RUOLO			= lea.Z_RUOLO__C;
			    ag.EMAIL			= lea.EMAIL;			//email FTC
			    ag.LINK_CONT		= 'test.salesforce.com/'+ac.LeadId;
			    ag.CELL				= lea.MobilePhone;
			    
			} else {
				// Il membro campagna è un Contatto
		        //DATI ACCOUNT
		        
		        Contact con = ac.Contact;
				Account cli = con.Account;
		        
		    	ag.ID_ACC			= cli.Id;
		    	ag.TITOLARE_CLI		= cli.Owner.NAME;
		    	
		    	//25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_MacroArea__c per CRM-1073: nuova org vendita
			    ag.REGION			= cli.Z_MacroArea__c;//ac.cli.Z_REGION__C;
			    //
			    ag.ASS_ATTIVITA		= '';
			    ag.COLORE			= cli.Z_COLORE__C;
			    ag.RAG_SOC_ACC		= cli.NAME;
			    ag.LOCALITA_ACC		= cli.BILLINGCITY;
			    ag.PROV_ACC			= cli.BILLINGSTATE;
			    ag.MACROCAT			= cli.Z_MACROCAT__C;
			    
			    //DATI CONTATTO
			    ag.ID_CONT			= ac.ContactId;
			    ag.COD_CONT			= con.Z_Id_Contatto__c;
			    ag.CONTATTABILITA	= con.Z_CONTATTABILITA__C ;
			    ag.NOME				= con.FIRSTNAME;
			    ag.COGNOME			= con.LASTNAME;
			    ag.RUOLO			= con.Z_RUOLO__C;
			    ag.EMAIL			= con.EMAIL;			//email FTC
			    ag.LINK_CONT		= 'test.salesforce.com/'+ac.ContactId;
			    ag.CELL				= con.MobilePhone;
			    
			   
			}
			
			 //DATI CAMPAIGN MEMBER
		    ag.ID_MEM_CAMP		= ac.Id;
		    ag.ORIGINE			= ac.Z_EV_Origine__c;
		    ag.STATO			= ac.Status;
		    ag.NPART			= ac.Z_EV_NPart__c;
		    ag.NINVITI			= ac.Z_NumeroInviti__c;
		    ag.ID_FTC_INVITO	= ac.Z_EV_InvitatoDa__c; //Id User che invita
		    ag.FTC_INVITO		= ac.Z_EV_InvitatoDa__r.Name; //nome e cognome dell'FTC che invita
		    ag.DATA_INVITO		= ac.Z_EV_DataUltimoInvito__c;
	    	ag.LINK_INVITO		= 'test.salesforce.com/'+ac.Id;
			
	        listCM.add(ag);
	   }
  	}

	static void setError(MembriCampagna ag, String code, String descr){
	    
		ag.Code_error = code;
	    ag.Desc_error = descr;
	}
  
  	global class MembriCampagna{

	    webservice String  Code_error;
	    webservice String  Desc_error;
	
	    //DATI ACCOUNT
	    webservice String ID_ACC;
	    webservice String TITOLARE_CLI;
	    webservice String REGION;
	    webservice String ASS_ATTIVITA;
	    webservice String COLORE; 
	    webservice String RAG_SOC_ACC;
	    webservice String LOCALITA_ACC;
	    webservice String PROV_ACC;
	    webservice String MACROCAT;
	    
	    //DATI CONTATTO
	    webservice String ID_CONT;
	    webservice String COD_CONT;
	    webservice String CONTATTABILITA;
	    webservice String NOME;
	    webservice String COGNOME;
	    webservice String RUOLO;
	    webservice String EMAIL;
	    webservice String LINK_CONT;
	    webservice String CELL;
	    
	    //DATI CAMPAIGN MEMBER
	    webservice String ID_MEM_CAMP;
	    webservice String ORIGINE;
	    webservice String STATO;
	    webservice String NPART;
	    webservice Decimal NINVITI;
	    webservice String FTC_INVITO;
	    webservice String ID_FTC_INVITO;
	    webservice DateTime   DATA_INVITO;
	    webservice String LINK_INVITO;
	    
  	}
  	
}