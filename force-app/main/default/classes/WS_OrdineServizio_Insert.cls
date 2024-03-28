/**
*   Autore:         Andrea Borsani
*   Data creazione: 27/05/2014
*   Descrizione:    Inserisce un ordine di servizio per il Centro Assistenza Tecnica 
*                   dal portale eCommerce
*
**/
global class WS_OrdineServizio_Insert {

    static Map<String,String> mapCodiceTipoContr = new Map<String,String>{
							//08/03/2016:ABorsani:sostituzione tipo ODS MH
							//'1010'=>'MH - Intervento CAT',
							'1010'=>'MH - Estensione Garanzia',
							'2010'=>'UM - Assistenza on Site F.G.',
							'2020'=>'UM - Assistenza Tecnica',
							'2030'=>'UM - Exchange',
							'2040'=>'UM - Intervento per Verifica Tecnica',
							'2050'=>'UM - Messa in Funzione',
							'2060'=>'UM - Riparazione',
							'2070'=>'UM - Sostituzione F.G.',
							'2080'=>'UM - Visita di Manutenzione Preventiva'
							};
                                        
    webservice static Response insertOrdineServizio(InputOrdineServizio inputOdS){
        
        Error err = new Error();
        DatiOrdineServizio dos = new DatiOrdineServizio();
        Response res = new Response(err, dos);
        
        Savepoint sp;
        
        try{
        	
        	system.debug('$$$ inputOdS '+inputOdS);
            if(inputOdS==null || String.isBlank(inputOdS.idImpiantoSF))
                    err.setMsg('8', 'Dati obbligatori');
            else{
                
                system.debug('$$$ inputOdS '+inputOdS);
    
                //Controllo validità impianto
                Asset imp = recuperaImpianto(inputOdS.idImpiantoSF, err);
                if(imp==null)
                    return res;
                
                //Controllo eventuale codice prodotto acquisito
                Product2 prodServizio;
                if(String.isNotBlank(inputOdS.codiceArticolo)){
                    
                    prodServizio = recuperaProdotto(inputOdS.codiceArticolo.trim(), err);               
                    if(prodServizio==null)
                        return res;
                }
                
                Product2 prodBT;
                if(String.isNotBlank(inputOdS.descrizione)){
                    
                    prodServizio = recuperaProdotto(inputOdS.descrizione.trim(), err);              
                    if(prodServizio==null)
                        return res;
                }
                
                sp = Database.setSavepoint();
                
                //Verifico se l'indirizzo dell'impianto coincide con quello del proprietario
                Z_OrdineServizio__c ods = new Z_OrdineServizio__c(
                                                    Z_Impianto__c       	= imp.Id,
                                                    Z_Cliente__c        	= imp.Z_Cliente_Finale__c,
                                                    Z_Serial_Number__c  	= inputOds.serialNumber,
                                                    Z_Prodotto_BT__c    	= prodBT!=null?prodBT.Id:null,
                                                    Z_Note__c           	= inputOds.note,
                                                    Z_Type__c           	= integer.valueOf(inputOds.codiceTipoServizio),
                                                    Z_TipoServizio__c   	= mapCodiceTipoContr.get(inputOds.codiceTipoServizio),
                                                    Z_Codice_Coupon_Ods__c 	= inputOds.codiceCoupon,
                                                    Z_Servizio__c       	= prodServizio.Id,
                                                    Z_Provenienza__c    	= Cost.ODS_PROVENIENZA_eCOMM,
                                                    Stato__c            	= Cost.ODS_REGISTRATO,
                                                    Z_Fax_Intervento__c                 = imp.Z_Fax_Proprietario__c,
                                                    Z_Posta_Elettronica_Intervento__c   = imp.Z_Email_Proprietario__c,
                                                    Z_Societa_Intervento__c             = imp.Z_Ragione_Sociale_Proprietario__c,
                                                    Z_Telefono_Intervento__c            = imp.Z_Telefono_Proprietario__c,
                                                    Z_Fatturazione__c                   = true,
                                                    Z_Contratto__c						= inputOds.idContrattoSF
                                        );
                                        
                if(imp.Z_Flag_Stesso_Indirizzo_Proprietario__c){
                
                    ods.Z_Indirizzo_Intervento__c   	= imp.Z_Indirizzo_Proprietario__c;
                    ods.Z_Cap_Intervento__c         	= imp.Z_CAP_Proprietario__c;
                    ods.Z_Localita_Intervento__c    	= imp.Z_Localita_Proprietario__c;
                    ods.Z_Provincia_Intervento__c   	= imp.Z_Provincia_Proprietario__c;
                    ods.Z_Nazione_Intervento__c     	= imp.Z_Cliente_Finale__r.Z_Descrizione_Nazione__r.Name!=null?imp.Z_Cliente_Finale__r.Z_Descrizione_Nazione__r.Name:'Italia';
                    ods.Z_Stesso_Indirizzo_Richiedente__c = true;   
                }else{
                
                    ods.Z_Indirizzo_Intervento__c   = imp.Z_Indirizzo_Impianto__c;
                    ods.Z_Cap_Intervento__c         = imp.Z_CAP_Impianto__c;
                    ods.Z_Localita_Intervento__c    = imp.Z_Localita_Impianto__c;
                    ods.Z_Provincia_Intervento__c   = imp.Z_Provincia_Impianto__c;
                    ods.Z_Nazione_Intervento__c     = imp.Z_Nazione_Impianto__c;
                }
                
                Util_eCommerce.getContatto(ods);
                
                insert ods;
                
                Z_RigaOrdineServizio__c rigaOds = new Z_RigaOrdineServizio__c(
                                                                            Z_Ordine_di_servizio__c= ods.Id,
                                                                            Z_Prezzo_di_Listino__c= inputOds.importoOriginale,
                                                                            Z_Importo__c        = inputOds.importoScontato,
                                                                            Z_Desc_Prodotto__c  = prodServizio.Z_Gruppo__r.Name+' - '+prodServizio.Name,
                                                                            Z_Prodotto__c       = prodServizio.Id,
                                                                            Z_RichiestaFatturazione__c = true);
                insert rigaOds;
                
                Z_OrdineServizio__c newOds = [select id,Name
                                             from Z_OrdineServizio__c
                                             where id=:ods.Id];
                
                dos.idOrdineSF = newOds.Id;
                dos.numeroODS = newOds.Name;
                
                err.setMsg('0', Cost.WS_Valid_Code);
            }   
        }catch(Exception e){
            
            system.debug('$$$ exception '+e);
            err.setMsg('-1', Cost.WS_Error_DB+': '+e);
            
            if(sp!=null)
                Database.rollback(sp);
        }   
        
        return res;
    }
    
    //Verifica la validità dell'impianto
    static Asset recuperaImpianto(String impId, Error err){
        
        Asset imp;
        List<Asset> listImp = [select id,Status,Z_Cliente_Finale__c, Z_Ragione_Sociale_Proprietario__c,Z_Indirizzo_Impianto__c,Z_Nazione_Impianto__c,
                                    Z_Provincia_Impianto__c,Z_CAP_Impianto__c,Z_Localita_Impianto__c,Z_Telefono_Proprietario__c,
                                    Z_Email_Proprietario__c,Z_Fax_Proprietario__c, Z_Indirizzo_Proprietario__c,Z_CAP_Proprietario__c,
                                    Z_Localita_Proprietario__c,Z_Provincia_Proprietario__c,Z_Cliente_Finale__r.Z_Descrizione_Nazione__r.Name,
                                    Z_Flag_Stesso_Indirizzo_Proprietario__c
                                from Asset
                                where id=:impId];
        if(listImp.isEmpty())
            err.setMsg('1', 'Impianto non trovato');
        else{
            
            if(listImp[0].Status=='1')
                imp=listImp[0];
            else
                err.setMsg('6', 'Impianto non attivo');
        }
        
        return imp;
    }
    
    //Verifica la validità del prodotto
    static Product2 recuperaProdotto(String productCode, Error err){
        
        Product2 prod;
        List<Product2> listProd = [select id,isActive, Name, Z_Gruppo__r.Name
                                    from Product2
                                    where productCode=:productCode];
        
        if(!listProd.isEmpty()){
        
            if(listProd[0].isActive)
                prod = listProd[0];
            else
                err.setMsg('6','Prodotto ['+productCode+'] non attivo');
        }else
            err.setMsg('1','Prodotto ['+productCode+'] non esistente');
        
        return prod;
    }
    
    global class InputOrdineServizio{
        
        webservice String idImpiantoSF;
        webservice String serialNumber;//   NULL se MYHOME, Serial NUMBER DEL SINGOLO ups
        webservice String descrizione;//Descrizione Opzionale
        webservice String codiceTipoServizio;//Codice tipo di servizio
        webservice String codiceArticolo;
        webservice String codiceCoupon;//Codice Coupon  Opzionale
        webservice Decimal importoOriginale;//Importo originale
        webservice Decimal importoScontato;//Importo Scontato   
        webservice String note;//Note   Opzionale
        //07/04/2015:ABorsani: aggiunto id contratto
        webservice String idContrattoSF;
    }
    
    global class DatiOrdineServizio{
        
        webservice String idOrdineSF;
        webservice String numeroODS;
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
        webservice DatiOrdineServizio ordineServizio;
        
        public Response(Error err, DatiOrdineServizio dos){
            
            this.err            = err;
            this.ordineServizio = dos;
        }
        
    }
    
}