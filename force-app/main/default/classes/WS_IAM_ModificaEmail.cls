/**
*  Autore:          Riccardo Rotatori
*  Data creazione:  14/12/2015
*  Descrizione:     IAM 2.0 -   Richiesta di cambio email.Il ws viene chiamato in fase di richiesta di modifica della login.
*
**/  

global class WS_IAM_ModificaEmail {
    webservice static Response ModificaEmail (Request req)
    {
        Error       err     =   new Error();        
        Response    res     =   new Response(err);
        
        try
        {
            if( req.login       !=null  &&  req.portaleId   !=null  &&  req.newlogin    !=null)
            {
                List<Z_Portale__c> listPortal = [Select Id,Z_Attivo__c From  Z_Portale__c where Id=:req.portaleId];
                
                if(!listPortal.isEmpty())               //  1   -   Controllo validità Portale
                {
                    List<Z_PortalUser__c>   listPortalUser  =   [SELECT Z_Lead__c,Z_Contatto__c,Z_Login__c FROM Z_PortalUser__c where Z_Login__c =:req.login];
                    
                    if(!listPortalUser.isEmpty())
                    {
                        if(listPortalUser[0].Z_Contatto__c != null)
                        {   
                            searchContact(err,listPortalUser[0].Z_Contatto__c,req.newlogin);
                            err.setMsg('0', Cost.WS_Valid_Code);
                        }
                        else if (listPortalUser[0].Z_Lead__c != null)
                        {

                            System.debug('WS_IAM_ModificaEmail.updateLead(): before enter new email is ' + req.newlogin);

                            searchLead(err,listPortalUser[0].Z_Lead__c,req.newlogin);
                            err.setMsg('0', Cost.WS_Valid_Code);
                        }
                        else
                            err.setMsg('-1', 'Login non associata a nessun Lead/Contact');
                    }       
                    else
                    {
                        err.setMsg('1', 'Login non presente su oggetto Utenti Portali');
                    }
                }
                else
                {
                    err.setMsg('11', 'Portale non esistente');
                }
            }
            else
            {
                err.setMsg('8', 'Specificare tutti i dati input');
            }
            Res.err         = err;
        }   
        catch(Exception e)
        {
            err             = new Error();
            err.code        = '-1';
            err.description = 'Errore generico: ' + e;
            Res.err         = err;
        }
        return Res;
    }
    
    global class Request {
    
        webservice String portaleId;
        webservice String login;
        webservice String newlogin;
        
        public Request() {
            portaleId   =   '';
            login       =   '';
            newlogin    =   '';
        }
    }
    
    global class Response 
    {    
        webservice Error err;
        
        public Response(Error err)
        {
            this.err= err;
        }
    }
    
    global class Error
    {
        webservice String code;
        webservice String description;
        
        public void setMsg(String code, String description)
        {
            this.code = code;
            this.description = description;
        }
    }
    
    //*******************************************************************Ricerca il contatto
    static void searchContact(Error err, String conId,String newLog)
    {
                
        List<Contact> listCon = [select id, FirstName, LastName, Z_Cellulare__c,Z_Email__c,Z_EmailTmp__c,Z_Stato_Nominativo__c, 
                                        Account.Phone, Account.Name, Account.Z_Stato_Cliente__c,Z_RichiestaCanc__c,Z_AttesaConfermaUserName__c
                                from Contact
                                where id =:conId];
        
        if(!listCon.isEmpty())
            //Salvataggio in struttura dati da restituire
            updateContact(err, listCon[0],newLog);
        else
            //Verifico la presenza di record non più esistenti/cancellati
            err.setMsg('-1', 'Contact Id associato al Portal User non presente tra i Contact');
    }
    
    //*******************************************************************Ricerca il lead
    static void searchLead(Error err, String leaId,String newLog)
    {
        List<Lead> listLea = [select id, FirstName, LastName, Company,Z_Cellulare_Contatto__c, Z_Telefono_Contatto__c, Z_Email__c, Z_EmailTmp__c, Z_AttesaConfermaUserName__c
                              from Lead where id =:leaId];            
        
        if(!listLea.isEmpty())
            //Salvataggio in struttura dati da restituire
            updateLead(err, listLea[0],newLog);
        else
            //Verifico la presenza di record non più esistenti/cancellati
            err.setMsg('-1', 'Lead Id associato al Portal User non presente tra i Contact');
    }
    
    //*******************************************************************Valorizza i campi del contatto identificato
    static void updateContact(Error err, Contact con, String newL)
    {   
        con.Z_EmailTmp__c               =   newL;
        con.Z_AttesaConfermaEmail__c =   true;
		
        try
        {
            update con;
        }
        catch (System.DmlException e)
        {
            err.setMsg('9', e.getMessage());
        }
        catch (Exception e)
        {
            err.setMsg('-1', e.getMessage());
        }
    }
    
    //*******************************************************************Valorizza i campi del lead identificato
    static void updateLead(Error err,Lead lea,String newL)
    {

        System.debug('WS_IAM_ModificaEmail.updateLead(): lea is ' + lea.Z_EmailTmp__c);
        System.debug('WS_IAM_ModificaEmail.updateLead(): new email is ' + newL);

        lea.Z_EmailTmp__c               =   newL;
        lea.Z_AttesaConfermaEmail__c =   true;
        
        try
        {
            //system.debug('newL '+newL);
            //system.debug('prima upd lea.Z_EmailTmp__c '+lea.Z_EmailTmp__c);
            update lea;
            err.setMsg('0', Cost.WS_Valid_Code);
            //system.debug('dopo upd lea.Z_EmailTmp__c '+lea.Z_EmailTmp__c);
        }
        catch (System.DmlException e)
        {
            err.setMsg('9', e.getMessage());
        }
        catch (Exception e)
        {
            err.setMsg('-1', e.getMessage());
        }
    }
}