/* Classe che gestisce l'apertura di un Intervento CAT per un Ordine di Servizio:
   - crea l'evento per il CAT selezionato
   - cambia lo stato dell'Ods in In Lavorazione ed inserisce la Data Apertura Intervento
   - invia una email al CAT selezionato con il link all'Evento ed uno all'Impianto, con eventuali files allegati ai Contratti Attivi esistenti
 */
public class aperturaIntervCatOdsController {

    public Boolean    error {get; set;} 
    public String     odsID {get; set;}
    public String     emailAgg {get; set;}
    public Z_OrdineServizio__c   ods {get; set;}
    public List<CustomCat>    customCat {get; set;}
    //public List<User>    lCat {get; set;}
    public List<Account>    lCliCat {get; set;}
    
    public aperturaIntervCatOdsController () {
    
        error = false;
        odsID = ApexPages.currentPage().getParameters().get('id');
        ods = [Select Z_TipoServizio__c, Z_Telefono_Intervento__c, Z_Telefono_Cliente__c, Z_Societa_Intervento__c, Z_Servizio__c,
               Z_Indirizzo_Intervento__c, Z_Localita_Intervento__c, Z_Data_Apertura_Intervento_Cat__c, Z_Impianto__c, Z_Fax_Intervento__c,
               Z_Serial_Number__c, Z_Provincia_Intervento__c, Z_Provincia_Cliente__c, Z_Prodotto_BT__c, Z_Posta_Elettronica_Intervento__c,
               Z_Posta_Elettronica_Cliente__c, Z_Materiale_Inviato__c, Z_Importo__c, Z_Fatturazione__c, Z_Difetto__c, Z_Contatto_Intervento__c,
               Z_Condizioni_di_Pagamento__c, Z_Cliente__c, Z_Cap_Intervento__c, Z_Cap_Cliente__c, Z_Articoli_da_Sostituire__c, Stato__c, Name, Id
               From Z_OrdineServizio__c
               Where Id = :odsID];
        startIns();
    
    }
    
    public PageReference startIns() {
    
        lCliCat = [SELECT Id, Name, isPartner, Z_IDCliente__c, BillingStreet, BillingState, BillingPostalCode, BillingCountry, 
                    BillingCity, Z_MacroArea__C
                   FROM Account WHERE Z_Macrocategoria__c = :Cost.MACROCAT_CAT AND Z_Stato_Cliente__c =:Cost.cliAttivo order by Name];
                   
        // Recupero l'email del Titolare del CAT
        List<Contact> lNom = new List<Contact>();
        if(!lCliCat.isEmpty()) {
            lNom = [Select Z_Nominativo_Principale__c, Z_Nome_Cliente__c, Name, LastName, FirstName, Email, AccountId 
                    From Contact Where AccountId IN :lCliCat and Z_Nominativo_Principale__c = true];
        }
        Boolean found = false;          
        customCat = New List<customCat>(); 
        for(Account acc : lCliCat) {
            found = false;
            for(Contact c : lNom) {
                if(acc.Id == c.AccountId) {
                    found = true;
                    customCat.add(new customCat(false,acc,c.Name,c.Email,emailAgg));
                }
            }
            if(!found)
                customCat.add(new customCat(false,acc,null,null,null));
        }
        return null;
    }
    
    public PageReference save() {
    
        if(customCat!=null) {
            Integer cont = 0;
            for(CustomCat cc: customCat) {
                if(cc.selezionato) cont++;
            }
            if(cont > 1) {
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Non è possibile selezionare più di un CAT!');
                ApexPages.addMessage(m);
                return null;
            } else if(cont == 0) {
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Occorre selezionare almeno un CAT!');
                ApexPages.addMessage(m);
                return null;
            } else {
                for(CustomCat cc: customCat) {
                    if(cc.selezionato) {

                        // Verifico che l'indirizzo email del CAT sia strutturalmente corretto
                        if(cc.email == null || cc.email == '') {
                            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Occorre indicare l\'indirizzo Email per il CAT selezionato!');
                            ApexPages.addMessage(m);
                            return null;
                        } else {                        
                            if(validateMail(cc.email)=='invalid') {
                                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'L\'indirizzo Email per il CAT selezionato non è strutturalmente corretto!');
                                ApexPages.addMessage(m);
                                return null;
                            }
                        }
                    
                        // Verifico che l'indirizzo email aggiuntivo sia strutturalmente corretto
                        if(String.isNotBlank(cc.emailAgg)) {
                            if(validateMail(cc.emailAgg)=='invalid') {
                                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'L\'indirizzo Email aggiuntivo non è strutturalmente corretto!');
                                ApexPages.addMessage(m);
                                return null;
                            }
                        }
                    
                        // Verifico che il CAT selezionato abbia il titolare 'attivo'
                        Map<Id,User> mapCatUserId = new Map<Id,User>();
                        for(User us:[select id,Name,AccountId from User where isPortalEnabled=true and accountId = :cc.clienteCat.Id
                                                                          and Z_CAT_Titolare__c=true and isActive=true]) {
                            mapCatUserId.put(cc.clienteCat.Id, us);
                        }                       
                        if(mapCatUserId.isEmpty()) {                     
                            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,
                            'L\'utente del CAT selezionato non risulta attivo sul portale CAT. Contattare l\'amministratore del sistema.');
                            ApexPages.addMessage(m);
                            //isError = true;
                            return null;
                        }
                        
                        // Recupero il tipo record "eventi CAT"
                        List<RecordType> listRTEvtCat = [select id from RecordType where developername = : Cost.evtRT_DevName_EventoCAT];
                        String rtEvtCatId;
                        if(listRTEvtCat.isEmpty()){                   
                            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,
                            'Non e\' stato trovato il tipo record "'+ Cost.evtRT_DevName_EventoCAT+'". Contattare l\'amministratore del sistema.');
                            ApexPages.addMessage(m);
                            return null;
                        } else
                            rtEvtCatId = listRTEvtCat[0].Id;
                                
                        // Genero l'evento per l'utente associato al CAT
                        User us = mapCatUserId.get(cc.clienteCat.Id);
                        Date dtToday = Date.today();
                        try {
                            Event evt = new Event(RecordTypeId = rtEvtCatId, Z_EvtType__c = Cost.evtIntervTec, 
                                            Z_Intervento_garanzia__c= Cost.IntervInGaranzia, OwnerId = us.id);
                            
                            evt.ActivityDate            = dtToday;                   
                            
                            /*
                            AT - Lcoccia - 19/10/2016
                            Commentato per poter eliminare i campi
                            Logica di creazione evento da rivedere in base al nuovo requisito di legare l'vento al calendario pubblico del CAT ed alla possibilità di creare una lookup su ODS senza dover copiare tutte le info
                            
                            evt.Z_CliCognome__c         = ods.Z_Societa_Intervento__c;    
                            evt.Z_Via__c                = ods.Z_Indirizzo_Intervento__c;  
                            evt.Z_Localit__c            = ods.Z_Localita_Intervento__c;
                            evt.Z_CAP__c                = ods.Z_Cap_Intervento__c;       
                            evt.Z_CliProvincia__c       = ods.Z_Provincia_Intervento__c;  
                            evt.Z_Telefono__c           = ods.Z_Telefono_Intervento__c;
                            evt.Z_Posta_Elettronica__c  = ods.Z_Posta_Elettronica_Intervento__c;  
                            evt.Z_Tipo_Intervento__c    = 'My Home'; // Lo sceglierà il CAT in creazione del Modulo Intervento
                            evt.Z_OrdineServizioID__c   = ods.Id;
                            evt.Z_Numero_Ordine_di_Servizio__c = ods.Name;
                            evt.Z_ImpiantoID__c         = ods.Z_Impianto__c;
                            
                            
                            List<Asset> lImp = [select Z_Cod_impianto__c from Asset Where ID = :ods.Z_Impianto__c];
                            if(lImp.isEmpty()) {
                                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,
                                'Per attivare l\'intervento CAT è necessario specificare l\'Impianto.');
                                ApexPages.addMessage(m);
                                return null;
                            }                           
                            evt.Z_Codice_Impianto__c    = [select Z_Cod_impianto__c from Asset Where ID = :ods.Z_Impianto__c].Z_Cod_impianto__c;
                            */                   
                            insert evt;
                            
                            // Cambio lo stato dell'ODS in IN LAVORAZIONE e scrivo la Data di apertura intervento
                            ods.Z_Data_Apertura_Intervento_Cat__c = dtToday;
                            ods.Stato__c = 'In Lavorazione';                            
                            update ods;
                            
                            // *** Invio l'Email al CAT selezionato inserendo il LINK all'Evento, locazione e caratteristiche 
                            //     del Soggetto presso cui intervenire, il link all'Impianto ed eventuali FILES allegati di 
                            //     Contratti ATTIVI associati ***
                            sendEmail(ods, cc.clienteCat, cc.email, cc.emailAgg, evt);
                            
                        } catch(Exception e) {
                            return SystemMessage.controllerError('Salvataggio Evento CAT', e);
                        }
                    }
                }
            }
        }
        PageReference page = new PageReference('/'+odsID);
        page.setRedirect(true);
        return page; 
    }
    
    public PageReference sendEmail(Z_OrdineServizio__c ods, Account cat, String email, String emailAgg, Event evt) {
        
        List<String> ldest = new List<String>();
        List<String> ldestTo = new List<String>();
        ldest.add(email);
        if(String.isNotBlank(emailAgg)) ldestTo.add(emailAgg);
        String oggetto = 'Richiesta Intervento CAT';
        String emailText;
        DateTime dT = evt.ActivityDate;
        String dataEv = String.valueOf(date.newinstance(dT.year(), dT.month(), dT.day()));        
        Utility__c serv = Utility__c.getInstance();  
        String url = serv.ServerURL__c;
        List<Asset> lImpOds = [Select Z_Cod_Impianto__c, Z_Telefono_Proprietario__c, Z_Provincia_Proprietario__c, Z_Provincia_Impianto__c, Z_Nazione_Impianto__c, 
                               Z_Localita_Proprietario__c, Z_Localita_Impianto__c, Z_Indirizzo_Proprietario__c, Z_Indirizzo_Impianto__c, 
                               Z_Email_Proprietario__c, Z_Cliente_Finale__c, Z_Cliente_Finale__r.Name, Z_CAP_Proprietario__c, Z_CAP_Impianto__c, Name 
                               From Asset where Id = :ods.Z_Impianto__c];
        
        emailText = 'Gentile utente,\n la presente per notificarLe che è stato inserito un nuovo evento in data '+dataEv+'.\n\n'+
                    'Per ulteriori dettagli, cliccare sul seguente link: "'+url+'/'+evt.Id+'" \n\n';

        emailText += 'Il Soggetto presso cui intervenire è: \n'+ods.Z_Societa_Intervento__c+', '+
                     ods.Z_Indirizzo_Intervento__c+' - '+ods.Z_Localita_Intervento__c+' - '+ods.Z_Cap_Intervento__c+' ('+ods.Z_Provincia_Intervento__c+') \n'+'Tel.'+
                     ods.Z_Telefono_Intervento__c+' - Fax.'+ods.Z_Fax_Intervento__c+' - Email: '+ods.Z_Posta_Elettronica_Intervento__c+ ' \n'+'Contatto: '+ods.Z_Contatto_Intervento__c+' \n\n';

        // Se esiste l'impianto associato...
        if(!lImpOds.isEmpty()) {
            String codeImp;
            String idImp;
            for(Asset imp : lImpOds) {
                codeImp = imp.Z_Cod_Impianto__c;
                idImp = imp.Id;
            }
            emailText += 'L\'Impianto corrispondente è il '+codeImp+', per ulteriori dettagli cliccare sul seguente link: "'+url+'/'+idImp+'" \n\n';
        }

        Savepoint sp = Database.setSavepoint();
        try {        
            // Creo il messaggio da inviare
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            
            // Imposto i parametri
            //mail.setTargetObjectId(utente di cat.Id); // Per inviare l'email al solo indirizzo del CAT selezionato
            mail.setToAddresses(ldest); 
            if(!ldestTo.isEmpty()) mail.setCcAddresses(ldestTo);
            mail.setSenderDisplayName(Userinfo.getName());
            mail.setSubject(oggetto);
            mail.setPlainTextBody(emailText);
            mail.setUseSignature(false);
            mail.setSaveAsActivity(false); 
            
            // AGGIUNGO eventuali ALLEGATI ALLA MAIL - non posso farlo perché può superare il limite di dimensione totale allegabile        
            if(!lImpOds.isEmpty()) {
                /*
                // Recupero i files presenti sui Contratti ATTIVI associati all'impianto
                List<Contract> lContr = [Select Id From Contract Where Z_Impianto__c = :ods.Z_Impianto__c and Status = 'Attivato'];
                if(!lContr.isEmpty()) {   
                    List<Attachment> lAtt = [Select Id From Attachment where ParentId IN :lContr];
                    if(!lAtt.isEmpty()) {
                        List<Messaging.Emailfileattachment> attachs = new List<Messaging.Emailfileattachment>();                        
                        for (Attachment curr: [SELECT Body, Name, ContentType FROM Attachment WHERE Id IN :lAtt]) {
                            Messaging.Emailfileattachment temp = new Messaging.Emailfileattachment();
                            temp.setBody(curr.Body);
                            temp.setFileName(curr.Name);
                            temp.setContentType(curr.ContentType);
                            attachs.add(temp);                    
                            curr.Body = null; // Annullo Body per problema Max View State (128k)
                        }
                        mail.setFileAttachments(attachs);
                    }
                }*/            
            }
            
            // INVIO
            List<Messaging.Sendemailresult> results;
            try{
                results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
                
                system.debug('ALB - results: '+results);
                system.debug('ALB - mail: '+mail);
                
            }catch(Exception e){
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,SystemMessage.getWellFormedMessage(e)));
                
                // Aggiunta istruzione di rollback per ripristinare lo stato del db
                Database.rollback(sp);
                SystemMessage.controllerError('aperturaIntervCatOdsController ', e);
                return null;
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
                Z_Email_Contratti_Servizi__c emailContr = new Z_Email_Contratti_Servizi__c();
                emailContr.Z_Ordine_di_Servizio__c = ods.Id;
                emailContr.Z_Indirizzo_To__c = email;
                emailContr.Z_Indirizzi_CC__c = emailAgg;
                emailContr.Z_Oggetto__c = oggetto;
                emailContr.Z_Testo__c = emailText;
                insert emailContr;

                // INSERISCO GLI ALLEGATI nell'elenco Note e Allegati dell'elenco correlato dedicato
                /*if(!allegatiID.isEmpty()) {               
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
                }*/                   

                // ELIMINO SEMPRE GLI ALLEGATI dal Contratto
                //delete allegati;
                
                                       
                // Torno all'Ods
                Pagereference pageCS = new Pagereference('/' + odsID);
                return pageCS;
                
            } else {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Specificare almeno un indirizzo email valido'));
                return null;
            }
            
        } catch(Exception e){
            Database.rollback(sp);
            SystemMessage.controllerError('aperturaIntervCatOdsController - sendEmail ', e);
            return null;
        }       
        
        return null;
    }
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+odsID);        
        page.setRedirect(true);      
        return page;          
    }
    
    private  String validateMail(String email) {
        String emailpattern = '[a-zA-Z0-9\\.\\!\\#\\$\\%\\&\\*\\/\\=\\?\\^\\_\\+\\-\\`\\{\\|\\}\\~\'._%+-]+@[a-zA-Z0-9\\-.-]+\\.[a-zA-Z]+';
        Pattern pat = Pattern.compile(emailpattern);
        Matcher match = pat.matcher(email);
        Boolean validEmail = match.matches();
        return (validEmail)?'valid':'invalid';
    }
    
    public class customCat {
    
        public Boolean                selezionato{get; set;}
        public Account                clienteCat{get; set;}
        public String                 nameReferente {get; set;}
        public String                 email {get; set;}
        public String                 emailAgg {get; set;}
        
        public customCat(Boolean sel, Account acc, String ref, String mail, String emailAgg) {
        
            sel = selezionato;
            clienteCat = acc;
            nameReferente = ref;
            email = mail;
            emailAgg = emailAgg;
        }
    }
}