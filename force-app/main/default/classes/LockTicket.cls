/********************************
    Creata da: Ramona
    Data: 09 giugno 2010
     
 	Classi di test: Test_CallCenter
********************************/

public class LockTicket
{   
    public Case      caso; 
    public Boolean   viewLink{get; set;}
    public static Boolean varInCarico = true;
     
     public LockTicket(ApexPages.StandardController stdController)
     { 
         system.debug('&&&& LockTicket ');
         caso = [Select c.Status, c.Id, c.Origin
                 From Case c                       
                 Where Case.Id = :ApexPages.currentPage().getParameters().get('id')];
         system.debug('&&&& caso.status '+ caso.status ); 

     }
     
     //Metodo legato al pulsante "Presa In Carico"
     public PageReference Lock()
     {     
         PageReference page = null;
        //Cambio titolarità tkt. Viene forzato lo stato 'In Carico' e
        //viene l'utente che esegue il cambio di stato      
        if(caso.Status == 'Da Assegnare' )
        {
         caso.OwnerId = UserInfo.getUserId();
         caso.Status  = 'In Carico';
         varInCarico = false;
         update caso;        
        }
        else
        {
            //errore
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'ATTENZIONE!!! Operazione non valida. Il tkt deve essere in stato "Da Assegnare"');
            ApexPages.addMessage(m);
            return null;      
        }
        return new PageReference('/'+ caso.Id);
    }
    
    //Metodo legato al pulsante "Chiudi"
    public PageReference ChiudiCaso()
     {     
         PageReference page = null;
        //Cambio titolarità tkt. Viene forzato lo stato 'In Carico' e
        //viene l'utente che esegue il cambio di stato
       
        if (caso.Origin != 'Account BT'&& caso.Origin != 'Account Mercato')
        {        
         caso.Z_Caso_Servizio__c  = 'Problema Prodotto';
         caso.Z_Caso_Oggetto__c  = 'Chiarimento/Approfondimento Tecnico';
         
         caso.Status  = 'Chiuso';
         system.debug('&&&& caso .Status:   ' + caso.Status);

         update caso; 
         system.debug('Dopo update');
        } else
        {
         //errore
         ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'ATTENZIONE!!! Operazione non valida. Il tkt deve avere una Categoria diversa da "Account BT" o "Account Mercato" ');
         ApexPages.addMessage(m);
         return null;
        }
            
        return new PageReference('/'+ caso.Id);
    }
    
    //Metodo che gestisce l'assegnazione del tkt da InCarico a DaAssegnare e relativa coda
    //E' legato al pulsante Assegna Coda
    public PageReference AssegnaCoda()
     {                 
         //permette di far scattare le regole di WF legate all'assegnazione del tkt
         //alla coda in base allo stato "Da Assegnare" e Oggetto= "ZED...."
         Database.DMLOptions dmo = new Database.DMLOptions();
         dmo.assignmentRuleHeader.useDefaultRule= true;     
         
         caso.Status  = 'Da Assegnare';
         caso.setOptions(dmo);
        
         system.debug('&&&& caso .Status:   ' + caso.Status);
         update caso; 
    
         system.debug('Dopo update');
         
         return new PageReference('/'+ caso.Id);
     }
    
    //Ramona: 22/06/2011 
    //Metodo legato al pulsante "FollowUp"
    public PageReference FollowUpCaso()
     {     
        PageReference page = null;
        //Cambio titolarità tkt. Viene forzato lo stato 'In Carico' e
        //viene forzato l'utente che esegue il cambio di stato
       
        if (caso.Origin != 'Account BT'&& caso.Origin != 'Account Mercato')
        {        
         caso.Z_Caso_Servizio__c  = 'Problema Prodotto';
         caso.Z_Caso_Oggetto__c  = 'Follow up';
         
         caso.Status  = 'Chiuso';
         system.debug('&&&& caso .Status:   ' + caso.Status);

         update caso; 
         system.debug('Dopo update');
        } else
        {
         //errore
         ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING, 'ATTENZIONE!!! Operazione non valida. Il tkt deve avere una Categoria diversa da "Account BT" o "Account Mercato" ');
         ApexPages.addMessage(m);
         return null;
        }
        return new PageReference('/'+ caso.Id);
    }
}