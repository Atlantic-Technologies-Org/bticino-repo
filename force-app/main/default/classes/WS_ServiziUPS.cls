/**
*   Autore:         Andrea Borsani
*   Data creazione: 20/04/2015
*   Descrizione:    Restituisce i servizi di estensione di garanzia in funzione del S/N di un UPS e 
*                   della relativa data di acquisto. WS richiamato dal portale BtStore
*
**/
global class WS_ServiziUPS {

    webservice static Response checkProdottoUPS(Request req){
        
        Error err                       = new Error();
        List<ServizioUPS> listServUPS   = new List<ServizioUPS>();
        Response res                    = new Response(err, listServUPS);
        
        try{
            
            system.debug('$$$ req '+req);
            
            //Verifica obbligatorietà parametri
            if(req!=null && String.isNotEmpty(req.serialNumberUPS) && 
                String.isNotEmpty(req.codiceProdottoUPS) && req.dataAcquistoUPS!=null){
            
            	//15/04/2016:ABorsani:si verifica se esistono dei contratti attivi con il SN specificato, affinché l'utente
            	//non possa procedere con l'acquisto
                String status;
                Contract contr;
				ServizioUPS tmpServUPS;
                Map<String,List<Contract>> mapStatoContr = new Map<String,List<Contract>>();
                String serNumber = req.serialNumberUPS.trim();
                
                for(Contract currContr:  [select id, Status, Z_Data_Scadenza__c
                                        from Contract
                                        where Z_Serial_Number_UM__c=:serNumber and 
                                        	  Status in (:Cost.CONTRACT_STATUS_ATTIVATO, :Cost.CONTRACT_STATUS_SCADUTO, 
                                        	  			:Cost.CONTRACT_STATUS_CESSATO)]){
                    status = currContr.Status.toLowerCase();
                    
                    system.debug('$$$$ contr found '+currContr);
                    
                    //Raggruppamento contratti per stato, necessari per controlli successivi
                    if(!mapStatoContr.containsKey(status))
                        mapStatoContr.put(status, new List<Contract>{currContr});
                    else
                        mapStatoContr.get(status).add(currContr);
                }
                
                status = Cost.CONTRACT_STATUS_ATTIVATO.toLowerCase();
                boolean isAttivo=false;
                if(mapStatoContr.containsKey(status)){
                	
                	isAttivo 	= true;
                	contr		= mapStatoContr.get(status)[0];
                	system.debug('$$$$ isAttivo '+isAttivo);
                }
            	
            	if(!isAttivo){
            
	                //Verifica presenza prodotto UPS
	                //Il prodotto UPS è legato a più servizi, che saranno restituiti nella risposta
	                List<Z_ServizioProdotto__c> listServProd = [Select Z_Servizio__r.ProductCode, Z_Servizio__r.Name, Z_Servizio__r.Id,
	                                                                    Z_Servizio__r.Z_GaranziaBase__c, Z_Servizio__r.Z_GaranziaEstensione__c
	                                                            From Z_ServizioProdotto__c
	                                                            where Z_CodiceProdotto__c=:req.codiceProdottoUPS
	                                                            		and Z_eCommerce__c = true
	                                                                and Z_Prodotto__r.isActive=true];
	                if(!listServProd.isEmpty()){
	
	                    List<Product2>	listServizi = new List<Product2>();
	                    for(Z_ServizioProdotto__c sp: listServProd)
	                    	listServizi.add(sp.Z_Servizio__r);
	                    
	                    integer garBase, garEstens;
	                    
	                    /*
	                    //Verifica esistenza SN in SF
	                    String status;
	                    Map<String,List<Contract>> mapStatoContr = new Map<String,List<Contract>>();
	                    for(Contract contr:  [select id, Status, Z_Data_Scadenza__c
	                                            from Contract
	                                            where Z_Serial_Number_UM__c=:serNumber and 
	                                            	  Status in (:Cost.CONTRACT_STATUS_ATTIVATO, :Cost.CONTRACT_STATUS_SCADUTO, 
	                                            	  			:Cost.CONTRACT_STATUS_CESSATO)]){
	                        status = contr.Status.toLowerCase();
	                        
	                        system.debug('$$$$ contr found '+contr);
	                        
	                        //Raggruppamento contratti per stato, necessari per controlli successivi
	                        if(!mapStatoContr.containsKey(status))
	                            mapStatoContr.put(status, new List<Contract>{contr});
	                        else
	                            mapStatoContr.get(status).add(contr);
	                    }
	                    */
	                    
	                    Date dtToday        = Date.today();
	                    Date dtAcqUPS       = req.dataAcquistoUPS;
	                    boolean esisteSN    = !mapStatoContr.isEmpty();
	                    
	                    //CASO A: Data di acquisto UPS deve essere compresa nell’intervallo: Data Odierna – 7 anni
	                    //CASO B: Data di acquisto UPS deve essere compresa nell’intervallo: Data Odierna – 5 anni
	                    Date thresholdDate = dtToday.addYears(esisteSN? -7 : -5);
	                    
	                    system.debug('$$$ thresholdDate '+thresholdDate+' - dtToday '+dtToday+' - dtAcqUPS '+dtAcqUPS);
	                    
	                    integer daysRemThres    = dtAcqUPS.daysBetween(thresholdDate);
	                    integer dayRemToday     = dtAcqUPS.daysBetween(dtToday);
	                    
	                    if(daysRemThres<=0 && dayRemToday>=0){  //Data compresa nell'intervallo
	    
	    					err.setMsg('0', Cost.WS_Valid_Code);
	                        
	                        /*
	                        Contract contr;
	                        ServizioUPS tmpServUPS;
	                        
	                        //Verifico la presenza di un contratto attivo (dovrebbe essercene uno solo), per controlli successivi
	                        status = Cost.CONTRACT_STATUS_ATTIVATO.toLowerCase();
	                        boolean isAttivo=false;
	                        if(mapStatoContr.containsKey(status)){
	                        	
	                        	isAttivo 	= true;
	                        	contr		= mapStatoContr.get(status)[0];
	                        	system.debug('$$$$ isAttivo '+isAttivo);
	                        }
	                        */
	                        
	                        Date periodoDal, periodoAl;
				            
				            //Scorro i servizi identificati dal prodotto UPS
				            for(Product2 servUPS: listServizi){
				            	
				                tmpServUPS  = generaServizio(servUPS);
				                
				                garBase     = servUPS.Z_GaranziaBase__c!=null && servUPS.Z_GaranziaBase__c>0? integer.valueOf(servUPS.Z_GaranziaBase__c): 0;
	                    		garEstens   = servUPS.Z_GaranziaEstensione__c!=null && servUPS.Z_GaranziaEstensione__c>0? integer.valueOf(servUPS.Z_GaranziaEstensione__c): 0;
				                system.debug('$$$ servUPS '+servUPS);
				                
				                if(esisteSN && garEstens>0){
				                	
				                	//CASO A – Esistenza di un contratto con quel serialNumber
					                //  -   Se Il contratto con quel SN è attivo e E>0:
								    //      la data di scadenza del contratto mi determina i campi VALIDO DAL e VALIDO AL
								    //      Valido DAL = data scadenza contratto + 1 gg
								    //      Valido AL = Valido dal + E del prodotto
								    //
								    //  -   Se Il contratto con quel SN è scaduto e E>0:
								    //      Valido DAL = data odierna + 60 gg
								    //      Valido AL = Valido dal + E del prodotto
				                	
				                	periodoDal 	= isAttivo?contr.Z_Data_Scadenza__c.addDays(1): dtToday.addDays(60);
	            					periodoAl	= periodoDal.addMonths(garEstens);
				                	
				                	system.debug('$$$ A: isAttivo '+isAttivo+' - periodoDal '+periodoDal+' - periodoAl '+periodoAl);
				                }else
				                	if(!esisteSN && garEstens>0){
				                		
				                		//CASO B – Serial Number non ha contratti e E>0:
			                            //  -   Se data odierna è compresa in DATA ACQUISTO UPS + GB
			                            //      Valido DAL = data odierna + GB + 1 gg
			                            //      Valido AL = Valido dal + E del prodotto
			                            //
			                            //  -   Se data odierna non è compresa in DATA ACQUISTO UPS + GB
			                            //      Valido DAL = data odierna + 60 gg
			                            //      Valido AL = Valido dal + E del prodotto
				                		boolean isExpired = (dtToday.daysBetween(dtAcqUPS.addMonths(garBase))<0);
				                		
	                                	periodoDal 	= (!isExpired? dtToday.addMonths(garBase).addDays(1)
		                                                                    : dtToday.addDays(60));
		                                periodoAl	= periodoDal.addMonths(garEstens);
		                                system.debug('$$$ B: isExpired '+isExpired+' - periodoDal '+periodoDal+' - periodoAl '+periodoAl);
				                	}
				                else
				                	if(garEstens==0){
				                		
				                		//CASO C – Se E=0
			                            //  Valido DAL = Data odierna 
			                            //  Valido AL = Data Acquisto + GB
				                		periodoDal 	= dtToday;
	            						periodoAl	= dtAcqUPS.addMonths(garBase);
	            						
	            						system.debug('$$$ C: periodoDal '+periodoDal+' - periodoAl '+periodoAl);
				                	}
				                
				                tmpServUPS.periodoDal   = periodoDal;
				                tmpServUPS.periodoAl    = periodoAl;
				                listServUPS.add(tmpServUPS);
				            }
	                    }else
	                        err.setMsg('10','Data Acquisto UPS non compresa nell\'intervallo');
	                }else
	                    err.setMsg('9', 'Codice Prodotto UPS non valido');
            	}else
            		err.setMsg('11', 'Serial Number già utilizzato');
            }else
                err.setMsg('8','Dati obbligatori');
                
        }catch(Exception e){
            
            err.setMsg('-1', Cost.WS_Error_DB+':'+e.getMessage());
        }
        
        return res;
    }
    
    static ServizioUPS generaServizio(Product2 servUPS){
        
        return new ServizioUPS(servUPS.Id, servUPS.ProductCode, servUPS.Name);
    }
    
    global class Request{
        
        webservice String serialNumberUPS;
        webservice String codiceProdottoUPS;
        webservice Date dataAcquistoUPS;
    }
    
    global class Error {
        
        webservice String code;
        webservice String description;
        
        public void setMsg(String code, String description){
            
            this.code = code;
            this.description = description;
        }
    }

    global class Response{
        
        webservice Error err;
        webservice List<ServizioUPS> 	servizioUPS;

        public Response(Error err, List<ServizioUPS> listServUPS){
            
            this.err            = err;
            this.servizioUPS    = listServUPS;
        }
    }
    
    global class ServizioUPS{
        
        webservice String   idServizioUPS;
        webservice String   codServizioUPS;
        webservice String   descrizione;
        webservice Date     periodoDal;
        webservice Date     periodoAl;
        
        global ServizioUPS(String idServizioUPS, String codServizioUPS,
                            String descrizione){
            
            this.idServizioUPS  = idServizioUPS;
            this.codServizioUPS = codServizioUPS;
            this.descrizione    = descrizione;
        }
    }
    
}