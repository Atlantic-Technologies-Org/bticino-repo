/* Classe che gestisce l'invio mail dai Contratti */
public class invioMailContrattoController {

    public String     contractID {get; set;}
    public String     typeEmail {get; set;}
    public Boolean    error {get; set;} 
    public Contract   co {get; set;}
    public User       u {get; set;}
    public Asset      imp {get; set;}
    public String     emailText {get; set;}
    public String     emailTextAgg {get; set;}
    public String     toCc {get; set;}
    public String     destGen {get; set;}
    public String     oggetto {get; set;}
    public String     oggettoGen {get; set;}
    public Boolean    isMailGenerica {get; set;}
    public List<custAttach>    listCustAtt {get; set;}
    public Boolean             tblAttRender {get;set;}
    public List<Attachment>    allegati {get; set;}
    public List<String>        allegatiID {get; set;} 
    public List<Attachment> newAttachments {get; set;}
    
    // Numero di attachments gestibili
    public static final Integer NUM_ATTACHMENTS_TO_ADD=1;
        
	//25/11/2015:ABorsani:aggiunta variabile
    boolean isValidType = false;
    
    //11/10/2016:ABorsani:aggiunto
    UserPermission__c upCS = UserPermission__c.getInstance();
    
    public invioMailContrattoController () {
    	
        try{
        	
            error = false;
            isMailGenerica = false;
            
            Map<String,String> mapParams = ApexPages.currentPage().getParameters();
            
            contractID 	= mapParams.get('id');
            typeEmail 	= mapParams.get('type');
                      
            co 	= [SELECT Id, Name, Status, OwnerId, Z_Data_Scadenza__c, Z_Impianto__r.Id, Z_Email_Proprietario__c
            		FROM Contract
            		WHERE Id = :contractID];
            		
            imp = [SELECT Id, Name, Z_Cod_Impianto__c
            		FROM Asset
            		WHERE ID = : co.Z_Impianto__r.Id];
            		
            u 	= [SELECT Id, Name, Email
            		FROM User
            		WHERE Id = :co.OwnerID];
                        
            listCustAtt = new List<CustAttach>();
            tblAttRender = false;
            allegati = new List<Attachment>();
            allegatiID  = new List<String>();
            
            //11/10/2016:ABorsani:aggiunto controllo
	        if(co.OwnerId!=UserInfo.getUserId() && !upCS.Z_AbilitaPulsContr__c){
	        	
				systemMessage.messageError('Utente non abilitato');
				error = true;
	        }else
	            if(typeEmail==null) {
	                isMailGenerica = true;
	            } else {
	            	
	                if(co.Z_Data_Scadenza__c != null && co.Status != 'Bozza') {
	                	
	                	//25/11/2015:ABorsani:aggiunta variabile
	                	isValidType = true;
	                	
	                    if(typeEmail=='SCADENZA') {
	                        oggetto='BIC - Contratti - Notifica SCADENZA Contratto "' + co.Name + '"';
	                        emailText='Con la presente comunichiamo che il Contratto "' + co.Name + '", di cui siete titolari, scadrà in data ' + DateUtilities.convertToEUFormat(co.Z_Data_Scadenza__c,'/');// + '. "https://emea.salesforce.com/' + co.Id + '" Cliccate qui per accedere al contratto';                                
	                    } else if(typeEmail=='SCADUTO') {
	                        oggetto='BIC - Contratti - Notifica Contratto SCADUTO "' + co.Name + '"';
	                        emailText='Con la presente comunichiamo che il Contratto "' + co.Name + '", di cui siete titolari, è scaduto in data ' + DateUtilities.convertToEUFormat(co.Z_Data_Scadenza__c,'/');// + '. "https://emea.salesforce.com/' + co.Id + '" Cliccate qui per accedere al contratto';                                
	                    } else if(typeEmail=='RINNOVO') {
	                        oggetto='BIC - Contratti - Notifica RINNOVO Contratto "' + co.Name + '"';
	                        emailText='Con la presente sollecitiamo il rinnovo del Contratto "' + co.Name + '", di cui siete titolari, e che risulta scaduto in data ' + DateUtilities.convertToEUFormat(co.Z_Data_Scadenza__c,'/');// + '. "https://emea.salesforce.com/' + co.Id + '" Cliccate qui per accedere al contratto';                                
	                    } else if(typeEmail=='RINNOVATO') {
	                        oggetto='BIC - Contratti - Notifica Contratto RINNOVATO "' + co.Name + '"';
	                        emailText='Con la presente comunichiamo che il Contratto "' + co.Name + '", di cui siete titolari, è stato rinnovato e che la nuova scadenza è ora in data ' + DateUtilities.convertToEUFormat(co.Z_Data_Scadenza__c,'/');// + '. "https://emea.salesforce.com/' + co.Id + '" Cliccate qui per accedere al contratto';                                
	                    }
	                } else {
	                    oggetto = 'n.d.';
	                    emailText = 'n.d.';
	                    SystemMessage.messageWarning('Impossibile inviare questa e-mail perché non è stata specificata la Data di Scadenza o il Contratto è in Bozza!');
	                    //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Impossibile inviare questa e-mail perché non è stata specificata la Data di Scadenza o il Contratto è in Bozza!'));
	                    error = true;   
	                }
	            }
            
            newAttachments=new List<Attachment>();
            for(integer i=0;i<NUM_ATTACHMENTS_TO_ADD;i++)
                newAttachments.add(new Attachment());
            
        } catch(Exception e) {
            SystemMessage.messageError(''+e);
            error = true;
        }
    }

    public Pagereference sendEmail() {

        List<String> dest = new List<String>();
        List<String> to = new List<String>();
        if(typeEmail==null) {
            if(co.Z_Email_Proprietario__c != null) dest.addAll(destGen.split(';'));
        } else {
            if(co.Z_Email_Proprietario__c != null) dest.addAll(co.Z_Email_Proprietario__c.split(';'));
        }     
        if(toCc != null && toCc != '') to.addAll(toCc.split(';'));
    
        if(!to.isEmpty() || co.Z_Email_Proprietario__c != null) {
        
            Savepoint sp = Database.setSavepoint();
            try {
            
                // Creo il messaggio da inviare
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

                // Imposto i parametri
                mail.setToAddresses(dest);
                if(!to.isEmpty()) {
                    mail.setCcAddresses(to);
                }
               
               	Email__c emailCS = Email__c.getInstance(); 
               
               	//25/11/2015:ABorsani:sostituzione mittente con email generica
                //mail.setSenderDisplayName(Userinfo.getName());
	            List<OrgWideEmailAddress> listOWEA = [Select Id
	                                                  From OrgWideEmailAddress 
	                                                  where address=:emailCS.SenderEmailContratto__c];
	            if(!listOWEA.isEmpty())
	                mail.setOrgWideEmailAddressId(listOWEA[0].Id);
				//else{
				//	SystemMessage.messageError('Non è presente il mittente della mail. Contattare l\'amministratore del sistema');
				//	return null;
				//}
				
				String soggettoEmail;
                String testoEmail;
                if(typeEmail==null) {
                    soggettoEmail = oggettoGen;
                    testoEmail = emailTextAgg;
                }else
                	//25/11/2015:ABorsani:semplificazione
                	if(isValidType){
                		
                		soggettoEmail 	= oggetto;
                		testoEmail		= emailText+'\n'+emailTextAgg;
                	}
                /*	//25/11/2015:ABorsani:commentato per semplificazione
                	else if(typeEmail=='SCADENZA') {
                    soggettoEmail = 'BIC - Contratti - Notifica SCADENZA Contratto "' + co.Name + '"';
                    //testoEmail = '<p style="font-family: Verdana"> Con la presente comunichiamo che il Contratto "<span style = "font-weight: bold">' + co.Name + '</span>", di cui siete titolari, scadrà in data ' + DateUtilities.convertToEUFormat(co.Z_Data_Scadenza__c,'/') + '.<br><br><span style="font-family:Verdana; position:relative; top:2em"><a href="https://emea.salesforce.com/' + co.Id + '">Clicca qui per accedere al contratto.</a></span>' + '<br><br><span style="font-family:Verdana; position:relative; top:2em">' + emailTextAgg;                                
                    testoEmail = 'Con la presente comunichiamo che il Contratto "' + co.Name + '", di cui siete titolari, scadrà in data ' + DateUtilities.convertToEUFormat(co.Z_Data_Scadenza__c,'/') + '. "https://emea.salesforce.com/' + co.Id + '" Cliccate qui per accedere al contratto. '+ emailTextAgg;
                } else if(typeEmail=='SCADUTO') {
                    soggettoEmail = 'BIC - Contratti - Notifica Contratto SCADUTO "' + co.Name + '"';
                    //testoEmail = '<p style="font-family: Verdana"> Con la presente comunichiamo che il Contratto "<span style = "font-weight: bold">' + co.Name + '</span>", di cui siete titolari, è scaduto in data ' + DateUtilities.convertToEUFormat(co.Z_Data_Scadenza__c,'/') + '.<br><br><span style="font-family:Verdana; position:relative; top:2em"><a href="https://emea.salesforce.com/' + co.Id + '">Clicca qui per accedere al contratto</a></span>' + '<br><br><span style="font-family:Verdana; position:relative; top:2em">' + emailTextAgg;                                
                    testoEmail ='Con la presente comunichiamo che il Contratto "' + co.Name + '", di cui siete titolari, è scaduto in data ' + DateUtilities.convertToEUFormat(co.Z_Data_Scadenza__c,'/') + '. "https://emea.salesforce.com/' + co.Id + '" Cliccate qui per accedere al contratto. '+ emailTextAgg;
                } else if(typeEmail=='RINNOVO') {
                    soggettoEmail = 'BIC - Contratti - Notifica RINNOVO Contratto "' + co.Name + '"';
                    //testoEmail = '<p style="font-family: Verdana"> Con la presente sollecitiamo il rinnovo del Contratto "<span style = "font-weight: bold">' + co.Name + '</span>", di cui siete titolari, e che risulta scaduto in data ' + DateUtilities.convertToEUFormat(co.Z_Data_Scadenza__c,'/') + '.<br><br><span style="font-family:Verdana; position:relative; top:2em"><a href="https://emea.salesforce.com/' + co.Id + '">Clicca qui per accedere al contratto</a></span>' + '<br><br><span style="font-family:Verdana; position:relative; top:2em">' + emailTextAgg;                                
                    testoEmail = 'Con la presente sollecitiamo il rinnovo del Contratto "' + co.Name + '", di cui siete titolari, e che risulta scaduto in data ' + DateUtilities.convertToEUFormat(co.Z_Data_Scadenza__c,'/') + '. "https://emea.salesforce.com/' + co.Id + '" Cliccate qui per accedere al contratto. '+ emailTextAgg;
                } else if(typeEmail=='RINNOVATO') {
                    soggettoEmail = 'BIC - Contratti - Notifica Contratto RINNOVATO "' + co.Name + '"';
                    //testoEmail = '<p style="font-family: Verdana"> Con la presente comunichiamo che il Contratto "<span style = "font-weight: bold">' + co.Name + '</span>", di cui siete titolari, è stato rinnovato e che la nuova scadenza è ora in data ' + DateUtilities.convertToEUFormat(co.Z_Data_Scadenza__c,'/') + '.<br><br><span style="font-family:Verdana; position:relative; top:2em"><a href="https://emea.salesforce.com/' + co.Id + '">Clicca qui per accedere al contratto</a></span>' + '<br><br><span style="font-family:Verdana; position:relative; top:2em">' + emailTextAgg;                                
                    testoEmail = 'Con la presente comunichiamo che il Contratto "' + co.Name + '", di cui siete titolari, è stato rinnovato e che la nuova scadenza è ora in data ' + DateUtilities.convertToEUFormat(co.Z_Data_Scadenza__c,'/') + '. "https://emea.salesforce.com/' + co.Id + '" Cliccate qui per accedere al contratto. '+ emailTextAgg;
                }
                */
                mail.setSubject(soggettoEmail);
                mail.setPlainTextBody(testoEmail);
                mail.setUseSignature(false);
                mail.setSaveAsActivity(false);

                // AGGIUNGO ALLEGATI ALLA MAIL
                List<Messaging.Emailfileattachment> attachs = new List<Messaging.Emailfileattachment>();
                
                // Recupero gli allegati precedentemente inseriti sul Contratto
                for (Attachment curr: [SELECT Body, Name, ContentType FROM Attachment WHERE Id IN :allegatiID]) {
                    Messaging.Emailfileattachment temp = new Messaging.Emailfileattachment();
                    temp.setBody(curr.Body);
                    temp.setFileName(curr.Name);
                    temp.setContentType(curr.ContentType);
                    attachs.add(temp);                    
                    curr.Body = null; // Annullo Body per problema Max View State (128k)
                }
                mail.setFileAttachments(attachs);

                // INVIO
                List<Messaging.Sendemailresult> results;
                try{
                    results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
                }catch(Exception e){
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,SystemMessage.getWellFormedMessage(e)));
                    
                    // Aggiunta istruzione di rollback per ripristinare lo stato del db
                    Database.rollback(sp);
                    SystemMessage.controllerError('invioMailContrattoController', e);
                    return null;
                }

                // L'invio di ogni singola mail potrebbe non essere andato a buon fine
                Boolean success = true;
                for (Messaging.SendEmailResult ser : results) {
                    if (!ser.isSuccess()) {
                        success = false;
                        break;
                    }
                }
                if (success) {
                
                    // Aggiungo la MAIL nell'elenco correlato dedicato
                    Z_Email_Contratti_Servizi__c emailContr = new Z_Email_Contratti_Servizi__c();
                    emailContr.Z_Contratto__c = co.Id;
                    if(typeEmail==null) {
                        emailContr.Z_Indirizzo_To__c = destGen;
                    } else 
                        emailContr.Z_Indirizzo_To__c = co.Z_Email_Proprietario__c;
                    emailContr.Z_Indirizzi_CC__c = toCc;
                    emailContr.Z_Oggetto__c = soggettoEmail;
                    emailContr.Z_Testo__c = testoEmail;
                    insert emailContr;

                    // INSERISCO GLI ALLEGATI nell'elenco Note e Allegati dell'elenco correlato dedicato
                    if(!allegatiID.isEmpty()) {               
                        for (Attachment newAtt : [SELECT Body, Name, ContentType FROM Attachment WHERE Id IN :allegatiID]) {                         
                            if (newAtt.Name != null && newAtt.Body != null) {
                                Attachment attEmailContr = new Attachment();
                                attEmailContr = newAtt.clone();
                                attEmailContr.ParentId = emailContr.Id;
                                attEmailContr.IsPrivate = true;
                                attEmailContr.OwnerId = UserInfo.getUserId();
                                attEmailContr.Body = newAtt.Body;
                                attEmailContr.Name = newAtt.Name;
                                attEmailContr.ContentType = newAtt.ContentType;
                                insert attEmailContr;  
                                newAtt.Body = null; // Annullo Body per problema Max View State (128k)
                            }
                        }
                    }                    

                    // ELIMINO SEMPRE GLI ALLEGATI dal Contratto
                    delete allegati;
                
                    Pagereference pageCS = new Pagereference('/' + contractID);
                    return pageCS;
                } else {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Specificare almeno un indirizzo email valido'));
                    return null;
                }
                                
            } catch(Exception e){
                Database.rollback(sp);
                SystemMessage.controllerError('invioMailContrattoController', e);
                return null;
            }
         
        } else {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Specificare almeno un indirizzo email valido'));
            return null;
        }  
    }

    public Pagereference addAttachment() {
    
        Savepoint sp = Database.setSavepoint();
        try{
            for (Attachment newAtt : newAttachments)
              if (newAtt.Name != null && newAtt.Body != null) {
                // Gestisco due liste, una di attachment ed una di ID per problema Max View State (128k)
                Attachment temp     = new Attachment();
                temp                = newAtt.clone();
                temp.ParentId       = co.Id;
                temp.IsPrivate      = true;
                temp.OwnerId        = UserInfo.getUserId();
                allegati.add(temp);
                
                // Inserisco l'allegato sotto il Contratto per tenerlo in memoria - problema Max View State (128k)
                insert temp;
                    
                listCustAtt.add(new custAttach(new Attachment(id=temp.Id,name = newAtt.Name)));
                 
                // Aggiorno la lista ID per la SELECT prima dell'invio Email
                allegatiID.add(temp.ID);
                
                // Annullo Body per problema Max View State (128k)
                temp.Body = null;
                
                // Resetto il file per evitare problema allegati duplicati
                newAtt.Body = null;
                newAtt.Name = null;
                tblAttRender = true;
            }        

        } catch(Exception e){
            if(sp!=null)
                Database.rollback(sp);
            SystemMessage.messageError(''+e);
        }
 
        return null;
    }

    public Pagereference removeAttachment() {

        try{            
            List<Integer> listToDel = new List<Integer>();
            List<Attachment> listAttachToDel = new List<Attachment>();
            Integer i = 0;
            for(custAttach custAtt: listCustAtt){
                if(custAtt.selected){                    
                    if(!listToDel.isEmpty())
                        listToDel.add(0,i);
                    else
                        listToDel.add(i);
                        
                    listAttachToDel.add(custAtt.att);
                }                
                i++;
            }

            if(!listAttachToDel.isEmpty()){
                delete listAttachToDel;
                
                // Rimuovo l'allegato dalla lista nella mail
                for(Integer pos: listToDel){
                    listCustAtt.remove(pos);                    
                    allegati.remove(pos);
                    allegatiID.remove(pos);
                }                
                tblAttRender = !listCustAtt.isEmpty();
            }

        } catch(Exception e){
            SystemMessage.messageError(''+e);
        }
        return null;
    }

    public Pagereference cancel() {
        Pagereference pageCS = new Pagereference('/' + contractID);
        return pageCS;
    }
    
    public Pagereference cancelEmail() {
        Pagereference pageCS = new Pagereference('/apex/selMailSegnalazContratto?id=' + contractID + '&idImpianto=' + co.Z_Impianto__r.Id);
        return pageCS;
    }
    
    public class custAttach{
        
        public boolean selected     {get;set;}
        public Attachment att       {get;set;}
        
        public custAttach(Attachment att){
            this.att = att;
            selected = false;
        }
        
    }

}