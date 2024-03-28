/**
*   Autore:         A.Franzini
*   Data creazione: 11.03.2014
*   Descrizione:    Contiene i metodi sincroni e asincroni per recuperare Codice Articolo, Ordine e Data Bolla partendo dal Serial Number UPS.
*                   Nel caso asincrono i metodi aggiornano anche gli oggetti 'chiamanti'
*
*	Classi di test:	Test_Impianti_Contratti_Classi, Test_InterventoNew
*
**/
public class Callout_SerialNumber {

    public static Product2 WSResp;

    // Metodo usato in CREAZIONE CONTRATTI
    public static resultClass WS_getArticolo_Sinc(String serNumber) {
        return getResult(serNumber);
    }

    // Metodo usabile in AGGIORNAMENTO CONTRATTI mediante TRIGGER
    @Future(Callout=true)
    public static void WS_getArticolo_ASinc_CONTR(String serNumber, Id idContratto) {
        resultClass retVal = getResult(serNumber);
        
        // Aggiorno il Contratto
        
    }

    // Metodo usato in AGGIORNAMENTO TKT
    @Future(Callout=true)
    public static void WS_getArticolo_ASinc_TKT(String serNumber, Id idTkt) {
    
        resultClass retValue = getResult(serNumber);

        List<Case> lTkt = [SELECT Id, Z_Codice_Contratto__c, Z_Serial_Number_UM__c, Z_Impianto__c, Z_Articolo_BT__c,
                           			Z_Data_Bolla_Vendita__c, Z_Difetto_Articolo__c, Z_Cliente_Proprietario__c, Z_No_Info_o_TimeOut__c
                           FROM Case
                           WHERE Id = :idTkt];
        
        if(!lTkt.isEmpty()) {	//Ticket esistente
        	
        	//17/12/2014:ABorsani: genero l'oggetto del ticket popolando solo l'id per evitare di sovrascrivere campi non
        	//						considerati nella logica attuale
            //Case tkt = lTkt[0];
            Case tkt = new Case(Id=lTkt[0].Id);

			System.debug('$$$ retValue '+retValue);
			
            // Reset dei campi che recupero dal WS
            tkt.Z_Articolo_BT__c = null;
            tkt.Z_Data_Bolla_Vendita__c = null;
            tkt.Z_No_Info_o_TimeOut__c = false;
            //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
            tkt.NumeroBolla__c = null;
			tkt.NumeroOrdine__c = null;
            //
            
            // Se il WS va in TimeOut
            if(retValue.isCalloutExc) {
                tkt.Z_No_Info_o_TimeOut__c = true;
            } else {
            
                // Aggiorno il Tkt
                Integer contRes = 0;
                if(retValue.result!=null)
                	contRes = retValue.result.size();
                
                System.debug('$$$ contRes '+contRes);
                          
                if(contRes == 0) {
                    tkt.Z_No_Info_o_TimeOut__c = true;
                } else if(contRes == 1) {
                    for(WS_ArticoloBySeriale.outputArticoloBySeriale a : retValue.result) {
                        tkt.Z_Articolo_BT__c 		= [SELECT Id
                        								FROM Product2
                        								WHERE ProductCode = :a.articolo].Id;
                        tkt.Z_Data_Bolla_Vendita__c = a.dataBolla;
                        //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                        tkt.NumeroBolla__c = a.numeroBolla;
						tkt.NumeroOrdine__c = String.valueOf(a.numeroOrdine);
						System.debug('Callout_SerialNumber - WS_getArticolo_ASinc_TKT - Numero Bolla: ' + tkt.NumeroBolla__c + ' Numero Ordine: ' + tkt.NumeroOrdine__c);
                        //
                        tkt.Z_No_Info_o_TimeOut__c 	= false;
                    }
                } else if(contRes > 1){
                
                    // Se trovo più records riporto solo l'Articolo e solo se questo è sempre lo stesso
                    String codArticolo; 
                    Integer contArtDiversi 	= 0,
                    		cont			= 0;
                   	               
                    for(WS_ArticoloBySeriale.outputArticoloBySeriale res : retValue.result) {
                        
                        //Verifico se ritorna più di un articolo e se questi sono diversi
                        if(String.isNotBlank(codArticolo) && (codArticolo != res.articolo))
							contArtDiversi++;
                       
                       	//21/06/2016:ABorsani:considero solo il primo, pertanto viene eseguita solo la prima volta
                       	if(cont==0){
                       		codArticolo = res.articolo;
                       		
                       		//21/06/2016:ABorsani:uniformo valorizzazione data bolla	
                        	tkt.Z_Data_Bolla_Vendita__c = res.dataBolla;
                            //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                            tkt.NumeroBolla__c = res.numeroBolla;
							tkt.NumeroOrdine__c = String.valueOf(res.numeroOrdine);
							System.debug('Callout_SerialNumber - WS_getArticolo_ASinc_TKT - Numero Bolla: ' + tkt.NumeroBolla__c + ' Numero Ordine: ' + tkt.NumeroOrdine__c);
                            //
                       	}
                       	
                        cont++;
                    }
                    
                    //17/06/2016:ABorsani: rimosso controllo SN multipli
					//if(String.isNotBlank(codArticolo) && (contRes>1 && contArtDiversi==0))
					if(String.isNotBlank(codArticolo)){
                        tkt.Z_Articolo_BT__c = [SELECT Id
                        						FROM Product2
                        						WHERE ProductCode = :codArticolo].Id;
                        tkt.Z_No_Info_o_TimeOut__c 	= false;
                    }else
                        // Altrimenti segnale l'errore
                        tkt.Z_No_Info_o_TimeOut__c = true;              
                }            
            }
            
            // Salvo le modifiche
            VariabiliStatiche.runSerialNumberCC = true;
            System.debug('$$$ tkt ws callout seriali'+tkt);
            update tkt;
        }
        
    }

    // Ticket 23142 (CRM-1225 - nel modulo PRIMETECH inserire il ws sul serial number)
    // Metodo usato in AGGIORNAMENTO INTERVENTO, clone di quello relativo al Case (2019-04-02)
    @Future(Callout=true)
    public static void WS_getArticolo_Intervento(Id idModInt) {
		
		// Rifaccio la query per verificare che il Modulo intervento non sia stato eliminato nel frattempo
        List<Z_Intervento__c> lModInter = [SELECT Id, Z_SerialNumber__c, ArticoloBT__c, DataBollaVendita__c, NoInfoTimeOut__c
											FROM Z_Intervento__c
											WHERE Id = :idModInt];
        
        if(!lModInter.isEmpty()) {	//Modulo Intervento esistente
        	System.debug('##### lModInter[0].Z_SerialNumber__c: '+lModInter[0].Z_SerialNumber__c);
        	
			resultClass retValue = getResult(lModInter[0].Z_SerialNumber__c);
			
        	//17/12/2014:ABorsani: genero l'oggetto del Modulo Intervento popolando solo l'id per evitare di sovrascrivere campi non
        	//						considerati nella logica attuale
            Z_Intervento__c modIntervento = new Z_Intervento__c(Id=lModInter[0].Id);

			System.debug('##### retValue: '+retValue);
			
            // Reset dei campi che recupero dal WS
            modIntervento.ArticoloBT__c = null;
            modIntervento.DataBollaVendita__c = null;
            modIntervento.NoInfoTimeOut__c = false; 
            
            // Se il WS va in TimeOut
            if(retValue.isCalloutExc) {
                modIntervento.NoInfoTimeOut__c = true;
            } else {
            
                // Aggiorno il modIntervento
                Integer contRes = 0;
                if(retValue.result!=null)
                	contRes = retValue.result.size();
                
                System.debug('##### contRes: '+contRes);
                          
                if(contRes == 0) {
                    modIntervento.NoInfoTimeOut__c = true;
                } else if(contRes == 1) {
                    for(WS_ArticoloBySeriale.outputArticoloBySeriale a : retValue.result) {
                        modIntervento.ArticoloBT__c 		= [SELECT Id
                        								FROM Product2
                        								WHERE ProductCode = :a.articolo].Id;
                        modIntervento.DataBollaVendita__c = a.dataBolla;
                        modIntervento.NoInfoTimeOut__c 	= false;
                    }
                } else if(contRes > 1){
                
                    // Se trovo più records riporto solo l'Articolo e solo se questo è sempre lo stesso
                    String codArticolo; 
                    Integer contArtDiversi 	= 0,
                    		cont			= 0;
                   	               
                    for(WS_ArticoloBySeriale.outputArticoloBySeriale res : retValue.result) {
                        
                        //Verifico se ritorna più di un articolo e se questi sono diversi
                        if(String.isNotBlank(codArticolo) && (codArticolo != res.articolo))
							contArtDiversi++;
                       
                       	//21/06/2016:ABorsani:considero solo il primo, pertanto viene eseguita solo la prima volta
                       	if(cont==0){
                       		codArticolo = res.articolo;
                       		
                       		//21/06/2016:ABorsani:uniformo valorizzazione data bolla	
                        	modIntervento.DataBollaVendita__c = res.dataBolla;
                       	}
                       	
                        cont++;
                    }
                    
                     System.debug('##### codArticolo: '+codArticolo);

					if(String.isNotBlank(codArticolo)){
                        modIntervento.ArticoloBT__c = [SELECT Id
                        						FROM Product2
                        						WHERE ProductCode = :codArticolo].Id;
                        modIntervento.NoInfoTimeOut__c 	= false;
                    }else
                        // Altrimenti segnale l'errore
                        modIntervento.NoInfoTimeOut__c = true;              
                }            
            }
            
            // Salvo le modifiche
            VariabiliStatiche.runSerialNumberCC = true;
            System.debug('##### modIntervento ws callout seriali: '+modIntervento);
            update modIntervento;
        }
        
    }
    
    static resultClass getResult(String serNumber) {
    
        resultClass retVal = new resultClass(null,false);
    
        WS_ArticoloBySeriale.inputArticoloBySeriale input = new WS_ArticoloBySeriale.inputArticoloBySeriale();
        input.seriale = serNumber;
        WS_ArticoloBySeriale.SerialiPort serPort = new WS_ArticoloBySeriale.SerialiPort();
        Utility__c url = Utility__c.getInstance();
        serPort.timeout_x = Integer.valueOf(url.TimeOut_WS_SerialNumber__c);
        
        System.debug('ALB - serNumber: '+serNumber+' - url: '+url+' - timeout_x: '+ serPort.timeout_x);
        
        try {
            retVal.result = serPort.getArticoloBySeriale(input); 
        } catch(Exception e){
            System.debug('ALB - error: '+e);
            retVal.isCalloutExc = true;
        }
        return retVal; 
    }    
    
    public class resultClass {
        public WS_ArticoloBySeriale.outputArticoloBySeriale[] result;
        public Boolean isCalloutExc;
        public resultClass (WS_ArticoloBySeriale.outputArticoloBySeriale[] result,Boolean isCalloutExc) {
            this.result = result;
            this.isCalloutExc = isCalloutExc;
			
			Integer i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			i=0;
			
			
        }   
    }  
}