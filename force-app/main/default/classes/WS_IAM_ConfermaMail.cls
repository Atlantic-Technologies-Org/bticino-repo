/**
*  Autore:          Riccardo Rotatori
*  Data creazione:  14/12/2015
*  Descrizione:     IAM 2.0 -   Conferma email post registrazione o richiesta di cambio email. Il ws viene 
*                               chiamato in fase di conferma indirizzo email, solo dopo aver creato/modificato 
*                               con successo l'utenza su AD.
*
**/

global class WS_IAM_ConfermaMail 
{    
    webservice static Response ConfermaMail(AnagRequest ar)
    {
        Error err       = new Error();
        Response resp   = new Response(err);
        
        try
        {
            //Controllo che la la SOAP Request non sia vuota
            if(ar==null || ar.idNominativo==null)
                //Messaggio di errore
                err.setMsg('1','Specificare tutti lo userId');
            else
            {
                Id tmpId;
                String sKey;
                boolean isError = false;
                Set<String> setConId = new Set<String>();
                Set<String> setLeaId = new Set<String>();
                
                try
                {
                    tmpId   = (Id) ar.idNominativo;
                    sKey    = tmpId;
                }
                catch(Exception e)
                {
                    invalidRecord(err, '9','ID nominativo non valido');
                    isError = true;
                }
                
                if(!isError)    //L'id è valido per salesforce, pertanto controllo a quale oggetto si rfierisce
                {
                    sObject sObj = tmpId.getSObjectType().newSObject();

                    if(sObj instanceof Contact)
                    {   //L'id fa riferimento ad un contatto
                        searchContact(err, sKey);
                    }
                    else if(sObj instanceof Lead)
                    {   //L'id fa riferimento ad un lead
                        searchLead(err, sKey);
                    }
                } //if(!isError)
            }
        }
        catch(Exception e)
        {
            err.setMsg('-1',Cost.WS_Error_DB+' '+e);
        }
        
        return resp;
    }
    
    //*******************************************************************Ricerca il contatto
    static void searchContact(Error err, String conId)
    {
                
        List<Contact> listCon = [select id, FirstName,Z_Facebook_ID__c, LastName, Z_Cellulare__c,Email,Z_EmailTmp__c,Z_Stato_Nominativo__c, 
                                        Account.Phone, Account.Name, Account.Z_Stato_Cliente__c,Z_RichiestaCanc__c,Z_AttesaConfermaUserName__c,Z_AttesaConfermaEmail__c, Z_PasswordTmp__c
                                from Contact
                                where id =:conId];
        
        if(!listCon.isEmpty())
        {
            //Salvataggio in struttura dati da restituire
            System.debug('Entra in searchContact con id: '+listCon[0].id);
            updateContact(err, listCon[0]);
        }
        else
            //Verifico la presenza di record non più esistenti/cancellati
            invalidRecord(err,'1', Cost.WS_Rec_Not_Found);
    }
    
    //*******************************************************************Ricerca il lead
    static void searchLead(Error err, String leaId)
    {
        List<Lead> listLea = [select Id,Z_Facebook_ID__c, FirstName, LastName, Company,Phone, MobilePhone, Email,Z_EmailTmp__c,Z_AttesaConfermaEmail__c,
                              Z_AttesaConfermaUserName__c, Z_PasswordTmp__c,Z_Email__c  from Lead where id =:leaId For Update];            
        
        if(!listLea.isEmpty())
        {
            //Salvataggio in struttura dati da restituire
            updateLead(err, listLea[0]);
        }
        else
            //Verifico la presenza di record non più esistenti/cancellati
            invalidRecord(err,'1', Cost.WS_Rec_Not_Found);
    }
    
    //*******************************************************************Valorizza i campi del contatto identificato
    static void updateContact(Error err, Contact con)
    {
        Savepoint   sp;
        sp = Database.setSavepoint();
        System.debug('***updateContact_1');
        try
        {
            if(con.Z_AttesaConfermaUserName__c == true || con.Z_AttesaConfermaEmail__c == true)
            {
                con.Z_Email__c                       =   con.Z_EmailTmp__c;
                con.Z_AttesaConfermaUserName__c =   false;
                con.Z_EmailTmp__c               =   null;
                con.Z_AttesaConfermaEmail__c    =   false;
                
                update con;
            }
            List<Z_PortalUser__c>   listUserPortal  =   [SELECT Id,Z_Macrocategoria_JSON__c,Z_Lead__c,Z_Contatto__c,Z_Login__c FROM Z_PortalUser__c WHERE Z_Contatto__c =:con.id];
            
            if(!listUserPortal.isEmpty())
            {
                listUserPortal[0].Z_Login__c    =   con.Z_Email__c;
                update listUserPortal;
            }
            else
                creaUtentePortale(err,'Contact',con.Email,con.Id,con.Z_Facebook_ID__c, con.Z_PasswordTmp__c);
            
            err.setMsg('0', Cost.WS_Valid_Code);
        }
        catch (Exception e)
        {
            err.setMsg('9', 'Errore chiave duplicata!');
            if(sp != null) Database.rollback(sp);
        }
    }
    
    //*******************************************************************Valorizza i campi del lead identificato
    static void updateLead(Error err,Lead lea)
    {
        Savepoint   sp;
        
        sp = Database.setSavepoint();
            
        try
        {
            if(lea.Z_AttesaConfermaUserName__c == true || lea.Z_AttesaConfermaEmail__c == true)
            {
                lea.Z_Email__c                       =   lea.Z_EmailTmp__c;
                lea.Z_AttesaConfermaUserName__c =   false;
                lea.Z_EmailTmp__c               =   null;
                lea.Z_AttesaConfermaEmail__c    =   false;
                update lea;
            }
            
            List<Z_PortalUser__c>   listUserPortal1 =   [SELECT Id,Z_Macrocategoria_JSON__c,Z_Lead__c,Z_Contatto__c,Z_Login__c FROM Z_PortalUser__c WHERE Z_Lead__c =:lea.id];
            
            if(!listUserPortal1.isEmpty())
            {
                listUserPortal1[0].Z_Login__c   =   lea.Z_Email__c;
                update listUserPortal1;
            }
            else
                creaUtentePortale(err,'Lead',lea.Email,lea.Id,lea.Z_Facebook_ID__c, lea.Z_PasswordTmp__c);
            
            err.setMsg('0', Cost.WS_Valid_Code);
        }
        catch (Exception e)
        {
            err.setMsg('9', 'Errore chiave duplicata!');
            if(sp != null) Database.rollback(sp);
        }
    }
    
    //*******************************************************************CREA IL PORTAL USER POST MODIFICA LEAD/CONTACT
    static void creaUtentePortale(Error err,String tipoOggetto,String emailTmp,String identificativoObj,String idfb, String tempPassword)
    {
        Z_PortalUser__c utentePortNew = new Z_PortalUser__c();
        if(tipoOggetto  ==  'Lead')
        {
            utentePortNew.Z_Login__c        =   emailTmp;
            utentePortNew.Z_Lead__c         =   identificativoObj;
            utentePortNew.Z_isEnabled__c    =   true;
            utentePortNew.Z_Facebook_ID__c  =   idfb;
            utentePortNew.Z_Password__c     =   tempPassword;
            
        }
        else if (tipoOggetto    ==  'Contact')
        {
            utentePortNew.Z_Login__c        =   emailTmp;
            utentePortNew.Z_Contatto__c     =   identificativoObj;
            utentePortNew.Z_isEnabled__c    =   true;
            utentePortNew.Z_Facebook_ID__c  =   idfb;
            utentePortNew.Z_Password__c     =   tempPassword;
        }
        
        insert utentePortNew;
    }
    
    //*******************************************Metodo che segnala che l'input non ha trovato alcuna corrispondenza
    static void invalidRecord(Error err, String code, String description)
    {
        err.setMsg(code, description);
    }

    global class AnagRequest
    {   
        webservice String idNominativo;
        
        public AnagRequest(String idNominativo) 
        {
            
            this.idNominativo   = idNominativo;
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
}