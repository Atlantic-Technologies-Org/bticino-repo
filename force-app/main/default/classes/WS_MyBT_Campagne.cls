/*
    Autore      = R. Tocchella
    Descrizione = Campagne
    Input       = Mode (1= Promozioni; 2=Corsi di formazione; 3=Download SW), IdUtente
    Output      = elenco delle campagne in base alle caratteristiche date in input
    
    Classe di test: Test_WS_MyBT_Campagne
*/
global class WS_MyBT_Campagne {
 //global class AnagRequest
 global class CampagneRequest
    {
        webservice Integer mode;
        webservice String  IdContact;        

        public CampagneRequest(Integer mode, String IdContact)
        {
            this.mode = mode;
            
            if(IdContact != null)
            	this.IdContact = IdContact;
        }
    }
  
  
    
    webservice static Response Campagne (CampagneRequest MyBTCamp)
    {
        List<Campagne> cr = new List<Campagne>();
        Error err=null;
        
        Set<String> setConId = new Set<String>();
        Set<String> setLeaId = new Set<String>(); 
        Set<Id> setId = new Set<Id>(); 
          
            
        try{
            // Verifico i Paramentri in Input  
            if( MyBTCamp.IdContact <> null && MyBTCamp.mode <> null ) {
                // Parametri di input valorizzati
            
                //Verifico se id che viene passato é un  id di un contatto o no
                Id tmpId; 
                sObject sObj;
                tmpId = (Id) MyBTCamp.IdContact;      
                sObj = tmpId.getSObjectType().newSObject();    
                if(sObj instanceof Contact || sObj instanceof Lead ) {
                    
                    //Verifico che il valore che è stato passato del mode sia uno di quelli ammessi
                    if ( MyBTCamp.mode == 1 || MyBTCamp.mode == 2 || MyBTCamp.mode == 3) {     
                        // Verifica se IdContact é un ID SF e se é un ID Contatto o Prospect
                        checkIdSF(MyBTCamp.IdContact, err, setConId, setLeaId ) ;
                                                
                        if (!setConId.IsEmpty()) {
                            // Verifico che il Contatto sia Attivo
                            List<Contact> listCont = [ Select c.Z_Stato_Nominativo__c , Account.Z_MacroArea__c, Account.Z_MacroCat__c,
                            								Account.BillingState
                            							From Contact c 
                            							where id = :string.valueOf(MyBTCamp.IdContact)];
                            if( !listCont.isEmpty()) {
                                // Verifico se il cliente é Attivo
                                for(Contact con: listCont ){
                                    if (con.Z_Stato_Nominativo__c == cost.cliAttivo ){
                                        
                                        List<CampaignMember> lcm = new List<CampaignMember>();
                                        List<Campaign> lc = new List<Campaign>();
                                        
                                        
                                        if (MyBTCamp.mode == 1 ) {
                                            /*  Se il mode di chiamata = 1 allora cerco le campagne di tipo PROMOZIONE
                                                Tipo Campagna = 'Promozione' 
                                                Attiva = true
                                                Stato = Chiusa
                                               	Tipo target = Tutti
												Tipo target = Criteri and
															Macrocategoria is not null  = a quella dell’utente
															Region	is not null = a quella dell’utente
															Provincia Target is not null = a quella dell’utente

												Tipo target = Elenco Fisso - Deve essere un membro campagna della promo
                                                
                                            */
                                            //******************************************************
                                            //Recupero tutte le promozioni Con tipo Target = 'Tutti'
                                            //******************************************************
                                            
                                            integer a = 0;
                                            
                                            lc = [Select  StartDate, EndDate, Description,
                                            			  Z_CF_DataFineIscr__c, Z_CF_DataInizioIscri__c,
                                            			  Id, Name,
                                            			  Z_CF_Corso_Online__c,
                                            			  Z_CF_Corso_Aperto__c, Status, Z_TargetTipo__c,
                                            			  Z_TargetMacrocategoria__c,
                                            			  Z_CF_Provincia__c, Z_CF_Area__c
                                                      From Campaign 
                                                     where Type = 'Promozione'
                                                       and Status <> 'Chiusa'
                                                       //and Contactid = :MyBTCamp.IdContact
                                                       and IsActive = true
                                                       and Z_TargetTipo__c = 'Tutti'                                                                         
                                                       ];  
                                                          
                                              if( !lc.isEmpty())
                                        		{
		                                            a = lc.size();
		                                            // Inserisco le promo aperte a tutti
		                                            populateCamp( lcm, lc, cr, MyBTCamp,setId );
		                                            
		                                            err =new Error(0,'Codice Valido - Trovati n.' + string.valueOf(a) + ' corsi');
		                                            
                                        		}else {
                                            				// Errore Nessun corso per l'utente selezionato
                                            				err =new Error(12,'Risposta Vuota - TargetTipo = Tutti');    
                                        		}
                                        		
                                        	//******************************************************	         
                                            //Recupero tutte le promozioni Con tipo Target = 'Criteri'
                                            //******************************************************
                                            

                                            //Estraggo tutte le campagne che hanno Region o Provincia come criterio
                                            
                                            //valorizzo acc con i dati dell'account
                                            Account acc = listCont[0].Account;
                                            
                                            lc = [Select StartDate, EndDate, Description,
                                            			  Z_CF_DataFineIscr__c, Z_CF_DataInizioIscri__c,
                                            			  Id, Name, 
                                            			  Z_CF_Corso_Online__c,
                                            			  Z_CF_Corso_Aperto__c, Status, Z_TargetTipo__c,
                                            			  Z_TargetMacrocategoria__c, Z_TargetArea__c, Z_TargetProvincia__c,
                                            			  Z_CF_Provincia__c, Z_CF_Area__c
                                                      From Campaign
                                                     where Type = 'Promozione'
                                                       and Status <> 'Chiusa'
                                                       and IsActive = true
                                                       and Z_TargetTipo__c = 'Criteri'
                                                       and ( (Z_TargetProvincia__c = :acc.BillingState and Z_TargetProvincia__c != null)
                                                       // 12/06/18, EScudo: changed Region with MacroArea and Z_TargetRegion__c with Z_TargetArea__c
                                                       		//or (Z_TargetRegion__c = :acc.Z_Region__c and Z_TargetRegion__c !=null)
                                                          or (Z_TargetArea__c = :acc.Z_MacroArea__c and Z_TargetArea__c !=null)
                                                       		or (Z_TargetMacrocategoria__c = :acc.Z_MacroCat__c and Z_TargetMacrocategoria__c != null)
                                                       		)
                                                       ];    
                                                       
                                                                                                     
                                              if( !lc.isEmpty())
                                        		{
		                                            
		                                            List<Campaign> listCrit = new List<Campaign>();
		                                            
		                                            for(Campaign ct: lc ){  
		                                            
		                                            /* test IF
		                                            	Se MacroCatCampagna = MacrocatAccount e RegionCampagna = null ---> la prendo
		                                            	Se MacrocatCampagna = MacrocatAccount e RegionCampagna = RegionAccount e (ProvCamp = null o Prov Account = ProvCamp) ---> la prando 
		                                                Se MacrocatCampagna = null 			  e RegionCampagna = RegionAccount e (ProvCamp = null o Prov Account = ProvCamp) ---> la prando 
		                                            
		                                            */
                                                // 12/06/18, EScudo: changed Region with Area and Z_TargetRegion__c with Z_TargetArea__c
		                                            //	if ((ct.Z_TargetMacrocategoria__c == acc.Z_MacroCat__c && ct.Z_TargetRegion__c == null )
                                                  if ((ct.Z_TargetMacrocategoria__c == acc.Z_MacroCat__c && ct.Z_TargetArea__c == null )  
		                                            		//	|| ( ct.Z_TargetMacrocategoria__c == acc.Z_MacroCat__c && ct.Z_TargetRegion__c == acc.Z_Region__c
                                                    || ( ct.Z_TargetMacrocategoria__c == acc.Z_MacroCat__c && ct.Z_TargetArea__c == acc.Z_MacroArea__c
		                                            				&& (ct.Z_TargetProvincia__c == null || ct.Z_TargetProvincia__c == acc.BillingState) ||
		                                            		//(ct.Z_TargetMacrocategoria__c == null && ct.Z_TargetRegion__c == acc.Z_Region__c &&
                                                    (ct.Z_TargetMacrocategoria__c == null && ct.Z_TargetArea__c == acc.Z_MacroArea__c &&
		                                            		 ( ct.Z_TargetProvincia__c == null || ct.Z_TargetProvincia__c == acc.BillingState) )))
		                                            	{
															listCrit.add(ct);
		                                            	}

		                                            }
		                                            
		                                            
		                                            integer b = listCrit.size();
		                                            a = a + b;
		                                            // Inserisco le promo aperte a tutti
		                                            populateCamp( lcm, listCrit, cr, MyBTCamp, setId );
		                                            
		                                            err =new Error(0,'Codice Valido - Trovati n.' + string.valueOf(a) + ' corsi') ;
                                        		}  
                                        		else {
                                            				// Errore Nessun corso per l'utente selezionato
                                            				err =new Error(12,'Risposta Vuota - TargetTipo = Criteri');    
                                        		}              
                                            
                                            //*************************************************************
                                            //Recupero tutte le promozioni Con tipo Target = 'Elenco Fisso'
                                            //*************************************************************
                                            
                                            lcm = [Select Status, Contactid, Z_SW_DataDownload__c, Z_SW_Versione__c,
                                            			  Campaign.StartDate, Campaign.EndDate, Campaign.Description,
                                            			  Campaign.Z_CF_DataFineIscr__c, Campaign.Z_CF_DataInizioIscri__c,
                                            			  CampaignId, Campaign.Name, 
                                            			  Campaign.Z_CF_Corso_Online__c, 
                                            			  Campaign.Z_CF_Corso_Aperto__c, Z_SW_TienimiAgg__c,
                                            			  Campaign.Z_CF_Provincia__c, Campaign.Z_CF_Area__c
                                                      From CampaignMember  
                                                     where Campaign.Type = 'Promozione'
                                                       and Contactid = :MyBTCamp.IdContact
                                                       and Campaign.Status <> 'Chiusa'
                                                       and Campaign.IsActive = true
                                                       and Campaign.Z_TargetTipo__c = 'Elenco Fisso'                                          
                                                       ];     
                                                       
                                              if( !lcm.isEmpty())
                                        		{
		                                            integer c = lcm.size();
		                                            a = a + c;
		                                            // Inserisco le promo aperte a tutti
		                                            populateCamp( lcm, lc, cr, MyBTCamp, setId );
		                                            
		                                            err =new Error(0,'Codice Valido - Trovati n.' + string.valueOf(a) + ' corsi') ;
                                        		}  
                                        		else {
                                            				// Errore Nessun corso per l'utente selezionato
                                            				err =new Error(12,'Risposta Vuota - TargetTipo = Elenco Fisso');    
                                        		}              
                                            
                                        } 
                                        if (MyBTCamp.mode == 2 ) {
                                            /*  Se il mode di chiamata = 2 allora cerco le campagne di tipo CORSO DI FORMAZIONE
                                                Tipo Campagna = 'Corso di Formazione' 
			    								Stato Campagna = 'Pianificato' o 'Completo'
			    								Data fine iscrizione >= della data odierna
			    								Corso aperto = true
			    								??? Corso aperto = false and Macrocategoria = Macrocategoria utente
			    								
			    								
                                            */
                                            lcm = [Select Status, Contactid, Z_SW_DataDownload__c, Z_SW_Versione__c,
                                            			  Campaign.StartDate, Campaign.EndDate, Campaign.Description,
                                            			  Campaign.Z_CF_DataFineIscr__c, Campaign.Z_CF_DataInizioIscri__c,
                                            			  CampaignId, Campaign.Name, 
                                            			  Campaign.Z_CF_Corso_Online__c, 
                                            			  Campaign.Z_CF_Corso_Aperto__c, Z_SW_TienimiAgg__c, 
                                            			  Campaign.Z_CF_Provincia__c, Campaign.Z_CF_Area__c
                                                      From CampaignMember  
                                                     where Campaign.Type = 'Corso di Formazione'
                                                       and Contactid = :MyBTCamp.IdContact
                                                       and ( Campaign.Status = 'Pianificato' OR Campaign.Status = 'Completo')
                                                       and Campaign.Z_CF_Corso_Aperto__c = true
                                                       ]; 
                                                       
                                                        if( !lcm.isEmpty())
				                                        {
				                                            integer a = lcm.size();
				                                            // Corsi Trovati compilo la risposta 
				                                            populateCamp( lcm, lc, cr, MyBTCamp, setId );
				                                            
				                                            err =new Error(0,'Codice Valido - Trovati n.' + string.valueOf(a) + ' corsi');
				                                        
				                                        } else {
				                                            // Errore Nessun corso per l'utente selezionato
				                                            err =new Error(12,'Risposta Vuota');    
				                                        }
                                            
                                        } // if (MyBTCamp.mode == 2 )
                                        
										if (MyBTCamp.mode == 3 ) {
                                            /*  Se il mode di chiamata = 3 allora cerco cerco le campagne di tipo SOFTWARE
                                                Tipo Campagna = 'Software' 
                                            */
                                         lcm = [Select Status, Contactid, Z_SW_DataDownload__c, Z_SW_Versione__c,
                                        			  Campaign.StartDate, Campaign.EndDate, Campaign.Description,
                                        			  Campaign.Z_CF_DataFineIscr__c, Campaign.Z_CF_DataInizioIscri__c,
                                        			  CampaignId, Campaign.Name, 
                                        			  Campaign.Z_CF_Corso_Online__c,
                                        			  Campaign.Z_CF_Corso_Aperto__c, Z_SW_TienimiAgg__c,
                                        			  Campaign.Z_CF_Provincia__c, Campaign.Z_CF_Area__c
                                                  From CampaignMember  
                                                 where Campaign.Type = 'Software'
                                                   and Contactid = :MyBTCamp.IdContact];
		                                     if( !lcm.isEmpty())
		                                        {
		                                            integer a = lcm.size();
		                                            // Corsi Trovati compilo la risposta 
		                                            populateCamp( lcm, lc, cr, MyBTCamp, setId );
		                                            
		                                            err =new Error(0,'Codice Valido - Trovati n.' + string.valueOf(a) + ' corsi');
		                                        
		                                        } else {
		                                            // Errore Nessun corso per l'utente selezionato
		                                            err =new Error(12,'Risposta Vuota');    
		                                        }
                                        
                                        } // if (MyBTCamp.mode == 3 )
                                        
                                        //Fine Controllo Mode di chiamata
                                        
                                       
                                    } else {
                                        // Errore Contatto non attivo  
                                        err = new Error(6,'CLIENTE  NON ATTIVO');
                                    } // Endif Controllo Contatto Attivo
                                } //Chiusura For sui Contatti
                            } //if (!setConId.IsEmpty())
                        } else {
                        	
                        	//*******************************
                        	//
                        	//	LEAD
                        	//
                        	//*******************************
                        	
                            if (!setLeaId.IsEmpty()) {
                                List<Lead> listLead = [Select id, Z_Area__c, Z_Macrocategoria__c, State
                                						  From Lead  
                                						  where id = :string.valueOf(MyBTCamp.IdContact)];
                                if( !listLead.isEmpty()) {
                                    // Verifico se il cliente é Attivo
                                    for(Lead ld: listLead ){
                                    	
                                        List<CampaignMember> lcm = new List<CampaignMember>();
                                        List<Campaign> lc = new List<Campaign>();
                                        
		                                 if (MyBTCamp.mode == 1 ) {
		                                           /*  Se il mode di chiamata = 1 allora cerco le campagne di tipo PROMOZIONE
                                                Tipo Campagna = 'Promozione' 
                                                Attiva = true
                                                Stato = Chiusa
                                               	Tipo target = Tutti
												Tipo target = Criteri and
															Macrocategoria is not null  = a quella dell’utente
															Region	is not null = a quella dell’utente
															Provincia Target is not null = a quella dell’utente

												Tipo target = Elenco Fisso - Deve essere un membro campagna della promo
                                                
                                            */
                                             //******************************************************
                                            //Recupero tutte le promozioni Con tipo Target = 'Tutti'
                                            //******************************************************
                                            
                                            integer a = 0;
                                            
                                            lc = [Select  StartDate, EndDate, Description,
                                            			  Z_CF_DataFineIscr__c, Z_CF_DataInizioIscri__c,
                                            			  Id, Name, 
                                            			  Z_CF_Corso_Online__c,
                                            			  Z_CF_Corso_Aperto__c, Status, Z_TargetTipo__c,
                                            			  Z_TargetMacrocategoria__c,
                                            			  Z_CF_Provincia__c, Z_CF_Area__c
                                                      From Campaign 
                                                     where Type = 'Promozione'
                                                       and Status <> 'Chiusa'
                                                       and IsActive = true
                                                       and Z_TargetTipo__c = 'Tutti'                                                                         
                                                       ];  
                                                          
                                              if( !lc.isEmpty())
                                        		{
		                                            a = lc.size();
		                                            // Inserisco le promo aperte a tutti
		                                            populateCamp( lcm, lc, cr, MyBTCamp,setId );
		                                            
		                                            err =new Error(0,'Codice Valido - Trovati n.' + string.valueOf(a) + ' corsi');
		                                            
                                        		}else {
                                            				// Errore Nessun corso per l'utente selezionato
                                            				err =new Error(12,'Risposta Vuota - TargetTipo = Tutti');    
                                        		}
                                        	
                                        	//******************************************************	         
                                            //Recupero tutte le promozioni Con tipo Target = 'Criteri'
                                            //******************************************************
                                                                                        
											Lead lld = listLead[0];
											
                                            lc = [Select StartDate, EndDate, Description,
                                            			  Z_CF_DataFineIscr__c, Z_CF_DataInizioIscri__c,
                                            			  Id, Name, 
                                            			  Z_CF_Corso_Online__c,
                                            			  Z_CF_Corso_Aperto__c, Status, Z_TargetTipo__c,
                                            			  Z_TargetMacrocategoria__c, Z_TargetArea__c, Z_TargetProvincia__c,
                                            			  Z_CF_Provincia__c, Z_CF_Area__c
                                                      From Campaign
                                                     where Type = 'Promozione'
                                                       and Status <> 'Chiusa'
                                                       and IsActive = true
                                                       and Z_TargetTipo__c = 'Criteri'
                                                       and ( (Z_TargetProvincia__c = :lld.State and Z_TargetProvincia__c != null)
                                                          // 12/06/18, EScudo: changed Region with Area and Z_TargetRegion__c with Z_TargetArea__c
                                                       		or (Z_TargetArea__c = :lld.Z_Area__c and Z_TargetArea__c !=null)
                                                       		or (Z_TargetMacrocategoria__c = :lld.Z_Macrocategoria__c and Z_TargetMacrocategoria__c != null)
                                                       		)
                                                       ];    
                                                       
                                                                                                     
                                              if( !lc.isEmpty())
                                        		{
		                                            
		                                            List<Campaign> listCrit = new List<Campaign>();
		                                            
		                                            for(Campaign ct: lc ){  
		                                              // 12/06/18, EScudo: changed Region with Area and Z_TargetRegion__c with Z_TargetArea__c
		                                            	//if ((ct.Z_TargetMacrocategoria__c == lld.Z_Macrocategoria__c && ct.Z_TargetRegion__c == null )
                                                  if ((ct.Z_TargetMacrocategoria__c == lld.Z_Macrocategoria__c && ct.Z_TargetArea__c == null )    
		                                            			//|| ( ct.Z_TargetMacrocategoria__c == lld.Z_Macrocategoria__c && ct.Z_TargetRegion__c == lld.Z_Region__c
                                                      || ( ct.Z_TargetMacrocategoria__c == lld.Z_Macrocategoria__c && ct.Z_TargetArea__c == lld.Z_Area__c
		                                            			&& (ct.Z_TargetProvincia__c == null || ct.Z_TargetProvincia__c == lld.State) ||
		                                            		//(ct.Z_TargetMacrocategoria__c == null && ct.Z_TargetRegion__c == lld.Z_Region__c &&
                                                      (ct.Z_TargetMacrocategoria__c == null && ct.Z_TargetArea__c == lld.Z_Area__c &&
		                                            		 ( ct.Z_TargetProvincia__c == null || ct.Z_TargetProvincia__c == lld.State) )))
		                                            	{
															listCrit.add(ct);
		                                            	}

		                                            }
		                                            
		                                            
		                                            integer b = listCrit.size();
		                                            a = a + b;
		                                            // Inserisco le promo aperte a tutti
		                                            populateCamp( lcm, listCrit, cr, MyBTCamp, setId );
		                                            
		                                            err =new Error(0,'Codice Valido - Trovati n.' + string.valueOf(a) + ' corsi') ;
                                        		}  
                                        		else {
                                            				// Errore Nessun corso per l'utente selezionato
                                            				err =new Error(12,'Risposta Vuota - TargetTipo = Criteri');    
                                        		}              
                                        		
                                        	//*************************************************************
                                            //Recupero tutte le promozioni Con tipo Target = 'Elenco Fisso'
                                            //*************************************************************
                                            
                                            lcm = [Select Status, Contactid, Z_SW_DataDownload__c, Z_SW_Versione__c,
                                            			  Campaign.StartDate, Campaign.EndDate, Campaign.Description,
                                            			  Campaign.Z_CF_DataFineIscr__c, Campaign.Z_CF_DataInizioIscri__c,
                                            			  CampaignId, Campaign.Name, 
                                            			  Campaign.Z_CF_Corso_Online__c, 
                                            			  Campaign.Z_CF_Corso_Aperto__c, Z_SW_TienimiAgg__c,
                                            			  Campaign.Z_CF_Provincia__c, Campaign.Z_CF_Area__c
                                                      From CampaignMember  
                                                     where Campaign.Type = 'Promozione'
                                                     	// Modifica Roberto 24/01/2018
                                                        // and Contactid = :MyBTCamp.IdContact
                                                       and Leadid = :MyBTCamp.IdContact
                                                       and Campaign.Status <> 'Chiusa'
                                                       and Campaign.IsActive = true
                                                       and Campaign.Z_TargetTipo__c = 'Elenco Fisso'                                          
                                                       ];     
                                                       
                                              if( !lcm.isEmpty())
                                        		{
		                                            integer c = lcm.size();
		                                            a = a + c;
		                                            // Inserisco le promo aperte a tutti
		                                            populateCamp( lcm, lc, cr, MyBTCamp, setId );
		                                            
		                                            err =new Error(0,'Codice Valido - Trovati n.' + string.valueOf(a) + ' corsi') ;
                                        		}  
                                        		else {
                                            				// Errore Nessun corso per l'utente selezionato
                                            				err =new Error(12,'Risposta Vuota - TargetTipo = Elenco Fisso');    
                                        		}              
                                            
                                            
                                        } 
                                        if (MyBTCamp.mode == 2 ) {
                                            /*  Se il mode di chiamata = 2 allora cerco le campagne di tipo CORSO DI FORMAZIONE
                                                Tipo Campagna = 'Corso di Formazione' 
			    								Stato Campagna = 'Pianificato' o 'Completo'
			    								
                                            */
                                            lcm = [Select Status, LeadId, Z_SW_DataDownload__c,Z_SW_Versione__c,
                                            			  Campaign.StartDate, Campaign.EndDate, Campaign.Description,
                                            			  Campaign.Z_CF_DataFineIscr__c, Campaign.Z_CF_DataInizioIscri__c,
                                            			  CampaignId, Campaign.Name, 
                                            			  Campaign.Z_CF_Corso_Online__c,
                                            			  Campaign.Z_CF_Corso_Aperto__c, Z_SW_TienimiAgg__c,
                                            			  Campaign.Z_CF_Provincia__c, Campaign.Z_CF_Area__c
                                                      From CampaignMember  
                                                     where Campaign.Type = 'Corso di Formazione'
                                                       and Lead.Id = :MyBTCamp.IdContact
                                                       and ( Campaign.Status = 'Pianificato' OR Campaign.Status = 'Completo')
                                                       and Campaign.Z_CF_DataFineIscr__c >= today
                                                       and Campaign.Z_CF_Corso_Aperto__c = true
                                                       
                                                       ]; 
                                            
                                        } 
                                        if (MyBTCamp.mode == 3 ) {
                                            /*  Se il mode di chiamata = 3 allora cerco cerco le campagne di tipo SOFTWARE
                                                Tipo Campagna = 'Software' 
                                            */
                                             lcm = [Select Status, LeadId, Z_SW_DataDownload__c, Z_SW_Versione__c,
                                            			  Campaign.StartDate, Campaign.EndDate, Campaign.Description,
                                            			  Campaign.Z_CF_DataFineIscr__c, Campaign.Z_CF_DataInizioIscri__c,
                                            			  CampaignId, Campaign.Name,                                             			 
                                            			  Campaign.Z_CF_Corso_Online__c,
                                            			  Campaign.Z_CF_Corso_Aperto__c, Z_SW_TienimiAgg__c,
                                            			  Campaign.Z_CF_Provincia__c, Campaign.Z_CF_Area__c
                                                      From CampaignMember  
                                                     where Campaign.Type = 'Software'
                                                       and Lead.Id = :MyBTCamp.IdContact
                                                       ];
                                        } // else
                                        
                                        //Fine Controllo Mode di chiamata
                                        
                                        if( !lcm.isEmpty())
                                        {
                                            integer a = lcm.size();
                                            // Corsi Trovati compilo la risposta 
                                            populateCamp( lcm, lc, cr, MyBTCamp, setId );
                                            
                                            err =new Error(0,'Codice Valido - Trovati n.' + string.valueOf(a) + ' corsi');
                                            
                                        } else {
                                            // Errore Nessun corso per l'utente selezionato
                                            err =new Error(12,'Risposta Vuota');    
                                        }// else
                                        
                                    } //Chiusura For sui Contatti
                                } //if (!listLead.IsEmpty())
                            } //if (!setLeaId.IsEmpty())
                        } //if( !listCont.isEmpty())
                    } else {
                        // Errore il Parametro Mode non è del valore che ci si aspetta
                        err = new Error(11,'Il Parametro mode non valido. Il valore passato è: ' + string.valueOf(MyBTCamp.mode));
                    } //if ( BTAcr.mode == 1 || BTAcr.mode == 2 )
                        
                } else {
                    // Errore Id Passato non è un ID Contatto o un id Lead
                    err = new Error(9,'ID SF non valido');  
                } // endif Verifica ID Contatto
            } 
            else {  
                //Codice Cliente Nullo - Impossibile Continuare
                err = new Error(8, 'Dati Obbligatori');
            }  // Endif Controllo parametri input
            
            } catch(Exception e)
            {
                err= new Error(-1,Cost.WS_Error_DB+' '+e);
            }
        
            return new Response(err,cr);
    }
    
    // Verifico che tipo di ID viene passato, Contatto o Prospect
    static void checkIdSF ( string idrec, Error err, Set<String> setConId, Set<String> setLeaId) {
        sObject sObj;
        Id tmpId;
                    
        try{
            
            tmpId = (Id) idrec;
            sObj = tmpId.getSObjectType().newSObject();
                        
            if(sObj instanceof Contact) //L'id fa riferimento ad un contatto
                setConId.add(tmpId);
            else
                if(sObj instanceof Lead)    //L'id fa riferimento ad un lead
                    setLeaId.add(tmpId);
                else
                    //Tipo di dato non previsto
                    err = new Error(10,'ID SF Diverso da Contatto o Prospect');
        }catch(Exception e){
            err = new Error(9,'ID SF non valido');      
        }
    }
    
    global class Response
    {
        webservice Error err;
        webservice List<Campagne> Contactid;
        
        public Response(Error err, List<Campagne> Contactid)
        {
            this.err= err;
            this.Contactid= Contactid;
            
        }
    }

    global class Error{
        
        webservice String Code;
        webservice String description;
        
        public Error(integer code, String description)
        {
            this.code= String.valueOf(code);
            this.description= description;
        }
    }
    
    global class Campagne{
        
        webservice String code;
        webservice String description;
        
        webservice String	StatoMember;
        webservice String	IdContLead;
        webservice Date		DataDownloadSW;
        webservice String	VersioneSW;
        webservice Date		DataInizio;
        webservice Date		DataFine;
        webservice String	NomeCampagna;
        webservice Date		DataFineIscr;
        webservice Date		DataInizioIscr;
        webservice String	CampaignId;
        // Modifica Roberto 28/7/2016 modificata da Boolean a String il CorsoOnline
        //webservice String	CorsoOnline;
        webservice Boolean	CorsoOnline;
        webservice Boolean	CorsoAperto;
        webservice Boolean	TienimiAgg;
        webservice String   ProvinciaCorso;
        webservice String   AreaCorso;
        
    }
     
 static void populateCamp( List<CampaignMember> lcm, List<Campaign> lc,  List<Campagne> listCamp, CampagneRequest MyBTCamp, Set<Id> setId ){  
 	
 	if (!lcm.IsEmpty())
 	{
	 	for(CampaignMember ct: lcm ){  
	   
	        if (!setId.contains(ct.CampaignId))
	        {
	        	Campagne ag = new Campagne();
	        	
		        ag.StatoMember		= ct.Status;
		        ag.IdContLead		= MyBTCamp.IdContact;
		        ag.DataDownloadSW	= (ct.Z_SW_DataDownload__c!= null ? ct.Z_SW_DataDownload__c.Date() : null);
		        ag.VersioneSW		= ct.Z_SW_Versione__c;
		        ag.DataInizio		= ct.Campaign.StartDate;
		        ag.DataFine			= ct.Campaign.EndDate;
		        ag.NomeCampagna		= ct.Campaign.Name;
		        ag.DataFineIscr		= ct.Campaign.Z_CF_DataFineIscr__c;
		        ag.DataInizioIscr	= ct.Campaign.Z_CF_DataInizioIscri__c;
		        ag.CampaignId		= ct.CampaignId;
		        ag.CorsoOnline		= ct.Campaign.Z_CF_Corso_Online__c;
		        ag.CorsoAperto		= ct.Campaign.Z_CF_Corso_Aperto__c;
		        ag.TienimiAgg		= ct.Z_SW_TienimiAgg__c;
		        ag.ProvinciaCorso   = ct.Campaign.Z_CF_Provincia__c;
		        ag.AreaCorso		= ct.Campaign.Z_CF_Area__c;
		        
		        setId.add(ct.CampaignId);
		        listCamp.add(ag);
	        }  
	   }
 	}//if (!lcm.IsEmpty())
 	
 	
 	
 	if (!lc.IsEmpty())
 	{
	 	for(Campaign ct: lc ){  
	      if (!setId.contains(ct.Id))
	        {
		        Campagne ag = new Campagne();
		       
		        ag.StatoMember		= '';
		        ag.IdContLead		= MyBTCamp.IdContact;
		        ag.DataDownloadSW	= null;
		        ag.VersioneSW		= '';
		        ag.DataInizio		= ct.StartDate;
		        ag.DataFine			= ct.EndDate;
		        ag.NomeCampagna		= ct.Name;
		        ag.DataFineIscr		= ct.Z_CF_DataFineIscr__c;
		        ag.DataInizioIscr	= ct.Z_CF_DataInizioIscri__c;
		        ag.CampaignId		= ct.Id;
		        ag.CorsoOnline		= ct.Z_CF_Corso_Online__c;
		        ag.CorsoAperto		= ct.Z_CF_Corso_Aperto__c;
		        ag.TienimiAgg		= false;
		        ag.ProvinciaCorso   = ct.Z_CF_Provincia__c; 
		        ag.AreaCorso		= ct.Z_CF_Area__c;
		        
		        setId.add(ct.Id);
		        listCamp.add(ag);  
	        }  
	   }
 	}//if (!lcm.IsEmpty())
 	
 	  
  }
            
}