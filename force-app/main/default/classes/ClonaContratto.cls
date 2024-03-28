/* Classe associata alla pagina Clona_Contratto.
 * Serve per modificare i campi non modificabili di un Contratto esistente ATTIVO.
 * L'operazione clona il Contratto originale mettendolo nello stato CESSATO ed inserendo quello nuovo nello stato BOZZA.
 */
public class ClonaContratto
{
    public Contract    c_Orig {get; set;}          
    public Boolean     viewLink {get; set;}
    public Boolean     tipo_clone {get; set;}
    public String      titoloPag {get; set;}
    public String      operazione;
    
	//11/10/2016:ABorsani:aggiunto
    UserPermission__c upCS = UserPermission__c.getInstance();
    
    public ClonaContratto(ApexPages.StandardController stdController){
    	
    	Map<String,String> mapParams = ApexPages.currentPage().getParameters();

        c_Orig = [Select Z_Tipologia__c, Z_Telefono__c, Z_Provincia_Impianto__c, Z_Posta_Elettronica__c, Z_PIVA__c, Z_Nome_Titolare_Impianto__c, 
                  Z_Localita_Impianto__c, Z_Indirizzo_Impianto__c, Z_Impianto__c, Z_Fax__c, Z_Data_Acquisto__c, Z_Serial_Number_UM__c,
                  Z_Cognome_Titolare_Impianto__c, Z_CAP_Impianto__c, Z_Approvatore_Contratto__c, Status, StartDate, Z_Codice_Prodotto__c,
                  RecordTypeId, Name, EndDate, Description, BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity, AccountId,
                  Z_Ragione_Sociale_Proprietario__c, Z_Indirizzo_Proprietario__c, Z_CAP_Proprietario__c, Z_Localita_Proprietario__c,
                  Z_Provincia_Proprietario__c, Z_Telefono_Proprietario__c, Z_Fax_Proprietario__c, Z_Codice_Fiscale_Proprietario__c,
                  Z_Email_Proprietario__c, Z_Codice_Prodotto_Manuale__c, Z_Prodotto__c, Z_Nazione_Impianto__c, OwnerId,
                  Z_Data_Prima_Manutenzione__c,Z_Data_Seconda_Manutenzione__c,Z_Alert_prima_Manutenzione__c,Z_Alert_seconda_Manutenzione__c
                  From Contract
                  Where Contract.Id = :mapParams.get('id')];
        viewLink = false;
        operazione = mapParams.get('op');
        if(operazione=='cl') {
            titoloPag = 'Clona Contratto';
        } else
            titoloPag = 'Rinnova Contratto';
    }
    
    public PageReference clonazione(){
    	
        PageReference page = null; 
        
        //11/10/2016:ABorsani:aggiunto controllo
        if(c_orig.OwnerId!=UserInfo.getUserId() && !upCS.Z_AbilitaPulsContr__c){
			systemMessage.messageError('Utente non abilitato');
        	return page;       
        }
        
        Database.error err1;
        Contract c_Clone = new Contract();        
        
        // CLONAZIONE
        if(operazione=='cl') {
            try {
                // Si possono clonare solo Contratti nello stato ATTIVATO
                if (c_Orig.Status == 'Attivato') {
                    c_Clone = c_Orig.clone(false,false); 
                    
                    // Imposto delle eventuali forzature a qualche campo
                    c_Clone.Status = 'Bozza';
                    c_Clone.Z_Data_Acquisto__c = system.today();
                    
                    // Servizio e Serial Number - Prodotto BT rimangono gli stessi
                    c_Clone.Z_Serial_Number_UM__c = c_Orig.Z_Serial_Number_UM__c;
                    c_Clone.Z_Prodotto__c = c_Orig.Z_Prodotto__c;
                    c_Clone.Z_Codice_Prodotto_Manuale__c = c_Orig.Z_Codice_Prodotto_Manuale__c;
                    c_Clone.Z_Codice_Prodotto__c = c_Orig.Z_Codice_Prodotto__c;
                    
                    //c_Clone.Name = 'Clone di '+c_Orig.Name; // Mantengo lo stesso codice
                    c_Clone.Z_Contratto_Origine__c = c_Orig.Id;

                    // Riporto i dati del PROPRIETARIO
                    c_Clone.AccountId = c_Orig.AccountId;
                    c_Clone.Z_Ragione_Sociale_Proprietario__c = c_Orig.Z_Ragione_Sociale_Proprietario__c;
                    c_Clone.Z_Cognome_Titolare_Impianto__c = c_Orig.Z_Cognome_Titolare_Impianto__c;
                    c_Clone.Z_Nome_Titolare_Impianto__c = c_Orig.Z_Nome_Titolare_Impianto__c;
                    c_Clone.Z_Indirizzo_Proprietario__c = c_Orig.Z_Indirizzo_Proprietario__c;
                    c_Clone.Z_CAP_Proprietario__c = c_Orig.Z_CAP_Proprietario__c;
                    c_Clone.Z_Localita_Proprietario__c = c_Orig.Z_Localita_Proprietario__c;
                    c_Clone.Z_Provincia_Proprietario__c = c_Orig.Z_Provincia_Proprietario__c;
                    c_Clone.Z_Telefono_Proprietario__c = c_Orig.Z_Telefono_Proprietario__c;
                    c_Clone.Z_Fax_Proprietario__c = c_Orig.Z_Fax_Proprietario__c;
                    c_Clone.Z_Codice_Fiscale_Proprietario__c = c_Orig.Z_Codice_Fiscale_Proprietario__c;
                    // Recupero l'email perché potrebbe essere cambiata
                    Account acc = [Select Id, Z_Posta_Elettronica__c From Account Where Id = :c_Orig.AccountId];
                    c_Clone.Z_Email_Proprietario__c = acc.Z_Posta_Elettronica__c;
                          
                    // Salvo
                    Database.SaveResult result1 = Database.insert(c_Clone,false);
                    if(result1.isSuccess()) {
                    
                        // Clono eventuali elenchi correlati - Se va in errore: delete(c_Clone);
                        // NOTE
                        Boolean errorNote = false;
                        List<Note> lNotes = [Select Title, SystemModstamp, ParentId, OwnerId, LastModifiedDate, LastModifiedById, IsPrivate, IsDeleted, Id, CreatedDate, CreatedById, Body
                                             From Note Where ParentId = :c_Orig.Id];
                        if(!lNotes.isEmpty()) {
                            List<Note> lNotesNew = new List<Note>();
                            for(Note n : lNotes) {
                                Note no = new Note();
                                no.Body = n.Body;
                                no.IsPrivate = n.IsPrivate;
                                no.OwnerId = n.OwnerId;
                                no.ParentId = c_Clone.Id;
                                no.Title = n.Title;
                                lNotesNew.add(no);
                            }
                            if(!lNotesNew.isEmpty()) {
                                for(Note n : lNotesNew) {
                                    Database.SaveResult result2 = Database.insert(n,false);
                                    if(!result2.isSuccess()) {
                                        errorNote = true;
                                        SystemMessage.messageError('Errore durante la clonazione delle Note del Contratto:'+SystemMessage.getWellFormedMessage(result2.getErrors()[0]));   
                                    }
                                }
                            }
                        }
                        /*
                        // ALLEGATI                 //COMMENTO PER MIGRAZIONE A FILE -- GVitanza
                        Boolean errorAtt = false;
                        List<Attachment> lAtt = [Select SystemModstamp, ParentId, OwnerId, Name, LastModifiedDate, LastModifiedById, IsPrivate, IsDeleted, Id, Description, CreatedDate, CreatedById, ContentType, BodyLength, Body 
                                                 From Attachment Where ParentId = :c_Orig.Id];  
                        if(!lAtt.isEmpty()) {
                            List<Attachment> lAttNew = new List<Attachment>();
                            for(Attachment a : lAtt) {
                                Attachment at = new Attachment();
                                at.Name = a.Name;
                                at.ParentId = c_Clone.Id;                               
                                at.Description = a.Description;
                                at.OwnerId = a.OwnerId;
                                at.Body = a.Body;
                                at.ContentType = a.ContentType;
                                lAttNew.add(at);
                            }   
                            if(!lAttNew.isEmpty()) {
                                for(Attachment a : lAttNew) {
                                    Database.SaveResult result3 = Database.insert(a,false); 
                                    if(!result3.isSuccess()) {
                                        errorAtt = true;
                                        SystemMessage.messageError('Errore durante la clonazione degli Allegati del Contratto:'+SystemMessage.getWellFormedMessage(result3.getErrors()[0]));
                                            
                                    }
                                }   
                            }
                        } */

                        Boolean errorAtt = false;
                        List<ContentVersion> lFiles = [Select SystemModstamp, FirstPublishLocationId, PathOnClient, OwnerId, Title, LastModifiedDate, LastModifiedById, IsDeleted, Id, Description, CreatedDate, CreatedById, FileType, VersionData
                        From ContentVersion Where FirstPublishLocationId = :c_Orig.Id];
                        if(!lFiles.isEmpty()) {
                            List<ContentVersion> lFilesNew = new List<ContentVersion>();
                            for(ContentVersion cv : lFiles) {
                                ContentVersion c = new ContentVersion();
                                c.Title = cv.Title;
                                c.PathOnClient = cv.PathOnClient;
                                c.FirstPublishLocationId = c_Clone.Id;
                                c.Description = cv.Description;
                                c.OwnerId = cv.OwnerId;
                                c.VersionData = cv.VersionData;
                                lFilesNew.add(c);
                            }
                            if(!lFilesNew.isEmpty()) {
                                for(ContentVersion c : lFilesNew) {
                                    Database.SaveResult result3 = Database.insert(c,false);
                                    if(!result3.isSuccess()) {
                                        errorAtt = true;
                                        SystemMessage.messageError('Errore durante la clonazione degli Allegati del Contratto:'+SystemMessage.getWellFormedMessage(result3.getErrors()[0]));

                                    }
                                }
                            }
                        }

                        // Se tutto bene apro il nuovo contratto
                        String msgErr;
                        if(errorNote)
                            msgErr = 'Errore in Clonazione Note';
                        if(errorAtt)
                            msgErr = 'Errore in Clonazione Allegati';
                        if(errorNote && errorAtt)
                            msgErr = 'Errore in Clonazione Note e Allegati';
                        if(msgErr != '') {
                        
                            // Metto in Stato CESSATO il vecchio Contratto
                            c_Orig.Status = 'Cessato';
                            c_Orig.Z_Data_Cessazione__c = system.today();
                            update c_Orig;
                            
                            SystemMessage.messageConfirm('Clonazione avvenuta correttamente.'); // non si vede
                            page = new PageReference('/'+c_Clone.Id+'/e?retURL=%2F'+c_Clone.Id);  //se voglio aprirlo in modifica
                            //page = new PageReference('/'+c_Clone.Id);
                            page.setRedirect(true);
                        } else {
                            SystemMessage.messageError('Errore durante la clonazione del Contratto - '+msgErr+': '+SystemMessage.getWellFormedMessage(result1.getErrors()[0]));    
                        }
                        
                    } else {
                        SystemMessage.messageError('Errore durante la clonazione del Contratto:'+SystemMessage.getWellFormedMessage(result1.getErrors()[0]));
                    } 
                } else
                    SystemMessage.messageError('Attenzione: si possono clonare solo Contratti con Stato uguale a ATTIVATO');
            } catch(System.Exception e) {
                if(c_Clone!=null && c_Clone.Id!=null)
                    delete(c_Clone);
                    SystemMessage.controllerError('ClonaContratto', e);
            }
            
        } // RINNOVO
        else if(operazione=='ri') {
            try {
                // Si possono rinnovare solo Contratti nello stato SCADUTO o ancora ATTIVATO
                if (c_Orig.Status == 'Scaduto' || c_Orig.Status == 'Attivato') {
                    c_Clone = c_Orig.clone(false,false); 
                    
                    // Imposto delle eventuali forzature a qualche campo
                    c_Clone.Status = 'Bozza';
                    c_Clone.Z_Data_Acquisto__c = system.today();

                    //c_Clone.Name = c_Orig.Name; // Stesso Codice Contratto

                    /* 12/02/2016:ABorsani:commentata versione precedente
                    // Resetto il Codice Prodotto (ma non il Serial Number per UM)
                    if(c_Orig.Z_Tipologia__c.contains('UM -')) { //commentare condizione
                        c_Clone.Z_Serial_Number_UM__c = c_Orig.Z_Serial_Number_UM__c; // Stesso Serial Number Ups
                        c_Clone.Z_Prodotto__c = c_Orig.Z_Prodotto__c; // Prodotto BT corrispondente al Serial Number
                        c_Clone.Z_Codice_Prodotto__c = null; // Reset Contratto/Servizio
                    } else {
                        c_Clone.Z_Codice_Prodotto_Manuale__c = null; // Reset Contratto/Servizio
                    }
                    */
                    //12/02/2016:ABorsani:nuova versione
                    c_Clone.Z_Serial_Number_UM__c = c_Orig.Z_Serial_Number_UM__c; // Stesso Serial Number Ups
                    c_Clone.Z_Prodotto__c = c_Orig.Z_Prodotto__c; // Prodotto BT corrispondente al Serial Number
                    //c_Clone.Z_Codice_Prodotto__c = null; // Reset Contratto/Servizio
                    c_Clone.Z_Codice_Prodotto__c = c_Orig.Z_Codice_Prodotto__c; // BICSWT-1211 MMARINELLI
                    c_Clone.Z_Codice_Prodotto_Manuale__c = null; // Reset Contratto/Servizio
					//  
                    c_Clone.Z_Contratto_Origine__c = c_Orig.Id;

                    // Riporto i dati del PROPRIETARIO
                    c_Clone.AccountId = c_Orig.AccountId;
                    c_Clone.Z_Ragione_Sociale_Proprietario__c = c_Orig.Z_Ragione_Sociale_Proprietario__c;
                    c_Clone.Z_Cognome_Titolare_Impianto__c = c_Orig.Z_Cognome_Titolare_Impianto__c;
                    c_Clone.Z_Nome_Titolare_Impianto__c = c_Orig.Z_Nome_Titolare_Impianto__c;
                    c_Clone.Z_Indirizzo_Proprietario__c = c_Orig.Z_Indirizzo_Proprietario__c;
                    c_Clone.Z_CAP_Proprietario__c = c_Orig.Z_CAP_Proprietario__c;
                    c_Clone.Z_Localita_Proprietario__c = c_Orig.Z_Localita_Proprietario__c;
                    c_Clone.Z_Provincia_Proprietario__c = c_Orig.Z_Provincia_Proprietario__c;
                    c_Clone.Z_Telefono_Proprietario__c = c_Orig.Z_Telefono_Proprietario__c;
                    c_Clone.Z_Fax_Proprietario__c = c_Orig.Z_Fax_Proprietario__c;
                    c_Clone.Z_Codice_Fiscale_Proprietario__c = c_Orig.Z_Codice_Fiscale_Proprietario__c;
                    // Recupero l'email perché potrebbe essere cambiata
                    Account acc = [Select Id, Z_Posta_Elettronica__c From Account Where Id = :c_Orig.AccountId];
                    c_Clone.Z_Email_Proprietario__c = acc.Z_Posta_Elettronica__c;


                    //MMARINELLI 20220225 - BICSWT-1211 INIZIO
                    c_Clone.Z_Flag_Pagamento_Effettuato__c=true;
                    c_Clone.Z_Data_Prima_Manutenzione__c = c_Orig.Z_Data_Prima_Manutenzione__c;
                    c_Clone.Z_Data_Seconda_Manutenzione__c = c_Orig.Z_Data_Seconda_Manutenzione__c;
                    c_Clone.Z_Alert_prima_Manutenzione__c = c_Orig.Z_Alert_prima_Manutenzione__c;
                    c_Clone.Z_Alert_seconda_Manutenzione__c = c_Orig.Z_Alert_seconda_Manutenzione__c;
                    //MMARINELLI 20220225 - BICSWT-1211 INIZIO
                    // Salvo
                    Database.SaveResult result1 = Database.insert(c_Clone,false);
                    if(result1.isSuccess()) {
                    
                        // Clono eventuali elenchi correlati - Se va in errore: delete(c_Clone);
                        // NOTE
                        Boolean errorNote = false;
                        List<Note> lNotes = [Select Title, SystemModstamp, ParentId, OwnerId, LastModifiedDate, LastModifiedById, IsPrivate, IsDeleted, Id, CreatedDate, CreatedById, Body
                                             From Note Where ParentId = :c_Orig.Id];
                        if(!lNotes.isEmpty()) {
                            List<Note> lNotesNew = new List<Note>();
                            for(Note n : lNotes) {
                                Note no = new Note();
                                no.Body = n.Body;
                                no.IsPrivate = n.IsPrivate;
                                no.OwnerId = n.OwnerId;
                                no.ParentId = c_Clone.Id;
                                no.Title = n.Title;
                                lNotesNew.add(no);
                            }
                            if(!lNotesNew.isEmpty()) {
                                for(Note n : lNotesNew) {
                                    Database.SaveResult result2 = Database.insert(n,false);
                                    if(!result2.isSuccess()) {
                                        errorNote = true;
                                        SystemMessage.messageError('Errore durante la clonazione delle Note del Contratto:'+SystemMessage.getWellFormedMessage(result2.getErrors()[0]));   
                                    }
                                }
                            }
                        }
                        /*
                        // ALLEGATI                 //COMMENTO PER MIGRAZIONE A FILE -- GVitanza
                        Boolean errorAtt = false;
                        List<Attachment> lAtt = [Select SystemModstamp, ParentId, OwnerId, Name, LastModifiedDate, LastModifiedById, IsPrivate, IsDeleted, Id, Description, CreatedDate, CreatedById, ContentType, BodyLength, Body 
                                                 From Attachment Where ParentId = :c_Orig.Id];  
                        if(!lAtt.isEmpty()) {
                            List<Attachment> lAttNew = new List<Attachment>();
                            for(Attachment a : lAtt) {
                                Attachment at = new Attachment();
                                at.Name = a.Name;
                                at.ParentId = c_Clone.Id;                               
                                at.Description = a.Description;
                                at.OwnerId = a.OwnerId;
                                at.Body = a.Body;
                                at.ContentType = a.ContentType;
                                lAttNew.add(at);
                            }   
                            if(!lAttNew.isEmpty()) {
                                for(Attachment a : lAttNew) {
                                    Database.SaveResult result3 = Database.insert(a,false); 
                                    if(!result3.isSuccess()) {
                                        errorAtt = true;
                                        SystemMessage.messageError('Errore durante la clonazione degli Allegati del Contratto:'+SystemMessage.getWellFormedMessage(result3.getErrors()[0]));
                                            
                                    }
                                }   
                            }
                        }              */

                        Boolean errorAtt = false;
                        List<ContentVersion> lFiles = [Select SystemModstamp, FirstPublishLocationId, PathOnClient, OwnerId, Title, LastModifiedDate, LastModifiedById, IsDeleted, Id, Description, CreatedDate, CreatedById, FileType, VersionData
                        From ContentVersion Where FirstPublishLocationId = :c_Orig.Id];
                        if(!lFiles.isEmpty()) {
                            List<ContentVersion> lFilesNew = new List<ContentVersion>();
                            for(ContentVersion cv : lFiles) {
                                ContentVersion c = new ContentVersion();
                                c.Title = cv.Title;
                                c.PathOnClient = cv.PathOnClient;
                                c.FirstPublishLocationId = c_Clone.Id;
                                c.Description = cv.Description;
                                c.OwnerId = cv.OwnerId;
                                c.VersionData = cv.VersionData;
                                lFilesNew.add(c);
                            }
                            if(!lFilesNew.isEmpty()) {
                                for(ContentVersion c : lFilesNew) {
                                    Database.SaveResult result3 = Database.insert(c,false);
                                    if(!result3.isSuccess()) {
                                        errorAtt = true;
                                        SystemMessage.messageError('Errore durante la clonazione degli Allegati del Contratto:'+SystemMessage.getWellFormedMessage(result3.getErrors()[0]));

                                    }
                                }
                            }
                        }
                        
                        // Se tutto bene apro il nuovo contratto passando per la pagina di inserimento del Codice Servizio
                        // nel caso di Contratti UM)
                        String msgErr;
                        if(errorNote)
                            msgErr = 'Errore in Clonazione Note';
                        if(errorAtt)
                            msgErr = 'Errore in Clonazione Allegati';
                        if(errorNote && errorAtt)
                            msgErr = 'Errore in Clonazione Note e Allegati';
                        if(msgErr != '') {
                            
                            SystemMessage.messageConfirm('Rinnovo avvenuto correttamente.'); // non si vede
                            //page = new PageReference('/'+c_Clone.Id+'/e');
                            page = new PageReference('/'+c_Clone.Id);
                            //page = new PageReference('/'+c_Clone.Id+'/e?retURL=%2F'+c_Clone.Id);  //se voglio aprirlo in modifica
                            page.setRedirect(true);
                        } else {
                            SystemMessage.messageError('Errore durante la clonazione del Contratto - '+msgErr+': '+SystemMessage.getWellFormedMessage(result1.getErrors()[0]));    
                        }
                        
                    } else {
                        SystemMessage.messageError('Errore durante il rinnovo del Contratto:'+SystemMessage.getWellFormedMessage(result1.getErrors()[0]));
                    } 
                } else
                    SystemMessage.messageError('Attenzione: si possono rinnovare solo Contratti ATTIVATI o SCADUTI.');
            } catch(System.Exception e) {
                if(c_Clone!=null && c_Clone.Id!=null)
                    delete(c_Clone);
                    SystemMessage.controllerError('Rinnovo Contratto', e);
            }        
        
        }
        viewLink = true;
        return page;
    }
    
    public PageReference backContratto()
    {
        PageReference page = new PageReference('/'+c_Orig.Id);
        page.setRedirect(true);
        return page;
    }
}