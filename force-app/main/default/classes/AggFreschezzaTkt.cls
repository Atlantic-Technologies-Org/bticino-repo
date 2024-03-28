/********************************
    Creata da: Ramona
    Data: 26/07/16
    Descrizione: Classe legata al pulsante "Aggiorna Freschezza" presente sul tkt.
    			Viene impostata la data odierna nel campo Data/ora Freschezza e il colore verde sul campo
    			Freschezza presenti sull'oggetto account.
    			Il cliente viene cercato tra gli account prendendo il codice cliente (non codice SF) presente nel tkt.
    
    Classe di Test: Test_AggiornaFreschezza
********************************/

public class AggFreschezzaTkt
{   
    public Case      caso;
    public Account   account;
     
     public AggFreschezzaTkt(ApexPages.StandardController stdController)
     { 
         system.debug('&&&& AggFreschezzaTkt ');
         caso = [Select c.Z_Codice_Cliente__c
                 From Case c                       
                 Where Case.Id = :stdController.getId()];
         system.debug('&&&& caso.Z_Codice_Cliente__c '+ caso.Z_Codice_Cliente__c ); 

     }
     
     //Metodo per la gestione dell'aggiornamento della freschezza sull'account
     public PageReference AggFre()
     {     
         PageReference page = null;
        //Si aggiorna il campo Data/ora Freschezza (Z_DataOraFreschezza__c) e
        //il campo Freschezza (Z_Freschezza__c)
       
        if(String.isNotBlank(caso.Z_Codice_Cliente__c))
        {
         system.debug('&&&& Account ');
         account = [Select 	Z_IDCliente__c, Z_DataOraFreschezza__c, Z_Freschezza__c
                 From Account                       
                 Where account.Z_IDCliente__c = :caso.Z_Codice_Cliente__c];
         
         account.Z_DataOraFreschezza__c = datetime.now();
         account.Z_Freschezza__c  = '1';
         update account; 
        }
        else
        {
            //errore
            SystemMessage.MessageWarning ('ATTENZIONE!!! Non è possibile aggiornare l\'anagrafica. Nessun cliente codificato presente nel ticket.');
            return null;      
        }
        return new PageReference('/'+ caso.Id);
    }
}