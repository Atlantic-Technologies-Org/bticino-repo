/********************************
    Creata da: Ramona
    Data: 26/07/16
    Descrizione: Classe legata al pulsante "Aggiorna Freschezza" presente sul tkt.
    			Viene impostata la data odierna nel campo Data/ora Freschezza e il colore verde sul campo
    			Freschezza presenti sull'oggetto account.
    			Il cliente viene cercato tra gli account prendendo il codice cliente (non codice SF) presente nel tkt.
    
    Classe di Test: Test_AggFreschAccount
********************************/

public class AggFreschezzaAcc
{   
    public Account   account;
     
     public AggFreschezzaAcc(ApexPages.StandardController stdController)
     { 
         system.debug('&&&& AggFreschezzaTkt ');
         account = [Select 	Id, Z_DataOraFreschezza__c, Z_Freschezza__c
                 From Account                       
                 Where Id = :stdController.getId()];
                 
         system.debug('&&&& account.id '+ account.id); 

     }
     
     //Metodo per la gestione dell'aggiornamento della freschezza sull'account
     public PageReference AggFreAcc()
     {     
         PageReference page = null;
        //Si aggiorna il campo Data/ora Freschezza (Z_DataOraFreschezza__c) e
        //il campo Freschezza (Z_Freschezza__c)
       
        if(String.isNotBlank(account.Id))
        {
         system.debug('&&&& Account ');
         account.Z_DataOraFreschezza__c = datetime.now();
         account.Z_Freschezza__c  = '1';
         update account; 
        }
        else
        {
            //errore
            SystemMessage.MessageWarning ('ATTENZIONE!!! Non è possibile aggiornare l\'anagrafica. ID SF null.');
            return null;      
        }
        return new PageReference('/'+ account.Id);
    }
}