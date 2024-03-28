/**
*   Autore:         R. Tocchella
*   Data creazione: 02/03/2017
*   Descrizione:    WS creato per la gestione dei tkt in casella legati al CTI Genesys
*                   In input verranno passati:
*                   IDAccount, IdContact, DAS (Valore scelto nell'IVR) , 
*                   ANI (Numero del chiamante), DNIS (Numero a cui essere richiamato), 
*                   TIPO (1 = Urgente ; 2 = Non Urgente) 
*                    
*   Classe di Test: Test_WS_CTI_STCBO_CreaTktCasella
**/

global class WS_CTI_STCBO_CreaTktCasella {
 
    webservice static Response CreaTkt(TktRequest tk){
         
        //metodo per la gestione delle regole di assegnazione delle code
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.assignmentRuleHeader.useDefaultRule= true;
        
        Ticket ag = new Ticket();
        Error err = new Error();
        Response resp = new Response(err, ag);
        
        String Oggetto;
        String Servizio;
        String Priorita;
        String TipoUtente;
        String SMS;   
        Id tmpId;
        String sKey;  
        boolean isError = false;   
        
        Case c = null;
        Z_Sollecito__c sollecito = null;
        
        String DescB = '';
        
        System.debug('*******DATI IN INPUT tk  ' + tk);
        
        
        try{  
        
            //try{
            
                //verifico che sia una chiamata urgente o no
                Priorita = tk.TIPO == '1'? 'Alta': 'Standard';
            //}catch (System.StringException e){
            //  System.debug('*******Errore sul TIPO di priorità:  ' + e);
            //} 
            
            //In base al valore del campo DAS setto l'oggetto del caso
            if(tk.DAS == '0'){
                
                Oggetto     = 'BO Home System/Terziario';
                Servizio    = 'Problema Prodotto';
                DescB       = 'TER - ';
                TipoUtente  = 'FTC'; 
            }else
                if(tk.DAS == '2'){
                    
                    Oggetto     = 'BO Home System/Terziario';
                    Servizio    = 'Problema Prodotto';
                    DescB       = 'TER - ';
                    TipoUtente  = 'CAT'; 
            }else
                if(tk.DAS == '1'){
                    
                    Oggetto     = 'BO Home System/Terziario';
                    Servizio    = 'Problema Prodotto';
                    TipoUtente  = 'FTC';
                    DescB       = 'HS - '; 
            }else
                if(tk.DAS == '3'){
                    
                    Oggetto     = 'BO Home System/Terziario';
                    Servizio    = 'Problema Prodotto';
                    TipoUtente  = 'CAT';
                    DescB       = 'HS - ';
            }else
                if(tk.DAS == '4'){
                    
                    Oggetto = 'BO Protezione Potenza';
                    Servizio = 'Problema Prodotto';
            }else
                if(tk.DAS == '5'){
                    
                    Oggetto = 'BO Serie Civili';
                    Servizio = 'Problema Prodotto';
                    TipoUtente = 'FTC';
            }else
                if(tk.DAS == '7'){
                    
                    Oggetto     = 'BO UPS';
                    Servizio    = 'Problema Prodotto UPS';
                    TipoUtente  = 'FTC';
            }else
                if(tk.DAS == '6'){
                    
                    Oggetto     = 'BO Preventivazione UPS';
                    Servizio    = 'Preventivi UPS';
                    TipoUtente  = 'CAT';
            }else
                if(tk.DAS == '8'){
                    
                    Oggetto     = 'BO IME';
                    Servizio    = 'Problema Prodotto IME';
                    TipoUtente  = 'FTC';        
            }else
                if(tk.DAS == '10'){
                    
                    Oggetto     = 'BO ZUCCHINI/EDM/MT';
                    Servizio    = 'Preventivi ZUCCHINI/EDM/MT';
                    TipoUtente  = 'FTC';                         
            }else
                if(tk.DAS == ''){
                    
                    Oggetto     = 'BO Home System/Terziario';
                    Servizio    = 'Problema Prodotto';
                    TipoUtente  = 'N.D.';
                    DescB       = 'Nessuna Selezione - ';
            }
            
            System.debug('******* Oggetto ='+ Oggetto);
            System.debug('******* Servizio ='+ Servizio);
            System.debug('******* ANI ='+ tk.ANI);
            System.debug('******* DNIS ='+ tk.DNIS);
            System.debug('******* IDAccount ='+ tk.IDAccount);
            System.debug('******* IdContact ='+ tk.IdContact);
            System.debug('******* DAS ='+ tk.DAS);
            System.debug('******* TIPO ='+ tk.TIPO);

            List<CaseServizioCode__mdt> cscMdt = new List<CaseServizioCode__mdt>();
            List<Group> listGroup = new List<Group>();
            String sOwnerId = '';
            if(Oggetto != null){

                cscMdt = [SELECT Id,Coda__c FROM CaseServizioCode__mdt WHERE Oggetto__c =: Oggetto LIMIT 1];
                if(!cscMdt.isEmpty()){
                    listGroup = [SELECT Id FROM Group WHERE Name =:cscMdt[0].Coda__c AND Type = 'Queue'];
                }
                if(!listGroup.isEmpty()){sOwnerId=listGroup[0].Id;}
            }
            
            Email__c emCS = Email__c.getInstance();
            String dominioSMS = emCS.DominioSms__c;
            
            //Invio SMS di avvenuta registrazione del tkt        
            if(String.isNotBlank(tk.DNIS)){
                
                SMS = tk.DNIS + dominioSMS;//'@sms.kqumg.it';
            }else      
                if(String.isNotBlank(tk.ANI))
                    SMS = tk.ANI + dominioSMS;//'@sms.kqumg.it';
                  
            System.debug('******* SMS ='+ SMS );
          
            try{
                    
                tmpId = (Id) tk.IdContact;
                sKey = tmpId;
                        
            }catch(Exception e){

                invalidRecord(err, '9','ID nominativo non valido', ag, tk.IdContact);
                isError = true;
            }
                
            if(!isError)
            //if (tk.IdContact == null)  
            {              
                //Se l'FTC ha già aperto un tkt con il flag 'Tkt In Casella' alzato allora ci inserisco un SOLLECITO
                
                //Creo un sollecito solo se lo stato è "Da Assegnare" 
                System.debug('******* prima dell IF stampo tk.IdContact=  ' + tk.IdContact);
                
                List<String> listStatus = new List<String>{Cost.Caso_Status_Chiuso, Cost.Caso_Status_Completo};
                
                List<Case> cOld = [Select Id, Z_TktCasella__c, Status, Z_Account_Codice_Servizi__c,ContactId, Subject 
                                     From Case 
                                     Where ContactId = :tk.IdContact and 
                                           Z_TktCasella__c = true and 
                                           Status = 'Da Assegnare'
                                           //NOT IN :listStatus
                                     //limit 1
                                     ];
                     
                System.debug('******* prima dell IF stampo cOld=  ' + cOld); 
                 
                                
                if(!cOld.IsEmpty()) 
                { 
                    date myDateTime = date.Today();
                    system.debug('******* myDateTime ='+ myDateTime );
                    
                                       
                    //Creo un sollecito solo se lo stato è "Da Assegnare"
                    //if(cOld[0].Status!=Cost.Caso_Status_Assegn ){
                    
                    //Verifico che la DAS sia uguale. Se uguale creo sollecito se diversa creo tkt
                    String DescrBreve = DescB + '' + TipoUtente;
                    System.debug('******* DescrBreve  ' + DescrBreve);
                    String IdTktOld;
                    
                    //scorro la lista per vedere se esiste un tkt in stato da assegnare e se la DAS selezionata è la stessa
                    for(Case cas: cOld ){
                        if (cas.Subject == DescrBreve)
                      { 
                          IdTktOld = cas.Id;  
                      }     
                    }//For  
                        
                    system.debug('******* IdTktOld ='+ IdTktOld );
                    
                    //Verifico che nella lista ho trovato un tkt che soddisfa i criteri     
                    if(IdTktOld == null)    
                       {
                        // Creo un nuovo tkt perché non ho tkt con stato da assegnare e DAS uguale
                           c = new Case();
                           c.Priority    = Priorita;
                           c.Subject     = DescB + '' + TipoUtente;
                           c.Status      = Cost.Caso_Status_Assegn;
                           c.Origin      = Cost.TktOrigin_STC;
                           c.Z_Caso_Servizio__c = Servizio;
                           //c.Z_Caso_Oggetto__c = Oggetto;
                           if(String.isNotBlank(sOwnerId)){c.OwnerId = sOwnerId;}
                           c.Z_Esigenza_Cliente__c =  tk.ANI + ' --- Telefono: ' + tk.DNIS;
                           c.ContactId       = tk.IdContact;
                           c.AccountId       = tk.IdAccount;
                           c.Z_TktCasella__c = true;
                           c.Z_Utente_Finale_Telefono__c = tk.DNIS;
                           c.Z_Caso_SMSMHClasseA__c = SMS;

                        system.debug('******* caso 1 ='+ c );
                    }else{
                        
                        //Creo un sollecito perché ho trovato un tkt con le caratteristiche cercate
                        String msg = 'Chiamata di sollecito del '+myDateTime.format();
                        sollecito = new Z_Sollecito__c(//Z_Id_Caso__c       = cOld[0].Id,
                                                        Z_Id_Caso__c = IdTktOld,
                                                        Testo_Sollecito__c  = msg,
                                                        Z_SMS_Genesys__c    = SMS);
                        system.debug('******* sono nel sollecito ='+ sollecito );
                    }
                 
                  
                 
                }else{
                    
                    // Creo un nuovo tkt perché il tkt trovato ha stato diverso da "Da Assegnare"
                    c = new Case();
                    c.Priority    = Priorita;
                    c.Subject     = DescB + '' + TipoUtente;
                    c.Status      = Cost.Caso_Status_Assegn;
                    c.Origin      = Cost.TktOrigin_STC;
                    c.Z_Caso_Servizio__c  = Servizio;
                    //c.Z_Caso_Oggetto__c = Oggetto;
                    if(String.isNotBlank(sOwnerId)){c.OwnerId = sOwnerId;}
                    c.Z_Esigenza_Cliente__c = tk.ANI + ' --- Telefono: ' + tk.DNIS;
                    c.ContactId = tk.IdContact;
                    c.AccountId = tk.IdAccount;
                    c.Z_TktCasella__c     = true;
                    c.Z_Utente_Finale_Telefono__c = tk.DNIS;
                    c.Z_Caso_SMSMHClasseA__c      = SMS;
                        
                        system.debug('******* caso 2 ='+ c );
                }
                 
            }else{
                
                   // L'utente non viene trovato a BIC apro un tkt come 'Utente Sconosciuto'
                c = new Case();
                c.Priority   = Priorita;
                c.Status     = Cost.Caso_Status_Assegn;
                c.Origin     = Cost.TktOrigin_STC;
                c.Z_Caso_Servizio__c = Servizio;
                //c.Z_Caso_Oggetto__c = Oggetto;
                if(String.isNotBlank(sOwnerId)){c.OwnerId = sOwnerId;}
                c.Z_Esigenza_Cliente__c      = 'Cliente Sconosciuto - ' + tk.ANI + ' --- Telefono: ' + tk.DNIS;
                c.Z_Utente_Finale_RagSoc__c  = 'Utente Sconosciuto';
                c.Z_TktCasella__c            = true;
                c.Z_Utente_Finale_Telefono__c = tk.DNIS;
                c.Z_Caso_SMSMHClasseA__c     = SMS;

                system.debug('******* caso sconosciuto ='+ c );
            }
            
            // Insert the new Case and it will be created and appended to the Case record
            if(c != null){
                
                c.setOptions(dmo);
                insert c;     
                err.code = '0';
                err.descr = 'Creato ticket';
                ag.IDAccount = c.AccountId;
                ag.IDContact = c.ContactId;
                              
            }else{
                
                // Insert Sollecito al Case esistente
                insert sollecito;
                err.code = '2';
                err.descr = ' Inserito Sollecito';
                ag.IdSollecito = sollecito.Id;
            }
        
        }catch(Exception e){
        
            err.code = '-1';
            err.descr = e.getMessage();
        } 
        
        return resp;
    }
    
    //Metodo che segnala che l'input non ha trovato alcuna corrispondenza
    static void invalidRecord(Error err, String code, String description, Ticket ag, String recId){
        
        ag.IDContact    = recId;
        err.setMsg(code, description);
    }

    global class TktRequest{
           
        webservice String DAS;
        webservice String IdAccount;
        webservice String IdContact;
        webservice String ANI;
        webservice String DNIS;
        webservice String TIPO;
        
        public TktRequest(String DAS, String IdAccount, String IdContact, String ANI, String DNIS, String TIPO) {
            
            this.DAS        = DAS;
            this.IdAccount  = IdAccount;
            this.IdContact  = IdContact;
            this.ANI        = ANI;
            this.DNIS       = DNIS;
            this.TIPO       = TIPO;
        }
    }
    
    global class Response {
        
        webservice Error err;
        webservice Ticket tkt;
        
        public Response(Error err, Ticket tkt){
            
            this.err= err;
            this.tkt= tkt;
        }
    }

    global class Error {
        
        webservice String code;
        webservice String descr;
        
        public void setMsg(String code, String descr){
            
            this.code = code;
            this.descr = descr;
        }
    }

    
    global class Ticket{
       
        webservice String IDAccount;
        webservice String IDContact;
        webservice String IdSollecito;

    }
}