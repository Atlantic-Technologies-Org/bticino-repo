public /*with sharing*/ class GestioneOdsSerNumbUM {
    
    public String     errorMessage {get;set;}
    public String     errorTitle {get;set;}
    public String     errorSeverity {get;set;}
    public Boolean    errorShow {get;set;}
    
    public Z_OrdineServizio__c   ods_Orig {get;set;}
    public String                idOds {get;set;}
    public String                oldSerNumber {get;set;}
    
    // 20150615:SAnastasi:OdS per Contratti UM
    public Boolean 	noServices	{get;set;}
    //public List<productWrapper> productList = new List<productWrapper>();
    public List<productWrapper> productList {get;set;}
    //public List<productWrapper> selectedProducts = new List<productWrapper>();
    public List<productWrapper> selectedProducts {get;set;}
    //
    
    public GestioneOdsSerNumbUM (ApexPages.StandardController stdController) {
        
        errorMessage = '';
        errorTitle = ''; 
        errorSeverity = '';
        errorShow = false;
		noServices = false;
		
        idOds = ApexPages.currentPage().getParameters().get('id');   
               
        ods_Orig = [SELECT Id, Name, Z_TipoServizio__c, Z_Serial_Number__c, Z_Prodotto_BT__c,Z_Codice_Servizio__c,Z_Data_Bolla_Vendita__c
                    FROM Z_OrdineServizio__c
                    WHERE Z_OrdineServizio__c.Id = :idOds];
        oldSerNumber = ods_Orig.Z_Serial_Number__c;
        this.startIns();              
    }
    
    public PageReference startIns() {
        errorMessage = '';
        
        productList = new List<productWrapper>();
        selectedProducts = new List<productWrapper>();
        
        // Per sicurezza verifico che l'Ods sia di Tipo UM se no impedisco l'utilizzo di questa funzione
        if(!ods_Orig.Z_TipoServizio__c.contains('UM -')) {
            errorMessage = 'Funzione non abilitata per la tipologia UM dell\'Ordine di Servizio: '+ods_Orig.Name;
            errorTitle = 'Modifica Serial Number UM';
            errorSeverity = 'warning';
            errorShow = true;
            return null;
        }
       	
       	// 20150616:SAnastasi:OdS per Contratti UM
       	//if (ods_Orig.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI) {
       		productsFromSerialNumber();
       	//}
        //
        
        return null;
    }
    
    // Se il Modello UPS non è nullo lo aggiorno insieme alla sua Descrizione e recupero il Prodotto BT se possibile se no lo cancello
    public PageReference save() {
        
        Boolean redirect = false;          
     
        // Il Serial Number non può essere annullato
        if(ods_Orig.Z_Serial_Number__c == null || ods_Orig.Z_Serial_Number__c == '') {
            errorTitle = 'ATTENZIONE';
            errorMessage = 'Il Serial Number UM deve essere specificato!';
            errorSeverity = 'warning';
            errorShow = true;
            redirect = true;
        } else {
        	
        	//20150617:SAnastasi:OdS per Contratti UM: parte commentata
        	
            // Recupero l'Articolo BT corrispondente al Serial Number se questo è cambiato
            if(ods_Orig.Z_TipoServizio__c != Cost.ODS_TIPOSERV_UM_CONTRATTI && oldSerNumber != ods_Orig.Z_Serial_Number__c) {
     
                Callout_SerialNumber.resultClass retVal = Callout_SerialNumber.WS_getArticolo_Sinc(ods_Orig.Z_Serial_Number__c);
                
                //21/06/2016:ABorsani:svuoto data bolla
				ods_Orig.Z_Data_Bolla_Vendita__c = null;
                //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                ods_Orig.NumeroBolla__c = null;
                ods_Orig.NumeroOrdine__c = null;
                System.debug('GestioneOdsSerNumbUM - save() - Numero Bolla: ' + ods_Orig.NumeroBolla__c + ' Numero Ordine: ' + ods_Orig.NumeroOrdine__c);
                //
                
                if(retVal.isCalloutExc) {
                    // Se la procedura va in TimeOut non segnalo nulla e non riporto nessun risultato  
                    ods_Orig.Z_Prodotto_BT__c = null;                                 
                } else {
                    // Se recupero l'articolo BT corrispondente lo riporto nel Contratto:
                    // se NON è NULL
                    // se ne ottengo SOLO UNO 
                    // se ne ottengo PIU' di UNO ma tutti UGUALI
                    // e senza segnalare anomalie
                    ods_Orig.Z_Prodotto_BT__c = null;

                    if(retVal.result != null) {
                    	
                        String codArticolo;
                        Integer cont 			= 0,
                        		contArtDiversi 	= 0;
                        
                        for(WS_ArticoloBySeriale.outputArticoloBySeriale res : retVal.result) {
                            
                            // Verifico se ritorna più di un articolo e se questi sono diversi
                            if(String.isNotBlank(codArticolo) && (codArticolo != res.articolo)){
								contArtDiversi++;
                            }
                            
                            //31/07/2015:SAnastasi: PPM Luglio 2015 - ticket 78886 - viene considerata solo la data bolla di vendita del primo articolo
	                        if (cont == 0) {
	                        	
	                        	//21/06/2016:ABorsani:commentato per valorizzarla solo in presenza del codice prodotto
                        		ods_Orig.Z_Data_Bolla_Vendita__c = res.dataBolla;
                                //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                                ods_Orig.NumeroBolla__c = res.numeroBolla;
                                ods_Orig.NumeroOrdine__c = String.valueOf(res.numeroOrdine);
                                System.debug('GestioneOdsSerNumbUM - save() - Numero Bolla: ' + ods_Orig.NumeroBolla__c + ' Numero Ordine: ' + ods_Orig.NumeroOrdine__c);
                                //
	                        	
	                        	//21/06/2016:ABorsani:considero solo il primo, pertanto viene eseguita solo la prima volta
                            	codArticolo = res.articolo;
	                        }
	                        //
                            
                            cont++;
                            
                            //21/06/2016:ABorsani:commentata e spostata di sopra
                            //codArticolo = res.articolo;
                        }
                        
                        //17/06/2016:ABorsani: rimosso controllo SN multipli
                    	//if(String.isNotBlank(codArticolo) && (cont==1 || (cont>1 && contArtDiversi==0)))
                    	if(String.isNotBlank(codArticolo))
							for(Product2 prd : [SELECT Id
                            					FROM Product2
                            					WHERE ProductCode = :codArticolo]) {
                                // Recupero il Prodotto BT
                                ods_Orig.Z_Prodotto_BT__c = prd.Id;
                                
                                //06/11/2014:aggiunta riga per uniformare la logica dalla classe OrdServController
                                // Alzo il flag che impedisce di modificare l'articolo recuperato da Serial Number
                                ods_Orig.Z_Flag_art_da_Ser_Num__c = true;
                            }
                    }
                }
                
                // fine
                
                /*
                //06/11/2014:ABorsani: identifico contratto attivo legato al serial number
                //						ed il suo impianto
                if(ods_Orig.Z_Serial_Number__c!=null){
                
                	Map<String,List<Z_OrdineServizio__c>> mapSerialNumbODS = new Map<String,List<Z_OrdineServizio__c>>();
                	mapSerialNumbODS.put(ods_Orig.Z_Serial_Number__c, new List<Z_OrdineServizio__c>{ods_Orig});
                	Util_ODS.RecuperaContrattoImpiantoSerialNumber(mapSerialNumbODS);
                	
	                //
	                //List<Contract> listImpSM = [select id, Z_Impianto__c
	                //						 	from Contract
	                //						 	where Z_Serial_Number_UM__c = :ods_Orig.Z_Serial_Number__c 
	                //						 			and Status= :Cost.CONTRACT_STATUS_ATTIVATO];
	                //
	                //if(!listImpSM.isEmpty()){
	                //	
	                //	Contract contr = listImpSM[0];
	                //	ods_Orig.Z_Contratto__c = contr.Id;
	                //	
	                //	if(contr.Z_Impianto__c!=null)
	                //		ods_Orig.Z_Impianto__c = contr.Z_Impianto__c;
	                //} 
	                //   
                }
                */
     		//20150617:SAnastasi:OdS per Contratti UM: parte commentata
            } //if(oldSerNumber != ods_Orig.Z_Serial_Number__c)
         	// fine
         	
         	calcSelectedProduct();
         	
         	//20150616:SAnastasi: OdS per Contratti UM
	    	if (ods_Orig.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI) {
		    	if (noServices == true) {
		    		errorTitle = 'ATTENZIONE';
		            errorMessage = 'Non esistono dei servizi associati al Serial Number inserito.';
		            errorSeverity = 'warning';
		            errorShow = true;
		            redirect = false;
		            return null;
		    	}  
		    	
		    	if (getSelectedProducts().isEmpty()) {
		            errorTitle = 'ATTENZIONE';
		            errorMessage = 'E\' necessario selezionare almeno un servizio.';
		            errorSeverity = 'warning';
		            errorShow = true;
		            redirect = true;	 
		    	}
		    	
		    	for (productWrapper pw : getSelectedProducts()) {
					if (pw.salesPrice == null || pw.salesPrice == 0) {
			            errorTitle = 'ATTENZIONE';
			            errorMessage = 'E\' necessario specificare il prezzo di vendita per ogni servizio selezionato.';
			            errorSeverity = 'warning';
		            	errorShow = true;
		            	redirect = true;	
					}
				}
	    	
	    		if (!redirect) {
			    	// Calcellazione dei vecchi servizi selezionati
			    	List<Z_ServizioSelezionato__c> ssList = new List<Z_ServizioSelezionato__c>();
			    	for (Z_ServizioSelezionato__c ss : [SELECT Id, Name
			    										FROM Z_ServizioSelezionato__c
			    										WHERE Z_Ordine_Servizio__c = :idOds]) {
			    		ssList.add(ss);
			    	}  
			    	System.debug('*** - ssToBeDeleted: ' + ssList);
			    	if (!ssList.isEmpty()) {
			    		delete ssList;
			    	}
			    	ssList.clear();
			    	// Inserimento dei nuovi servizi selezionati
					for (productWrapper pw : getSelectedProducts()) {
						ssList.add(new Z_ServizioSelezionato__c(Z_Codice_Servizio__c 	= pw.product.ProductCode,
																Z_Servizio__c 			= pw.product.Id,
																Z_Ordine_Servizio__c 	= idOds,
																Z_Prezzo_di_Listino__c 	= pw.unitPrice,
																Z_Prezzo_di_Vendita__c 	= pw.salesPrice));
					}
					System.debug('*** - ssToInsert: ' + ssList);
					if (!ssList.isEmpty()) {
						insert ssList;
					}
					ssList.clear();

					// Aggiornamento del campo Articolo Condizioni di Pagamento
					ods_Orig.Z_Articolo_Cond_Pagamento__c = getSelectedProducts().get(0).product.ProductCode;	
	    		}
	        }	
	    	//

            try {
                update ods_Orig;
            } catch(DmlException e){
            	      
                SystemMessage.messageError(e);
                
                errorTitle = 'ATTENZIONE';
                errorMessage = 'Errore in Modifica Serial Number UM';
                errorSeverity = 'warning';
                errorShow = true;
                redirect = true;
            }
        }
        
        // Se l'operazione va a buon fine referenzio la pagina dell'Ods inserito
        if (!redirect) {
            return new PageReference('/'+idOds);
        } else 
            return null;
    }
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idOds);        
        page.setRedirect(true);      
        return page;   
    }
    
    // 20150617:SAnastasi:OdS per Contratti UM
    /*
    public void checkSerialNumber() {
    	getProductsFromSerialNumber();
	}
    */
	public void productsFromSerialNumber() {
		if (!productList.isEmpty()) {
			productList.clear();
		}
		/*
		if (!getProducts().isEmpty()) {
			getProducts().clear();
		}
		*/
		if (!getSelectedProducts().isEmpty()) {
			getSelectedProducts().clear();
		}
		// Recupero l'Articolo BT corrispondente al Serial Number se questo è cambiato
        if (oldSerNumber != ods_Orig.Z_Serial_Number__c) {
 			
 			noServices = true;
 			
            Callout_SerialNumber.resultClass retVal = Callout_SerialNumber.WS_getArticolo_Sinc(ods_Orig.Z_Serial_Number__c);
            
            //21/06/2016:ABorsani:svuoto data bolla
			ods_Orig.Z_Data_Bolla_Vendita__c = null;
            //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
            ods_Orig.NumeroBolla__c = null;
            ods_Orig.NumeroOrdine__c = null;
            System.debug('GestioneOdsSerNumbUM - productsFromSerialNumber - Numero Bolla: ' + ods_Orig.NumeroBolla__c + ' Numero Ordine: ' + ods_Orig.NumeroOrdine__c);
            //
            
            if (retVal.isCalloutExc) {
                // Se la procedura va in TimeOut non segnalo nulla e non riporto nessun risultato  
                ods_Orig.Z_Prodotto_BT__c = null;                                 
            } else {
                // Se recupero l'articolo BT corrispondente lo riporto nel Contratto:
                // se NON è NULL
                // se ne ottengo SOLO UNO 
                // se ne ottengo PIU' di UNO ma tutti UGUALI
                // e senza segnalare anomalie
                ods_Orig.Z_Prodotto_BT__c = null;
                if (retVal.result != null) {
                	
                    String codArticolo;
                    Integer cont = 0,
                    		contArtDiversi = 0;
                    		                   
                    for (WS_ArticoloBySeriale.outputArticoloBySeriale res : retVal.result) {
                    	
                        // Verifico se ritorna più di un articolo e se questi sono diversi
                        if(String.isNotBlank(codArticolo) && (codArticolo != res.articolo)){
							contArtDiversi++;
                        }
                        
                        //31/07/2015:SAnastasi: PPM Luglio 2015 - ticket 78886 - viene considerata solo la data bolla di vendita del primo articolo
                        if (cont == 0) {
                        	
                        	//21/06/2016:ABorsani:commentato per valorizzarla solo in presenza del codice prodotto
                        	ods_Orig.Z_Data_Bolla_Vendita__c = res.dataBolla;
                            //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                            ods_Orig.NumeroBolla__c = res.numeroBolla;
                            ods_Orig.NumeroOrdine__c = String.valueOf(res.numeroOrdine);
                            System.debug('GestioneOdsSerNumbUM - productsFromSerialNumber - Numero Bolla: ' + ods_Orig.NumeroBolla__c + ' Numero Ordine: ' + ods_Orig.NumeroOrdine__c);
                            //
                        	
                        	//21/06/2016:ABorsani:considero solo il primo, pertanto viene eseguita solo la prima volta
							codArticolo = res.articolo;
                        }
                        //
                        
                        //21/06/2016:ABorsani:commentata e spostata di sopra
                        //codArticolo = res.articolo;
                        
                        cont++;
                    }
                    
                    //17/06/2016:ABorsani: rimosso controllo SN multipli
					//if(String.isNotBlank(codArticolo) && (cont==1 || (cont>1 && contArtDiversi==0)))
					if(String.isNotBlank(codArticolo)){
                    	if (ods_Orig.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI) {
	                    	// For test: M43M902347
	                    	//           O31M103773
	                    	
	                    	List<String> servCodes = new List<String>();	                    	
	                    	
	                    	//31/07/2015:SAnastasi: PPM Luglio 2015 - ticket 82806 
	                    	//for (Z_ServizioProdotto__c ps : [SELECT Z_CodiceServizio__c FROM Z_ServizioProdotto__c WHERE Z_CodiceProdotto__c =: codArticolo]) {
	                    	for (Z_ServizioProdotto__c ps : [SELECT Z_CodiceServizio__c
															FROM Z_ServizioProdotto__c
	                    									WHERE Z_CodiceProdotto__c =: codArticolo AND
	                    											Z_Ecommerce__c = FALSE]) {
	                    	//
	                    		servCodes.add(ps.Z_CodiceServizio__c);
	                    	}
	                    	//system.debug('*** servCodes: ' + servCodes);
	                    	if (!servCodes.isEmpty())
	                    		noServices = false;
	                    		
	                    	//system.debug('*** 1 servCodes.isEmpty(): ' + servCodes.isEmpty() + ', noServices: ' + noServices);
	                    	
	                    	Map<Id, Decimal> prod2price = new Map<Id, Decimal>();
	                    	for (PricebookEntry pbe : [SELECT Product2Id, UnitPrice
	                    								 FROM PricebookEntry
	                    								WHERE ProductCode = :servCodes //codArticolo
	                    								  AND Pricebook2.Name LIKE 'RR%'
	                    								  AND Pricebook2.IsActive = TRUE]) {
	                    			prod2price.put(pbe.Product2Id, pbe.UnitPrice);
	                    	}
	                    	if (!prod2price.isEmpty()) {
	                            for (Product2 prd : [SELECT Id, Name, ProductCode
	                            					FROM Product2
	                            					WHERE Id IN :prod2price.keySet()]) {
	                                // Recupero il Prodotto BT
	                                //ods_Orig.Z_Prodotto_BT__c = prd.Id;
									
	                                productList.add(new productWrapper(prd, prod2price.get(prd.Id), prod2price.get(prd.Id)));
	                                
	                                // Alzo il flag che impedisce di modificare l'articolo recuperato da Serial Number
	                                //ods_Orig.Z_Flag_art_da_Ser_Num__c = true;
	                            }
	                    	}
	                    	prod2price.clear();
	                    	servCodes.clear();
                    	} //else {

                                for(Product2 prd : [SELECT Id
                                					FROM Product2
                                					WHERE ProductCode = :codArticolo]) {
                                    // Recupero il Prodotto BT
                                    ods_Orig.Z_Prodotto_BT__c = prd.Id;
                                    
                                    //06/11/2014:aggiunta riga per uniformare la logica dalla classe OrdServController
                                    // Alzo il flag che impedisce di modificare l'articolo recuperato da Serial Number
                                    ods_Orig.Z_Flag_art_da_Ser_Num__c = true;
                                }
                    	//}
                    }
                }
            }     
        } 
        // Altrimenti recupero l'Articolo BT dall OdS
        else {
        	if (ods_Orig.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI) {
	        	// For test: M43M902347
	        	//           O31M103773      	
	        	List<String> servCodes = new List<String>();	
	        	System.debug('QQQ Z_Codice_Servizio__c: ' + ods_Orig.Z_Codice_Servizio__c);
	        	for (Z_ServizioProdotto__c ps : [SELECT Z_CodiceServizio__c
	        									FROM Z_ServizioProdotto__c
	        									WHERE Z_CodiceProdotto__c =: ods_Orig.Z_Codice_Servizio__c /*codArticolo*/]) {
	        		servCodes.add(ps.Z_CodiceServizio__c);
	        	}
	            
	            noServices = servCodes.isEmpty();
	            
	            System.debug('*** 2 servCodes.isEmpty(): ' + servCodes.isEmpty() + ', noServices: ' + noServices);
	                    	
		    	Map<Id, Decimal> prod2price = new Map<Id, Decimal>();
		    	for (PricebookEntry pbe : [SELECT Product2Id, UnitPrice
		    								 FROM PricebookEntry
		    								WHERE ProductCode = :servCodes //ods_Orig.Z_Codice_Servizio__c
		    								  AND Pricebook2.Name LIKE 'RR%'
		    								  AND Pricebook2.IsActive = TRUE]) {
		    			prod2price.put(pbe.Product2Id, pbe.UnitPrice);
		    	}
		    	
		    	if (!prod2price.isEmpty())
	                for(Product2 prd : [SELECT Id, Name, ProductCode
	                					FROM Product2
	                					WHERE Id IN :prod2price.keySet()]) {
	                    // Recupero il Prodotto BT
	                    //ods_Orig.Z_Prodotto_BT__c = prd.Id;
						
	                    productList.add(new productWrapper(prd, prod2price.get(prd.Id), prod2price.get(prd.Id)));
	                    
	                    // Alzo il flag che impedisce di modificare l'articolo recuperato da Serial Number
	                    //ods_Orig.Z_Flag_art_da_Ser_Num__c = true;
	                }
		    	
		    	prod2price.clear();
		        for (Z_ServizioSelezionato__c ss : [SELECT Z_Codice_Servizio__c, Z_Servizio__c, Z_Prezzo_di_Listino__c, Z_Prezzo_di_Vendita__c
		        									FROM Z_ServizioSelezionato__c
		        									WHERE Z_Ordine_Servizio__c = :idOds]) {
		        	prod2price.put(ss.Z_Servizio__c, ss.Z_Prezzo_di_Vendita__c);
		        }
		        
		        for (productWrapper pw : productList) {
		        	if (prod2price.containsKey(pw.product.Id)) {
		        		pw.selected = true;
		        		pw.salesPrice = prod2price.get(pw.product.Id);
		        	}
		        }
		        calcSelectedProduct();
		        prod2price.clear();
		        servCodes.clear();
        	//} 
        	//else{

                    for(Product2 prd : [SELECT Id
                    					FROM Product2
                    					WHERE ProductCode = :ods_Orig.Z_Codice_Servizio__c]){
                        // Recupero il Prodotto BT
                        ods_Orig.Z_Prodotto_BT__c = prd.Id;
                        
                        //06/11/2014:aggiunta riga per uniformare la logica dalla classe OrdServController
                        // Alzo il flag che impedisce di modificare l'articolo recuperato da Serial Number
                        ods_Orig.Z_Flag_art_da_Ser_Num__c = true;
                    }   
                    
        	}
        	
        }
	}

    public List<productWrapper> getProducts() {
        return productList;
    }

    public void calcSelectedProduct() {
        selectedProducts.clear();
        for (productWrapper prodWrapper : productList) {        
        	if (prodWrapper.selected == true) {
        		selectedProducts.add(prodWrapper);
        	}
        }
    }
    
    public List<productWrapper> getSelectedProducts() {
        return selectedProducts;
    } 
    
    public class productWrapper {
    	
        public Boolean	selected	{get; set;}
        public Product2	product		{get; set;}
        public Decimal	unitPrice	{get; set;}
        public Decimal	salesPrice	{get; set;}
        
        public productWrapper(Product2 product, Decimal unitPrice, Decimal salesPrice) {
            selected = false;
            this.product = product;
            this.unitPrice = unitPrice;
            this.salesPrice = salesPrice;
        }
    }
    //
    
}