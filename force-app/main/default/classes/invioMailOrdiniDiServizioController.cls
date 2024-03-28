/* Classe che gestisce l'invio dei Documenti per un Ordine di Servizio mediante mail */
public class invioMailOrdiniDiServizioController {

    public Boolean    error {get; set;} 
    public String     odsID {get; set;}
    public Z_OrdineServizio__c   ods {get; set;}
    
    public String     destMail {get; set;}
    public String     emailText {get; set;}
    public String     toCc {get; set;}
    public String     oggetto {get; set;}
    public Boolean    flagDocOfferta {get; set;}
    
    public List<Attachment> newAttachments {get; set;}
    public List<Attachment> allegati {get; set;}
    public List<custAttach> listCustAtt {get; set;}
    public List<String> allegatiID {get; set;} 
    public Boolean tblAttRender {get;set;}
    
    // Numero di attachments gestibili
    public static final Integer NUM_ATTACHMENTS_TO_ADD=1;
    
    Email__c emailCS;
    
    public invioMailOrdiniDiServizioController () {
    
        error = false;
        odsID = ApexPages.currentPage().getParameters().get('id');
        ods = [Select Z_TipoServizio__c, Z_Telefono_Intervento__c, Z_Telefono_Cliente__c, Z_Societa_Intervento__c, Z_Servizio__c,
               			Z_Serial_Number__c, Z_Provincia_Intervento__c, Z_Provincia_Cliente__c, Z_Prodotto_BT__c, Z_Posta_Elettronica_Intervento__c,
               			Z_Posta_Elettronica_Cliente__c, Z_Materiale_Inviato__c, Z_Importo__c, Z_Fatturazione__c, Z_Difetto__c, Z_Contatto_Intervento__c,
               			Z_Condizioni_di_Pagamento__c, Z_Cliente__c, Z_Cap_Intervento__c, Z_Cap_Cliente__c, Z_Articoli_da_Sostituire__c, Stato__c, Name, Id,
               			Z_Provenienza__c, Z_IDTicket__c
               From Z_OrdineServizio__c
               Where Id = :odsID];
        oggetto = 'Ordine di Servizio: '+ods.Name;
        
        // L'indirizzo email proposto dipende dalla provenienza
        //15/12/2015:ABorsani: spostata logica nel metodo
        destMail = Util_ODS.recuperaEmail(ods);
        
        flagDocOfferta = true;        
        try {
            error = false;         
            listCustAtt = new List<CustAttach>();
            tblAttRender = false;
            allegati = new List<Attachment>();
            allegatiID  = new List<String>();

            newAttachments=new List<Attachment>();
            for(integer i=0;i<NUM_ATTACHMENTS_TO_ADD;i++)
                newAttachments.add(new Attachment());
            
        } catch(Exception e) {
            SystemMessage.messageError(e);
            error = true;
        }
        
        //04/11/2014:ABorsani: recupero testo email default
        emailCS = Email__c.getInstance();
        List<EmailTemplate> listTempl =  Util.getEmailTemplate(emailCS.EmailODSGenerica__c);
        emailText = !listTempl.isEmpty()? listTempl[0].Body: null;

    }

    public Pagereference sendEmail() {
        
        PageReference retPage;
        
        List<String> dest = new List<String>();
        List<String> to = new List<String>();        
        if(String.isNotBlank(destMail)) dest.addAll(destMail.split(';'));
        if(String.isNotBlank(toCc)) to.addAll(toCc.split(';'));
        
        // E' necessario specificare almeno un destinatario della email
        if(dest.isEmpty() && to.isEmpty()) {
            SystemMessage.messageWarning('Occorre specificare almeno un destinatario!');
            return retPage;
        }
        
        Savepoint sp = Database.setSavepoint();
        try {
        
            // Creo il messaggio da inviare
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

            // Imposto i parametri
            if(!dest.isEmpty()) mail.setToAddresses(dest);
            if(!to.isEmpty()) mail.setCcAddresses(to);
            
            //29/10/2014:ABorsani:sosituzione mittente
            //mail.setSenderDisplayName(Userinfo.getName());
            List<OrgWideEmailAddress> listOWEA = [Select Id
            									  From OrgWideEmailAddress 
            									  where address=:emailCS.senderEmailODSGenerica__c];
            if(!listOWEA.isEmpty())
            	mail.setOrgWideEmailAddressId(listOWEA[0].Id);
            	
            mail.setSubject(oggetto);
            mail.setPlainTextBody(emailText);
            mail.setUseSignature(false);
            mail.setSaveAsActivity(false);            
			
			system.debug('$$$ listOWEA '+listOWEA);

            // AGGIUNGO ALLEGATI ALLA MAIL
            List<Messaging.Emailfileattachment> attachs = new List<Messaging.Emailfileattachment>();
            
            // Recupero gli allegati precedentemente inseriti
            Messaging.Emailfileattachment tmpEfa;
            for (Attachment curr: [SELECT Body, Name, ContentType
            						FROM Attachment
            						WHERE Id IN :allegatiID]) {
                tmpEfa = new Messaging.Emailfileattachment();
                tmpEfa.setBody(curr.Body);
                tmpEfa.setFileName(curr.Name);
                tmpEfa.setContentType(curr.ContentType);
                attachs.add(tmpEfa);                    
                curr.Body = null; // Annullo Body per problema Max View State (128k)
            }
            mail.setFileAttachments(attachs);
            
            // INVIO
            List<Messaging.Sendemailresult> results;
            try{
                results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
            }catch(Exception e){
            	
                SystemMessage.messageError(e);
                
                // Aggiunta istruzione di rollback per ripristinare lo stato del db
                Database.rollback(sp);
                return retPage;
            }
            
            // L'invio della mail potrebbe non essere andato a buon fine
            Boolean success = true;
            for (Messaging.SendEmailResult ser : results) {
                if (!ser.isSuccess()) {
                    success = false;
                    break;
                }
            }

            if (success) { 

                // Aggiungo la MAIL nell'elenco correlato dedicato
                Z_Email_Contratti_Servizi__c emailContr = 
                						new Z_Email_Contratti_Servizi__c(Z_Ordine_di_Servizio__c 	= ods.Id,
                														Z_Indirizzo_To__c 			= destMail,
                														Z_Indirizzi_CC__c 			= toCc,
                														Z_Oggetto__c 				= oggetto,
                														Z_Testo__c 					= emailText);
                //emailContr.Z_Contratto__c = ods.Id;
                insert emailContr;

                // INSERISCO GLI ALLEGATI nell'elenco Note e Allegati dell'elenco correlato dedicato
                if(!allegatiID.isEmpty()) {               
                    for (Attachment newAtt : [SELECT Body, Name, ContentType
                    							FROM Attachment
                    							WHERE Id IN :allegatiID]){                         
                        if (newAtt.Name != null && newAtt.Body != null) {
                            Attachment attEmailContr = new Attachment();
                            attEmailContr = newAtt.clone();
                            attEmailContr.ParentId = emailContr.Id;
                            attEmailContr.IsPrivate = false;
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
                
                //04/11/2014:ABorsani: rimosso cambio di stato quando viene inviata questa mail                    
                //// Cambio lo stato dell'Ods, salvo le Date di Offerta e Scadenza e torno all'Ods
                //ods.Stato__c = 'Preventivato';
                ods.Z_Data_Invio_Offerta__c = date.Today();
                ods.Z_Data_Scadenza_Offerta__c = date.Today() + 30;
                update ods;
                
                retPage = new Pagereference('/' + odsID);
                
            } else {
                SystemMessage.messageWarning('Specificare almeno un indirizzo email valido');
            }
        
        } catch(Exception e){
            Database.rollback(sp);
            SystemMessage.messageError(e);
        }
        
        return retPage;
    }

    public Pagereference cancel() {
        Pagereference pageCS = new Pagereference('/' + odsID);
        return pageCS;
    }
    
    public Pagereference addAttachmentDocOfferta() {
        return null;
    }
    
    public Pagereference addAttachment() {
    
        Savepoint sp = Database.setSavepoint();
        try{
            for (Attachment newAtt : newAttachments)
              if (newAtt.Name != null && newAtt.Body != null) {
                // Gestisco due liste, una di attachment ed una di ID per problema Max View State (128k)
                Attachment temp     = new Attachment();
                temp                = newAtt.clone();
                temp.ParentId       = ods.Id;
                temp.IsPrivate      = false;
                temp.OwnerId        = UserInfo.getUserId();
                allegati.add(temp);
                
                // Inserisco l'allegato sotto l'Ods per tenerlo in memoria - problema Max View State (128k)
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
    
    public class custAttach{
        
        public boolean selected     {get;set;}
        public Attachment att       {get;set;}
        
        public custAttach(Attachment att){
            this.att = att;
            selected = false;
        }
        
    }
    
}