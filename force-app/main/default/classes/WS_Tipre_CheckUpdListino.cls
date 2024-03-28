/*
    Autore      = BobH2o
    Descrizione = Bticino Academy Ritorno dei corsi di un utente 
    Input       = TipoListino (GG/RR/VD/CT/LIVA), Data Aggiornamento
    Output      = true  se ci sono aggiornameni per il listino selezionato
*   Classe test = Test_tipre.cls	
*/
global class WS_Tipre_CheckUpdListino {
    global class TipreCheckUpdRequest
    {
        webservice String TipoListino;
        webservice Date   dtAgg;
        
        public TipreCheckUpdRequest(String TipoListino, Date dtAgg)
        {
            this.TipoListino = TipoListino;
            this.dtAgg = dtAgg;
        }
    }
    
    global class Response
    {
        webservice Error err;
        webservice Boolean isUpd;
        
        public Response(Error err, Boolean isUpd)
        {
            this.err= err;
            this.IsUpd = isUpd;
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
    
    webservice static Response CheckUpdListino(TipreCheckUpdRequest TpCheck)
    {
        
        List<Pricebook2> Listino = new List<Pricebook2>();
        List<PricebookEntry> Listpbe = new List<PricebookEntry>();
        List<Z_ListinoLivelloA__c> listLiVa = new List<Z_ListinoLivelloA__c>();
        
        Boolean isUpd = false;
        Error err=null;
        String livA = 'LIVA';        
        try
        {       
            if (TpCheck <> null) {
                
                String tList = tpCheck.TipoListino.ToUpperCase() ;
                Date dtAgg = tpCheck.dtAgg;
                
                if (tList != livA) {
                	tList += '%';
                	Listino = [Select Id, Name from Pricebook2 
                	            where IsActive = true 
                	              and Z_Catalogo_Estero__c = false
                	              and Name like :tList];
                    
	                if (Listino.IsEmpty()) {
	                    system.debug('NESSUN LISTINO ATTIVO A SISTEMA');
	                    err =new Error(21,'Nessun Listino Attivo di tipo: ' +  tList);
	                } else {
	                    system.debug('BOBH2O ID LISTINI: ' + listino[0].id);  
	                             
	                    if ( TpCheck.dtAgg != null )  {     
	                        Listpbe = [Select Id from Pricebookentry 
	                                    where IsActive = true and SystemModStamp >= :dtAgg and  PriceBook2.Name like :tList limit 1];
	                                
	                        if (Listpbe.IsEmpty() &&  dtAgg != null ) {
	                            err = new Error(-2,'Nessun Articolo da aggiornare per il listino: ' +  tList.substring(0,tlist.length() - 1));
	                        } else {
	                            err = new Error(0,'Aggiornamenti Disponibili per il listino: ' +  tList);
	                            isUpd=true;
	                        } // if (Listpbe.IsEmpty() &&  dtAgg != null )
	                    } else {
	                        err = new Error(-4,'Il parametro data é nullo');
	                    }//if ( TpCheck.dtAgg != null )
	                } //if (Listino.IsEmpty())
                } else { 
                	// Verifica se ci sono state modifiche al custom setting Livello A
                	if ( TpCheck.dtAgg != null ) {
	                	listLiVa =  [select id, systemmodstamp 
	                	               from Z_ListinoLivelloA__c 
	                	              where setupOwnerId = :userinfo.getOrganizationId() 
	                	                and systemmodstamp >= :dtAgg];
                	              
	                	if (listLiVa.IsEmpty()) {
	                		system.debug('NESSUN CUSTOM SETTING LIVELLO A PRESENTE A SISTEMA');
		                    err =new Error(22,'NESSUN CUSTOM SETTING LIVELLO A PRESENTE A SISTEMA: ' +  tList);
	                	} else {
	                		err = new Error(0,'Aggiornamenti Disponibili per il custom setting: ' +  tList);
	                        isUpd=true;
	                	}
                	} else {
                		err = new Error(-4,'Il parametro data é nullo');
                	}
                } //if (tList != livA)
            } else {
                err = new Error(-3,'Parametri di chiamata non definiti');
            } //if(TpChech <> null)
            
        } catch(Exception e){
            err= new Error(-1,Cost.WS_Error_DB+' '+e);
        }
        return new Response(err,isUpd);
    }       
}