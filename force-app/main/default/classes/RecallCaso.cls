/*********************
* Creato da: Ramona
* Data: 28 Febbraio 2012
*********************/

public class RecallCaso
{
    
    public Case        caso_Orig;
    public Boolean     viewLink{get; set;}
    

    
    public RecallCaso(ApexPages.StandardController stdController)
    {
        
        //Recupero il Caso da clonare
        caso_Orig = [Select c.AccountId, c.CaseNumber, c.Description, c.Id, c.Origin, 
                            c.Subject, c.Z_Caso_Led__c, c.Z_Caso_Oggetto__c, c.Z_Caso_Rif_Cliente__c, 
                            c.Z_Caso_Servizio__c, c.Z_Caso_Sollecito__c, c.Z_Codice_Cliente__c, 
                            c.Z_Utente_Finale_Cap__c, c.Z_Utente_Finale_Email__c, c.Z_Utente_Finale_Fax__c, 
                            c.Z_Utente_Finale_Indirizzo__c, c.Z_Utente_Finale_Localita__c, 
                            c.Z_Utente_Finale_Provincia__c, c.Z_Utente_Finale_RagSoc__c, 
                            c.Z_Utente_Finale_Telefono__c
                       from Case c
                       Where Case.Id = :ApexPages.currentPage().getParameters().get('id')];
        viewLink = false;
    }
    
    public PageReference RecallCaso()
    {  
            system.debug('&&&& RecallCaso');
        PageReference page = null;
        
        Database.error err1;
        Case caso_Clone = new Case();
        
        try 
        {    
            system.debug('&&&& TRY RecallCaso');
            caso_Clone = caso_Orig.clone(false,false);
            
            //Aggiungo il riferimento al caso originale
            caso_clone.ParentId = caso_Orig.Id;
           
            //if (caso_Orig.Origin != 'Account BT'&& caso_Orig.Origin != 'Account Mercato'&& caso_Orig.Origin != 'STC FTC-CAT')
            //{        
             
             caso_Clone.Origin  = 'BT Outbound';
             caso_Clone.Z_Caso_Servizio__c  = 'Appuntamenti';
             caso_Clone.Z_Caso_Oggetto__c  = 'ZED BT Outbound';
             
             caso_Clone.Status  = 'Da Assegnare';
             system.debug('&&&& caso .Status:   ' + caso_Clone.Status);
             
             //metodo per la gestione delle regole di assegnazione delle code
             Database.DMLOptions dmo = new Database.DMLOptions();
             dmo.assignmentRuleHeader.useDefaultRule = true;
              
             caso_Clone.setOptions(dmo);             
             Database.SaveResult result1 = Database.insert(caso_Clone,false);
             
             system.debug('&&&& result1 RecallCaso' + caso_Clone.Z_Caso_Oggetto__c);
             
             page = new PageReference('/'+caso_Clone.Id);
             page.setRedirect(true);
             
          /*  } else
            {
             //errore
             ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'ATTENZIONE!!! Operazione non valida. Il tkt deve avere una Categoria diversa da "Account BT", "Account Mercato" o "STC FTC-CAT"');
             ApexPages.addMessage(m);
             return null;
            }*/
            
        }catch(System.DMLException e)
        {
             system.debug('&&&& catch RecallCaso');
            if(caso_Clone!=null && caso_Clone.Id!=null)
              delete(caso_Clone);
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, SystemMessage.getWellFormedMessage(e)));
        }
        viewLink = true;
        return page;
    }
    
    public PageReference backCaso()
    {
        PageReference page = new PageReference('/'+caso_Orig.Id);
        system.debug('&&&& caso .page :   ' );
        //PageReference page = new PageReference('/500S0000001S1UW');
        system.debug('&&&& caso .page :   ' + page );
        
        page.setRedirect(true);
        return page;
    }
}